import Foundation

/// The result registers of the 16-bit parts, 0x0089...0x0099, as one of ST's drivers reads them.
struct Vl53l1Result {
    enum Variant: String {
        case l4  // VL53L4CD, and the low-power driver of the VL53L3CX
        case l1  // VL53L1X: another signal register, another scale

        var signalAt: Int { self == .l4 ? 5 : 15 }
        var perSpadScale: Int { self == .l4 ? 256 : 25 }
    }

    static let size = 17
    private static let statuses: [Int] = [
        255, 255, 255, 5, 2, 4, 1, 7, 3, 0, 255, 255, 9, 13, 255, 255, 255, 255, 10, 6, 255, 255, 11, 12,
    ]
    private static let names: [Int: String] = [
        0: "valid", 1: "sigma above threshold", 2: "signal below threshold", 3: "distance below detection threshold",
        4: "phase out of valid limit", 5: "hardware fail", 6: "no wrap-around check done",
        7: "wrapped target, phase mismatch", 8: "processing fail", 9: "crosstalk signal fail", 10: "interrupt error",
        11: "merged target", 12: "signal too low", 255: "other error",
    ]

    let rangeStatus, distanceMm, sigmaMm, signalRateKcps, ambientRateKcps: Int
    let signalPerSpadKcps, ambientPerSpadKcps, numberOfSpad, streamCount: Int

    init(_ p: [UInt8], _ variant: Variant) throws {
        try Wire.need("the result block", p, Self.size)
        let status = p.u8(0) & 0x1F
        rangeStatus = Self.statuses.indices.contains(status) ? Self.statuses[status] : status
        streamCount = p.u8(2)
        let spads = p.u16be(3)  // 8.8
        signalRateKcps = p.u16be(variant.signalAt) * 8
        ambientRateKcps = p.u16be(7) * 8
        signalPerSpadKcps = spads == 0 ? 0 : signalRateKcps * variant.perSpadScale / spads
        ambientPerSpadKcps = spads == 0 ? 0 : ambientRateKcps * variant.perSpadScale / spads
        numberOfSpad = spads / 256
        sigmaMm = p.u16be(9) / 4
        distanceMm = p.u16be(13)
    }

    var measurement: Vl53lxMeasurement {
        Vl53lxMeasurement(
            distanceMm: distanceMm, status: rangeStatus,
            statusText: Self.names[rangeStatus] ?? "unknown (\(rangeStatus))",
            signalKcps: signalRateKcps, ambientKcps: ambientRateKcps, sigmaMm: sigmaMm, spads: numberOfSpad,
            extra: [
                "signal_per_spad_kcps": signalPerSpadKcps, "ambient_per_spad_kcps": ambientPerSpadKcps,
                "stream_count": streamCount,
            ])
    }
}

/// The 16-bit parts driven by ST's light drivers; as it is here, the VL53L4CD's.
class Vl53l1Die: Vl53lxDriver {
    enum Reg {
        static let osc = 0x0006, vhvLoopBound = 0x0008
        static let xtalkOffset = 0x0016, xtalkGradientX = 0x0018, xtalkGradientY = 0x001A
        static let rangeOffset = 0x001E, innerOffset = 0x0020, outerOffset = 0x0022
        static let config = 0x002D, interruptPolarity = 0x0030, interruptConfig = 0x0046
        static let phasecalTimeout = 0x004B, timeoutA = 0x005E, vcselPeriodA = 0x0060, timeoutB = 0x0061
        static let vcselPeriodB = 0x0063, sigmaThreshold = 0x0064, signalThreshold = 0x0066, validPhaseHigh = 0x0069
        static let period = 0x006C, thresholdHigh = 0x0072, thresholdLow = 0x0074
        static let woi = 0x0078, initialPhase = 0x007A, roiCentre = 0x007F, roiSize = 0x0080
        static let mode = 0x0087, result = 0x0089, oscCalibration = 0x00DE, opticalCentre = 0x013E
    }

