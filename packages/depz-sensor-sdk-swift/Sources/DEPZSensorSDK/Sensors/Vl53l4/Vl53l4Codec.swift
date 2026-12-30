// What goes over the wire, and what the sensor's registers mean. Registers are big-endian.
extension Vl53l4cd {
    enum Cmd: Int { case readReg = 0x32, writeReg, xshut, startStream, stopStream, getInfo, setI2cSpeed }
    enum Rpt: Int { case regData = 0x91, info, stream }

    /// The longest register read or write of one request.
    static let maxTransfer = 253

    static func encodeReadReg(_ addr: Int, _ count: Int) throws -> [UInt8] {
        try checkBlock(addr, count, max: maxTransfer)
        return le16(addr, count)
    }
    static func encodeWriteReg(_ addr: Int, _ data: [UInt8]) throws -> [UInt8] {
        try checkBlock(addr, data.count, max: maxTransfer)
        return le16(addr) + data
    }
    static func encodeStartStream(_ addr: Int, _ count: Int, flags: Int) throws -> [UInt8] {
        try Wire.checkUint("address", addr, 16)
        try Wire.checkUint("count", count, 16)
        return le16(addr, count) + [UInt8(try Wire.checkUint("flags", flags, 8))]
    }
    static func encodeI2cSpeed(_ khz: Int) throws -> [UInt8] { le16(try Wire.checkUint("I2C speed", khz, 16)) }

    static func checkBlock(_ addr: Int, _ count: Int, max: Int = 0x10000) throws {
        try Wire.checkUint("register address", addr, 16)
        guard (1...max).contains(count), addr + count <= 0x10000 else {
            throw DepzError.invalidArgument("\(count) bytes at register 0x\(hexDigits(addr, 4)): 1...\(max), up to 0xFFFF")
        }
    }
    private static func le16(_ values: Int...) -> [UInt8] {
        values.reduce(into: []) { $0.putLE($1, 2) }
    }

