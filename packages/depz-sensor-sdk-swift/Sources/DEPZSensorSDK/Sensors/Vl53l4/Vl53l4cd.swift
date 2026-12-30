import Foundation

/// One VL53L4CD result.
public struct Vl53l4Measurement: Sendable, Equatable {
    /// The board's clock: when the sensor finished, or for `measureOnce()` when its result was read.
    public let timestampUs: UInt64
    /// 0: a good measurement; `statusText` says what the others mean.
    public let rangeStatus: Int
    public let distanceMm: Int
    /// The expected error of the distance.
    public let sigmaMm: Int
    /// The light that came back, thousand photons a second.
    public let signalRateKcps: Int
    /// The other light.
    public let ambientRateKcps: Int
    public let signalPerSpadKcps: Int
    public let ambientPerSpadKcps: Int
    /// Detector cells in use.
    public let numberOfSpad: Int
    /// The sensor's own count of its measurements, 0...255 and around.
    public let streamCount: Int
    /// When it was taken; nil: not known.
    public internal(set) var hostTime: HostTime?

    public var valid: Bool { rangeStatus == 0 }

    public var statusText: String {
        switch rangeStatus {
        case 0: return "valid"
        case 1: return "sigma above threshold"
        case 2: return "signal below threshold"
        case 3: return "distance below detection threshold"
        case 4: return "phase out of valid limit"
        case 5: return "hardware fail"
        case 6: return "no wrap-around check done"
        case 7: return "wrapped target, phase mismatch"
        case 8: return "processing fail"
        case 9: return "crosstalk signal fail"
        case 10: return "interrupt error"
        case 11: return "merged target"
        case 12: return "signal too low"
        case 255: return "other error"
        default: return "unknown (\(rangeStatus))"
        }
    }

    /// The sensor's status codes 0..., as ST's driver reports them.
    private static let statuses = [
        255, 255, 255, 5, 2, 4, 1, 7, 3, 0, 255, 255, 9, 13, 255, 255, 255, 255, 10, 6, 255, 255, 11, 12,
    ]

    init(timestampUs: UInt64, block p: [UInt8]) throws {
        guard p.count >= Vl53l4cd.resultLength else { throw DepzError.sensor("result block: \(p.count) bytes") }
        let status = p.u8(0) & 0x1F, spads = p.u16be(3)
        self.timestampUs = timestampUs
        rangeStatus = status < Self.statuses.count ? Self.statuses[status] : status
        streamCount = p.u8(2)
        numberOfSpad = spads / 256
        signalRateKcps = p.u16be(5) * 8
        ambientRateKcps = p.u16be(7) * 8
        signalPerSpadKcps = spads == 0 ? 0 : signalRateKcps * 256 / spads
        ambientPerSpadKcps = spads == 0 ? 0 : ambientRateKcps * 256 / spads
        sigmaMm = p.u16be(9) / 4
        distanceMm = p.u16be(13)
    }
}

/// The VL53L4CD laser ranger: one zone, up to 1.3 m. The VL53L4ED opens as this class too.
///
/// Call `initialize()` first, then set it up, then `startRanging()`. While it ranges its settings can be
/// read, not changed: `.invalidState`.
public final class Vl53l4cd: DepzDevice, @unchecked Sendable {
    public struct RangeTiming: Sendable, Equatable {
        /// How long one measurement takes, 10...200 ms.
        public var budgetMs: Int
        /// From one measurement to the next; 0: at once.
        public var interMeasurementMs: Int

        public init(budgetMs: Int, interMeasurementMs: Int = 0) {
            (self.budgetMs, self.interMeasurementMs) = (budgetMs, interMeasurementMs)
        }
    }

    /// Which distances the sensor reports.
    public struct DetectionThresholds: Sendable, Equatable {
        public enum Window: Int, Sendable, CaseIterable {
            /// Below the low distance.
            case below = 0
            /// Above the high one.
            case above
            /// Below the low one or above the high one.
            case outside
            /// Between them.
            case inside
            /// Every measurement: what `initialize()` sets.
            case all = 0x20
        }
        public var lowMm: Int
        public var highMm: Int
        public var window: Window

        public init(lowMm: Int, highMm: Int, window: Window) {
            (self.lowMm, self.highMm, self.window) = (lowMm, highMm, window)
        }
    }