    override var block: (addr: Int, count: Int) { (Reg.result, Vl53l1Result.size) }
    var variant: Vl53l1Result.Variant { .l4 }
    /// Registers 0x2D...0x87. The first byte lets the sensor's bus run at 1 MHz.
    var configuration: String { fatalError("abstract") }
    /// What stops the ranging.
    var stopMode: Int { 0 }

    override func decode(_ raw: [UInt8]) throws -> Vl53lxMeasurement { try Vl53l1Result(raw, variant).measurement }

    // MARK: init

    override func sensorInit() throws {
        try bus.setAddrWidth(addrWidth)
        try bus.setI2cSpeed(400)  // the most before the configuration is in
        try boot()
        try bus.write(Reg.config, [UInt8](hex: configuration)!)
        try bus.setI2cSpeed(maxKhz)
        try afterConfiguration()

        try bus.write8(Reg.mode, 0x40)  // calibrates the laser driver
        try waitDataReady()
        try clearInterrupt()
        try stopRanging()
        try bus.write8([(Reg.vhvLoopBound, 0x09), (0x000B, 0)])
        try afterCalibration()
        try setRangeTiming(50, 0)
    }

    func boot() throws { try waitDieBoot() }
    func afterConfiguration() throws {}
    func afterCalibration() throws {}

    // MARK: ranging

    override func startRanging() throws {
        try bus.write8(Reg.mode, try bus.read32(Reg.period) == 0 ? 0x21 : 0x40)  // continuous : timed
    }
    override func stopRanging() throws { try bus.write8(Reg.mode, stopMode) }
    override func dataReady() throws -> Bool { try dieDataReady() }

    /// `count` measurements, one after another.
    final func collect(_ count: Int) throws -> [Vl53lxMeasurement] {
        try startRanging()
        do {
            var out: [Vl53lxMeasurement] = []
            for _ in 0..<count {
                try waitDataReady(5)
                out.append(try decode(bus.read(block.addr, block.count)))
                try clearInterrupt()
            }
            try stopRanging()
            return out
        } catch {
            try? stopRanging()
            throw error
        }
    }

    // MARK: timing

    private func oscillator() throws -> Int {
        let osc = try bus.read16(Reg.osc)
        guard osc != 0 else { throw DepzError.sensor("the sensor's oscillator frequency reads 0") }
        return osc
    }
    private static func macroPeriodUs(_ osc: Int) -> Int { (2304 * (0x4000_0000 / osc) & 0xFFFF_FFFF) >> 6 }
    final func clockPll() throws -> Int { try bus.read16(Reg.oscCalibration) & 0x3FF }

    override func check(_ budgetMs: Int, _ periodMs: Int, _ mode: Vl53lx.RangingMode?) throws {
        try super.check(budgetMs, periodMs, mode)
        guard budgetRange.contains(budgetMs) else {
            throw DepzError.invalidArgument("the budget must be \(budgetRange.lowerBound)...\(budgetRange.upperBound) ms, not \(budgetMs)")
        }
        guard periodMs == 0 || periodMs > budgetMs else {
            throw DepzError.invalidArgument("the period must be 0 or longer than the budget (\(budgetMs) ms), not \(periodMs) ms")
        }
    }

    override func setRangeTiming(_ budgetMs: Int, _ periodMs: Int) throws {
        try check(budgetMs, periodMs, nil)
        let osc = try oscillator()
        let macro = Self.macroPeriodUs(osc)
        guard (macro * 12) >> 6 > 0 else { throw DepzError.sensor("the sensor's oscillator frequency reads \(osc)") }

        var budgetUs = budgetMs * 1000
        if periodMs == 0 {
            try bus.write32(Reg.period, 0)
            budgetUs -= 2500
        } else {
            try bus.write32(Reg.period, Int(1.055 * Double(periodMs) * Double(try clockPll())))
            budgetUs = (budgetUs - 4300) / 2
        }
        for (reg, vcselPeriod) in [(Reg.timeoutA, 16), (Reg.timeoutB, 12)] {
            let unit = (macro * vcselPeriod & 0xFFFF_FFFF) >> 6
            let mclks = ((budgetUs << 12 & 0xFFFF_FFFF) + unit >> 1) / unit
            try bus.write16(reg, Vl53lxTimeout.encode(mclks))
        }
    }

