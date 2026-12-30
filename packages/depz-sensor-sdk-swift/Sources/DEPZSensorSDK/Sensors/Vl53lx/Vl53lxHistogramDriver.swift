import Foundation

/// Has the sensor send its photon histogram and finds the targets here: all the 16-bit parts.
final class Vl53lxHistogramDriver: Vl53lxDriver {
    /// What a distance mode writes to 0x24...0x87. The timeouts and the period among them are set anew.
    private struct Preset {
        let registers: String
        /// Which bins the sensor samples, by turns; 7: the ambient light.
        let even, odd: [Int]
        let validPhaseHigh: Int
    }
    private static let presets: [Vl53lx.RangingMode: Preset] = [
        .short: Preset(
            registers: "140000000000000000000000110200020800771011101122771011100121020000002003000002f62100000100000000"
                + "8c000038ff01005100360065030043057710111011220000000000000001ffffffff000203050306010002c7ffbb0200"
                + "00010126",
            even: [7, 7, 0, 1, 1, 1], odd: [0, 1, 1, 1, 2, 2], validPhaseHigh: 0x28),
        .medium: Preset(
            registers: "140000000000000000000000110200020800071122101232071122100221030000002005000002f62100000100000000"
                + "8c000038ff01003600280043050032070711221012320000000000000001ffffffff000205070506010002c7ff9b0200"
                + "00010126",
            even: [7, 0, 1, 1, 2, 2], odd: [0, 1, 2, 1, 2, 3], validPhaseHigh: 0x48),
        .long: Preset(
            registers: "140000000000000000000000110200020800072143103254072143100243050000002009000002f62100000100000000"
                + "8c000038ff010020001a00280900210b0721431032540000000000000001ffffffff0002090b0906010002c7ff9b0200"
                + "00010126",
            even: [7, 0, 1, 2, 3, 4], odd: [0, 1, 2, 3, 4, 5], validPhaseHigh: 0x88),
    ]

    private enum Reg {
        static let osc = 0x06, innerOffset = 0x20, outerOffset = 0x22, config = 0x24, pad = 0x2D
        static let general = 0x44, vcselStart = 0x47, phasecalTimeout = 0x4B
        static let mmTimeoutA = 0x5A, mmTimeoutB = 0x5C, timeoutA = 0x5E, vcselPeriodA = 0x60, timeoutB = 0x61
        static let vcselPeriodB = 0x63, period = 0x6C, hold0 = 0x71, hold1 = 0x7C, hold = 0x82
        static let powerForce = 0x83, enable = 0x85, mode = 0x87, end = 0x88
    }
    /// Lets the pad of the sensor's bus run at 1 MHz.
    private static let fastPad = 0x12
    /// Of the laser pulse, in 1/16 of its clock.
    private static let vcselWidth = 40

    /// Registers 0x00...0x87, as they are to be: a start writes them all.
    private var image = [UInt8](repeating: 0, count: Reg.end)
    private var isL4 = false
    private var oscCalibration = 1
    private var rangeOffset = 0  // 1/4 mm

    private var current = Vl53lx.RangingMode.medium
    private var budgetMs = 33
    private var periodMs = 0
    private var rangeTimeoutUs = 0

    // Of the stream; the reader decodes.
    private var lastStreamCount: Int?
    private var odd = false
    /// The phases of the targets of the measurement before; nil at the first.
    private var previous: [Int]?

    override var features: Set<Vl53lx.Feature> { [.mode, .timing] }
    override var block: (addr: Int, count: Int) { (0x0088, 83) }
    /// It starts in medium.
    override var modes: [Vl53lx.RangingMode] { isL4 ? [.medium, .long] : [.short, .medium, .long] }
    override var budgetRange: ClosedRange<Int> { 2...(isL4 ? 200 : 550) }
    private var preset: Preset { Self.presets[current]! }
    /// The sensor's fast clock; a usual one for a sensor that was not calibrated.
    private var osc: Int { image.u16be(Reg.osc) < 0x1000 ? 0xBCCC : image.u16be(Reg.osc) }

