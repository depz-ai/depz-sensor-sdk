import Foundation

/// What the BNO08x hub is asked, and what it answers.
enum Sh2 {
    enum Command: Int {
        case errors = 0x01, counter, tare
        case saveCalibration = 0x06, calibrate
        case periodicSave = 0x09, oscillator, clearCalibrationAndReset
        case interactiveCalibration = 0x0E
    }

    /// Ids of the hub's answers and their lengths: a cargo may hold several.
    private static let replySizes = [
        CommandReply.id: CommandReply.size, FrsReadReply.id: FrsReadReply.size, FrsWriteReply.id: FrsWriteReply.size,
        Bno086.ProductID.id: Bno086.ProductID.size, Bno086.Feature.id: Bno086.Feature.size,
    ]

    /// The answers in a cargo; what is unknown or cut short is the last.
    static func split(_ cargo: [UInt8]) -> [[UInt8]] {
        var out: [[UInt8]] = []
        var at = 0
        while at < cargo.count {
            let end = replySizes[cargo.u8(at)].map { at + $0 } ?? cargo.count
            out.append(Array(cargo[at..<min(end, cargo.count)]))
            at = end
        }
        return out
    }

    // MARK: requests

    static func setFeature(_ f: Bno086.Feature) throws -> [UInt8] {
        try Wire.checkUint("sensorId", f.sensorId, 8)
        var out: [UInt8] = [0xFD, UInt8(f.sensorId), UInt8(try Wire.checkUint("flags", f.flags.rawValue, 8))]
        out.putLE(try Wire.checkUint("sensitivity", f.sensitivity, 16), 2)
        out.putLE(try Wire.checkUint("intervalUs", f.intervalUs, 32), 4)
        out.putLE(try Wire.checkUint("batchUs", f.batchUs, 32), 4)
        out.putLE(try Wire.checkUint("cfgWord", f.cfgWord, 32), 4)
        return out
    }
    static func getFeature(_ sensor: Bno086Sensor) -> [UInt8] { [0xFE, UInt8(sensor.rawValue)] }
    static let productID: [UInt8] = [0xF9, 0]
    static func flush(_ sensor: Bno086Sensor) -> [UInt8] { [0xF0, UInt8(sensor.rawValue)] }

    static func command(seq: Int, _ command: Int, _ params: [UInt8] = []) throws -> [UInt8] {
        try Wire.checkUint("seq", seq, 8)
        try Wire.checkUint("command", command, 8)
        guard params.count <= 9 else { throw DepzError.invalidArgument("a command has at most 9 parameters") }
        return [0xF2, UInt8(seq), UInt8(command)] + params + [UInt8](repeating: 0, count: 9 - params.count)
    }

    /// `words` 0: all of the record.
    static func frsRead(_ record: Int, offset: Int = 0, words: Int = 0) throws -> [UInt8] {
        var out: [UInt8] = [0xF4, 0]
        out.putLE(try Wire.checkUint("offset", offset, 16), 2)
        out.putLE(try Wire.checkUint("record", record, 16), 2)
        out.putLE(try Wire.checkUint("words", words, 16), 2)
        return out
    }
    static func frsWrite(_ record: Int, words: Int) throws -> [UInt8] {
        var out: [UInt8] = [0xF7, 0]
        out.putLE(try Wire.checkUint("words", words, 16), 2)
        out.putLE(try Wire.checkUint("record", record, 16), 2)
        return out
    }
    /// One or two words.
    static func frsData(offset: Int, _ words: [UInt32]) throws -> [UInt8] {
        guard (1...2).contains(words.count) else { throw DepzError.invalidArgument("1 or 2 words go into one frame") }
        var out: [UInt8] = [0xF6, 0]
        out.putLE(try Wire.checkUint("offset", offset, 16), 2)
        out.putLE(Int(words[0]), 4)
        out.putLE(words.count > 1 ? Int(words[1]) : 0, 4)
        return out
    }

