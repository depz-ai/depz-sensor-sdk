/// One reading of the BNO055. What the block that was read does not hold is nil.
public struct Bno055Sample: Sendable, Equatable {
    public struct Vector: Sendable, Equatable { public let x, y, z: Double }
    public struct Euler: Sendable, Equatable { public let heading, roll, pitch: Double }
    public struct Quaternion: Sendable, Equatable { public let w, x, y, z: Double }

    /// The board's clock.
    public let timestampUs: UInt64
    /// The first register of the block, and its bytes.
    public let addr: Int
    public let raw: [UInt8]
    /// What the values below are in.
    public let units: Bno055.Units
    /// With gravity, m/s² or mg.
    public let accel: Vector?
    /// µT.
    public let mag: Vector?
    /// °/s or rad/s.
    public let gyro: Vector?
    /// ° or rad.
    public let euler: Euler?
    public let quaternion: Quaternion?
    /// The acceleration without gravity, always m/s².
    public let linearAccel: Vector?
    /// Always m/s².
    public let gravity: Vector?
    /// °C or °F.
    public let temperature: Double?
    public let calibration: Bno055.CalibrationStatus?
    /// When it was taken; nil: not known.
    public internal(set) var hostTime: HostTime?

    init(timestampUs: UInt64, addr: Int, _ data: [UInt8], units: Bno055.Units) {
        let r = Bno055.RawBlock(addr: addr, data)
        func vector(_ v: [Int]?, _ lsb: Double) -> Vector? {
            v.map { Vector(x: Double($0[0]) / lsb, y: Double($0[1]) / lsb, z: Double($0[2]) / lsb) }
        }
        (self.timestampUs, self.addr, raw, self.units) = (timestampUs, addr, data, units)
        accel = vector(r.accel, units.accelMg ? 1 : 100)
        mag = vector(r.mag, 16)
        gyro = vector(r.gyro, units.gyroRps ? 900 : 16)
        euler = vector(r.euler, units.eulerRad ? 900 : 16).map { Euler(heading: $0.x, roll: $0.y, pitch: $0.z) }
        quaternion = r.quaternion.map { q in
            let v = q.map { Double($0) / 16384 }
            return Quaternion(w: v[0], x: v[1], y: v[2], z: v[3])
        }
        // the unit bit of the acceleration does not change these two
        linearAccel = vector(r.linearAccel, 100)
        gravity = vector(r.gravity, 100)
        temperature = r.temperature.map { Double($0) * (units.tempF ? 2 : 1) }
        calibration = r.calibStat.map(Bno055.CalibrationStatus.init(register:))
    }
}

extension Bno055 {
    /// What the sensor measures and computes.
    public enum Mode: Int, Sendable, CaseIterable {
        /// Measures nothing: the mode its settings are written in.
        case config = 0
        case accel, mag, gyro, accelMag, accelGyro, magGyro, accelMagGyro
        /// Orientation from accelerometer and gyroscope, 100 Hz; the heading drifts.
        case imu
        /// Heading to north, 20 Hz.
        case compass
        /// Orientation from accelerometer and magnetometer, 50 Hz.
        case m4g
        /// `ndof` without the fast calibration of the magnetometer.
        case ndofFmcOff
        /// Orientation to north from all three sensors, 100 Hz.
        case ndof

        /// The chip computes the orientation.
        public var isFusion: Bool { rawValue >= Mode.imu.rawValue }
    }

    public enum Power: Int, Sendable {
        case normal = 0
        /// After some 6 s without motion the outputs stand still, until it is moved.
        case low
        case suspend
    }

    public enum TemperatureSource: Int, Sendable { case accel = 0, gyro }

    /// What starts a reading of the stream.
    public enum Trigger: Int, Sendable {
        case timer = 0
        /// The sensor's interrupt pin: motion only, see `setInterruptEnable(_:)`.
        case interrupt
    }

    /// The units of the outputs. As it is made: m/s², °/s, °, °C.
    public struct Units: Sendable, Equatable {
        /// The acceleration in mg.
        public var accelMg: Bool
        /// The angular rate in rad/s.
        public var gyroRps: Bool
        public var eulerRad: Bool
        public var tempF: Bool
        /// The angles as Android counts them: the pitch has the other sign, the heading differs.
        public var android: Bool

        public init(accelMg: Bool = false, gyroRps: Bool = false, eulerRad: Bool = false, tempF: Bool = false, android: Bool = false) {
            (self.accelMg, self.gyroRps, self.eulerRad, self.tempF, self.android) = (accelMg, gyroRps, eulerRad, tempF, android)
        }
    }

