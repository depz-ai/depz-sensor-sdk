import Foundation

/// The BNO085 / BNO086 nine-axis motion sensor. A hub in the chip fuses the measurements: enable the
/// outputs you want and read `reports`.
///
///     try imu.hardwareReset()
///     try imu.enable(.rotationVector, hz: 100)
///     for try await report in imu.reports {
///         if let q = report.quaternion { … }
///     }
public final class Bno086: DepzDevice, @unchecked Sendable {
    enum Cmd: Int { case sensorReset = 0x32, sensorWakeUp, sendShtpPacket }
    enum Rpt: Int { case data = 0x91 }

    /// Waits for one kind of the hub's answers.
    private final class Listener {
        let id: Int
        let sensor: Int?
        var queue: [[UInt8]] = []
        init(_ id: Int, _ sensor: Int?) { (self.id, self.sensor) = (id, sensor) }
    }

    /// What the enabled outputs send. `parseErrors` counts the packets that were cut short.
    public let reports: SensorStream<Bno086Report>

    private let txLock = NSLock()  // from a frame's number to its OK
    private let state = NSCondition()  // guards the block below; signalled when an answer came, on a reset and at the end
    private var shtp = Shtp.Layer()
    private var listeners: [Listener] = []
    private var ended: DepzError?
    private var resetComplete = false
    private var advertised: [UInt8] = []
    private var commandSeq = 0
    private var attempts = 5
    private var backoff: TimeInterval = 0.2

    override init(core: Connection) {
        reports = Self.stream(core, report: Rpt.data.rawValue, capacity: 1024)
        super.init(core: core)
        core.onEnd { [weak self] why in
            guard let self else { return }
            self.state.locked {
                self.ended = why
                self.state.broadcast()
            }
        }
    }

    /// How often a frame is sent before the board is `.busy`, at least once.
    public var busyRetries: Int {
        get { state.locked { attempts } }
        set { state.locked { attempts = max(1, newValue) } }
    }
    /// The pause between two of them, seconds. The board wants 0.2 or more.
    public var busyBackoff: TimeInterval {
        get { state.locked { backoff } }
        set { state.locked { backoff = max(0, newValue) } }
    }
    /// What the hub said of itself after the last reset, as it came.
    public var advertisement: [UInt8] { state.locked { advertised } }

    // MARK: from the hub

    override func handleReport(_ packet: Packet) throws -> Bool {
        guard packet.cmd == Rpt.data.rawValue else { return false }
        guard packet.payload.count >= 9 else {
            reports.countParseError()
            return true
        }
        let time = packet.payload.u64le(1)
        guard let cargo = state.locked({ shtp.feed(Array(packet.payload[9...]), captureUs: time) }) else { return true }
        switch Shtp.Channel(rawValue: cargo.channel) {
        case .command: state.locked { advertised += cargo.payload }
        case .executable:
            guard cargo.payload.first == Shtp.Executable.reset.rawValue else { break }
            state.locked {
                resetComplete = true
                state.broadcast()
            }
        case .control: for reply in Sh2.split(cargo.payload) { post(reply.u8(0), reply) }
        case .input, .inputWake: Bno086Report.parse(cargo.payload, capturedUs: cargo.captureUs).forEach(emit)
        case .gyroRotation: Bno086Report.parseGyroIntegrated(cargo.payload, capturedUs: cargo.captureUs).map(emit)
        case nil: break
        }
        return true
    }

    private func emit(_ report: Bno086Report) {
        if case .flushCompleted(let sensor) = report.value { post(report.sensorId, sensor: sensor, []) }
        var report = report
        report.hostTime = hostTime(report.timestampUs, stream: report.sensorId)
        reports.emit(report)
    }

    private func post(_ id: Int, sensor: Int? = nil, _ reply: [UInt8]) {
        state.locked {
            for l in listeners where l.id == id && l.sensor == sensor { l.queue.append(reply) }
            state.broadcast()
        }
    }

    // MARK: to the hub

    private func sendShtp(_ channel: Shtp.Channel, _ payload: [UInt8]) throws {
        try txLock.locked {
            let frame = try state.locked { try shtp.nextFrame(channel.rawValue, payload) }
            var attempt = 1
            while true {
                do {
                    return try requestOk(Cmd.sendShtpPacket.rawValue, frame)
                } catch DepzError.busy where attempt < busyRetries {
                    attempt += 1
                    Thread.sleep(forTimeInterval: busyBackoff)
                }
            }
        }
    }

    private func listening<T>(_ id: Int, sensor: Int? = nil, _ body: (Listener) throws -> T) throws -> T {
        let listener = Listener(id, sensor)
        try state.locked {
            if let ended { throw ended }
            listeners.append(listener)
        }
        defer { state.locked { listeners.removeAll { $0 === listener } } }
        return try body(listener)
    }