    static func tare(_ axes: Bno086.Axes, _ basis: Bno086.TareBasis) throws -> [UInt8] {
        [0, UInt8(try Wire.checkUint("axes", axes.rawValue, 8)), UInt8(basis.rawValue)]
    }
    static let persistTare: [UInt8] = [1]
    static func reorientation(_ q: [Double]) throws -> [UInt8] {
        var out: [UInt8] = [2]
        for c in q {
            let v = (c * 16384).rounded(.toNearestOrEven)
            guard v >= -32768, v <= 32767 else { throw DepzError.invalidArgument("quaternion component \(c) is not within -2..<2") }
            out.putLE(Int(v), 2)
        }
        return out
    }
    static func calibration(_ c: Bno086.Calibration) -> [UInt8] { [c.accel ? 1 : 0, c.gyro ? 1 : 0, c.mag ? 1 : 0, 0, c.planar ? 1 : 0] }
    static let getCalibration: [UInt8] = [0, 0, 0, 1]

    // MARK: answers

    struct CommandReply: Sh2Reply, Equatable {
        static let id = 0xF1, size = 16
        /// `commandSeq` is the number of the command this answers, `responseSeq` counts the answers to it.
        let seq, command, commandSeq, responseSeq: Int
        /// The first is the status of most commands, 0: done.
        let r: [Int]
        init(fields p: [UInt8]) {
            (seq, command, commandSeq, responseSeq) = (p.u8(1), p.u8(2), p.u8(3), p.u8(4))
            r = p[5..<16].map(Int.init)
        }
        func u32(_ at: Int) -> Int { r[at] | r[at + 1] << 8 | r[at + 2] << 16 | r[at + 3] << 24 }
    }

    struct FrsReadReply: Sh2Reply, Equatable {
        static let id = 0xF3, size = 16
        let status, dataLength, offsetWords: Int
        let data0, data1: UInt32
        let frsType: Int
        init(fields p: [UInt8]) {
            (status, dataLength, offsetWords) = (p.u8(1) & 15, p.u8(1) >> 4, p.u16le(2))
            (data0, data1, frsType) = (UInt32(p.u32le(4)), UInt32(p.u32le(8)), p.u16le(12))
        }
        var words: [UInt32] { Array([data0, data1].prefix(dataLength)) }
        /// No error, and the last of the record.
        func isLast() throws -> Bool {
            if [1, 2, 4, 5, 8].contains(status) { throw DepzError.sensor("reading record 0x\(hexDigits(frsType, 4)) failed: status \(status)") }
            return status == 3 || status == 7
        }
    }

    struct FrsWriteReply: Sh2Reply, Equatable {
        static let id = 0xF5, size = 4
        let status, offsetWords: Int
        init(fields p: [UInt8]) { (status, offsetWords) = (p.u8(1), p.u16le(2)) }
        var failed: Bool { [1, 2, 5, 6, 7, 9].contains(status) }
        var completed: Bool { status == 3 }
        var wantsMore: Bool { status == 0 || status == 4 }
    }
}

/// An answer of the hub.
protocol Sh2Reply {
    static var id: Int { get }
    static var size: Int { get }
    /// `p` is an answer of this kind, whole.
    init(fields p: [UInt8])
}

extension Sh2Reply {
    init(_ p: [UInt8]) throws {
        try Wire.need("\(Self.self)", p, Self.size)
        guard p.u8(0) == Self.id else { throw DepzError.invalidArgument("\(Self.self): report \(hex8(p.u8(0)))") }
        self.init(fields: p)
    }
}

extension Bno086 {
    /// How the hub runs one sensor.
    public struct Feature: Sendable, Equatable, Sh2Reply {
        static let id = 0xFC, size = 17

        public struct Flags: OptionSet, Sendable {
            public let rawValue: Int
            public init(rawValue: Int) { self.rawValue = rawValue }
            /// Its reports may wake the host.
            public static let wakeup = Flags(rawValue: 4)
            /// Goes on while the hub sleeps; for `sleep()` it needs `wakeup` too.
            public static let alwaysOn = Flags(rawValue: 8)
        }

