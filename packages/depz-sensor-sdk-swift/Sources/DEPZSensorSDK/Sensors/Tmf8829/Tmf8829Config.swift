extension Tmf8829 {
    /// A grid of zones and what it is tuned for.
    public enum Preset: String, Sendable, CaseIterable {
        case grid8x8 = "8x8"
        case grid8x8LongRange = "8x8-lr"
        case grid8x8HighAccuracy = "8x8-ha"
        case grid16x16 = "16x16"
        case grid16x16HighAccuracy = "16x16-ha"
        case grid32x32 = "32x32"
        case grid32x32HighAccuracy = "32x32-ha"
        /// 32 rows, 48 columns
        case grid48x32 = "48x32"
        case grid48x32HighAccuracy = "48x32-ha"
        case grid8x8ExtendedRange = "8x8-xr"

        var command: Int { 0x40 + Self.allCases.firstIndex(of: self)! }

        /// Thousands of laser pulses for a measurement.
        public var kiloIterations: Int {
            switch self {
            case .grid32x32, .grid32x32HighAccuracy: return 2344
            case .grid48x32, .grid48x32HighAccuracy: return 3516
            default: return 586
            }
        }
    }

    /// A field of the sensor's configuration page.
    public enum Field: String, Sendable, CaseIterable {
        case periodMs = "period_ms"
        case kiloIterations = "kilo_iterations"
        case fpMode = "fp_mode"
        case nrPeaks = "nr_peaks"
        case signalStrength = "signal_strength"
        case noiseStrength = "noise_strength"
        case xtalk
        case dumpHistograms = "dump_histograms"
        case refSpadFrame = "ref_spad_frame"
        case powerModes = "power_modes"
        case haKiloIterations = "ha_kilo_iterations"
        case dualMode = "dual_mode"
        case fovCorrection = "fov_correction"
        case distanceInMm = "distance_in_mm"

        var place: (register: Int, shift: Int, width: Int) {
            switch self {
            case .periodMs: return (0x22, 0, 16)
            case .kiloIterations: return (0x24, 0, 16)
            case .fpMode: return (0x26, 0, 3)
            case .nrPeaks: return (0x2A, 0, 3)
            case .signalStrength: return (0x2A, 3, 1)
            case .noiseStrength: return (0x2A, 4, 1)
            case .xtalk: return (0x2A, 5, 1)
            case .dumpHistograms: return (0x2B, 0, 1)
            case .refSpadFrame: return (0x2C, 0, 1)
            case .powerModes: return (0x2E, 0, 8)
            case .haKiloIterations: return (0x4A, 0, 16)
            case .dualMode: return (0x4C, 0, 2)
            case .fovCorrection: return (0x78, 0, 4)
            case .distanceInMm: return (0x8F, 0, 1)
            }
        }
    }

    /// The sensor's configuration page: the registers 0x22…0xDF.
    public struct ConfigPage: Sendable, Equatable {
        static let register = 0x22, size = 190
        public private(set) var bytes: [UInt8]

        public init(_ bytes: [UInt8]) throws {
            guard bytes.count == Self.size else { throw DepzError.invalidArgument("a page has \(Self.size) bytes, not \(bytes.count)") }
            self.bytes = bytes
        }

        public subscript(_ field: Field) -> Int {
            let (register, shift, width) = field.place
            let at = register - Self.register
            return width == 16 ? bytes.u16le(at) : bytes.u8(at) >> shift & (1 << width - 1)
        }

        public mutating func set(_ field: Field, _ value: Int) throws {
            let (register, shift, width) = field.place
            let at = register - Self.register
            try Wire.checkUint(field.rawValue, value, width)
            if width == 16 {
                (bytes[at], bytes[at + 1]) = (UInt8(value & 0xFF), UInt8(value >> 8))
            } else {
                bytes[at] = UInt8(bytes.u8(at) & ~((1 << width - 1) << shift) | value << shift)
            }
        }
    }

    /// What `configure` wrote, as the sensor gave it back.
    public struct Config: Sendable, Equatable {
        public let preset: Preset
        public let page: ConfigPage

        public subscript(_ field: Field) -> Int { page[field] }
        public var histograms: Bool { page[.dumpHistograms] != 0 }
        public var refFrame: Bool { page[.refSpadFrame] != 0 }
        /// Of a measurement.
        public var rows: Int { plane?.rows ?? 0 }
        public var cols: Int { plane?.cols ?? 0 }
        private var plane: Tmf8829Frame.FocalPlane? { .init(rawValue: page[.fpMode]) }
    }
}
