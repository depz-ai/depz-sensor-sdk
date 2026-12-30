/// The setup of the histograms (CNH) of a VL53L8CH or VL53L7CH. Zones are merged into aggregates; each
/// has a histogram of `bins` bins over the distance.
public struct Vl53l8CnhSetup: Sendable, Equatable {
    /// The length of one of the sensor's own bins, mm.
    public static let binWidthMm = 37.5348
    static let maxBytes = 6160
    private static let pulseWidthBins = 10.0

    public let aggregates: Int
    public let bins: Int
    public let startBin: Int
    public let subSample: Int
    /// Zone → aggregate, -1: in none; 64 entries.
    public let mapId: [Int]

    /// - Parameters:
    ///   - resolution: the one the sensor is set to
    ///   - startBin: the first of the sensor's bins
    ///   - bins: bins of a histogram, 0...255
    ///   - subSample: the sensor's bins summed into one of them
    ///   - startX: the column where the first aggregate begins; `startY`: its row
    ///   - mergeX: columns of zones in an aggregate; `mergeY`: rows
    ///   - columns: aggregates in a row; `rows`: rows of them
    ///
    /// `.invalidArgument` when they do not fit the grid, or need more memory than the sensor has: take
    /// fewer aggregates or bins.
    public init(
        resolution: Vl53l8Resolution, startBin: Int, bins: Int, subSample: Int, startX: Int = 0, startY: Int = 0,
        mergeX: Int = 1, mergeY: Int = 1, columns: Int, rows: Int
    ) throws {
        guard -0x10_0000..<0x10_0000 ~= startBin else { throw DepzError.invalidArgument("startBin \(startBin): out of range") }
        try Wire.checkUint("bins", bins, 8)
        try Wire.checkUint("subSample", subSample, 8)
        let side = resolution.side
        // each within the grid first: products of any Int would overflow
        guard 0..<side ~= startX, 0..<side ~= startY, [mergeX, mergeY, columns, rows].allSatisfy({ 1...side ~= $0 }),
            startX + columns * mergeX <= side, startY + rows * mergeY <= side
        else { throw DepzError.invalidArgument("the aggregates do not fit the \(side)x\(side) grid") }

        var map = [Int](repeating: -1, count: 64)
        for y in 0..<rows * mergeY {
            for x in 0..<columns * mergeX { map[(startY + y) * side + startX + x] = y / mergeY * columns + x / mergeX }
        }
        (self.startBin, self.bins, self.subSample, mapId, aggregates) = (startBin, bins, subSample, map, columns * rows)
        guard byteCount <= Self.maxBytes else {
            throw DepzError.invalidArgument("CNH needs \(byteCount) bytes, the sensor has \(Self.maxBytes): fewer aggregates or bins")
        }
    }

    private static func padded(_ n: Int) -> Int { (n + 3) & ~3 }

    /// The size of a frame's `cnhRaw`: a header of 5 words, one of 2, then for all aggregates the
    /// histograms, their scalers, the ambient levels and theirs.
    public var byteCount: Int {
        let n = aggregates * bins
        return 28 + 4 * n + Self.padded(n) + 4 * aggregates + Self.padded(aggregates)
    }

    /// The distances whose echo is wholly inside the histogram, mm.
    public var minMaxDistanceMm: (min: Int, max: Int) {
        let pulse = Self.pulseWidthBins / 2 * Self.binWidthMm
        return (Int(binCenterMm(0) + pulse), Int(binCenterMm(bins - 1) - pulse))
    }

    /// The distance at the middle of a bin, mm.
    public func binCenterMm(_ bin: Int) -> Double {
        (Double(startBin) + Double(bin) * Double(subSample) + Double(subSample) / 2) * Self.binWidthMm
    }

    func packed() throws -> [UInt8] {
        // the struct of the motion indicator, with other contents
        var c = Vl53l8MotionConfig(resolution: .grid8x8)
        c.refBinOffset = startBin * 2048
        (c.detectionThreshold, c.memUpdateMode, c.memUpdateChoice) = (0, 0, 0)
        (c.sumSpan, c.featureLength, c.nbOfAggregates, c.nbOfTemporalAccumulations) = (subSample, bins, aggregates, 1)
        (c.minNbForGlobalDetection, c.globalIndicatorFormat1, c.mapId) = (0, 0, mapId)
        // no ping-pong, no variance; ambient level, xtalk removal, invalid bins zero, reference residual
        (c.cnhConfig, c.cnhFlexShift) = (0x3F, 1)
        return try c.packed()
    }

    /// The histograms in a frame's `cnhRaw`.
    public func decode(_ raw: [UInt8]) throws -> Vl53l8Cnh {
        try Wire.need("CNH", raw, 28)
        let second = raw.u32le(0) != 0  // of two buffers
        let hist = 28 + (second ? raw.u16le(4) * 4 : 0)
        let n = aggregates * bins
        let scalers = hist + 4 * n, ambient = scalers + Self.padded(n), ambientScalers = ambient + 4 * aggregates
        try Wire.need("CNH", raw, ambientScalers + aggregates)
        return Vl53l8Cnh(
            refResidualWord: raw.u32le(8),
            aggregates: (0..<aggregates).map { a in
                let own = a * bins..<(a + 1) * bins
                return Vl53l8Cnh.Aggregate(
                    histRaw: own.map { raw.i32le(hist + 4 * $0) }, histScaler: own.map { raw.i8(scalers + $0) },
                    ambientRaw: raw.i32le(ambient + 4 * a), ambientScaler: raw.i8(ambientScalers + a))
            })
    }
}

/// The histograms of one frame.
public struct Vl53l8Cnh: Sendable, Equatable {
    public struct Aggregate: Sendable, Equatable {
        /// A bin is `histRaw / 2^histScaler`.
        public let histRaw: [Int]
        public let histScaler: [Int]
        public let ambientRaw: Int
        public let ambientScaler: Int

        public var hist: [Double] { zip(histRaw, histScaler).map(Self.scaled) }
        public var ambient: Double { Self.scaled(ambientRaw, ambientScaler) }

        private static func scaled(_ v: Int, _ scaler: Int) -> Double { Double(sign: .plus, exponent: -scaler, significand: Double(v)) }
    }
    public let refResidualWord: Int
    public let aggregates: [Aggregate]
    public var refResidual: Double { Double(refResidualWord) / 2048 }
}