    override func rangeTiming() throws -> Vl53lx.RangeTiming {
        let period = try bus.read32(Reg.period)
        let pll = Int(1.065 * Double(try clockPll()))
        let macro = (Self.macroPeriodUs(try oscillator()) * 16 & 0xFFFF_FFFF) >> 6
        let timeout = try bus.read16(Reg.timeoutA)
        let mantissa = (timeout & 0xFF) << 4
        let shift = 4 - timeout >> 8
        var budgetUs = (((mantissa + 1) * macro - macro >> 1) & 0xFFFF_FFFF) >> 12
        if shift >= 0 { budgetUs >>= shift }
        budgetUs = period == 0 ? budgetUs + 2500 : budgetUs * 2 + 4300
        return .init(budgetMs: budgetUs / 1000, periodMs: pll == 0 ? 0 : period / pll & 0xFFFF)
    }

    override func reachMm() throws -> Int? {
        vl53lxPhaseWindowMm(fastOsc: try oscillator(), validPhaseHigh: try bus.read8(Reg.validPhaseHigh))
    }

    // MARK: settings

    func setThresholds(_ t: Vl53lx.Thresholds) throws {
        try bus.write8(Reg.interruptConfig, t.window.rawValue)
        try bus.write16(Reg.thresholdHigh, t.highMm)
        try bus.write16(Reg.thresholdLow, t.lowMm)
    }
    final func thresholds() throws -> Vl53lx.Thresholds {
        let high = try bus.read16(Reg.thresholdHigh), low = try bus.read16(Reg.thresholdLow)
        return .init(lowMm: low, highMm: high, window: .init(rawValue: try bus.read8(Reg.interruptConfig) & 3)!)
    }

    final func setSignalThreshold(_ kcps: Int) throws { try bus.write16(Reg.signalThreshold, kcps >> 3) }
    final func signalThreshold() throws -> Int { try bus.read16(Reg.signalThreshold) << 3 & 0xFFFF }
    final func setSigmaThreshold(_ mm: Int) throws { try bus.write16(Reg.sigmaThreshold, mm << 2) }
    final func sigmaThreshold() throws -> Int { try bus.read16(Reg.sigmaThreshold) >> 2 }

    final func setRoi(_ width: Int, _ height: Int) throws {
        let centre = try bus.read8(Reg.opticalCentre)
        try bus.write8([(Reg.roiCentre, max(width, height) > 10 ? 199 : centre), (Reg.roiSize, (height - 1) << 4 | (width - 1))])
    }
    final func roi() throws -> (width: Int, height: Int) {
        let v = try bus.read8(Reg.roiSize)
        return (v & 0x0F + 1, v >> 4 + 1)
    }

    final func temperatureUpdate() throws {
        try bus.write8([(Reg.vhvLoopBound, 0x81), (0x000B, 0x92)])
        try startRanging()
        try waitDataReady()
        try clearInterrupt()
        try stopRanging()
        try bus.write8([(Reg.vhvLoopBound, 0x09), (0x000B, 0)])
    }

    // MARK: offset and crosstalk

    let offsetRange = -1024...1023
    let xtalkRange = 0...127

