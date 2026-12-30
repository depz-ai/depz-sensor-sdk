import Foundation

/// One link in use: the reader thread, and which reply belongs to which request.
final class Connection: @unchecked Sendable {
    typealias Matcher = (Packet) throws -> Any?

    private final class Pending {
        let cmd: Int
        let matcher: Matcher?  // nil: an OK status completes it
        var result: Result<Any, Error>?
        init(_ cmd: Int, _ matcher: Matcher?) { (self.cmd, self.matcher) = (cmd, matcher) }
    }

    let link: Link
    let stats = LinkStats()
    let events = SensorStream<DeviceEvent>(report: nil)
    private(set) lazy var sync = ClockSync(self)

    private let state = NSCondition()  // guards the block below; signalled on a result and at the end
    private var pending: [Pending] = []
    private var closing = false
    private var readerDone = false
    private var lostError: DepzError?
    private var defaultTimeout: TimeInterval
    private var crc = CrcType.none
    private weak var currentOwner: DepzDevice?
    private var ownerID: ObjectIdentifier?
    private var finishers: [(DepzError) -> Void] = []

    private let txLock = NSLock()
    private var txSeq = 0
    private var lastRxSeq: Int?
    private var parser = PacketParser()
    private var reader: Thread?

    init(_ link: Link, timeout: TimeInterval) {
        self.link = link
        defaultTimeout = timeout
        sync.hookReplay()
        let t = Thread { [self] in run() }
        t.name = "depz-reader"
        t.qualityOfService = .userInitiated
        reader = t
    }

    func start() { reader?.start() }

    var timeout: TimeInterval {
        get { state.locked { defaultTimeout } }
        set { state.locked { defaultTimeout = newValue } }
    }
    var txCrcType: CrcType {
        get { state.locked { crc } }
        set { state.locked { crc = newValue } }
    }
    var lost: DepzError? { state.locked { lostError } }
    var isClosed: Bool { state.locked { closing || lostError != nil } }

    func own(_ device: DepzDevice) {
        state.locked { (currentOwner, ownerID) = (device, ObjectIdentifier(device)) }
    }
    /// The device object went away without `close()`.
    func released(_ id: ObjectIdentifier) {
        if state.locked({ ownerID == id }) { close() }
    }

    /// `finish` runs when the reader ends: at once when it has.
    func onEnd(_ finish: @escaping (DepzError) -> Void) {
        let now: Bool = state.locked {
            if !readerDone { finishers.append(finish) }
            return readerDone
        }
        if now { finish(endError()) }
    }

    private func endError() -> DepzError { state.locked { lostError } ?? .closed("the device is closed") }

    func checkOpen() throws {
        let error: DepzError? = state.locked { lostError ?? (closing ? .closed("the device is closed") : nil) }
        if let error { throw error }
    }

    func close() {
        state.locked { closing = true }
        sync.stop()
        link.close()
        guard Thread.current !== reader else { return }
        let deadline = Date(timeIntervalSinceNow: 2)
        state.locked { while !readerDone, state.wait(until: deadline) {} }
    }

    // MARK: sending

    func send(_ cmd: Int, _ payload: [UInt8], crcType: CrcType? = nil, write: (([UInt8]) throws -> Void)? = nil) throws {
        try checkOpen()
        let crcType = crcType ?? txCrcType
        try txLock.locked {
            let frame = try Framing.buildPacket(cmd: cmd, payload: payload, seq: txSeq, crcType: crcType)
            do {
                if let write { try write(frame) } else { try link.write(frame) }
            } catch DepzError.closed(let why) {
                if state.locked({ closing }) { throw DepzError.closed(why) }
                throw DepzError.deviceLost("\(link.name): the link closed under a request: \(why)")
            }
            txSeq = (txSeq + 1) & 0xFF
            stats.add {
                $0.txPackets += 1
                $0.txBytes += frame.count
            }
        }
    }

    /// Sends and waits for what `matcher` claims, or without one for the OK status.
    func request(
        _ cmd: Int, _ payload: [UInt8], timeout: TimeInterval?, write: (([UInt8]) throws -> Void)? = nil, matcher: Matcher?
    ) throws -> Any {
        try checkOpen()
        let p = Pending(cmd, matcher)
        let wait: TimeInterval = try state.locked {
            guard !pending.contains(where: { $0.cmd == cmd }) else { throw DepzError.busy(cmd: cmd) }
            // checkOpen() ran before the lock: an end in between has already failed everything pending
            guard !readerDone else { throw lostError ?? .closed("the device is closed") }
            pending.append(p)
            return timeout ?? defaultTimeout
        }
        do {
            try send(cmd, payload, write: write)
        } catch {
            state.locked { pending.removeAll { $0 === p } }
            throw error
        }
        let deadline = Date(timeIntervalSinceNow: wait)
        let result: Result<Any, Error>? = state.locked {
            while p.result == nil, state.wait(until: deadline) {}
            pending.removeAll { $0 === p }
            return p.result
        }
        guard let result else { throw DepzError.noReply(cmd, wait) }
        return try result.get()
    }