    /// The sensor's power pin.
    public enum Xshut: Int, Sendable { case off = 0, on, reset }

    /// The board's own view of its sensor.
    public struct BridgeInfo: Sendable, Equatable {
        /// Measurements the sensor announced.
        public let intEdges: Int
        /// Those the board did not read.
        public let slotsSkipped: Int
        /// Failed transfers since the sensor was last reset.
        public let i2cErrors: Int
        /// 0 none, 1 not acknowledged, 2 timeout, 3 bus error.
        public let lastI2cError: Int
        /// 0xEBAA; 0 without a sensor.
        public let modelId: Int
        /// 3: the sensor has started.
        public let fwStatus: Int
        /// 1: the sensor answered with its model id just now.
        public let initialized: Int
        public let xshutLevel: Int
        public let intLevel: Int
        public let i2cKhz: Int

        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_VL53_INFO", p, 21)
            (intEdges, slotsSkipped, i2cErrors, lastI2cError) = (p.u32le(0), p.u32le(4), p.u32le(8), p.u8(12))
            (modelId, fwStatus, initialized) = (p.u16le(13), p.u8(15), p.u8(16))
            (xshutLevel, intLevel, i2cKhz) = (p.u8(17), p.u8(18), p.u16le(19))
        }
    }

    private static let registerTimeout: TimeInterval = 2

    /// The results of `startRanging()`.
    public let measurements: SensorStream<Vl53l4Measurement>

    private let turn = NSRecursiveLock()  // one operation at a time: most are several requests
    private let state = NSLock()  // guards the block below
    private var isRanging = false
    private var isInitialized = false

    override init(core: Connection) {
        measurements = Self.stream(core, report: Rpt.stream.rawValue, capacity: 64)
        super.init(core: core)
    }

    public var ranging: Bool { state.locked { isRanging } }
    /// `initialize()` was called and the sensor has kept its power since.
    public var initialized: Bool { state.locked { isInitialized } }

    /// One operation that must not meet a running stream.
    private func idle<R>(_ body: () throws -> R) throws -> R {
        try turn.locked {
            try core.checkOpen()
            if ranging { throw DepzError.invalidState("call stopRanging() first") }
            return try body()
        }
    }

    // MARK: the board and the sensor's power

    /// The sensor answers as what it is.
    public func isAlive() -> Bool { (try? readWord(Reg.modelId)) == Self.modelId }

    public func getBridgeInfo() throws -> BridgeInfo {
        try request(Cmd.getInfo.rawValue, report: Rpt.info.rawValue, decode: BridgeInfo.init(_:))
    }

    /// `.off` and `.reset` end the ranging, and the sensor forgets its settings: `initialize()` after.
    public func setXshut(_ level: Xshut) throws {
        try turn.locked {
            try requestOk(Cmd.xshut.rawValue, [UInt8(level.rawValue)], timeout: level == .reset ? Self.registerTimeout : nil)
            if level != .on { state.locked { (isRanging, isInitialized) = (false, false) } }
        }
    }
    /// Restarts the sensor by its power pin; `initialize()` after.
    public func resetSensor() throws { try setXshut(.reset) }

    /// The speed between board and sensor, 100...1000 kHz: the board takes the nearest it has, see
    /// `getBridgeInfo()`. Above 400 only after `initialize()`.
    public func setI2cSpeedKhz(_ khz: Int) throws {
        let payload = try Self.encodeI2cSpeed(khz)
        try idle { try requestOk(Cmd.setI2cSpeed.rawValue, payload) }
    }

    /// Loads the default settings, 50 ms a measurement without a pause, and leaves the bus at `busKhz`.
    public func initialize(busKhz: Int = 1000) throws {
        try Wire.checkUint("I2C speed", busKhz, 16)
        try idle {
            try setI2cSpeedKhz(400)  // all a sensor without its settings is made for
            try wait(1, "the sensor did not start") { try readByte(Reg.firmwareStatus) == 3 }
            try writeRegisters(Reg.config, Self.configBlock)
            if busKhz != 400 { try setI2cSpeedKhz(busKhz) }
            try writeByte(Reg.systemStart, 0x40)
            try waitForData()
            try writeByte(Reg.interruptClear, 1)
            try stopSensor()
            try writeByte(Reg.vhvTimeout, 0x09)
            try writeByte(Reg.vhvStart, 0x00)
            try writeWord(Reg.tuning24, 0x0500)
            try setRangeTiming(budgetMs: 50)
            state.locked { isInitialized = true }
        }
    }

    // MARK: settings

    public func getRangeTiming() throws -> RangeTiming {
        try turn.locked {
            let raw = try readRegisters(Reg.interMeasurement, count: 4).u32be(0)
            let pll = try readWord(Reg.oscCalibration), osc = try readWord(Reg.oscFrequency)
            return try Self.decodeTiming(interMeasurement: raw, pll: pll, osc: osc, rangeConfigA: readWord(Reg.rangeConfigA))
        }
    }
    /// The time of one measurement, 10...200 ms: longer is more precise. A period above it makes the sensor
    /// rest in between; 0: no rest.
    public func setRangeTiming(budgetMs: Int, interMeasurementMs: Int = 0) throws {
        try Self.checkTiming(budgetMs: budgetMs, interMeasurementMs: interMeasurementMs)
        try idle {
            let pll = interMeasurementMs > 0 ? try readWord(Reg.oscCalibration) : 0
            let r = try Self.encodeTiming(
                budgetMs: budgetMs, interMeasurementMs: interMeasurementMs, osc: readWord(Reg.oscFrequency), pll: pll)
            try write(Reg.interMeasurement, r.interMeasurement, 4)
            try writeWord(Reg.rangeConfigA, r.rangeConfigA)
            try writeWord(Reg.rangeConfigB, r.rangeConfigB)
        }
    }

    /// What the sensor adds to every distance.
    public func getOffsetMm() throws -> Int { Self.decodeOffset(try readWord(Reg.rangeOffset)) }
    /// -1024...1023.
    public func setOffsetMm(_ mm: Int) throws {
        let word = try Self.encodeOffset(mm: mm)
        try idle { try writeOffset(word) }
    }

    /// The light a cover glass sends back, which the sensor takes off; 0: none.
    public func getXtalkKcps() throws -> Int { Self.decodeXtalk(try readWord(Reg.xtalkOffset)) }
    /// 0...127.
    public func setXtalkKcps(_ kcps: Int) throws {
        let word = try Self.encodeXtalk(kcps: kcps)
        try idle {
            try writeWord(Reg.xtalkX, 0)
            try writeWord(Reg.xtalkY, 0)
            try writeWord(Reg.xtalkOffset, word)
        }
    }

    public func getDetectionThresholds() throws -> DetectionThresholds {
        try turn.locked {
            let high = try readWord(Reg.thresholdHigh), low = try readWord(Reg.thresholdLow)
            let v = try readByte(Reg.interrupt)
            guard let window = DetectionThresholds.Window(rawValue: v & 0x20 != 0 ? 0x20 : v & 7) else {
                throw DepzError.sensor("the interrupt register reads \(hex8(v))")
            }
            return DetectionThresholds(lowMm: low, highMm: high, window: window)
        }
    }
    /// Only distances in the window are reported.
    public func setDetectionThresholds(_ t: DetectionThresholds) throws {
        try Wire.checkUint("low distance, mm", t.lowMm, 16)
        try Wire.checkUint("high distance, mm", t.highMm, 16)
        try idle {
            try writeByte(Reg.interrupt, t.window.rawValue)
            try writeWord(Reg.thresholdHigh, t.highMm)
            try writeWord(Reg.thresholdLow, t.lowMm)
        }
    }

    /// Measurements with less signal have the status 2.
    public func getSignalThresholdKcps() throws -> Int { Self.decodeSignalThreshold(try readWord(Reg.signalThreshold)) }
    /// 0...65535, in steps of 8.
    public func setSignalThresholdKcps(_ kcps: Int) throws {
        let word = try Self.encodeSignalThreshold(kcps: kcps)
        try idle { try writeWord(Reg.signalThreshold, word) }
    }

    /// Measurements with a larger sigma have the status 1.
    public func getSigmaThresholdMm() throws -> Int { Self.decodeSigmaThreshold(try readWord(Reg.sigmaThreshold)) }
    /// 0...16383.
    public func setSigmaThresholdMm(_ mm: Int) throws {
        let word = try Self.encodeSigmaThreshold(mm: mm)
        try idle { try writeWord(Reg.sigmaThreshold, word) }
    }

    // MARK: calibration

    /// Adapts the sensor to its temperature: call it when that changed by more than 8 °C.
    public func startTemperatureUpdate() throws {
        try idle {
            try writeByte(Reg.vhvTimeout, 0x81)
            try writeByte(Reg.vhvStart, 0x92)
            try whileSensorRuns {
                try waitForData()
                try writeByte(Reg.interruptClear, 1)
            }
            try writeByte(Reg.vhvTimeout, 0x09)
            try writeByte(Reg.vhvStart, 0x00)
        }
    }

    /// Finds the offset with a target at a known distance, 10...1000 mm, from 5...255 samples; sets and
    /// returns it, mm.
    @discardableResult
    public func calibrateOffset(targetMm: Int, samples: Int = 20) throws -> Int {
        try Self.checkCalibration(targetMm, 10...1000, samples)
        return try idle {
            try writeOffset(0)
            _ = try collect(10)  // warms up
            let offset = targetMm - (try collect(samples).reduce(0) { $0 + $1.distanceMm }) / samples
            guard let word = try? Self.encodeOffset(mm: offset) else {
                throw DepzError.sensor("offset calibration failed: \(offset) mm")
            }
            try writeWord(Reg.rangeOffset, word)
            return offset
        }
    }

    /// Finds the crosstalk of a cover glass with a target at a known distance, 10...5000 mm, from 5...255
    /// samples; sets and returns it, kcps.
    @discardableResult
    public func calibrateXtalk(targetMm: Int, samples: Int = 20) throws -> Int {
        try Self.checkCalibration(targetMm, 10...5000, samples)
        return try idle {
            try writeWord(Reg.xtalkOffset, 0)
            _ = try collect(10)  // warms up
            let good = try collect(samples).dropFirst().filter(\.valid)
            guard !good.isEmpty else { throw DepzError.sensor("crosstalk calibration failed: no valid measurement") }
            func mean(_ value: (Vl53l4Measurement) -> Int) -> Double {
                Double(good.reduce(0) { $0 + value($1) }) / Double(good.count)
            }
            let xtalk = (1 - mean(\.distanceMm) / Double(targetMm)) * (mean(\.signalRateKcps) / mean(\.numberOfSpad))
            guard xtalk.isFinite, xtalk <= 127 else { throw DepzError.sensor("crosstalk calibration failed: \(xtalk) kcps") }
            try writeWord(Reg.xtalkOffset, Int(xtalk * 512) & 0xFFFF)
            return Int(xtalk.rounded())
        }
    }

    private static func checkCalibration(_ target: Int, _ range: ClosedRange<Int>, _ samples: Int) throws {
        guard range.contains(target), (5...255).contains(samples) else {
            throw DepzError.invalidArgument("target \(target) mm, \(samples) samples: \(range) mm, 5...255 samples")
        }
    }

    // MARK: ranging

    /// Measures again and again, into `measurements`.
    public func startRanging() throws {
        try idle {
            try startSensor()
            do {
                try requestOk(Cmd.startStream.rawValue, try Self.encodeStartStream(Reg.result, Self.resultLength, flags: 0))
            } catch {
                try? stopSensor()
                throw error
            }
            state.locked { isRanging = true }
        }
    }

    public func stopRanging() throws {
        try turn.locked {
            guard ranging else { return }
            try attempt { try requestOk(Cmd.stopStream.rawValue) } finally: {
                state.locked { isRanging = false }
                try stopSensor()
            }
        }
    }

    /// One measurement. Wait longer than the timing's budget.
    public func measureOnce(timeout: TimeInterval = 1) throws -> Vl53l4Measurement {
        try idle {
            var m = try whileSensorRuns { try nextResult(timeout) }
            m.hostTime = hostTime(m.timestampUs)
            return m
        }
    }

    override func willClose() {
        // A board that does not answer must not hold up close() with a second wait.
        if ranging, (try? requestOk(Cmd.stopStream.rawValue)) != nil { try? stopSensor() }
    }

    override func handleReport(_ packet: Packet) throws -> Bool {
        guard packet.cmd == Rpt.stream.rawValue else { return false }
        do {
            let block = try StreamBlock(packet.payload)
            var m = try Vl53l4Measurement(timestampUs: block.timestampUs, block: block.data)
            m.hostTime = hostTime(m.timestampUs)
            measurements.emit(m)
        } catch { measurements.countParseError() }
        return true
    }

    private func startSensor() throws {
        let continuous = try readRegisters(Reg.interMeasurement, count: 4).u32be(0) == 0
        try writeByte(Reg.systemStart, continuous ? 0x21 : 0x40)
    }
    private func stopSensor() throws { try writeByte(Reg.systemStart, 0x80) }

    private func whileSensorRuns<R>(_ body: () throws -> R) throws -> R {
        try attempt {
            try startSensor()
            return try body()
        } finally: {
            try stopSensor()
        }
    }

    private func wait(_ timeout: TimeInterval, _ what: String, until ready: () throws -> Bool) throws {
        let deadline = Date(timeIntervalSinceNow: timeout)
        while !(try ready()) {
            guard Date() < deadline else { throw DepzError.sensor("\(what) within \(DepzError.seconds(timeout))") }
            Thread.sleep(forTimeInterval: 0.001)
        }
    }
    private func waitForData(_ timeout: TimeInterval = 1) throws {
        try wait(timeout, "no measurement") {
            let readyLevel = try readByte(Reg.gpioMux) & 0x10 == 0 ? 1 : 0
            return try readByte(Reg.gpioStatus) & 1 == readyLevel
        }
    }
    private func nextResult(_ timeout: TimeInterval) throws -> Vl53l4Measurement {
        try waitForData(timeout)
        let r = try read(Reg.result, Self.resultLength)
        try writeByte(Reg.interruptClear, 1)
        return try Vl53l4Measurement(timestampUs: r.timestampUs, block: r.data)
    }
    private func collect(_ n: Int) throws -> [Vl53l4Measurement] {
        try whileSensorRuns { try (0..<n).map { _ in try nextResult(5) } }
    }
    private func writeOffset(_ word: Int) throws {
        try writeWord(Reg.rangeOffset, word)
        try writeWord(Reg.innerOffset, 0)
        try writeWord(Reg.outerOffset, 0)
    }

    // MARK: registers

    /// The sensor's registers as they are, numbers high byte first.
    public func readRegisters(_ addr: Int, count: Int) throws -> [UInt8] { try read(addr, count).data }

    /// Writes the sensor's registers with no check of what they do.
    public func writeRegisters(_ addr: Int, _ data: [UInt8]) throws {
        try Self.checkBlock(addr, data.count)
        try turn.locked {
            for at in stride(from: 0, to: data.count, by: Self.maxTransfer) {
                let part = Array(data[at..<min(at + Self.maxTransfer, data.count)])
                try requestOk(Cmd.writeReg.rawValue, try Self.encodeWriteReg(addr + at, part), timeout: Self.registerTimeout)
            }
        }
    }

    private func read(_ addr: Int, _ count: Int) throws -> (timestampUs: UInt64, data: [UInt8]) {
        try Self.checkBlock(addr, count)
        return try turn.locked {
            var out = (timestampUs: UInt64(0), data: [UInt8]())
            while out.data.count < count {
                let n = min(count - out.data.count, Self.maxTransfer)
                let part = try request(
                    Cmd.readReg.rawValue, try Self.encodeReadReg(addr + out.data.count, n), report: Rpt.regData.rawValue,
                    timeout: Self.registerTimeout
                ) { p in
                    let r = try RegData(p)
                    guard r.data.count == n else { throw DepzError.invalidArgument("\(r.data.count) register bytes, not \(n)") }
                    return r
                }
                out = (part.timestampUs, out.data + part.data)
            }
            return out
        }
    }
    private func readByte(_ addr: Int) throws -> Int { try readRegisters(addr, count: 1).u8(0) }
    private func readWord(_ addr: Int) throws -> Int { try readRegisters(addr, count: 2).u16be(0) }
    private func write(_ addr: Int, _ value: Int, _ bytes: Int) throws {
        var data = [UInt8]()
        data.putBE(value, bytes)
        try writeRegisters(addr, data)
    }
    private func writeByte(_ addr: Int, _ value: Int) throws { try write(addr, value, 1) }
    private func writeWord(_ addr: Int, _ value: Int) throws { try write(addr, value, 2) }
}
