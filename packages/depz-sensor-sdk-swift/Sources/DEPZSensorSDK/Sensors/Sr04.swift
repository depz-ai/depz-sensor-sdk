import Foundation

/// One HC-SR04 result.
public struct Sr04Measurement: Sendable, Equatable {
    public enum Source: String, Sendable {
        /// `measureOnce()`, or an edge on a sync pin
        case once
        case loop
    }
    /// The board's clock.
    public let timestampUs: UInt64
    /// There and back; 65535: no echo.
    public let echoTimeUs: Int
    public let source: Source
    /// When it was taken; nil: not known.
    public internal(set) var hostTime: HostTime?

    public var valid: Bool { echoTimeUs != Sr04.noEcho }
    /// At 343 m/s; nil without an echo.
    public var distanceMm: Double? { Sr04.distanceMm(echoTimeUs: echoTimeUs) }
    /// With the speed of sound at `airTempC` °C.
    public func distanceMm(airTempC: Double) -> Double? { Sr04.distanceMm(echoTimeUs: echoTimeUs, airTempC: airTempC) }

    /// Nil for a source that is neither command.
    init?(_ p: [UInt8]) throws {
        try Wire.need("RPT_SR04_DATA", p, 11)
        switch p.u8(0) {
        case Sr04.Cmd.measureOnce.rawValue: source = .once
        case Sr04.Cmd.start.rawValue: source = .loop
        default: return nil
        }
        (timestampUs, echoTimeUs) = (p.u64le(1), p.u16le(9))
    }
}

/// The HC-SR04 ultrasonic ranger.
public final class Sr04: DepzDevice, @unchecked Sendable {
    enum Cmd: Int { case getSamplePeriod = 0x32, setSamplePeriod, getEchoDecay, setEchoDecay, measureOnce, start, stop }
    enum Rpt: Int { case data = 0x91, samplePeriod, echoDecay }
    static let noEcho = 0xFFFF

    /// The loop's results, and the shots a sync pin triggers.
    public let measurements: SensorStream<Sr04Measurement>

    override init(core: Connection) {
        measurements = Self.stream(core, report: Rpt.data.rawValue)
        super.init(core: core)
    }

    static func distanceMm(echoTimeUs: Int, airTempC: Double? = nil) -> Double? {
        guard echoTimeUs != noEcho else { return nil }
        return Double(echoTimeUs) * (airTempC.map { 331.3 + 0.606 * $0 } ?? 343.0) / 2000
    }

    /// The shortest time from one measurement to the next, µs. The echo may take longer.
    public func getSamplePeriodUs() throws -> Int {
        try request(Cmd.getSamplePeriod.rawValue, report: Rpt.samplePeriod.rawValue, decode: Self.decodeSamplePeriod)
    }
    public func setSamplePeriodUs(_ us: Int) throws {
        try requestOk(Cmd.setSamplePeriod.rawValue, try Self.encodeSamplePeriod(us))
    }

    /// The pause after an echo, µs.
    public func getEchoDecayUs() throws -> Int {
        try request(Cmd.getEchoDecay.rawValue, report: Rpt.echoDecay.rawValue, decode: Self.decodeEchoDecay)
    }
    /// The board keeps it within 4000…65000: returns what it took.
    @discardableResult
    public func setEchoDecayUs(_ us: Int) throws -> Int {
        try requestOk(Cmd.setEchoDecay.rawValue, try Self.encodeEchoDecay(us))
        return try getEchoDecayUs()
    }

    /// One shot. `.busy` while the loop runs.
    public func measureOnce(timeout: TimeInterval = 1) throws -> Sr04Measurement {
        try request(Cmd.measureOnce.rawValue, timeout: timeout) { [weak self] p in
            guard p.cmd == Rpt.data.rawValue, p.payload.first == UInt8(Cmd.measureOnce.rawValue) else { return nil }
            return try self?.timed(p.payload)
        }
    }

    /// Measures again and again, into `measurements`.
    public func start() throws { try requestOk(Cmd.start.rawValue) }
    public func stop() throws { try requestOk(Cmd.stop.rawValue) }

    private func timed(_ p: [UInt8]) throws -> Sr04Measurement? {
        guard var m = try Sr04Measurement(p) else { return nil }
        m.hostTime = hostTime(m.timestampUs)
        return m
    }

    override func handleReport(_ packet: Packet) throws -> Bool {
        guard packet.cmd == Rpt.data.rawValue else { return false }
        do {
            guard let m = try timed(packet.payload) else { return false }
            measurements.emit(m)
        } catch { measurements.countParseError() }
        return true
    }

    static func encodeSamplePeriod(_ us: Int) throws -> [UInt8] {
        var out = [UInt8]()
        out.putLE(try Wire.checkUint("sample period", us, 32), 4)
        return out
    }
    static func decodeSamplePeriod(_ p: [UInt8]) throws -> Int {
        try Wire.need("RPT_SAMPLE_PERIOD", p, 4)
        return p.u32le(0)
    }
    static func encodeEchoDecay(_ us: Int) throws -> [UInt8] {
        var out = [UInt8]()
        out.putLE(try Wire.checkUint("echo decay", us, 16), 2)
        return out
    }
    static func decodeEchoDecay(_ p: [UInt8]) throws -> Int {
        try Wire.need("RPT_ECHO_DECAY", p, 2)
        return p.u16le(0)
    }
}
