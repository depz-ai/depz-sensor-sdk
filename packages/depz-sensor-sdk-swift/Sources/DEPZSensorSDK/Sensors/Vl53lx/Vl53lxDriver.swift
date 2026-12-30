import Foundation

extension Vl53lx {
    /// The timing of the measurements.
    public struct RangeTiming: Sendable, Equatable {
        /// How long one measurement takes, ms.
        public let budgetMs: Int
        /// From one measurement to the next, ms; 0: one right after the other.
        public let periodMs: Int
    }

    /// The configurations of a driver. Which it has: `modes`.
    public enum RangingMode: String, Sendable, CaseIterable {
        case short, medium, long
        case standard = "default", longRange = "long-range", highSpeed = "high-speed", highAccuracy = "high-accuracy"
    }

    /// What not every product and driver has. Ask `supports(_:)`.
    public enum Feature: String, Sendable, CaseIterable {
        case mode, timing, offset, xtalk, thresholds, roi
        case offsetCalibration = "calib_offset", xtalkCalibration = "calib_xtalk"
        case signalThreshold = "signal_thresh", sigmaThreshold = "sigma_thresh"
        case temperatureUpdate = "temp_update", refSpads = "refspad"
    }

    /// Measurements are reported only when the distance is on this side of the limits.
    public struct Thresholds: Sendable, Equatable {
        public enum Window: Int, Sendable { case below = 0, above, outside, inside }
        public let lowMm: Int
        public let highMm: Int
        public let window: Window
        public init(lowMm: Int, highMm: Int, window: Window) { (self.lowMm, self.highMm, self.window) = (lowMm, highMm, window) }
    }

    /// The reference photodiodes of a VL53L0X.
    public struct RefSpads: Sendable, Equatable {
        public let count: Int
        public let isAperture: Bool
    }
}

/// One of ST's drivers, on the host. Not thread-safe: the device calls it from one thread at a time.
class Vl53lxDriver {
    let bus: Vl53lxBus
    init(_ bus: Vl53lxBus) { self.bus = bus }

    // MARK: what the driver is

    var features: Set<Vl53lx.Feature> { [] }
    var addrWidth: Int { 2 }
    /// The bus speed after init.
    var maxKhz: Int { 1000 }
    /// What releases the interrupt: register, value.
    var clearSteps: [(Int, Int)] { [(0x0086, 1)] }
    /// The registers of one measurement.
    var block: (addr: Int, count: Int) { fatalError("abstract") }
    /// The first is the one after init.
    var modes: [Vl53lx.RangingMode] { [] }
    var budgetRange: ClosedRange<Int> { 10...200 }
    /// The only budgets there are now; empty: all of `budgetRange`.
    var budgetChoices: [Int] { [] }
    /// Numbers worth showing.
    func info() throws -> [String: Double] { [:] }

    // MARK: what it does

    func modelId() throws -> Int { try bus.read16(0x010F) }
    func sensorInit() throws { fatalError("abstract") }
    func startRanging() throws { fatalError("abstract") }
    func stopRanging() throws { fatalError("abstract") }
    func dataReady() throws -> Bool { fatalError("abstract") }
    func clearInterrupt() throws { try bus.write8(clearSteps) }
    /// Once for every measurement, in order.
    func decode(_ raw: [UInt8]) throws -> Vl53lxMeasurement { fatalError("abstract") }
    func setRangeTiming(_ budgetMs: Int, _ periodMs: Int) throws { fatalError("abstract") }
    func rangeTiming() throws -> Vl53lx.RangeTiming { fatalError("abstract") }
    /// Nil: not known.
    func reachMm() throws -> Int? { nil }
    /// The budget it left when that can change with the mode.
    @discardableResult
    func setMode(_ mode: Vl53lx.RangingMode) throws -> Int? { fatalError("abstract") }
    func mode() throws -> Vl53lx.RangingMode { fatalError("abstract") }