    final func setOffset(_ mm: Int) throws {
        try bus.write16(Reg.rangeOffset, mm * 4)
        try bus.write16(Reg.innerOffset, 0)
        try bus.write16(Reg.outerOffset, 0)
    }
    /// 11 bits and two of a fraction.
    final func offset() throws -> Int {
        let v = (try bus.read16(Reg.rangeOffset) << 3 & 0xFFFF) >> 5
        return v > 1024 ? v - 2048 : v
    }

    final func setXtalk(_ kcps: Int) throws {
        try bus.write16(Reg.xtalkGradientX, 0)
        try bus.write16(Reg.xtalkGradientY, 0)
        try bus.write16(Reg.xtalkOffset, kcps << 9)
    }
    final func xtalk() throws -> Int { Int((Double(try bus.read16(Reg.xtalkOffset)) / 512).rounded()) }

    final func measureOffset(_ targetMm: Int, _ samples: Int, warmUp: Int) throws -> Int {
        try setOffset(0)
        if warmUp > 0 { _ = try collect(warmUp) }
        let mean = try collect(samples).reduce(0) { $0 + $1.distanceMm } / samples
        let offset = targetMm - mean
        guard offsetRange.contains(offset) else {
            throw DepzError.sensor("offset calibration failed: the target at \(targetMm) mm measures \(mean) mm")
        }
        try bus.write16(Reg.rangeOffset, offset * 4)
        return offset
    }

    /// The crosstalk these measurements of a target at `targetMm` show, kcps.
    final func xtalk(from samples: [Vl53lxMeasurement], _ targetMm: Int) throws -> Double {
        guard !samples.isEmpty else { throw DepzError.sensor("crosstalk calibration failed: no valid samples") }
        func mean(_ field: (Vl53lxMeasurement) -> Int) -> Double {
            Double(samples.reduce(0) { $0 + field($1) }) / Double(samples.count)
        }
        let spads = mean(\.spads)
        guard spads > 0 else { throw DepzError.sensor("crosstalk calibration failed: no SPADs enabled") }
        return mean(\.signalKcps) * (1 - mean(\.distanceMm) / Double(targetMm)) / spads
    }

    /// Returns it in whole kcps.
    final func program(xtalk kcps: Double) throws -> Int {
        let raw = min(max(Int(kcps * 512), 0), 0xFFFF)
        try bus.write16(Reg.xtalkOffset, raw)
        return Int((Double(raw) / 512).rounded())
    }

    final func check(samples: Int?, targetMm: Int, _ target: ClosedRange<Int>) throws {
        guard 5...255 ~= samples ?? 5, target.contains(targetMm) else {
            throw DepzError.invalidArgument(
                "a calibration takes 5...255 samples of a target at \(target.lowerBound)...\(target.upperBound) mm")
        }
    }
}

/// VL53L4CD.
final class Vl53l4Uld: Vl53l1Die, Vl53lxCompensated {
    override var features: Set<Vl53lx.Feature> {
        [.timing, .offset, .xtalk, .thresholds, .signalThreshold, .sigmaThreshold, .temperatureUpdate, .offsetCalibration, .xtalkCalibration]
    }
    override var configuration: String {
        "1200001102000208000810010100000000ff000f0000000000200b000002142100000500000000c8000038ff01000800"
            + "0001cc0701f10500a000800838000000000f89000000000000000107050606000002c7ff9b000000010000"
    }
    override var stopMode: Int { 0x80 }

    override func afterCalibration() throws { try bus.write16(0x0024, 0x0500) }

    func checkCalibration(targetMm: Int, samples: Int?, xtalk: Bool) throws {
        try check(samples: samples, targetMm: targetMm, 10...(xtalk ? 5000 : 1000))
    }

    func calibrateOffset(targetMm: Int, samples: Int?) throws -> Int {
        try measureOffset(targetMm, samples ?? 20, warmUp: 10)
    }

