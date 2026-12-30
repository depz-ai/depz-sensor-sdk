/// One measurement of all zones.
public struct Tmf8829Measurement: Sendable, Equatable {
    /// How well the time of a frame is known.
    public struct TimeFlags: OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        /// The speed of the sensor's clock is not measured yet: distances are up to 1.5 % short.
        public static let nominal = TimeFlags(rawValue: 1)
        /// The sensor's clock jumped at this frame.
        public static let clockReset = TimeFlags(rawValue: 2)
        /// Its interrupt came more than 2 ms later than usual.
        public static let edgeLate = TimeFlags(rawValue: 4)
        /// The sensor paused within the measurement to send histograms.
        public static let stalled = TimeFlags(rawValue: 8)
        /// The time may be some 20 ms late, because of histograms.
        public static let t1Unsure = TimeFlags(rawValue: 16)
    }

    /// When one frame was taken, µs, the board's clock.
    public struct FrameTime: Sendable, Equatable {
        /// The middle of the measurement.
        public let timestampUs: Int
        public let flags: TimeFlags
        /// It is made of equal parts of this length: the start of the first and of the last.
        public let t1LenUs, t0Us, t1Us: Int
        /// The sensor's interrupt; 0: not known.
        public let edgeUs: Int
        /// When the frame's header was read.
        public let pairUs: Int
        /// µs of the board for a tick of the sensor, × 65536.
        public let ratioQ16: Int
    }

    /// The middle of the measurement, the board's clock.
    public let timestampUs: UInt64
    public let flags: TimeFlags
    /// The sensor's number for the grid, and the measurement's.
    public let fpMode, fNumber: Int
    public let results: Tmf8829Zones
    /// Millimetres, peak by peak, each row by row; 0: nothing there. Held with USB down, seen from behind
    /// the sensor, rows go from left to right and columns from top to bottom.
    public let distanceMm: [Double]?
    /// One, or two for the grids with 32 rows.
    public let frames: [Tmf8829Frame]
    public let times: [FrameTime]
    public let histograms: [Tmf8829Histogram]
    /// The raw frames of the reference SPADs.
    public let refFrames: [[UInt8]]
    /// What went wrong since the measurement before.
    public let problems: [String]
    /// When it was taken; nil: not known.
    public internal(set) var hostTime: HostTime?

    public var rows: Int { results.rows }
    public var cols: Int { results.cols }
    public var peaks: Int { results.peaks }
    /// Millimetres; nil: no such zone or peak, or nothing there.
    public func distanceMm(row: Int, col: Int, peak: Int = 0) -> Double? {
        guard let distanceMm, (0..<rows).contains(row), (0..<cols).contains(col), (0..<peaks).contains(peak) else { return nil }
        let mm = distanceMm[results.index(row: row, col: col, peak: peak)]
        return mm == 0 ? nil : mm
    }
    /// Of the sensor's chip.
    public var temperatureC: Int { frames.last?.temperature.first ?? 0 }
}

extension Tmf8829 {
    typealias TimeFlags = Tmf8829Measurement.TimeFlags
    typealias FrameTime = Tmf8829Measurement.FrameTime

    private static func u32(_ v: Int) -> Int { v & 0xFFFF_FFFF }

    /// The sensor's clock on the board's. The ratio is taken over the last one to two seconds.
    struct SensorClock {
        static let nominalQ16 = 8 << 16
        private typealias Pair = (us: Int, tick: Int)

        private(set) var ratioQ16 = nominalQ16
        private(set) var isNominal = true
        private var last, anchor, mid: Pair?

        var ratio: Double { Double(ratioQ16) / Double(Self.nominalQ16) }

        /// At `us` the sensor's clock showed `tick`.
        mutating func add(us: Int, tick: Int) -> TimeFlags {
            var flags: TimeFlags = []
            if let last {
                let elapsed = us - last.us, expected = u32(tick - last.tick) * 8
                let tolerance = floorDiv(elapsed, 10) + 50
                if expected > elapsed + tolerance || expected + tolerance < elapsed {
                    self = SensorClock()
                    flags = .clockReset
                }
            }
            last = (us, tick)
            guard let anchor else {
                anchor = last
                return flags
            }
            let span = us - anchor.us, ticks = u32(tick - anchor.tick)
            if span >= 200_000, ticks > 0 {
                ratioQ16 = u32((span << 16) / ticks)
                isNominal = false
            }
            if mid == nil, span >= 1_000_000 {
                mid = last
            } else if mid != nil, span >= 2_000_000 {
                (self.anchor, mid) = (mid, nil)
            }
            return flags
        }

        /// The board's time of `tick`, near a pair of times.
        func toUs(_ tick: Int, pairUs: Int, pairTick: Int) -> Int {
            pairUs + ((Int(Int32(truncatingIfNeeded: tick - pairTick)) * ratioQ16) >> 16)
        }

        private func floorDiv(_ a: Int, _ b: Int) -> Int { a >= 0 ? a / b : -((b - 1 - a) / b) }
    }

    /// When the results frames of a stream were taken.
    struct CaptureTimer {
        private(set) var histogramsSeen = false
        private var shortestLag: Int?
        private var shortestPart = 0

        mutating func sawHistograms() { histogramsSeen = true }