    /// Refuses what `setRangeTiming` would refuse after an init in `mode`, without the sensor.
    func check(_ budgetMs: Int, _ periodMs: Int, _ mode: Vl53lx.RangingMode?) throws {
        if let mode { try check(mode) }
        guard 0...3_600_000 ~= periodMs else {
            throw DepzError.invalidArgument("the period must be 0...3600000 ms, not \(periodMs)")
        }
    }

    final func check(_ mode: Vl53lx.RangingMode) throws {
        guard modes.contains(mode) else {
            throw DepzError.invalidArgument("no such mode: \(mode.rawValue) (have \(modes.map(\.rawValue).joined(separator: ", ")))")
        }
    }

    // MARK: waiting

    func sleepMs(_ ms: Int) { Thread.sleep(forTimeInterval: Double(ms) / 1000) }

    /// Asks again until `done`, at least once.
    final func wait(_ timeout: TimeInterval, for what: String, pauseMs: Int = 1, until done: () throws -> Bool) throws {
        let deadline = ProcessInfo.processInfo.systemUptime + timeout
        while try !done() {
            guard ProcessInfo.processInfo.systemUptime <= deadline else { throw DepzError.sensor("timeout waiting for \(what)") }
            if pauseMs > 0 { sleepMs(pauseMs) }
        }
    }

    final func waitDataReady(_ timeout: TimeInterval = 1) throws { try wait(timeout, for: "data ready", until: dataReady) }

    /// The polarity bit of the interrupt pin of a 16-bit part tells which level means "ready".
    final func dieDataReady() throws -> Bool {
        let ready = try bus.read8(0x0030) & 0x10 != 0 ? 0 : 1
        return try bus.read8(0x0031) & 1 == ready
    }

    final func waitDieBoot() throws { try wait(1, for: "FIRMWARE__SYSTEM_STATUS == 0x03") { try bus.read8(0x00E5) == 3 } }
}

/// The drivers with offset and crosstalk compensation.
protocol Vl53lxCompensated: Vl53lxDriver {
    var offsetRange: ClosedRange<Int> { get }
    var xtalkRange: ClosedRange<Int> { get }
    func offset() throws -> Int
    func setOffset(_ mm: Int) throws
    func xtalk() throws -> Int
    func setXtalk(_ kcps: Int) throws
    /// Refuses a calibration that cannot work, before anything is sent.
    func checkCalibration(targetMm: Int, samples: Int?, xtalk: Bool) throws
    func calibrateOffset(targetMm: Int, samples: Int?) throws -> Int
    func calibrateXtalk(targetMm: Int, samples: Int?) throws -> Int
}

extension DepzError {
    /// The board refused a register transfer or did not answer it: also what a restarting sensor looks like.
    var isBusFault: Bool {
        switch self {
        case .status, .busy, .timeout, .invalidReply: return true
        default: return false
        }
    }
    var isSensorFailure: Bool {
        if case .sensor = self { return true }
        return false
    }
}

/// How far a target can be before its phase is out of the valid window, mm.
func vl53lxPhaseWindowMm(fastOsc: Int, validPhaseHigh: Int) -> Int {
    fastOsc > 0 ? (validPhaseHigh * ((1 << 30) / fastOsc) * (299_704 >> 3)) >> 25 : 0
}

/// A timeout as the registers hold it: a mantissa in the low byte, a power of two in the high one.
enum Vl53lxTimeout {
    static func encode(_ mclks: Int) -> Int {
        guard mclks > 0 else { return 0 }
        var (mantissa, exponent) = (mclks - 1, 0)
        while mantissa & 0xFFFF_FF00 != 0 {
            mantissa >>= 1
            exponent += 1
        }
        return (exponent << 8 | mantissa & 0xFF) & 0xFFFF
    }

    /// No real exponent comes near the limit; it keeps a broken read out of overflow.
    static func decode(_ v: Int) -> Int { (v & 0xFF) << min(v >> 8 & 0xFF, 24) + 1 }
}