    func calibrateXtalk(targetMm: Int, samples: Int?) throws -> Int {
        try bus.write16(Reg.xtalkOffset, 0)
        _ = try collect(10)  // warms up
        let kcps = try xtalk(from: collect(samples ?? 20).dropFirst().filter { $0.status == 0 }, targetMm)
        guard kcps <= 127 else {
            throw DepzError.sensor("crosstalk calibration failed: \((kcps * 10).rounded() / 10) kcps > 127")
        }
        return try program(xtalk: kcps)
    }
}

/// VL53L3CX, low power, one target.
final class Vl53l3Ulp: Vl53l1Die {
    override var features: Set<Vl53lx.Feature> { [.timing, .thresholds, .signalThreshold, .sigmaThreshold, .roi] }
    override var configuration: String {
        "1200001102000208000810010100000000ff000f0000000000200b000002142100000500000000c8000038ff01000800"
            + "0000010700020500b400bb0838000000000f89000000000000000107050606000002c7ff9b000000010000"
    }

    override func afterCalibration() throws {
        try bus.write16(0x0024, 0x0500)
        try bus.write8([(0x0081, 0x8A), (Reg.phasecalTimeout, 0x03)])
    }
}

/// VL53L1CX and VL53L1CB.
final class Vl53l1Uld: Vl53l1Die, Vl53lxCompensated {
    override var features: Set<Vl53lx.Feature> {
        [
            .mode, .timing, .offset, .xtalk, .thresholds, .signalThreshold, .sigmaThreshold, .temperatureUpdate,
            .offsetCalibration, .xtalkCalibration, .roi,
        ]
    }
    override var configuration: String {
        "1200000102000208000810010100000000ff000f0000000000200b0000020a2100000500000000c8000038ff01000800"
            + "0001cc0f01f10d0168008008b8000000000f8900000000000000010f0d0e0e000002c7ff9b000000010000"
    }
    override var variant: Vl53l1Result.Variant { .l1 }
    override var modes: [Vl53lx.RangingMode] { [.long, .short] }
    override var budgetRange: ClosedRange<Int> { 15...500 }
    override var budgetChoices: [Int] { Self.budgets(current).map(\.ms) }

    private var current = Vl53lx.RangingMode.long

    /// The budgets there are, and the two timeout registers of each.
    private static func budgets(_ mode: Vl53lx.RangingMode) -> [(ms: Int, a: Int, b: Int)] {
        mode == .short
            ? [
                (15, 0x001D, 0x0027), (20, 0x0051, 0x006E), (33, 0x00D6, 0x006E), (50, 0x01AE, 0x01E8),
                (100, 0x02E1, 0x0388), (200, 0x03E1, 0x0496), (500, 0x0591, 0x05C1),
            ]
            : [
                (20, 0x001E, 0x0022), (33, 0x0060, 0x006E), (50, 0x00AD, 0x00C6), (100, 0x01CC, 0x01EA),
                (200, 0x02D9, 0x02F8), (500, 0x048F, 0x04A4),
            ]
    }

    private static func budget(_ ms: Int, _ mode: Vl53lx.RangingMode) throws -> (ms: Int, a: Int, b: Int) {
        let all = budgets(mode)
        guard let budget = all.first(where: { $0.ms == ms }) else {
            let have = all.map { "\($0.ms)" }.joined(separator: ", ")
            throw DepzError.invalidArgument("a budget of \(ms) ms is not one the \(mode.rawValue) mode has: \(have) ms")
        }
        return budget
    }

    /// A sensor that hangs from an earlier session reads as zeros: restarts it, by its pin when it
    /// does not take the command.
    override func boot() throws {
        do {
            try bus.write8(0x0000, 0)
            sleepMs(1)
            try bus.write8(0x0000, 1)
            try waitDieBoot()
        } catch let error as DepzError {
            guard error.isBusFault || error.isSensorFailure else { throw error }
            try bus.resetSensor()
            try waitDieBoot()
        }
    }

