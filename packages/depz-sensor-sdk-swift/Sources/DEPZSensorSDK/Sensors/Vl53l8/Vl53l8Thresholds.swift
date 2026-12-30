/// A rule of `setDetectionThresholds(_:)`.
public struct Vl53l8DetectionThreshold: Sendable, Equatable {
    /// What is compared, and the unit of `low` and `high`.
    public struct Measurement: RawRepresentable, Hashable, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let distanceMm = Self(rawValue: 1)
        /// kcps/SPAD
        public static let signalPerSpad = Self(rawValue: 2)
        public static let rangeSigmaMm = Self(rawValue: 4)
        /// kcps/SPAD
        public static let ambientPerSpad = Self(rawValue: 8)
        public static let targetsDetected = Self(rawValue: 9)
        public static let targetStatus = Self(rawValue: 12)
        public static let spadsEnabled = Self(rawValue: 13)
        public static let motionIndicator = Self(rawValue: 19)

        /// The sensor's units in one of ours.
        var scale: Int {
            switch self {
            case .distanceMm: return 4
            case .signalPerSpad, .ambientPerSpad: return 2048
            case .rangeSigmaMm: return 128
            case .spadsEnabled: return 256
            case .motionIndicator: return 65535
            default: return 1
            }
        }
    }
    public struct Window: RawRepresentable, Hashable, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let inside = Self(rawValue: 0)
        public static let outside = Self(rawValue: 1)
        /// Not above `low`.
        public static let below = Self(rawValue: 2)
        /// Above `high`.
        public static let above = Self(rawValue: 3)
        public static let equalToLow = Self(rawValue: 4)
        public static let notEqualToLow = Self(rawValue: 5)
    }
    /// How a rule combines with the others of its zone.
    public struct Operation: RawRepresentable, Hashable, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let or = Self(rawValue: 0)
        public static let and = Self(rawValue: 2)
    }

    /// Add it to the `zone` of the last rule.
    public static let last = 128
    public static let maxCount = 64

    public var low: Int
    public var high: Int
    public var measurement: Measurement
    public var window: Window
    public var zone: Int
    public var operation: Operation

    public init(low: Int, high: Int, measurement: Measurement = .distanceMm, window: Window = .inside, zone: Int, operation: Operation = .or) {
        (self.low, self.high, self.measurement) = (low, high, measurement)
        (self.window, self.zone, self.operation) = (window, zone, operation)
    }

    static func pack(_ rules: [Self]) throws -> [UInt8] {
        guard rules.count <= maxCount else { throw DepzError.invalidArgument("\(rules.count) thresholds: at most \(maxCount)") }
        var out = [UInt8]()
        for r in rules {
            for v in [r.low, r.high] {
                out.putLE(try Wire.checkInt("threshold", try Wire.checkInt("threshold", v, 32) * r.measurement.scale, 32), 4)
            }
            for v in [r.measurement.rawValue, r.window.rawValue, r.zone, r.operation.rawValue] {
                out.putLE(try Wire.checkUint("threshold", v, 8), 1)
            }
        }
        return out + [UInt8](repeating: 0, count: maxCount * 12 - out.count)
    }

    /// `raw` has all `maxCount` of them.
    static func unpack(_ raw: [UInt8]) -> [Self] {
        stride(from: 0, to: maxCount * 12, by: 12).map { i in
            let measurement = Measurement(rawValue: raw.u8(i + 8))
            func value(_ at: Int) -> Int { Int((Double(raw.i32le(at)) / Double(measurement.scale)).rounded(.down)) }
            return Self(
                low: value(i), high: value(i + 4), measurement: measurement, window: Window(rawValue: raw.u8(i + 9)),
                zone: raw.u8(i + 10), operation: Operation(rawValue: raw.u8(i + 11)))
        }
    }
}
