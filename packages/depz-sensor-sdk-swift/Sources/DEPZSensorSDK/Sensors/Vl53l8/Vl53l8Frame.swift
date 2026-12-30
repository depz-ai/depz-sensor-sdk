/// One frame of a VL53L5 / L7 / L8 multizone sensor. The arrays have one value per zone, row by row:
/// always `resolution.zones` of them.
public struct Vl53l8Frame: Sendable, Equatable {
    /// The board's clock.
    public let timestampUs: UInt64
    public let resolution: Vl53l8Resolution
    /// Temperature of the sensor's die, °C.
    public let siliconTempDegc: Int
    /// Meaningful where `targetStatus` is 5 or 9: see `distanceMm(zone:)`.
    public let distanceMm: [Int]
    /// 5: valid. 9: valid, with a large pulse. 255: no target. Others: no usable distance.
    public let targetStatus: [Int]
    public let nbTargetDetected: [Int]
    /// kcps/SPAD
    public let signalPerSpad: [Double]
    /// kcps/SPAD
    public let ambientPerSpad: [Double]
    public let nbSpadsEnabled: [Int]
    /// The noise of the distance, mm.
    public let rangeSigmaMm: [Double]
    /// Estimated reflectance of the target, %.
    public let reflectance: [Double]
    /// The raw histograms, when CNH is configured: `Vl53l8CnhSetup.decode(_:)`.
    public let cnhRaw: [UInt8]?
    /// The motion indicator, when it is configured.
    public let motion: Vl53l8Motion?
    /// When it was taken; nil: not known.
    public internal(set) var hostTime: HostTime?

    public func isValid(zone: Int) -> Bool { targetStatus[zone] == 5 || targetStatus[zone] == 9 }
    /// Nil when the zone has no valid distance.
    public func distanceMm(zone: Int) -> Int? { isValid(zone: zone) ? distanceMm[zone] : nil }
    public func distanceMm(row: Int, column: Int) -> Int? { distanceMm(zone: row * resolution.side + column) }
}

public enum Vl53l8Resolution: Int, Sendable, CaseIterable {
    /// Up to 60 Hz.
    case grid4x4 = 16
    /// Up to 15 Hz.
    case grid8x8 = 64

    public var zones: Int { rawValue }
    public var side: Int { self == .grid4x4 ? 4 : 8 }
    public var maxFrequencyHz: Int { self == .grid4x4 ? 60 : 15 }
}

/// What the motion indicator says of one frame.
public struct Vl53l8Motion: Sendable, Equatable {
    public let globalIndicator1: Int
    public let globalIndicator2: Int
    public let status: Int
    public let nbOfDetectedAggregates: Int
    public let nbOfAggregates: Int
    /// By aggregate: 32 values, the first `nbOfAggregates` in use.
    public let motion: [Int]
}

/// How to read the frames of a ranging session.
struct Vl53l8FrameFormat: Sendable {
    let resolution: Vl53l8Resolution
    /// Where the frame's id is repeated, bytes from the end.
    let footerOffset: Int
    let motion: Bool
}

extension Vl53l8Frame {
    enum Block {
        static let metadata = 0x54B4, commonData = 0x54C0, ambient = 0x54D0, spads = 0x55D0, targets = 0xDB84
        static let signal = 0xDBC4, sigma = 0xDEC4, distance = 0xDF44, reflectance = 0xE044, status = 0xE084
        static let motion = 0xD858, cnh = 0xC048
    }

    private static let corrupted = DepzError.sensor("corrupted frame")

    init(_ raw: [UInt8], timestampUs: UInt64, format: Vl53l8FrameFormat) throws {
        let end = raw.count, footer = end - format.footerOffset
        guard footer >= 16 else { throw Self.corrupted }
        let buf = raw.wordsSwapped()
        guard buf.u16le(8) == buf.u16le(footer) else { throw Self.corrupted }

        // A block may be missing, or carry 64 values in 4x4: whatever comes, the frame has one a zone.
        let zones = format.resolution.zones
        let zeros = [Int](repeating: 0, count: zones), zerosF = [Double](repeating: 0, count: zones)
        var distance = zeros, status = zeros, targets = zeros, spads = zeros
        var signal = zerosF, ambient = zerosF, sigma = zerosF, reflectance = zerosF
        var temperature = 0
        var cnh: [UInt8]?, motion: Vl53l8Motion?

        var i = 16
        while i + 4 <= end {
            let header = buf.u32le(i), type = header & 0xF, count = header >> 4 & 0xFFF
            let size = type > 1 && type < 13 ? type * count : count
            i += 4
            guard i + size <= end else { break }  // the footer
            let n1 = min(zones, size), n2 = min(zones, size / 2), n4 = min(zones, size / 4)
            switch header >> 16 {
            case Block.metadata: if size >= 9 { temperature = buf.i8(i + 8) }
            case Block.distance: for z in 0..<n2 { distance[z] = max(0, buf.i16le(i + 2 * z) >> 2) }
            case Block.status: for z in 0..<n1 { status[z] = buf.u8(i + z) }
            case Block.targets: for z in 0..<n1 { targets[z] = buf.u8(i + z) }
            case Block.spads: for z in 0..<n4 { spads[z] = buf.u32le(i + 4 * z) }
            case Block.signal: for z in 0..<n4 { signal[z] = Double(buf.u32le(i + 4 * z)) / 2048 }
            case Block.ambient: for z in 0..<n4 { ambient[z] = Double(buf.u32le(i + 4 * z)) / 2048 }
            case Block.sigma: for z in 0..<n2 { sigma[z] = Double(buf.u16le(i + 2 * z)) / 128 }
            case Block.reflectance: for z in 0..<n1 { reflectance[z] = Double(buf.u8(i + z)) / 2 }
            case Block.cnh: cnh = Array(buf[i..<i + size])
            case Block.motion where format.motion && motion == nil:
                guard size >= 140 else { throw Self.corrupted }
                motion = Vl53l8Motion(
                    globalIndicator1: buf.u32le(i), globalIndicator2: buf.u32le(i + 4), status: buf.u8(i + 8),
                    nbOfDetectedAggregates: buf.u8(i + 9), nbOfAggregates: buf.u8(i + 10),
                    motion: (0..<32).map { buf.u32le(i + 12 + 4 * $0) })
            default: break
            }
            i += size
        }
        for z in 0..<zones where targets[z] == 0 { status[z] = 255 }

        self.init(
            timestampUs: timestampUs, resolution: format.resolution, siliconTempDegc: temperature, distanceMm: distance,
            targetStatus: status, nbTargetDetected: targets, signalPerSpad: signal, ambientPerSpad: ambient,
            nbSpadsEnabled: spads, rangeSigmaMm: sigma, reflectance: reflectance, cnhRaw: cnh, motion: motion, hostTime: nil)
    }
}

extension Array where Element == UInt8 {
    /// The bytes of every whole 32-bit word reversed: the sensor sends its words high byte first.
    func wordsSwapped() -> [UInt8] {
        var out = self
        out.withUnsafeMutableBufferPointer { b in
            for i in stride(from: 0, to: b.count & ~3, by: 4) {
                b.swapAt(i, i + 3)
                b.swapAt(i + 1, i + 2)
            }
        }
        return out
    }

    /// Overwrites `bytes` bytes at `at`, little-endian.
    mutating func setLE(_ v: Int, at: Int, bytes: Int) {
        for i in 0..<bytes { self[at + i] = UInt8(truncatingIfNeeded: v >> (8 * i)) }
    }
    mutating func set(_ data: [UInt8], at: Int) { replaceSubrange(at..<at + data.count, with: data) }
}