    override func info() -> [String: Double] {
        ["range timeout us": Double(rangeTimeoutUs), "MM1/MM2 offset mm": Double(rangeOffset) / 4]
    }
    override func reachMm() -> Int? { vl53lxPhaseWindowMm(fastOsc: osc, validPhaseHigh: preset.validPhaseHigh) }

    // MARK: init

    override func sensorInit() throws {
        try bus.setAddrWidth(addrWidth)
        try bus.setI2cSpeed(400)
        try bus.resetSensor()
        try waitDieBoot()
        try readFactoryData()
        apply()
        try bus.write8(Reg.pad, Self.fastPad)
        try bus.setI2cSpeed(maxKhz)
    }

    /// The bits of the two factory blocks that have a meaning.
    private static let factoryMasks: [Int: [UInt8]] = [
        0x01: [0x7F, 0x0F, 0x7F, 0x03, 0x7F, 0xFF, 0xFF, 0xFF, 0xFF, 0x3F, 0xFF],
        0x0D: [
            0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x0F, 0xFF, 0x3F, 0x03, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x1F,
            0xFF, 0xFF, 0xFF, 0xFF, 0xFF,
        ],
    ]

    private func readFactoryData() throws {
        for (addr, masks) in Self.factoryMasks.sorted(by: { $0.key < $1.key }) {
            let raw = try bus.read(addr, masks.count)
            image.replaceSubrange(addr..<(addr + masks.count), with: zip(raw, masks).map { $0 & $1 })
        }
        let copy = try bus.read(0x010F, 49)
        // ST's driver reads these four; the light the offset was measured with is all that is used.
        _ = try readNvm(0x00B8, 4)
        _ = try readNvm(0x015C, 56)
        let offsets = try readNvm(0x0194, 8)
        _ = try readNvm(0x01AC, 16)
        oscCalibration = try bus.read16(0x00DE)
        guard oscCalibration != 0 else { throw DepzError.sensor("the sensor's oscillator calibration reads 0") }
        put(Reg.osc, osc, 2)
        isL4 = copy[1] == 0xAA && (copy[0] == 0xEB || copy[0] == 0xEC)

        var rates = (inner: offsets.u16be(4), outer: offsets.u16be(6))
        if rates == (0, 0) { rates = (0x0080, 0x0180) }
        let total = rates.inner + rates.outer
        let offset = image.i16be(Reg.innerOffset) * rates.inner + image.i16be(Reg.outerOffset) * rates.outer
        rangeOffset = Self.hasGoodSpads(copy) ? offset * 4 / total : 0
    }

    /// Good photodiodes both inside and outside the zone the inner offset is for.
    private static func hasGoodSpads(_ copy: [UInt8]) -> Bool {
        let good = copy[15..<47], centre = copy.u8(47), size = copy.u8(48)
        let row = centre > 127 ? 8 + (255 - centre) & 7 : centre & 7
        let column = centre > 127 ? (centre - 128) >> 3 : (127 - centre) >> 3
        func zone(_ centre: Int, _ size: Int) -> ClosedRange<Int> {
            let low = max(0, centre - (size + 1) / 2)
            return low...min(15, low + size)
        }
        let columns = zone(column, size & 0xF), rows = zone(row, size >> 4)
        var (inside, outside) = (false, false)
        for y in 0..<16 {
            for x in 0..<16 {
                let spad = y > 7 ? 128 + x << 3 + 15 - y : (15 - x) << 3 + y
                guard good[good.startIndex + spad >> 3] >> (spad & 7) & 1 == 1 else { continue }
                if columns.contains(x), rows.contains(y) { inside = true } else { outside = true }
            }
        }
        return inside && outside
    }