    /// The next answer; one that is there already counts whatever the time.
    private func next(_ listener: Listener, _ deadline: Date, _ timeout: TimeInterval) throws -> [UInt8] {
        try state.locked {
            while listener.queue.isEmpty {
                if let ended { throw ended }
                if !state.wait(until: deadline), listener.queue.isEmpty, ended == nil { throw DepzError.noReply(listener.id, timeout) }
            }
            return listener.queue.removeFirst()
        }
    }

    private func decode<R: Sh2Reply>(_ p: [UInt8]) throws -> R {
        do { return try R(p) } catch { throw DepzError.invalidReply(cmd: R.id, "\(error)") }
    }

    /// Sends `payload` and hands the answers of the kind `R` to `take` until it returns something.
    private func exchange<R: Sh2Reply, T>(_ payload: [UInt8], timeout: TimeInterval, take: (R) throws -> T?) throws -> T {
        try listening(R.id) { listener in
            try sendShtp(.control, payload)
            let deadline = Date(timeIntervalSinceNow: timeout)
            while true {
                if let result = try take(decode(next(listener, deadline, timeout))) { return result }
            }
        }
    }

    private func numbered(_ command: Sh2.Command, _ params: [UInt8]) throws -> (seq: Int, payload: [UInt8]) {
        let seq: Int = state.locked {
            defer { commandSeq = (commandSeq + 1) & 0xFF }
            return commandSeq
        }
        return (seq, try Sh2.command(seq: seq, command.rawValue, params))
    }

    private func command<T>(
        _ command: Sh2.Command, _ params: [UInt8] = [], timeout: TimeInterval, take: (Sh2.CommandReply) throws -> T?
    ) throws -> T {
        let (seq, payload) = try numbered(command, params)
        return try exchange(payload, timeout: timeout) { (r: Sh2.CommandReply) in
            r.command == command.rawValue && r.commandSeq == seq ? try take(r) : nil
        }
    }

    /// A command that answers with its status first.
    @discardableResult
    private func checked(_ what: String, _ command: Sh2.Command, _ params: [UInt8] = [], timeout: TimeInterval) throws -> Sh2.CommandReply {
        try self.command(command, params, timeout: timeout) {
            guard $0.r[0] == 0 else { throw DepzError.sensor("\(what) failed: status \($0.r[0])") }
            return $0
        }
    }

    /// A command the hub does not answer.
    private func tell(_ command: Sh2.Command, _ params: [UInt8] = []) throws {
        try sendShtp(.control, try numbered(command, params).payload)
    }

    // MARK: reset and power

    private func forgetHub() {
        state.locked { (resetComplete, shtp, advertised) = (false, Shtp.Layer(), []) }
    }

    /// False when it did not come in time, or the device ended.
    private func waitForReset(_ timeout: TimeInterval) -> Bool {
        let deadline = Date(timeIntervalSinceNow: timeout)
        return state.locked {
            while !resetComplete, ended == nil, state.wait(until: deadline) {}
            return resetComplete
        }
    }

    /// Resets the chip. Every output is off afterwards.
    public func hardwareReset(timeout: TimeInterval = 2) throws {
        forgetHub()
        try requestOk(Cmd.sensorReset.rawValue, timeout: timeout)
        _ = waitForReset(min(timeout, 0.5))  // old board firmware does not pass it on
    }

    /// Pulses the chip's wake pin. It does not end `sleep()`: `powerOn()` does.
    public func wake() throws { try requestOk(Cmd.sensorWakeUp.rawValue) }

    /// Stops every output but those enabled with the flags `[.wakeup, .alwaysOn]`. The hub keeps what is
    /// enabled for `powerOn()`.
    public func sleep() throws { try sendShtp(.executable, [Shtp.Executable.sleep.rawValue]) }
    /// Ends `sleep()`.
    public func powerOn() throws { try sendShtp(.executable, [Shtp.Executable.on.rawValue]) }

    // MARK: outputs

    /// Turns an output on. The hub rounds the rate, mostly up to the next of its own: returns what it
    /// runs. More than 0.9…2.1 times the rate you asked for: it cannot do that one.
    ///
    /// - Parameters:
    ///   - batchUs: the hub may hold reports back this long and send them together
    ///   - sensitivity: the change of the value a report needs, in raw units
    ///   - cfgWord: the sensor's own setting
    @discardableResult
    public func enable(
        _ sensor: Bno086Sensor, hz: Double, batchUs: Int = 0, sensitivity: Int = 0, flags: Feature.Flags = [], cfgWord: Int = 0,
        timeout: TimeInterval = 1
    ) throws -> Feature {
        try enable(
            Feature(
                sensor, intervalUs: Self.intervalUs(hz: hz), batchUs: batchUs, sensitivity: sensitivity, flags: flags, cfgWord: cfgWord),
            timeout: timeout)
    }