    /// A piece of the register map, 1...128 bytes.
    public struct Block: Sendable, Equatable {
        public var addr: Int
        public var count: Int
        public init(addr: Int, count: Int) { (self.addr, self.count) = (addr, count) }

        /// Every output.
        public static let all = Block(addr: 0x08, count: 46)
        /// The quickest way to the orientation.
        public static let quaternion = Block(addr: 0x20, count: 8)
    }

    /// How well each sensor is calibrated: 0 not, 3 fully.
    public struct CalibrationStatus: Sendable, Equatable {
        public let system, gyro, accel, mag: Int
        public var isComplete: Bool { [system, gyro, accel, mag].allSatisfy { $0 == 3 } }
    }

    /// The result of a calibration, in the sensor's numbers: store it, and give it to `configure` the next
    /// time. Worth storing when the calibration status is complete.
    public struct CalibrationProfile: Sendable, Equatable, Codable {
        /// x, y, z.
        public var accelOffset, magOffset, gyroOffset: [Int]
        public var accelRadius, magRadius: Int

        public init(accelOffset: [Int], magOffset: [Int], gyroOffset: [Int], accelRadius: Int, magRadius: Int) {
            (self.accelOffset, self.magOffset, self.gyroOffset) = (accelOffset, magOffset, gyroOffset)
            (self.accelRadius, self.magRadius) = (accelRadius, magRadius)
        }
    }

    /// How the chip sits in your product: which of its axes is your x, y and z, and which way it points.
    public struct AxisRemap: Sendable, Equatable {
        public enum Axis: Int, Sendable { case x = 0, y, z }
        /// The mountings of the chip's datasheet; `p1` is the usual one.
        public enum Placement: String, Sendable, CaseIterable { case p0 = "P0", p1 = "P1", p2 = "P2", p3 = "P3", p4 = "P4", p5 = "P5", p6 = "P6", p7 = "P7" }

        public var x, y, z: Axis
        public var xNegative, yNegative, zNegative: Bool

        public init(x: Axis = .x, y: Axis = .y, z: Axis = .z, xNegative: Bool = false, yNegative: Bool = false, zNegative: Bool = false) {
            (self.x, self.y, self.z) = (x, y, z)
            (self.xNegative, self.yNegative, self.zNegative) = (xNegative, yNegative, zNegative)
        }

        public init(_ placement: Placement) {
            // x and y change places in half of them
            switch placement {
            case .p0: self.init(x: .y, y: .x, xNegative: true)
            case .p1: self.init()
            case .p2: self.init(xNegative: true, yNegative: true)
            case .p3: self.init(x: .y, y: .x, yNegative: true)
            case .p4: self.init(yNegative: true, zNegative: true)
            case .p5: self.init(x: .y, y: .x, zNegative: true)
            case .p6: self.init(x: .y, y: .x, xNegative: true, yNegative: true, zNegative: true)
            case .p7: self.init(xNegative: true, zNegative: true)
            }
        }
    }

    /// The accelerometer's own settings; in a fusion mode the chip chooses them.
    public struct AccelConfig: Sendable, Equatable {
        /// ±2, 4, 8, 16 g.
        public enum Range: Int, Sendable { case g2 = 0, g4, g8, g16 }
        /// 7.81, 15.63, 31.25, 62.5, 125, 250, 500, 1000 Hz.
        public enum Bandwidth: Int, Sendable { case hz8 = 0, hz16, hz31, hz62, hz125, hz250, hz500, hz1000 }
        public enum Power: Int, Sendable { case normal = 0, suspend, low1, standby, low2, deepSuspend }
        public var range: Range
        public var bandwidth: Bandwidth
        public var power: Power

        public init(range: Range = .g4, bandwidth: Bandwidth = .hz62, power: Power = .normal) {
            (self.range, self.bandwidth, self.power) = (range, bandwidth, power)
        }
    }

    /// The gyroscope's own settings; in a fusion mode the chip chooses them.
    public struct GyroConfig: Sendable, Equatable {
        /// ±2000...125 °/s.
        public enum Range: Int, Sendable { case dps2000 = 0, dps1000, dps500, dps250, dps125 }
        public enum Bandwidth: Int, Sendable { case hz523 = 0, hz230, hz116, hz47, hz23, hz12, hz64, hz32 }
        public enum Power: Int, Sendable { case normal = 0, fastPowerUp, deepSuspend, suspend, advancedPowersave }
        public var range: Range
        public var bandwidth: Bandwidth
        public var power: Power

