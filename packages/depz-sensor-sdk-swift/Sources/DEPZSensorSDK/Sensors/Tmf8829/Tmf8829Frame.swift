/// The header and footer of one frame of the sensor's.
public struct Tmf8829Frame: Sendable, Equatable {
    enum Kind: Int { case results = 0x10, histograms = 0x20, reference = 0x30 }

    /// How the zones lie on the sensor.
    enum FocalPlane: Int {
        case grid8x8A = 0, grid8x8B, grid16x16, grid32x32, grid32x32s, grid48x32

        var rows: Int { [8, 8, 16, 32, 32, 32][rawValue] }
        var cols: Int { [8, 8, 16, 32, 32, 48][rawValue] }
        /// It comes in two frames, the even rows first.
        var isHalved: Bool { rows == 32 }
        /// A frame is this many equal measurements, one after the other.
        var subIntegrations: Int { [2, 2, 2, 4, 4, 6][rawValue] }
    }

    static let headSize = 21, footerSize = 12
    static let secondHalfBit = 0x40

    public let fifoStatus: Int
    /// The sensor's clock, about 125 kHz, when the board read the header.
    public let systick: Int
    public let id, layout, payload, fNumber: Int
    /// Of three places on the chip, °C.
    public let temperature: [Int]
    public let bdv: Int
    public let refPos: [Int]
    /// The start of the first and of the last part of the measurement, the sensor's clock.
    public let t0Integration, t1Integration: Int
    public let frameStatus, reserved, eof, size: Int

    var kind: Kind? { Kind(rawValue: id & 0xF0) }
    public var fpMode: Int { id & 15 }
    var isSecondHalf: Bool { layout & Self.secondHalfBit != 0 }
    /// Else in quarters of a millimetre.
    public var distanceInMm: Bool { reserved & 1 != 0 }

    init(_ p: [UInt8]) throws {
        try Wire.need("frame", p, Self.headSize + Self.footerSize)
        let f = p.count - Self.footerSize
        (fifoStatus, systick, size) = (p.u8(0), p.u32le(1), p.count)
        (id, layout, payload, fNumber) = (p.u8(5), p.u8(6), p.u16le(7), p.u32le(9))
        (temperature, bdv, refPos) = ([p.i8(13), p.i8(14), p.i8(15)], p.u8(16), [p.u16le(17), p.u16le(19)])
        (t0Integration, t1Integration) = (p.u32le(f), p.u32le(f + 4))
        (frameStatus, reserved, eof) = (p.u8(f + 8), p.u8(f + 9), p.u16le(f + 10))
    }

    /// What is wrong with it.
    public var problems: [String] {
        var out: [String] = []
        if eof != 0xE0F7 { out.append("EOF 0x\(hexDigits(eof, 4))") }
        if frameStatus & 1 == 0 { out.append("status \(hex8(frameStatus)) not valid") }
        if frameStatus & 0xC0 != 0 { out.append("aborted") }
        if frameStatus & 0x08 != 0 { out.append("HV_CP_OVERLOAD") }
        if frameStatus & 0x10 != 0 { out.append("VCDRV_OVERLOAD") }
        if frameStatus & 0x20 != 0 { out.append("VCDRV_BURST_EXCEEDED") }
        if fifoStatus & 0x10 != 0 { out.append("txfifo_underrun") }
        if fifoStatus & 0x20 != 0 { out.append("rxfifo_overrun") }
        return out
    }
}

/// The zones as the sensor sent them. `distance`, `snr` and `signal` go peak by peak, each row by row:
/// use `index(row:col:peak:)`; `noise` and `xtalk` have one peak. Nil: not enabled.
public struct Tmf8829Zones: Sendable, Equatable {
    public let peaks, rows, cols: Int
    /// In the unit `Tmf8829Frame.distanceInMm` tells, by the sensor's clock, which runs 1.5 % slow:
    /// `Tmf8829Measurement.distanceMm` is right.
    public private(set) var distance: [Int]?
    public private(set) var snr: [Int]?
    public private(set) var signal: [Int]?
    public private(set) var noise: [Int]?
    public private(set) var xtalk: [Int]?

    public func index(row: Int, col: Int, peak: Int = 0) -> Int { (peak * rows + row) * cols + col }

    /// The zones of the results frame `p` with the header `f`.
    init(_ p: [UInt8], _ f: Tmf8829Frame) throws {
        guard f.kind == .results, let plane = Tmf8829Frame.FocalPlane(rawValue: f.fpMode) else {
            throw DepzError.invalidArgument("frame id \(hex8(f.id)) is not a results frame")
        }
        (peaks, rows, cols) = (f.layout & 7, plane.isHalved ? plane.rows / 2 : plane.rows, plane.cols)
        let hasSignal = f.layout & 0x08 != 0, hasNoise = f.layout & 0x10 != 0, hasXtalk = f.layout & 0x20 != 0
        let n = rows * cols
        let zoneSize = (hasNoise ? 2 : 0) + (hasXtalk ? 2 : 0) + peaks * (hasSignal ? 5 : 3)
        guard p.count == Tmf8829Frame.headSize + n * zoneSize + Tmf8829Frame.footerSize else {
            throw DepzError.invalidArgument("results frame of \(p.count) bytes, layout \(hex8(f.layout)), for \(n) zones of \(zoneSize)")
        }
        func field(_ there: Bool, _ at: Int, each: Int = 1, _ read: (Int) -> Int) -> [Int]? {
            guard there else { return nil }
            var out = [Int]()
            out.reserveCapacity(each * n)
            for peak in 0..<each {
                for zone in 0..<n { out.append(read(Tmf8829Frame.headSize + zone * zoneSize + at + peak * (hasSignal ? 5 : 3))) }
            }
            return out
        }
        noise = field(hasNoise, 0, p.u16le)
        xtalk = field(hasXtalk, hasNoise ? 2 : 0, p.u16le)
        let first = (hasNoise ? 2 : 0) + (hasXtalk ? 2 : 0)
        distance = field(peaks > 0, first, each: peaks, p.u16le)
        snr = field(peaks > 0, first + 2, each: peaks, p.u8)
        signal = field(peaks > 0 && hasSignal, first + 3, each: peaks, p.u16le)
    }

    /// Two halves of the same layout: `even` has the rows 0, 2, …
    init(even: Self, odd: Self) {
        let cols = even.cols
        (peaks, rows, self.cols) = (even.peaks, even.rows * 2, cols)
        func merge(_ a: [Int]?, _ b: [Int]?) -> [Int]? {
            guard let a, let b, a.count == b.count else { return nil }
            var out = [Int]()
            out.reserveCapacity(a.count * 2)
            for row in stride(from: 0, to: a.count, by: cols) { out += a[row..<row + cols] + b[row..<row + cols] }
            return out
        }
        (distance, snr, signal) = (merge(even.distance, odd.distance), merge(even.snr, odd.snr), merge(even.signal, odd.signal))
        (noise, xtalk) = (merge(even.noise, odd.noise), merge(even.xtalk, odd.xtalk))
    }
}

/// A frame of raw histograms, in the layout ams describes.
public struct Tmf8829Histogram: Sendable, Equatable {
    public let frame: Tmf8829Frame
    /// All of it.
    public let raw: [UInt8]
    public var data: [UInt8] { Array(raw[Tmf8829Frame.headSize..<raw.count - Tmf8829Frame.footerSize]) }
}