        public var sensorId: Int
        public var flags: Flags
        /// The change of the value a report needs, in the sensor's raw units; 0: every one is sent.
        public var sensitivity: Int
        /// From one report to the next; 0: off.
        public var intervalUs: Int
        /// The hub may hold reports back this long and send them together; 0: it does not.
        public var batchUs: Int
        /// The sensor's own setting, such as the activities to classify.
        public var cfgWord: Int

        public init(
            _ sensor: Bno086Sensor, intervalUs: Int, batchUs: Int = 0, sensitivity: Int = 0, flags: Flags = [], cfgWord: Int = 0
        ) {
            (sensorId, self.flags, self.sensitivity) = (sensor.rawValue, flags, sensitivity)
            (self.intervalUs, self.batchUs, self.cfgWord) = (intervalUs, batchUs, cfgWord)
        }

        init(fields p: [UInt8]) {
            (sensorId, flags, sensitivity) = (p.u8(1), Flags(rawValue: p.u8(2)), p.u16le(3))
            (intervalUs, batchUs, cfgWord) = (p.u32le(5), p.u32le(9), p.u32le(13))
        }

        /// 0: off.
        public var hz: Double { intervalUs == 0 ? 0 : 1e6 / Double(intervalUs) }
    }

    /// One part of the hub's software.
    public struct ProductID: Sendable, Equatable, Sh2Reply {
        static let id = 0xF8, size = 16
        /// 1: power on, 2: internal, 3: watchdog, 4: external, 5: other. Of the first part only.
        public let resetCause: Int
        public let swVersionMajor, swVersionMinor, swPartNumber, swBuildNumber, swVersionPatch: Int
        public var version: String { "\(swVersionMajor).\(swVersionMinor).\(swVersionPatch)" }

        init(fields p: [UInt8]) {
            (resetCause, swVersionMajor, swVersionMinor) = (p.u8(1), p.u8(2), p.u8(3))
            (swPartNumber, swBuildNumber, swVersionPatch) = (p.u32le(4), p.u32le(8), p.u16le(12))
        }
    }

    /// Which calibrations run by themselves.
    public struct Calibration: Sendable, Equatable {
        public var accel, gyro, mag: Bool
        /// Of the accelerometer, for a device that only turns on a plane.
        public var planar: Bool
        public init(accel: Bool, gyro: Bool, mag: Bool, planar: Bool = false) {
            (self.accel, self.gyro, self.mag, self.planar) = (accel, gyro, mag, planar)
        }
    }

