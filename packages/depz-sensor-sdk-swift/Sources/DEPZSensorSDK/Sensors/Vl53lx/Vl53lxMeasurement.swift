extension Vl53lx {
    /// One thing the histogram driver saw.
    public struct Target: Sendable, Equatable {
        public let distanceMm: Int
        /// As a measurement's.
        public let status: Int
        public let statusText: String
        public let signalKcps: Int
        public let ambientKcps: Int
        public let sigmaMm: Int
        /// Its near and far edge, mm.
        public let minMm: Int
        public let maxMm: Int
    }

    /// The photon counts behind a measurement of the histogram driver.
    public struct Histogram: Sendable, Equatable {
        /// 24 counts, in the order the sensor took them: six groups of four.
        public let bins: [Int]
        /// Which four neighbouring bins of the laser's period each group is; 7: the ambient light.
        public let sequence: [Int]
        /// The laser's period as the sensor's register holds it. In bins it is `binsPerPeriod`.
        public let vcselPeriod: Int
        /// The phase of 0 mm, in 1/2048 of a bin.
        public let zeroDistancePhase: Int
        public let interruptStatus: Int
        public let rangeStatus: Int
        public let reportStatus: Int
        /// The sensor's count of its measurements, one byte.
        public let streamCount: Int
        /// In 1/256.
        public let effectiveSpads: Int
        public let referencePhase: Int
        public let vcselStart: Int

        public var binsPerPeriod: Int { (vcselPeriod + 1) * 2 }
    }
}

/// One measurement of a sensor of the 1D family.
public struct Vl53lxMeasurement: Sendable, Equatable {
    /// The board's clock.
    public internal(set) var timestampUs: UInt64 = 0
    /// With the histogram driver, of the strongest target; 8191 without one.
    public let distanceMm: Int
    /// 0: a good distance. Others: `statusText`. The histogram driver has two more for a good one,
    /// see `isPlottable`.
    public let status: Int
    public let statusText: String
    /// The light that came back, thousands of photons a second.
    public let signalKcps: Int
    /// The ambient light.
    public let ambientKcps: Int
    /// The estimated error of the distance.
    public let sigmaMm: Int
    /// The photodiodes in use.
    public let spads: Int
    /// All the histogram driver saw, up to four, the strongest first. Empty with the other drivers.
    public var targets: [Vl53lx.Target] = []
    /// Numbers only some drivers have, by name.
    public var extra: [String: Int] = [:]
    /// With the histogram driver only.
    public var bins: Vl53lx.Histogram?
    /// When it was taken; nil: not known.
    public internal(set) var hostTime: HostTime?

    public var valid: Bool { status == 0 }
    /// The distance is real: valid, or the first one of a stream (6), or two targets in one (11).
    public var isPlottable: Bool { Self.plottable.contains(status) }
    /// The real distances of all targets.
    public var plotDistances: [Int] {
        guard targets.isEmpty else { return targets.filter { Self.plottable.contains($0.status) }.map(\.distanceMm) }
        return isPlottable ? [distanceMm] : []
    }
    /// The strongest target with a real distance.
    public var primaryTarget: Vl53lx.Target? { targets.first { Self.plottable.contains($0.status) } }

    private static let plottable: Set<Int> = [0, 6, 11]
}