    /// The same with an interval in µs.
    @discardableResult
    public func enable(_ feature: Feature, timeout: TimeInterval = 1) throws -> Feature {
        guard let sensor = Bno086Sensor(rawValue: feature.sensorId) else {
            throw DepzError.invalidArgument("no sensor \(feature.sensorId)")
        }
        try setFeature(feature)
        var granted = try getFeature(sensor, timeout: timeout)
        // For up to 0.1 s after a reset the hub answers with what it ran before.
        for _ in 0..<15 where !(0.9 * feature.hz...2.1 * feature.hz).contains(granted.hz) {
            Thread.sleep(forTimeInterval: 0.02)
            granted = try getFeature(sensor, timeout: timeout)
        }
        return granted
    }

    /// Sends the setting without a look at what the hub makes of it.
    public func setFeature(_ feature: Feature) throws { try sendShtp(.control, try Sh2.setFeature(feature)) }

    public func disable(_ sensor: Bno086Sensor) throws { try setFeature(Feature(sensor, intervalUs: 0)) }

    /// How the hub runs `sensor` now.
    public func getFeature(_ sensor: Bno086Sensor, timeout: TimeInterval = 1) throws -> Feature {
        try exchange(Sh2.getFeature(sensor), timeout: timeout) { (f: Feature) in f.sensorId == sensor.rawValue ? f : nil }
    }

    static func intervalUs(hz: Double) throws -> Int {
        let us = (1e6 / hz).rounded(.toNearestOrEven)
        guard hz > 0, hz.isFinite, us <= Double(UInt32.max) else {
            throw DepzError.invalidArgument("\(hz) Hz: not a rate; disable() turns an output off")
        }
        return max(1, Int(us))
    }

    /// Makes the hub send the reports of `sensor` it holds back; returns when they are here.
    public func flush(_ sensor: Bno086Sensor, timeout: TimeInterval = 1) throws {
        try listening(Bno086Report.flushCompletedID, sensor: sensor.rawValue) {
            try sendShtp(.control, Sh2.flush(sensor))
            _ = try next($0, Date(timeIntervalSinceNow: timeout), timeout)
        }
    }

    // MARK: orientation and calibration

    /// Makes the present orientation the zero one, until the next reset.
    public func tareNow(_ axes: Axes = .all, basis: TareBasis = .rotationVector) throws { try tell(.tare, try Sh2.tare(axes, basis)) }
    /// Keeps the tare over a reset.
    public func persistTare() throws { try tell(.tare, Sh2.persistTare) }
    /// Turns the hub's axes by a quaternion; four zeros undo it. These are the hub's own axes: against
    /// the reports' x and y are swapped and z is negated.
    public func setReorientation(x: Double, y: Double, z: Double, w: Double) throws {
        try tell(.tare, try Sh2.reorientation([x, y, z, w]))
    }

    /// Which calibrations run by themselves.
    public func getCalibration(timeout: TimeInterval = 1) throws -> Calibration {
        let r = try checked("reading the calibration", .calibrate, Sh2.getCalibration, timeout: timeout).r
        return Calibration(accel: r[1] != 0, gyro: r[2] != 0, mag: r[3] != 0, planar: r[4] != 0)
    }
    public func setCalibration(_ calibration: Calibration, timeout: TimeInterval = 1) throws {
        try checked("setting the calibration", .calibrate, Sh2.calibration(calibration), timeout: timeout)
    }
    /// Writes what the calibrations found to the hub's flash.
    public func saveDcd(timeout: TimeInterval = 1) throws { try checked("saving the calibration", .saveCalibration, timeout: timeout) }
    /// Whether the hub does that from time to time by itself.
    public func configurePeriodicDcd(_ enable: Bool) throws { try tell(.periodicSave, [enable ? 0 : 1]) }

    /// Forgets the calibration not saved yet and resets the hub. Every output is off afterwards.
    public func clearDcdAndReset(timeout: TimeInterval = 2) throws {
        forgetHub()
        try tell(.clearCalibrationAndReset)
        guard waitForReset(timeout) else {
            throw state.locked { ended } ?? .noReply(Sh2.Command.clearCalibrationAndReset.rawValue, timeout)
        }
        state.locked { shtp.resetTx() }  // what the hub has sent since may be half here
    }