    private func complete(_ p: Pending, _ result: Result<Any, Error>) {  // under `state`
        p.result = result
        pending.removeAll { $0 === p }
        state.broadcast()
    }

    // MARK: the reader thread

    private func run() {
        while !state.locked({ closing }) {
            do {
                let data = try link.read(timeout: 0.05)
                if data.isEmpty { continue }
                stats.add { $0.rxBytes += data.count }
                autoreleased {
                    for event in parser.feed(data) { take(event) }
                }
                stats.add { $0.headerErrors = parser.headerErrors }
            } catch {
                lose(error)
                break
            }
        }
        let why: DepzError = endError()
        let finish: [(DepzError) -> Void] = state.locked {
            for p in pending { p.result = .failure(why) }
            pending.removeAll()
            readerDone = true
            state.broadcast()
            defer { finishers.removeAll() }
            return finishers
        }
        for f in finish { f(why) }
        events.finish(why)
    }

    private func autoreleased(_ body: () -> Void) {
        #if canImport(ObjectiveC)
        autoreleasepool(invoking: body)
        #else
        body()
        #endif
    }

    private func lose(_ error: Error) {
        let message = (error as? DepzError)?.description ?? "\(error)"
        let first: Bool = state.locked {
            guard !closing else { return false }
            lostError = .deviceLost(message)
            return true
        }
        guard first else { return }
        sync.stop()
        link.close()
        events.emit(.disconnected(message))
    }

    private func take(_ event: PacketParser.Event) {
        switch event {
        case .crcError(let cmd, let seq):
            stats.add { $0.crcErrors += 1 }
            events.emit(.crcError(cmd: cmd, seq: seq))
        case .trash(let data):
            stats.add { $0.trashBytes += data.count }
            events.emit(.trash(data))
        case .packet(let packet):
            stats.add { $0.rxPackets += 1 }
            if let last = lastRxSeq, packet.seq != (last + 1) & 0xFF {
                let expected = (last + 1) & 0xFF
                stats.add { $0.seqGaps += 1 }
                events.emit(.seqGap(expected: expected, received: packet.seq, missed: (packet.seq - expected) & 0xFF))
            }
            lastRxSeq = packet.seq
            dispatch(packet)
        }
    }

    private func dispatch(_ packet: Packet) {
        let payload = packet.payload
        if packet.cmd == Common.Rpt.status.rawValue, let r = try? Common.StatusReport(payload) {
            let handled: Bool = state.locked {
                guard r.cmd != 0, let p = pending.first(where: { $0.cmd == r.cmd }) else { return false }
                switch r.status {
                case Common.Status.ok.rawValue: if p.matcher == nil { complete(p, .success(())) }  // else its report follows
                case Common.Status.busy.rawValue: complete(p, .failure(DepzError.busy(cmd: r.cmd)))
                default: complete(p, .failure(DepzError.status(cmd: r.cmd, status: r.status)))
                }
                return true
            }
            if !handled { events.emit(.status(r.status)) }
            return
        }

        let claimed: Bool = state.locked {
            for p in pending {
                guard let matcher = p.matcher else { continue }
                do {
                    guard let result = try matcher(packet) else { continue }
                    complete(p, .success(result))
                } catch {
                    let why = (error as? DepzError)?.description ?? "\(error)"
                    complete(p, .failure(DepzError.invalidReply(cmd: p.cmd, why)))
                }
                return true
            }
            return false
        }
        if claimed { return }

        switch packet.cmd {
        case Common.Rpt.syncTime.rawValue where sync.mode == .auto: return  // the late answer to a sync that timed out
        case Common.Rpt.sequenceError.rawValue:
            if let r = try? Common.SequenceErrorReport(payload) {
                stats.add { $0.deviceSeqErrors += 1 }
                return events.emit(.sequenceError(expected: r.expectedSeq, received: r.receivedSeq))
            }
        case Common.Rpt.text.rawValue:
            if let r = try? Common.TextReport(payload) { return events.emit(.text(cmd: r.cmd, r.text)) }
        case Common.Rpt.temperature.rawValue:
            if let r = try? Common.TemperatureReport(payload) {
                return events.emit(.temperature(timestampUs: r.timestampUs, celsius: r.celsius))
            }
        default: break
        }
        do {
            if let owner = state.locked({ currentOwner }), try owner.handleReport(packet) { return }
        } catch {
            stats.add { $0.reportErrors += 1 }
            return
        }
        events.emit(.text(cmd: packet.cmd, payload.hex))
    }
}
