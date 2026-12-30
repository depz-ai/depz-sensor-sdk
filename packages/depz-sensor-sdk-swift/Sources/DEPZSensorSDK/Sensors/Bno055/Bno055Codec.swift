// What goes over the wire, and what the sensor's registers hold. Registers are little-endian.
extension Bno055 {
    enum Cmd: Int { case readReg = 0x32, writeReg, reset, startStream, stopStream, getInfo }
    enum Rpt: Int { case regData = 0x91, info, stream }

    /// The longest register read or write of one request.
    static let maxTransfer = 128

    /// Registers of page 0.
    enum Reg {
        static let page = 0x07, accel = 0x08, mag = 0x0E, gyro = 0x14, euler = 0x1A, quaternion = 0x20
        static let linearAccel = 0x28, gravity = 0x2E, temperature = 0x34, calibration = 0x35
        static let selfTest = 0x36, interruptStatus = 0x37, clockStatus = 0x38, systemStatus = 0x39
        static let units = 0x3B, mode = 0x3D, power = 0x3E, trigger = 0x3F, temperatureSource = 0x40
        static let axisMap = 0x41, softIron = 0x43, calibrationProfile = 0x55
    }
    /// Registers of page 1.
    enum Reg1 {
        static let accelConfig = 0x08, magConfig = 0x09, gyroConfig = 0x0A
        static let interruptMask = 0x0F, interruptEnable = 0x10, interruptSettings = 0x11...0x1F, uniqueId = 0x50
    }

    static func encodeReadReg(_ addr: Int, _ count: Int) throws -> [UInt8] {
        try checkBlock(addr, count, max: maxTransfer)
        return [UInt8(addr), UInt8(count)]
    }
    static func encodeWriteReg(_ addr: Int, _ data: [UInt8]) throws -> [UInt8] {
        try checkBlock(addr, data.count, max: maxTransfer)
        return [UInt8(addr)] + data
    }
    static func encodeStartStream(_ trigger: Trigger, _ block: Block, periodMs: Int) throws -> [UInt8] {
        try checkBlock(block.addr, block.count, max: maxTransfer)
        let periods = trigger == .timer ? 1...60000 : 0...0xFFFF
        guard periods.contains(periodMs) else { throw DepzError.invalidArgument("period \(periodMs) ms: \(periods)") }
        var out = [UInt8(trigger.rawValue), UInt8(block.addr), UInt8(block.count)]
        out.putLE(periodMs, 2)
        return out
    }

    static func checkBlock(_ addr: Int, _ count: Int, max: Int = 0x100) throws {
        try Wire.checkUint("register address", addr, 8)
        guard (1...max).contains(count), addr + count <= 0x100 else {
            throw DepzError.invalidArgument("\(count) bytes at register \(hex8(addr)): 1...\(max), up to 0xFF")
        }
    }

    struct RegData {
        let cmd: Int, timestampUs: UInt64, data: [UInt8]

        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_BNO_REG_DATA", p, 9)
            (cmd, timestampUs, data) = (p.u8(0), p.u64le(1), Array(p[9...]))
        }
    }

    struct StreamBlock {
        let timestampUs: UInt64, addr: Int, len: Int, data: [UInt8]

        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_BNO_REG_STREAM", p, 10)
            (timestampUs, addr, len) = (p.u64le(0), p.u8(8), p.u8(9))
            try Wire.need("RPT_BNO_REG_STREAM", p, 10 + len)
            data = Array(p[10..<10 + len])
        }
    }

    /// The outputs a piece of the register map holds; nil: not all of its bytes are in it.
    struct RawBlock {
        let accel, mag, gyro, euler, quaternion, linearAccel, gravity: [Int]?
        let temperature, calibStat: Int?

        init(addr: Int, _ data: [UInt8]) {
            func words(_ reg: Int, _ n: Int = 3) -> [Int]? {
                addr <= reg && reg + 2 * n <= addr + data.count ? (0..<n).map { data.i16le(reg - addr + 2 * $0) } : nil
            }
            func has(_ reg: Int) -> Bool { (addr..<addr + data.count).contains(reg) }
            (accel, mag, gyro, euler) = (words(Reg.accel), words(Reg.mag), words(Reg.gyro), words(Reg.euler))
            (quaternion, linearAccel, gravity) = (words(Reg.quaternion, 4), words(Reg.linearAccel), words(Reg.gravity))
            temperature = has(Reg.temperature) ? data.i8(Reg.temperature - addr) : nil
            calibStat = has(Reg.calibration) ? data.u8(Reg.calibration - addr) : nil
        }
    }

    static func packWords(_ words: [Int]) throws -> [UInt8] {
        try words.reduce(into: []) { $0.putLE(try Wire.checkInt("16-bit register", $1, 16), 2) }
    }
    static func unpackWords(_ data: [UInt8]) -> [Int] {
        stride(from: 0, to: data.count - 1, by: 2).map { data.i16le($0) }
    }

    /// A register's field as its enum.
    static func field<E: RawRepresentable>(_ v: Int) throws -> E where E.RawValue == Int {
        guard let e = E(rawValue: v) else { throw DepzError.sensor("the sensor's \(E.self) register reads \(v)") }
        return e
    }
}