    struct RegData {
        let cmd: Int, timestampUs: UInt64, data: [UInt8]

        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_VL53_REG_DATA", p, 9)
            (cmd, timestampUs, data) = (p.u8(0), p.u64le(1), Array(p[9...]))
        }
    }

    struct StreamBlock {
        let timestampUs: UInt64, addr: Int, len: Int, data: [UInt8]

        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_VL53_STREAM", p, 12)
            (timestampUs, addr, len) = (p.u64le(0), p.u16le(8), p.u16le(10))
            try Wire.need("RPT_VL53_STREAM", p, 12 + len)
            data = Array(p[12..<12 + len])
        }
    }

    enum Reg {
        static let oscFrequency = 0x0006, vhvTimeout = 0x0008, vhvStart = 0x000B
        static let xtalkOffset = 0x0016, xtalkX = 0x0018, xtalkY = 0x001A
        static let rangeOffset = 0x001E, innerOffset = 0x0020, outerOffset = 0x0022, tuning24 = 0x0024
        static let config = 0x002D, gpioMux = 0x0030, gpioStatus = 0x0031, interrupt = 0x0046
        static let rangeConfigA = 0x005E, rangeConfigB = 0x0061, sigmaThreshold = 0x0064, signalThreshold = 0x0066
        static let interMeasurement = 0x006C, thresholdHigh = 0x0072, thresholdLow = 0x0074
        static let interruptClear = 0x0086, systemStart = 0x0087, result = 0x0089
        static let oscCalibration = 0x00DE, firmwareStatus = 0x00E5, modelId = 0x010F
    }

    /// What a sensor of this kind answers in `Reg.modelId`.
    static let modelId = 0xEBAA
    static let resultLength = 17

    /// ST's default configuration, registers 0x2D...0x87. The first byte sets the sensor's I2C pins for
    /// more than 400 kHz.
    static let configBlock: [UInt8] = [
        0x12, 0x00, 0x00, 0x11, 0x02, 0x00, 0x02, 0x08, 0x00, 0x08, 0x10, 0x01, 0x01, 0x00, 0x00, 0x00,
        0x00, 0xFF, 0x00, 0x0F, 0x00, 0x00, 0x00, 0x00, 0x00, 0x20, 0x0B, 0x00, 0x00, 0x02, 0x14, 0x21,
        0x00, 0x00, 0x05, 0x00, 0x00, 0x00, 0x00, 0xC8, 0x00, 0x00, 0x38, 0xFF, 0x01, 0x00, 0x08, 0x00,
        0x00, 0x01, 0xCC, 0x07, 0x01, 0xF1, 0x05, 0x00, 0xA0, 0x00, 0x80, 0x08, 0x38, 0x00, 0x00, 0x00,
        0x00, 0x0F, 0x89, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01, 0x07, 0x05, 0x06, 0x06, 0x00,
        0x00, 0x02, 0xC7, 0xFF, 0x9B, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00,
    ]

    // MARK: timing. ST's arithmetic, cut to 32 bits where ST's is.

    private static func check(_ name: String, _ v: Int, _ range: ClosedRange<Int>) throws {
        guard range.contains(v) else { throw DepzError.invalidArgument("\(name): \(v) outside \(range)") }
    }

    static func checkTiming(budgetMs: Int, interMeasurementMs: Int) throws {
        try check("timing budget, ms", budgetMs, 10...200)
        try Wire.checkUint("inter-measurement period", interMeasurementMs, 32)
        guard interMeasurementMs == 0 || interMeasurementMs > budgetMs else {
            throw DepzError.invalidArgument("inter-measurement period \(interMeasurementMs) ms: 0 or above the budget of \(budgetMs) ms")
        }
    }

    private static func macroPeriodUs(osc: Int) throws -> Int {
        guard osc != 0 else { throw DepzError.sensor("the oscillator frequency reads 0") }
        try check("oscillator frequency", osc, 1...0xFFFF)
        return ((2304 * (0x4000_0000 / osc)) & 0xFFFF_FFFF) >> 6
    }

    static func encodeTiming(budgetMs: Int, interMeasurementMs: Int, osc: Int, pll: Int) throws
        -> (rangeConfigA: Int, rangeConfigB: Int, interMeasurement: Int)
    {
        try checkTiming(budgetMs: budgetMs, interMeasurementMs: interMeasurementMs)
        try Wire.checkUint("oscillator calibration", pll, 16)
        let macro = try macroPeriodUs(osc: osc)
        // a damaged reading: ST's code would divide by 0
        guard (macro * 12) >> 6 != 0 else { throw DepzError.sensor("oscillator frequency \(osc): macro period truncates to 0") }

        let raw = Int(1.055 * Double(interMeasurementMs) * Double(pll & 0x3FF))
        guard raw <= 0xFFFF_FFFF else {
            throw DepzError.invalidArgument("inter-measurement period \(interMeasurementMs) ms: too long for the sensor's clock")
        }
        let us = interMeasurementMs == 0 ? budgetMs * 1000 - 2500 : (budgetMs * 1000 - 4300) / 2
        func word(_ factor: Int) -> Int {
            let period = ((macro * factor) & 0xFFFF_FFFF) >> 6
            var low = ((((us << 12) & 0xFFFF_FFFF) + period >> 1) / period - 1) & 0xFFFF_FFFF, high = 0
            while low > 0xFF {
                low >>= 1
                high += 1
            }
            return high << 8 | low
        }
        return (word(16), word(12), raw)
    }

    static func decodeTiming(interMeasurement raw: Int, pll: Int, osc: Int, rangeConfigA: Int) throws -> RangeTiming {
        try Wire.checkUint("inter-measurement period", raw, 32)
        try Wire.checkUint("oscillator calibration", pll, 16)
        try Wire.checkUint("range config", rangeConfigA, 16)
        let period = ((try macroPeriodUs(osc: osc) * 16) & 0xFFFF_FFFF) >> 6
        let clock = Int(1.065 * Double(pll & 0x3FF))
        var us = ((((rangeConfigA & 0xFF) << 4 + 1) * period - period >> 1) & 0xFFFF_FFFF) >> 12
        let high = rangeConfigA >> 8
        if high <= 4 { us >>= 4 - high }
        us = raw == 0 ? us + 2500 : us * 2 + 4300
        return RangeTiming(budgetMs: us / 1000, interMeasurementMs: clock == 0 ? 0 : (raw / clock) & 0xFFFF)
    }

    // MARK: tuning, as register words

    static func encodeOffset(mm: Int) throws -> Int {
        try check("offset, mm", mm, -1024...1023)
        return (mm * 4) & 0xFFFF
    }
    static func decodeOffset(_ word: Int) -> Int {
        let v = ((word << 3) & 0xFFFF) >> 5
        return v > 1024 ? v - 2048 : v
    }
    static func encodeXtalk(kcps: Int) throws -> Int {
        try check("crosstalk, kcps", kcps, 0...127)
        return kcps << 9
    }
    static func decodeXtalk(_ word: Int) -> Int { Int((Double(word) / 512).rounded()) }
    static func encodeSignalThreshold(kcps: Int) throws -> Int { try Wire.checkUint("signal threshold, kcps", kcps, 16) >> 3 }
    static func decodeSignalThreshold(_ word: Int) -> Int { (word << 3) & 0xFFFF }
    static func encodeSigmaThreshold(mm: Int) throws -> Int { try Wire.checkUint("sigma threshold, mm", mm, 14) << 2 }
    static func decodeSigmaThreshold(_ word: Int) -> Int { word >> 2 }
}