    /// The board watches the falling edge; this configuration has it rising.
    override func afterConfiguration() throws {
        try bus.write8(Reg.interruptPolarity, try bus.read8(Reg.interruptPolarity) | 0x10)
    }
    override func afterCalibration() throws { current = .long }

    /// It has the timed mode only.
    override func startRanging() throws { try bus.write8(Reg.mode, 0x40) }

    override func mode() throws -> Vl53lx.RangingMode {
        switch try bus.read8(Reg.phasecalTimeout) {
        case 0x14: return .short
        case 0x0A: return .long
        case let v: throw DepzError.sensor("register 0x4B reads \(hex8(v)): neither distance mode")
        }
    }

    /// The budget goes on: where the new mode does not have it, as the nearest one it has.
    override func setMode(_ mode: Vl53lx.RangingMode) throws -> Int? {
        try check(mode)
        let timing = try rangeTiming()
        current = mode
        let short = mode == .short
        try bus.write8([
            (Reg.phasecalTimeout, short ? 0x14 : 0x0A), (Reg.vcselPeriodA, short ? 0x07 : 0x0F),
            (Reg.vcselPeriodB, short ? 0x05 : 0x0D), (Reg.validPhaseHigh, short ? 0x38 : 0xB8),
        ])
        try bus.write16(Reg.woi, short ? 0x0705 : 0x0F0D)
        try bus.write16(Reg.initialPhase, short ? 0x0606 : 0x0E0E)
        let budget = Self.budgets(mode).map(\.ms).min { abs($0 - timing.budgetMs) < abs($1 - timing.budgetMs) }!
        try setRangeTiming(budget, timing.periodMs)
        return budget
    }

    override func check(_ budgetMs: Int, _ periodMs: Int, _ mode: Vl53lx.RangingMode?) throws {
        if let mode { try check(mode) }
        _ = try Self.budget(budgetMs, mode ?? .long)
        guard 0...3_600_000 ~= periodMs else { throw DepzError.invalidArgument("the period must be 0...3600000 ms, not \(periodMs)") }
    }

    /// There is no continuous mode: a period of 0 is the budget.
    override func setRangeTiming(_ budgetMs: Int, _ periodMs: Int) throws {
        let budget = try Self.budget(budgetMs, mode())
        try bus.write16(Reg.timeoutA, budget.a)
        try bus.write16(Reg.timeoutB, budget.b)
        try bus.write32(Reg.period, Int(Double(try clockPll() * (periodMs == 0 ? budgetMs : periodMs)) * 1.075))
    }

    override func rangeTiming() throws -> Vl53lx.RangeTiming {
        let a = try bus.read16(Reg.timeoutA)
        let budget = (Self.budgets(.long) + Self.budgets(.short)).first { $0.a == a }
        let period = try bus.read32(Reg.period), pll = try clockPll()
        return .init(budgetMs: budget?.ms ?? 0, periodMs: pll == 0 ? 0 : Int(Double(period) / (Double(pll) * 1.065)))
    }

    /// Keeps the bits that are not about the window.
    override func setThresholds(_ t: Vl53lx.Thresholds) throws {
        try bus.write8(Reg.interruptConfig, try bus.read8(Reg.interruptConfig) & 0x90 | t.window.rawValue)
        try bus.write16(Reg.thresholdHigh, t.highMm)
        try bus.write16(Reg.thresholdLow, t.lowMm)
    }

    func checkCalibration(targetMm: Int, samples: Int?, xtalk: Bool) throws {
        try check(samples: samples, targetMm: targetMm, 10...8000)
    }
    func calibrateOffset(targetMm: Int, samples: Int?) throws -> Int { try measureOffset(targetMm, samples ?? 50, warmUp: 0) }
    func calibrateXtalk(targetMm: Int, samples: Int?) throws -> Int {
        try bus.write16(Reg.xtalkOffset, 0)
        return try program(xtalk: try xtalk(from: collect(samples ?? 50), targetMm))
    }
}