extension Bno055.BridgeInfo {
    init(_ p: [UInt8]) throws {
        try Wire.need("RPT_BNO_INFO", p, 38)
        (i2cAddr, chipId, accId, magId, gyrId) = (p.u8(0), p.u8(1), p.u8(2), p.u8(3), p.u8(4))
        (swRev, blRev, initialized, intLevel, intEdges) = (p.u16le(5), p.u8(7), p.u8(8), p.u8(9), p.u32le(10))
        (readMinUs, readMaxUs, readAvgUs) = (p.u16le(14), p.u16le(16), p.u16le(18))
        (txDropped, i2cErrors, slotsSkipped) = (p.u32le(20), p.u32le(24), p.u32le(28))
        (busRecoveries, lastI2cError, sensorResets, loopMaxUs) = (p.u16le(32), p.u8(34), p.u8(35), p.u16le(36))
    }
}

extension Bno055.Units {
    init(register v: UInt8) {
        self.init(
            accelMg: v & 0x01 != 0, gyroRps: v & 0x02 != 0, eulerRad: v & 0x04 != 0, tempF: v & 0x10 != 0,
            android: v & 0x80 != 0)
    }
    var register: UInt8 {
        (accelMg ? 0x01 : 0) | (gyroRps ? 0x02 : 0) | (eulerRad ? 0x04 : 0) | (tempF ? 0x10 : 0) | (android ? 0x80 : 0)
    }
}

extension Bno055.CalibrationStatus {
    init(register v: Int) { (system, gyro, accel, mag) = (v >> 6 & 3, v >> 4 & 3, v >> 2 & 3, v & 3) }
}

extension Bno055.CalibrationProfile {
    static let length = 22

    init(_ data: [UInt8]) throws {
        guard data.count == Self.length else { throw DepzError.invalidArgument("calibration profile: \(data.count) bytes, not 22") }
        let v = Bno055.unpackWords(data)
        self.init(
            accelOffset: Array(v[0..<3]), magOffset: Array(v[3..<6]), gyroOffset: Array(v[6..<9]), accelRadius: v[9], magRadius: v[10])
    }
    func pack() throws -> [UInt8] {
        guard [accelOffset, magOffset, gyroOffset].allSatisfy({ $0.count == 3 }) else {
            throw DepzError.invalidArgument("calibration profile: an offset has x, y and z")
        }
        return try Bno055.packWords(accelOffset + magOffset + gyroOffset + [accelRadius, magRadius])
    }
}

extension Bno055.AxisRemap {
    /// From the registers AXIS_MAP_CONFIG and AXIS_MAP_SIGN.
    init(config: Int, sign: Int) throws {
        self.init(
            x: try Bno055.field(config & 3), y: try Bno055.field(config >> 2 & 3), z: try Bno055.field(config >> 4 & 3),
            xNegative: sign & 4 != 0, yNegative: sign & 2 != 0, zNegative: sign & 1 != 0)
    }
    func pack() throws -> [UInt8] {
        guard Set([x, y, z]).count == 3 else { throw DepzError.invalidArgument("axis remap: each axis of the chip once") }
        return [
            UInt8(z.rawValue << 4 | y.rawValue << 2 | x.rawValue), (xNegative ? 4 : 0) | (yNegative ? 2 : 0) | (zNegative ? 1 : 0),
        ]
    }
}

extension Bno055.AccelConfig {
    init(register v: Int) throws {
        self.init(range: try Bno055.field(v & 3), bandwidth: try Bno055.field(v >> 2 & 7), power: try Bno055.field(v >> 5 & 7))
    }
    var register: Int { power.rawValue << 5 | bandwidth.rawValue << 2 | range.rawValue }
}

extension Bno055.GyroConfig {
    init(_ p: [UInt8]) throws {
        try Wire.need("gyroscope configuration", p, 2)
        self.init(range: try Bno055.field(p.u8(0) & 7), bandwidth: try Bno055.field(p.u8(0) >> 3 & 7), power: try Bno055.field(p.u8(1) & 7))
    }
    func pack() -> [UInt8] { [UInt8(bandwidth.rawValue << 3 | range.rawValue), UInt8(power.rawValue)] }
}

extension Bno055.MagConfig {
    init(register v: Int) throws {
        self.init(rate: try Bno055.field(v & 7), mode: try Bno055.field(v >> 3 & 3), power: try Bno055.field(v >> 5 & 3))
    }
    var register: Int { power.rawValue << 5 | mode.rawValue << 3 | rate.rawValue }
}