        mutating func time(
            _ clock: SensorClock, fpMode: Int, systick: Int, t0Tick: Int, t1Tick: Int, pairUs: Int, edgeUs: Int, flags: TimeFlags
        ) -> FrameTime {
            var flags = flags
            if clock.isNominal { flags.insert(.nominal) }
            let t0 = clock.toUs(t0Tick, pairUs: pairUs, pairTick: systick)
            let t1 = clock.toUs(t1Tick, pairUs: pairUs, pairTick: systick)
            if edgeUs != 0, !histogramsSeen {
                let lag = edgeUs - t1
                if lag <= 0 || lag > (shortestLag ?? lag) + 2000 {
                    flags.insert(.edgeLate)
                } else {
                    shortestLag = min(lag, shortestLag ?? lag)
                }
            }
            let gaps = (Tmf8829Frame.FocalPlane(rawValue: fpMode)?.subIntegrations ?? 2) - 1
            let part = u32(t1Tick - t0Tick) / gaps
            if shortestPart == 0 || part < shortestPart { shortestPart = part }
            if part > shortestPart + 1 { flags.insert(.stalled) }
            if histogramsSeen, gaps > 1 { flags.insert(.t1Unsure) }
            let length = u32((shortestPart &* clock.ratioQ16) >> 16)
            return FrameTime(
                timestampUs: (t0 + t1 + length) >> 1, flags: flags, t1LenUs: length, t0Us: t0, t1Us: t1, edgeUs: edgeUs, pairUs: pairUs,
                ratioQ16: clock.ratioQ16)
        }
    }

    /// Makes measurements of a stream's frames. Histograms and reference frames come before the results
    /// they belong to.
    struct Builder {
        private(set) var clock = SensorClock()
        private(set) var parseErrors = 0
        private var timer = CaptureTimer()
        private var histograms: [Tmf8829Histogram] = []
        private var refFrames: [[UInt8]] = []
        private var firstHalf: (frame: Tmf8829Frame, zones: Tmf8829Zones, time: FrameTime)?
        private var problems: [String] = []

        /// The measurement that the frame `raw` completes; its header was read at `timestampUs`.
        mutating func add(_ raw: [UInt8], timestampUs: UInt64, edgeUs: UInt64) -> Tmf8829Measurement? {
            let f: Tmf8829Frame
            do {
                // No board runs for 2^60 µs; the sums below cannot overflow.
                guard timestampUs < 1 << 60, edgeUs < 1 << 60 else { throw DepzError.invalidArgument("frame at \(timestampUs) µs") }
                f = try Tmf8829Frame(raw)
                guard f.kind != nil else { throw DepzError.invalidArgument("frame id \(hex8(f.id)): unknown kind") }
            } catch {
                parseErrors += 1
                problems.append("\(error)")
                return nil
            }
            if f.kind == .reference {
                refFrames.append(raw)
                return nil
            }
            let (pairUs, edgeUs) = (Int(timestampUs), Int(edgeUs))
            let flags = clock.add(us: pairUs, tick: f.systick)
            if !f.problems.isEmpty { problems.append("frame \(f.fNumber), id \(hex8(f.id)): " + f.problems.joined(separator: ", ")) }
            if f.kind == .histograms {
                timer.sawHistograms()
                histograms.append(Tmf8829Histogram(frame: f, raw: raw))
                return nil
            }
            var zones: Tmf8829Zones
            do { zones = try Tmf8829Zones(raw, f) } catch {
                parseErrors += 1
                firstHalf = nil
                return drop("frame \(f.fNumber): \(error)")
            }
            let time = timer.time(
                clock, fpMode: f.fpMode, systick: f.systick, t0Tick: f.t0Integration, t1Tick: f.t1Integration, pairUs: pairUs, edgeUs: edgeUs,
                flags: flags)
            var (frames, times) = ([f], [time])
            if Tmf8829Frame.FocalPlane(rawValue: f.fpMode)?.isHalved == true {
                guard f.isSecondHalf else {
                    if let old = firstHalf { problems.append("frames \(old.frame.fNumber) and \(f.fNumber): two first halves") }
                    firstHalf = (f, zones, time)
                    return nil
                }
                guard let first = firstHalf else { return drop("frame \(f.fNumber): a second half without the first") }
                firstHalf = nil
                guard first.frame.fpMode == f.fpMode, first.frame.layout == f.layout & ~Tmf8829Frame.secondHalfBit else {
                    return drop("frames \(first.frame.fNumber) and \(f.fNumber): halves of different formats")
                }
                zones = Tmf8829Zones(even: first.zones, odd: zones)
                (frames, times) = ([first.frame, f], [first.time, time])
            }
            defer { (histograms, refFrames, problems) = ([], [], []) }
            let scale = clock.ratio
            return Tmf8829Measurement(
                timestampUs: UInt64(max(0, times.reduce(0) { $0 + $1.timestampUs } >> (times.count - 1))),
                flags: times.reduce([]) { $0.union($1.flags) }, fpMode: f.fpMode, fNumber: f.fNumber, results: zones,
                distanceMm: zones.distance?.map { f.distanceInMm ? Double($0) * scale : Double($0) * scale / 4 }, frames: frames, times: times,
                histograms: histograms, refFrames: refFrames, problems: problems)
        }

        /// The measurement is lost with all that came for it.
        private mutating func drop(_ why: String) -> Tmf8829Measurement? {
            problems.append(why)
            (histograms, refFrames) = ([], [])
            return nil
        }
    }
}