        public init(range: Range = .dps2000, bandwidth: Bandwidth = .hz32, power: Power = .normal) {
            (self.range, self.bandwidth, self.power) = (range, bandwidth, power)
        }
    }

    /// The magnetometer's own settings; in a fusion mode the chip chooses them.
    public struct MagConfig: Sendable, Equatable {
        public enum Rate: Int, Sendable { case hz2 = 0, hz6, hz8, hz10, hz15, hz20, hz25, hz30 }
        public enum Mode: Int, Sendable { case lowPower = 0, regular, enhancedRegular, highAccuracy }
        public enum Power: Int, Sendable { case normal = 0, sleep, suspend, force }
        public var rate: Rate
        public var mode: Mode
        public var power: Power

        public init(rate: Rate = .hz10, mode: Mode = .regular, power: Power = .normal) {
            (self.rate, self.mode, self.power) = (rate, mode, power)
        }
    }

    /// The sensor's interrupts. The data-ready ones need a chip with software 03.14 or later.
    public struct Interrupts: OptionSet, Sendable {
        public let rawValue: UInt8
        public init(rawValue: UInt8) { self.rawValue = rawValue }

        public static let accelDataReady = Interrupts(rawValue: 0x01)
        public static let magDataReady = Interrupts(rawValue: 0x02)
        public static let gyroAnyMotion = Interrupts(rawValue: 0x04)
        public static let gyroHighRate = Interrupts(rawValue: 0x08)
        public static let gyroDataReady = Interrupts(rawValue: 0x10)
        public static let accelHighG = Interrupts(rawValue: 0x20)
        public static let accelAnyMotion = Interrupts(rawValue: 0x40)
        public static let accelNoMotion = Interrupts(rawValue: 0x80)
    }

    /// What the sensor says of itself.
    public struct SystemStatus: Sendable, Equatable {
        /// A bit for each part that passed its test: 1 accelerometer, 2 magnetometer, 4 gyroscope, 8 controller.
        public let selfTest: Int
        public let clkStatus: Int
        public let status: Int
        /// Of a meaning only when `status` is 1.
        public let error: Int

        public var selfTestPassed: Bool { selfTest & 0x0F == 0x0F }

        public var statusText: String {
            Self.text(status, [
                "idle", "system error", "initializing peripherals", "system initialization", "executing self-test",
                "fusion algorithm running", "running without fusion",
            ])
        }
        public var errorText: String {
            Self.text(error, [
                "no error", "peripheral initialization error", "system initialization error", "self-test failed",
                "register map value out of range", "register map address out of range", "register map write error",
                "low power mode not available for this operation mode", "accelerometer power mode not available",
                "fusion algorithm configuration error", "sensor configuration error",
            ])
        }
        private static func text(_ code: Int, _ names: [String]) -> String {
            names.indices.contains(code) ? names[code] : "unknown (\(code))"
        }
    }

    /// The board's own view of its sensor.
    public struct BridgeInfo: Sendable, Equatable {
        public let i2cAddr: Int
        /// The ids of the chip and its three sensors.
        public let chipId, accId, magId, gyrId: Int
        /// 0x0311: software 03.11, `swRevText`.
        public let swRev: Int
        public let blRev: Int
        /// 1: the board has found its sensor.
        public let initialized: Int
        public let intLevel, intEdges: Int
        /// How long the board's readings of the running stream take.
        public let readMinUs, readMaxUs, readAvgUs: Int
        /// Samples the link had no room for.
        public let txDropped: Int
        /// Failed transfers since the sensor was last reset.
        public let i2cErrors: Int
        /// Readings of the running stream that were left out.
        public let slotsSkipped: Int
        public let busRecoveries: Int
        /// 0 none, 1 not acknowledged, 2 timeout, 3 bus error.
        public let lastI2cError: Int
        /// When it grows, the board had to reset the sensor: `restoreConfiguration()`.
        public let sensorResets: Int
        public let loopMaxUs: Int

        /// The ids are those of a BNO055.
        public var idsOk: Bool { (chipId, accId, magId, gyrId) == (0xA0, 0xFB, 0x32, 0x0F) }
        /// "03.11"
        public var swRevText: String { hexDigits(swRev >> 8, 2) + "." + hexDigits(swRev & 0xFF, 2) }
    }
}