    public struct Axes: OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let x = Axes(rawValue: 1)
        public static let y = Axes(rawValue: 2)
        public static let z = Axes(rawValue: 4)
        public static let all: Axes = [.x, .y, .z]
    }

    /// The orientation a tare goes by.
    public enum TareBasis: Int, Sendable {
        case rotationVector = 0, gameRotationVector, geomagneticRotationVector, gyroIntegratedRotationVector
        case arvrRotationVector, arvrGameRotationVector
    }

    /// How the device is about to move.
    public enum MotionIntent: Int, Sendable { case unknown = 0, stationary, stationaryWithVibration, inMotion, accelerating }

    public enum Oscillator: Int, Sendable { case `internal` = 0, crystal, externalClock }

    /// An entry of the hub's error list.
    public struct ErrorRecord: Sendable, Equatable {
        /// `source` 1: motion engine, 2: motion hub, 3: sensor hub, 4: chip.
        public let severity, seq, source, error, module, code: Int
    }

    /// How many samples of a sensor went how far.
    public struct Counts: Sendable, Equatable {
        public let sensorId: Int
        /// `offered`: measured; `on`: of these, while the output was enabled; `accepted`: of these, due
        /// at its rate; `attempted`: of these, past the sensitivity and sent.
        public let offered, accepted, on, attempted: Int
    }

    /// A record in the hub's flash.
    public struct FlashRecord: RawRepresentable, Sendable, Hashable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let staticCalibration = Self(rawValue: 0x7979)
        public static let nominalCalibration = Self(rawValue: 0x4D4D)
        public static let dynamicCalibration = Self(rawValue: 0x1F1F)
        public static let motionEnginePower = Self(rawValue: 0xD3E2)
        /// How the chip is mounted: a quaternion x, y, z, w, each × 2³⁰.
        public static let systemOrientation = Self(rawValue: 0x2D3E)
        public static let accelerometerOrientation = Self(rawValue: 0x2D41)
        public static let gyroscopeOrientation = Self(rawValue: 0x2D46)
        public static let magnetometerOrientation = Self(rawValue: 0x2D4C)
        public static let arvrRotationVector = Self(rawValue: 0x3E2D)
        public static let arvrGameRotationVector = Self(rawValue: 0x3E2E)
        public static let gyroIntegratedRotationVector = Self(rawValue: 0xA1A2)
        public static let significantMotion = Self(rawValue: 0xC274)
        public static let shakeDetector = Self(rawValue: 0x7D7D)
        public static let stabilityDetector = Self(rawValue: 0xED85)
        public static let activityTracker = Self(rawValue: 0xED88)
        /// One word; empty unless somebody wrote it.
        public static let serialNumber = Self(rawValue: 0x4B4B)
        /// Yours: up to 64 words.
        public static let user = Self(rawValue: 0x74B4)

        /// The metadata of a sensor; nil: it has none.
        static func metadata(_ sensor: Bno086Sensor) -> Self? {
            let records: [Bno086Sensor: Int] = [
                .rawAccelerometer: 0xE301, .accelerometer: 0xE302, .linearAcceleration: 0xE303, .gravity: 0xE304,
                .rawGyroscope: 0xE305, .gyroscope: 0xE306, .uncalibratedGyroscope: 0xE307, .rawMagnetometer: 0xE308,
                .magnetometer: 0xE309, .uncalibratedMagnetometer: 0xE30A, .rotationVector: 0xE30B, .gameRotationVector: 0xE30C,
                .geomagneticRotationVector: 0xE30D, .tapDetector: 0xE313, .stepDetector: 0xE314, .stepCounter: 0xE315,
                .significantMotion: 0xE316, .stabilityClassifier: 0xE317, .shakeDetector: 0xE318, .activityClassifier: 0xE31C,
                .arvrRotationVector: 0xE322, .arvrGameRotationVector: 0xE323, .gyroIntegratedRotationVector: 0xE324,
                .motionRequest: 0xE325,
            ]
            return records[sensor].map(Self.init(rawValue:))
        }
    }

    /// What the hub tells about one of its sensors. A field that this revision of the record does not have is 0.
    public struct Metadata: Sendable, Equatable {
        public let meVersion, mhVersion, shVersion: Int
        /// In the sensor's raw units, `qPoint1`.
        public let rangeRaw, resolutionRaw: Int
        public let revision: Int
        /// The supply current, mA × 1024.
        public let powerMaQ10: Int
        /// `maxPeriodUs` from revision 4 on.
        public let minPeriodUs, maxPeriodUs: Int
        public let fifoMax, fifoReserved, batchBufferBytes: Int
        /// `qPoint3` from revision 3 on.
        public let qPoint1, qPoint2, qPoint3: Int
        /// The record itself.
        public let rawWords: [UInt32]

        public var powerMa: Double { Double(powerMaQ10) / 1024 }

        init(_ words: [UInt32]) {
            let w: [Int] = words.map { Int($0) } + [Int](repeating: 0, count: max(0, 10 - words.count))
            func low(_ i: Int) -> Int { w[i] & 0xFFFF }
            func high(_ i: Int) -> Int { w[i] >> 16 }
            rawWords = words
            (meVersion, mhVersion, shVersion) = (w[0] & 0xFF, w[0] >> 8 & 0xFF, w[0] >> 16 & 0xFF)
            (rangeRaw, resolutionRaw, revision, powerMaQ10) = (w[1], w[2], high(3), low(3))
            (minPeriodUs, maxPeriodUs) = (w[4], revision >= 4 ? w[9] : 0)
            (fifoMax, fifoReserved, batchBufferBytes) = (low(5), high(5), low(6))
            (qPoint1, qPoint2, qPoint3) = (low(7), high(7), revision >= 3 ? high(8) : 0)
        }
    }
}