    /// Reads whole words of the factory memory the firmware does not show.
    private func readNvm(_ index: Int, _ count: Int) throws -> [UInt8] {
        try power(true)
        try bus.write8([(0x0781, 1), (0x0683, 5)])
        sleepMs(1)
        try bus.write8(0x0780, 1)
        try bus.write16(0x0784, 4)
        let words = Result {
            try (index / 4..<(index + count) / 4).flatMap { word -> [UInt8] in
                try bus.write8([(0x0794, word), (0x0783, 0), (0x0783, 1)])
                return try bus.read(0x0790, 4)
            }
        }
        try bus.write8([(0x0783, 1), (0x0781, 0)])
        try power(false)
        return try words.get()
    }

    /// The firmware rests while the power is forced on.
    private func power(_ on: Bool) throws {
        if on {
            try bus.write8([(Reg.enable, 0), (Reg.powerForce, 1)])
            sleepMs(1)
        } else {
            try bus.write8([(Reg.powerForce, 0), (Reg.enable, 1)])
        }
    }

    // MARK: mode and timing: only the image, a start writes it

    private func put(_ addr: Int, _ v: Int, _ bytes: Int) {
        var data = [UInt8]()
        data.putBE(v, bytes)
        image.replaceSubrange(addr..<(addr + bytes), with: data)
    }

    private func apply() {
        image.replaceSubrange(Reg.config..., with: [UInt8](hex: preset.registers)!)
        put(Reg.pad, Self.fastPad, 1)
        rangeTimeoutUs = (budgetMs * 1000 - 1700) / 6
        put(Reg.period, periodMs * oscCalibration, 4)

        func mclks(_ us: Int, _ period: Int) -> Int {
            let macro = ((2304 * ((1 << 30) / osc)) >> 6 * (image.u8(period) + 1) * 2) >> 6
            return (us << 12 + macro >> 1) / macro
        }
        put(Reg.phasecalTimeout, min(0xFF, mclks(9000, Reg.vcselPeriodA)), 1)
        for (mm, range, period) in [
            (Reg.mmTimeoutA, Reg.timeoutA, Reg.vcselPeriodA), (Reg.mmTimeoutB, Reg.timeoutB, Reg.vcselPeriodB),
        ] {
            put(mm, Vl53lxTimeout.encode(mclks(2000, period)), 2)
            put(range, Vl53lxTimeout.encode(mclks(rangeTimeoutUs, period)), 2)
        }
    }

    override func setMode(_ mode: Vl53lx.RangingMode) throws -> Int? {
        try check(mode)
        current = mode
        apply()
        return nil
    }
    override func mode() -> Vl53lx.RangingMode { current }

    override func check(_ budgetMs: Int, _ periodMs: Int, _ mode: Vl53lx.RangingMode?) throws {
        try super.check(budgetMs, periodMs, mode)
        guard budgetRange.contains(budgetMs) else {
            throw DepzError.invalidArgument("the budget must be \(budgetRange.lowerBound)...\(budgetRange.upperBound) ms, not \(budgetMs)")
        }
    }

    override func setRangeTiming(_ budgetMs: Int, _ periodMs: Int) throws {
        try check(budgetMs, periodMs, nil)
        (self.budgetMs, self.periodMs) = (budgetMs, periodMs)
        apply()
    }
    override func rangeTiming() -> Vl53lx.RangeTiming {
        .init(budgetMs: (rangeTimeoutUs * 6 + 1700) / 1000, periodMs: periodMs)
    }

    // MARK: ranging

    override func startRanging() throws {
        (lastStreamCount, odd, previous) = (nil, false, nil)
        // ST's patch of the sensor's firmware.
        try power(true)
        try bus.write(0x0476, [0x29, 0xC9, 0x0E, 0x40, 0x28, 0x00])
        try bus.write(0x0496, [0x03, 0x6D, 0x03, 0x6F, 0x07, 0x29])
        try bus.write(0x0472, [0x00, 0x07])
        try bus.write(0x0474, [0x00, 0x07])
        try bus.write8([(0x0470, 1), (Reg.enable, 1)])

        // The configuration, then that of the second measurement: the sensor takes them by turns.
        image[Reg.mode] = image[Reg.mode] & 0x0F | 0x20
        for (hold, from) in [(UInt8(2), 0x01), (0, Reg.general)] {
            (image[Reg.hold0], image[Reg.hold1], image[Reg.hold]) = (hold | 1, hold | 1, hold)
            try bus.write(from, Array(image[from...]))
        }
    }

