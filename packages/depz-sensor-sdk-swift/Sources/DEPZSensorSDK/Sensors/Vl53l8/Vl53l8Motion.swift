/// The setup of the motion indicator, for `configureMotionIndicator(_:)`. The defaults are ST's; the
/// distance window and the zones follow from the initializer.
public struct Vl53l8MotionConfig: Sendable, Equatable {
    public var refBinOffset: Int
    /// A lower one detects smaller movements.
    public var detectionThreshold = 2_883_584
    public var extraNoiseSigma = 0
    public var nullDenClipValue = 0
    public var memUpdateMode = 6
    public var memUpdateChoice = 2
    public var sumSpan = 4
    public var featureLength: Int
    public var nbOfAggregates = 16
    public var nbOfTemporalAccumulations = 16
    public var minNbForGlobalDetection = 1
    public var globalIndicatorFormat1 = 8
    public var globalIndicatorFormat2 = 0
    var cnhConfig = 0
    var cnhFlexShift = 0
    /// Zone → aggregate, -1: in none; 64 entries.
    public var mapId: [Int]
    /// 32 entries.
    public var indicatorFormat1 = [Int](repeating: 0, count: 32)
    /// 32 entries.
    public var indicatorFormat2 = [Int](repeating: 0, count: 32)

    /// Movement between `minMm` and `maxMm`: 400...4000, at most 1500 apart.
    public init(resolution: Vl53l8Resolution, minMm: Int = 400, maxMm: Int = 1500) throws {
        guard minMm >= 400, maxMm <= 4000, minMm < maxMm, maxMm - minMm <= 1500 else {
            throw DepzError.invalidArgument("motion window \(minMm)...\(maxMm) mm: within 400...4000, at most 1500 long")
        }
        self.init(resolution: resolution)
        refBinOffset = Int((Double(minMm) / 37.5348 - 4) * 2048.5)
        featureLength = Int((Double(maxMm - minMm) / 10 + 30.02784) / 15.01392 + 0.5)
    }

    /// What ST's driver starts from.
    init(resolution: Vl53l8Resolution) {
        (refBinOffset, featureLength) = (13633, 9)
        mapId = (0..<64).map { i in
            switch resolution {
            case .grid4x4: return i < 16 ? i : -1
            case .grid8x8: return i % 8 / 2 + i / 16 * 4
            }
        }
    }

    func packed() throws -> [UInt8] {
        guard mapId.count == 64, indicatorFormat1.count == 32, indicatorFormat2.count == 32 else {
            throw DepzError.invalidArgument("motion setup: mapId has 64 entries, the indicator formats 32 each")
        }
        var out = [UInt8]()
        out.putLE(try Wire.checkInt("refBinOffset", refBinOffset, 32), 4)
        for v in [detectionThreshold, extraNoiseSigma, nullDenClipValue] { out.putLE(try Wire.checkUint("motion setup", v, 32), 4) }
        let bytes = [
            memUpdateMode, memUpdateChoice, sumSpan, featureLength, nbOfAggregates, nbOfTemporalAccumulations,
            minNbForGlobalDetection, globalIndicatorFormat1, globalIndicatorFormat2, cnhConfig, cnhFlexShift, 0,
        ]
        for v in bytes { out.putLE(try Wire.checkUint("motion setup", v, 8), 1) }
        for v in mapId { out.putLE(try Wire.checkInt("mapId", v, 8), 1) }
        for v in indicatorFormat1 + indicatorFormat2 { out.putLE(try Wire.checkUint("indicatorFormat", v, 8), 1) }
        return out
    }
}
