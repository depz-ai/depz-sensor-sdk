import Foundation

/// Plays the board's side of a `.depzrec` capture: each piece comes once the host has written what came
/// before it in the capture.
public final class ReplayLink: Link, @unchecked Sendable {
    private struct Rx {
        let tUs: Int
        let data: [UInt8]
        let txBefore: Int
    }

    public let name: String
    /// The capture's first line.
    public let header: [String: Any]
    private var rx: [Rx] = []
    private var tx: [UInt8] = []
    private var syncs: [Int: [TimeSync]] = [:]  // before the rx piece of that index
    private let strict, realtime: Bool
    private let started = DepzDevice.hostNowUs()
    private let hostT0Us: Int?
    private let state = NSCondition()  // guards the block below
    private var next = 0
    private var written = 0
    private var closed = false
    private var arrival = 0
    var onSync: ((TimeSync) -> Void)?

    /// - Parameters:
    ///   - strict: a write that differs from the capture's throws `.replayMismatch`
    ///   - realtime: at the pace of the recording
    public convenience init(url: URL, strict: Bool = false, realtime: Bool = false) throws {
        let data: Data
        do { data = try Data(contentsOf: url) } catch { throw DepzError.io("\(url.path): \(error.localizedDescription)") }
        try self.init(data: data, name: url.lastPathComponent, strict: strict, realtime: realtime)
    }

    public init(data: Data, name: String, strict: Bool = false, realtime: Bool = false) throws {
        (self.name, self.strict, self.realtime) = ("replay:" + name, strict, realtime)
        // Foundation drops a byte order mark; the format has none.
        guard !data.starts(with: [0xEF, 0xBB, 0xBF]), let text = String(data: data, encoding: .utf8) else { throw DepzError.invalidArgument("\(name): not UTF-8 text") }
        guard !text.isEmpty else { throw DepzError.invalidArgument("\(name): empty, no .depzrec capture") }
        let lines = Data(text.utf8).split(separator: 0x0A, omittingEmptySubsequences: false)
        func object(_ i: Int) throws -> [String: Any] {
            // JSONSerialization takes any depth; the format does not.
            guard Self.depth(lines[i]) <= 256, let o = try? JSONSerialization.jsonObject(with: Data(lines[i])) as? [String: Any] else {
                throw DepzError.invalidArgument("\(name):\(i + 1): not a JSON object")
            }
            return o
        }
        header = try object(0)
        hostT0Us = Self.integer(header["host_t0_us"]).flatMap { HostClock.isTime($0) ? $0 : nil }
        for i in 1..<max(1, lines.count) {
            if lines[i].allSatisfy({ [0x20, 0x09, 0x0D].contains($0) }) { continue }
            let line = try object(i)
            func bad(_ what: String) -> DepzError { .invalidArgument("\(name):\(i + 1): \(what)") }
            guard let t = Self.integer(line["t"]), t >= 0 else { throw bad("'t' must be a non-negative integer") }
            guard let dir = line["dir"] as? String else { throw bad("'dir' must be a string") }
            guard let hex = line["data"] as? String, let bytes = [UInt8](hex: hex) else { throw bad("'data' must be a hex string") }
            if dir == "sync", hostT0Us != nil, let o = Self.integer(line["offset_us"]), let r = Self.integer(line["rtt_us"]),
                let h = Self.integer(line["host_us"]), [o, r, h].allSatisfy(HostClock.isTime)
            {
                syncs[rx.count, default: []].append(TimeSync(offsetUs: o, rttUs: r, syncedAtHostUs: h))
            }
            if dir == "rx" {
                rx.append(Rx(tUs: t, data: bytes, txBefore: tx.count))
            } else {
                tx += bytes
            }
        }
    }

    private static func depth(_ line: Data) -> Int {
        var now = 0, most = 0, inString = false, escaped = false
        for b in line {
            if inString {
                if escaped { escaped = false } else if b == 0x5C { escaped = true } else if b == 0x22 { inString = false }
            } else if b == 0x22 {
                inString = true
            } else if b == 0x5B || b == 0x7B {
                now += 1
                most = max(most, now)
            } else if b == 0x5D || b == 0x7D {
                now -= 1
            }
        }
        return most
    }

    /// A JSON integer; not a boolean, not a number with a fraction.
    private static func integer(_ v: Any?) -> Int? {
        guard let n = v as? NSNumber, !(v is Bool) || !isBool(n) else { return nil }
        let type = String(cString: n.objCType)
        return type == "d" || type == "f" ? nil : Int(exactly: n)
    }
    private static func isBool(_ n: NSNumber) -> Bool {
        #if canImport(ObjectiveC)
        return CFGetTypeID(n) == CFBooleanGetTypeID()
        #else
        return String(cString: n.objCType) == "c" || String(cString: n.objCType) == "B"
        #endif
    }