    override func stopRanging() throws {
        image[Reg.mode] = image[Reg.mode] & 0x0F | 0x80
        try bus.write(Reg.powerForce, Array(image[Reg.powerForce...]))
        image[Reg.mode] &= 0x0F
        try bus.write8([(Reg.enable, 0), (Reg.powerForce, 0), (0x0470, 0), (Reg.enable, 1)])
    }

    override func dataReady() throws -> Bool { try dieDataReady() }

    // MARK: results

    /// The sensor's two timings and bin sequences take turns: `odd` is the second.
    private func histogram(_ raw: [UInt8]) -> Vl53lx.Histogram {
        var bins = (0..<24).map { raw.u8(6 + 3 * $0) << 16 | raw.u16be(7 + 3 * $0) }
        // The low byte of the last one comes in two parts.
        bins[23] = bins[23] & ~0xFF | (raw.u8(81) << 2 + raw.u8(82)) & 0xFF
        let vcselPeriod = image.u8(odd ? Reg.vcselPeriodB : Reg.vcselPeriodA)
        let period = 2048 * (vcselPeriod + 1) * 2
        let phase = period + raw.u16be(78) + 2048 * (raw.u8(80) - image.u8(Reg.vcselStart))
        return .init(
            bins: bins, sequence: odd ? preset.odd : preset.even, vcselPeriod: vcselPeriod,
            zeroDistancePhase: (phase % period + period) % period, interruptStatus: raw.u8(0), rangeStatus: raw.u8(1),
            reportStatus: raw.u8(2), streamCount: raw.u8(3), effectiveSpads: raw.u16be(4), referencePhase: raw.u16be(78),
            vcselStart: raw.u8(80))
    }

    override func decode(_ raw: [UInt8]) throws -> Vl53lxMeasurement {
        try Wire.need("the histogram", raw, block.count)
        if let last = lastStreamCount, last != raw.u8(3) { odd.toggle() }
        lastStreamCount = raw.u8(3)
        let histogram = histogram(raw)

        let timing = Vl53lxPulses.Timing(
            pllPeriod: (1 << 30) / osc,
            periods: Vl53lxTimeout.decode(image.u16be(odd ? Reg.timeoutB : Reg.timeoutA)) + 1,
            vcselWidth: Self.vcselWidth, validPhaseHigh: preset.validPhaseHigh, rangeOffset: rangeOffset)
        let found = Vl53lxPulses(histogram)
        var targets = found.targets(histogram, timing)
        if let previous {
            // A target that was not there a measurement ago may be an echo of an earlier pulse.
            for i in targets.indices where targets[i].status == .noWrapCheck {
                let known = previous.contains { abs($0 - targets[i].phase) < 8 << 8 }
                targets[i].status = known ? .valid : previous.isEmpty ? .nothingBefore : .wrapped
            }
        }
        previous = targets.map(\.phase)

        let seen = targets.map(\.target)
        var extra = ["stream_count": histogram.streamCount, "ambient_per_bin": found.ambient]
        if let first = targets.first {
            extra["min_range_mm"] = first.minMm
            extra["max_range_mm"] = first.maxMm
            extra["peak_bin"] = first.peakBin
        }
        let first = seen.first
        return Vl53lxMeasurement(
            distanceMm: first?.distanceMm ?? 8191, status: first?.status ?? 255, statusText: first?.statusText ?? "no target",
            signalKcps: first?.signalKcps ?? 0, ambientKcps: first?.ambientKcps ?? 0, sigmaMm: first?.sigmaMm ?? 0,
            spads: histogram.effectiveSpads >> 8, targets: seen, extra: extra, bins: histogram)
    }
}