    /// Tells the hub how the device is about to move: it calibrates the gyroscope while it is still.
    /// BNO086 only, a BNO085 ignores it. When the hub wants the device to stop it sends a `.motionRequest`.
    public func setMotionIntent(_ intent: MotionIntent) throws { try tell(.interactiveCalibration, [UInt8(intent.rawValue)]) }
    /// Turns the `.motionRequest` reports on. They come when the request changes, whatever the rate.
    public func enableMotionRequest(hz: Double) throws { try setFeature(Feature(.motionRequest, intervalUs: Self.intervalUs(hz: hz))) }

    // MARK: the hub's flash

    /// All words of a record. An empty one is an error of the `.sensor`.
    public func frsRead(_ record: FlashRecord, timeout: TimeInterval = 2) throws -> [UInt32] {
        var words: [UInt32] = []
        return try exchange(try Sh2.frsRead(record.rawValue), timeout: timeout) { (r: Sh2.FrsReadReply) in
            guard r.frsType == record.rawValue else { return nil }
            let last = try r.isLast()
            words += r.words
            return last ? words : nil
        }
    }

    /// Writes a whole record; no words: erases it. Most records take effect after a reset.
    public func frsWrite(_ record: FlashRecord, _ words: [UInt32], timeout: TimeInterval = 2) throws {
        var at = 0
        try exchange(try Sh2.frsWrite(record.rawValue, words: words.count), timeout: timeout) { (r: Sh2.FrsWriteReply) -> Void? in
            if r.failed { throw DepzError.sensor("writing record 0x\(hexDigits(record.rawValue, 4)) failed: status \(r.status)") }
            if r.completed { return () }
            if r.wantsMore, at < words.count {
                let part = Array(words[at..<min(at + 2, words.count)])
                try sendShtp(.control, try Sh2.frsData(offset: at, part))
                at += part.count
            }
            return nil
        }
    }

    /// Range, resolution, current and rates of a sensor. `.notSupported` for one the hub keeps none of.
    public func getMetadata(_ sensor: Bno086Sensor, timeout: TimeInterval = 2) throws -> Metadata {
        guard let record = FlashRecord.metadata(sensor) else { throw DepzError.notSupported("the hub has no metadata of \(sensor)") }
        return Metadata(try frsRead(record, timeout: timeout))
    }

    // MARK: the hub itself

    /// The hub's software: 10004148 is the part number of a BNO085's, 10004563 of a BNO086's.
    public func productId(timeout: TimeInterval = 1) throws -> ProductID { try productIds(timeout: timeout)[0] }

    /// All parts of the hub's software, the main one first; there are no more when none came for `settle` seconds.
    public func productIds(timeout: TimeInterval = 1, settle: TimeInterval = 0.15) throws -> [ProductID] {
        try listening(ProductID.id) { listener in
            try sendShtp(.control, Sh2.productID)
            var out: [ProductID] = [try decode(next(listener, Date(timeIntervalSinceNow: timeout), timeout))]
            while true {
                let more: [UInt8]
                do {
                    more = try next(listener, Date(timeIntervalSinceNow: settle), settle)
                } catch DepzError.timeout { return out }
                out.append(try decode(more))
            }
        }
    }

    public func getOscillatorType(timeout: TimeInterval = 1) throws -> Oscillator {
        try command(.oscillator, timeout: timeout) {
            guard let type = Oscillator(rawValue: $0.r[0]) else {
                throw DepzError.invalidReply(cmd: Sh2.CommandReply.id, "oscillator type \($0.r[0])")
            }
            return type
        }
    }

    /// The hub's error list, from `severity` on; 0: all of it.
    public func getErrors(severity: Int = 0, timeout: TimeInterval = 1) throws -> [ErrorRecord] {
        try Wire.checkUint("severity", severity, 8)
        var out: [ErrorRecord] = []
        return try command(.errors, [UInt8(severity)], timeout: timeout) {
            let r = $0.r
            if r[2] == 255 { return out }  // the end of the list
            out.append(ErrorRecord(severity: r[0], seq: r[1], source: r[2], error: r[3], module: r[4], code: r[5]))
            return nil
        }
    }

    public func getCounts(_ sensor: Bno086Sensor, timeout: TimeInterval = 1) throws -> Counts {
        var halves: [Int: Sh2.CommandReply] = [:]
        return try command(.counter, [0, UInt8(sensor.rawValue)], timeout: timeout) {
            if halves[$0.responseSeq] == nil { halves[$0.responseSeq] = $0 }
            guard let a = halves[0], let b = halves[1] else { return nil }
            return Counts(sensorId: sensor.rawValue, offered: a.u32(3), accepted: a.u32(7), on: b.u32(3), attempted: b.u32(7))
        }
    }
    public func clearCounts(_ sensor: Bno086Sensor, timeout: TimeInterval = 1) throws {
        try checked("clearing the counts", .counter, [1, UInt8(sensor.rawValue)], timeout: timeout)
    }
}