    /// When the piece served last came, on the recording's clock.
    var arrivalUs: Int { state.locked { arrival } }
    public var isClosed: Bool { state.locked { closed } }
    /// Pieces not played yet.
    public var rxRemaining: Int { state.locked { rx.count - next } }
    /// Bytes of the capture the host has not written yet.
    public var txRemaining: Int { state.locked { tx.count - written } }

    public func read(timeout: TimeInterval) throws -> [UInt8] {
        let deadline = Date(timeIntervalSinceNow: timeout)
        let piece: Rx = try state.locked {
            while true {
                if closed { throw DepzError.closed("the replay is closed") }
                if next < rx.count, written >= rx[next].txBefore { return rx[next] }
                if !state.wait(until: deadline) { return Rx(tUs: 0, data: [], txBefore: -1) }
            }
        }
        if piece.txBefore < 0 { return [] }
        if realtime {
            let wait = Double(started + piece.tUs - DepzDevice.hostNowUs()) / 1e6
            let budget = deadline.timeIntervalSinceNow
            if wait > 0 { Thread.sleep(forTimeInterval: max(0, min(wait, budget))) }
            if wait > budget { return [] }
        }
        for s in syncs[next] ?? [] { onSync?(s) }
        state.locked {
            if let hostT0Us { arrival = hostT0Us + piece.tUs } else { arrival = Int.max }
            next += 1
        }
        return piece.data
    }

    public func write(_ data: [UInt8]) throws {
        try state.locked {
            if closed { throw DepzError.closed("the replay is closed") }
            if strict {
                let end = min(written + data.count, tx.count)
                let want = Array(tx[min(written, tx.count)..<end])
                guard want == data else {
                    throw DepzError.replayMismatch("\(name): at tx byte \(written) wrote \(data.hex), the capture has \(want.hex)")
                }
            }
            written += data.count
            state.broadcast()
        }
    }

    public func close() {
        state.locked {
            closed = true
            state.broadcast()
        }
    }
}

/// Writes everything that passes a link into a `.depzrec` file.
public final class RecordingLink: Link, @unchecked Sendable {
    private let inner: Link
    private let lock = NSLock()
    private var file: FileHandle?
    private let t0Us = DepzDevice.hostNowUs()

    /// - Parameter header: more fields for the capture's first line, such as "device"
    public init(_ inner: Link, to url: URL, header: [String: Any] = [:]) throws {
        self.inner = inner
        var line: [String: Any] = [
            "schema": "depz.rec/1", "created_utc": ISO8601DateFormatter().string(from: Date()), "host_t0_us": t0Us,
        ]
        line.merge(header) { $1 }
        guard JSONSerialization.isValidJSONObject(line) else { throw DepzError.invalidArgument("header: not JSON") }
        do {
            try Data().write(to: url)
            file = try FileHandle(forWritingTo: url)
        } catch { throw DepzError.io("\(url.path): \(error.localizedDescription)") }
        put(line)
    }

    public var name: String { inner.name }
    public var isClosed: Bool { inner.isClosed }

    private func put(_ line: [String: Any]) {
        guard var data = try? JSONSerialization.data(withJSONObject: line, options: [.sortedKeys]) else { return }
        data.append(0x0A)
        lock.locked { try? file?.write(contentsOf: data) }
    }
    private func put(_ dir: String, _ data: [UInt8], _ more: [String: Any] = [:]) {
        put(["t": DepzDevice.hostNowUs() - t0Us, "dir": dir, "data": data.hex].merging(more) { $1 })
    }

    public func read(timeout: TimeInterval) throws -> [UInt8] {
        let data = try inner.read(timeout: timeout)
        if !data.isEmpty { put("rx", data) }
        return data
    }
    public func write(_ data: [UInt8]) throws {
        put("tx", data)  // first: a quick reply must not be in the file before its request
        try inner.write(data)
    }
    public func close() {
        lock.locked {
            try? file?.close()
            file = nil
        }
        inner.close()
    }

    // A sync the SDK makes for its own clock is a line of its own, not a request: the capture plays without it.

    static func isLive(_ link: Link) -> Bool {
        if let r = link as? RecordingLink { return isLive(r.inner) }
        return !(link is ReplayLink)
    }
    static func writeSync(_ link: Link, _ data: [UInt8]) throws {
        if let r = link as? RecordingLink { try writeSync(r.inner, data) } else { try link.write(data) }
    }
    static func syncDone(_ link: Link, _ s: TimeSync) {
        guard let r = link as? RecordingLink else { return }
        r.put("sync", [], ["offset_us": s.offsetUs, "rtt_us": s.rttUs, "host_us": s.syncedAtHostUs])
        syncDone(r.inner, s)
    }
}
