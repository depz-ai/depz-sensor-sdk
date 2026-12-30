import Foundation

/// Finds the pulses in a histogram: ST's algorithm, in its fixed point. A phase counts 2048 to a bin.
struct Vl53lxPulses {
    struct Timing {
        /// 2^30 / the frequency of the sensor's fast clock.
        let pllPeriod: Int
        /// Macro periods the histogram was collected for.
        let periods: Int
        let vcselWidth: Int
        /// In bins.
        let validPhaseHigh: Int
        /// 1/4 mm.
        let rangeOffset: Int
    }

    enum Status: Int {
        case valid = 0, sigma = 1, phase = 4, noWrapCheck = 6, wrapped = 7, nothingBefore = 12

        var text: String {
            switch self {
            case .valid: return "valid"
            case .sigma: return "sigma above threshold"
            case .phase: return "phase out of valid limit"
            case .noWrapCheck: return "no wrap-around check done"
            case .wrapped: return "wrapped target"
            case .nothingBefore: return "no target in the frame before"
            }
        }
    }

    struct Target {
        var status: Status
        let phase: Int
        let peakBin: Int
        let distanceMm, minMm, maxMm: Int
        let sigmaMm, signalKcps, ambientKcps: Int

        var target: Vl53lx.Target {
            .init(
                distanceMm: distanceMm, status: status.rawValue, statusText: status.text, signalKcps: signalKcps,
                ambientKcps: ambientKcps, sigmaMm: sigmaMm, minMm: minMm, maxMm: maxMm)
        }
    }

    /// A run of bins over the threshold and one more on either side. Bins count on past the period's end.
    private struct Pulse {
        let start: Int
        var end = 0
        var total = 0, signal = 0
        var peakBin: Int?
        var phase = 0, phaseStart = 0, phaseEnd = 0
        /// mm, 9.7
        var sigma = 0

        var range: ClosedRange<Int> { start...max(start, end) }
        var ambient: Int { total - signal }
    }

    private static let maxPulses = 8, maxTargets = 4
    private static let speedOfLight = 299_704 >> 3
    private static let maxPhase = 0xFFFF

    /// One laser period, a bin a value, each the mean of the times it was sampled.
    private let bins: [Int]
    /// How many times, by bin.
    private let samples: [Int]
    /// What the ambient light gives a bin.
    let ambient: Int

    init(_ histogram: Vl53lx.Histogram) {
        var groups: [(code: Int, sum: [Int], count: Int)] = []
        for (i, code) in histogram.sequence.enumerated() {
            let four = Array(histogram.bins[(4 * i)..<(4 * i + 4)])
            if let g = groups.firstIndex(where: { $0.code == code }) {
                groups[g].sum = zip(groups[g].sum, four).map(+)
                groups[g].count += 1
            } else {
                groups.append((code, four, 1))
            }
        }
        func mean(_ sum: Int, _ n: Int) -> Int { (sum + n / 2) / n }
        let means = groups.map { g in g.sum.map { mean($0, g.count) } }
        let light = groups.firstIndex { $0.code == 7 }
        bins = means.indices.filter { $0 != light }.flatMap { means[$0] }
        samples = groups.indices.filter { $0 != light }.flatMap { [Int](repeating: groups[$0].count, count: 4) }
        if let light {
            ambient = mean(means[light].reduce(0, +), 4)
        } else {
            let low = bins.min() ?? 0
            let dark = bins.filter { $0 < low + (Self.isqrt(low) * 80 + 7) >> 4 }
            ambient = dark.isEmpty ? 0 : mean(dark.reduce(0, +), dark.count)
        }
    }

    private static func isqrt(_ v: Int) -> Int {
        let n = v & 0xFFFF_FFFF
        var r = Int(Double(n).squareRoot())
        while r * r > n { r -= 1 }
        while (r + 1) * (r + 1) <= n { r += 1 }
        return r
    }

    // MARK: pulses

    /// The strongest first.
    func targets(_ histogram: Vl53lx.Histogram, _ timing: Timing) -> [Target] {
        let zero = histogram.zeroDistancePhase
        let lowest = max(0, zero - 8 << 8), highest = (timing.validPhaseHigh << 8 + zero) & 0xFFFF

        func distance(_ phase: Int) -> Int {
            let mm = ((phase & 0xFFFF - zero) * timing.pllPeriod / (1 << 9)) * Self.speedOfLight / (1 << 22)
            let tenths = ((mm + timing.rangeOffset) * 1987 + 0x400) / 0x800 * 10 / 4  // 1987: the gain
            return abs(tenths % 10) < 5 ? tenths / 10 : tenths / 10 + 1
        }
        func durationUs(_ width: Int) -> Int {
            min(((2048 * timing.pllPeriod) >> 12 * ((timing.periods * width) >> 4)) >> 12, 0xFFFF_FFFF)
        }

        return pulses(timing).filter { $0.signal > 100 }.sorted { ($0.signal, $1.start) > ($1.signal, $0.start) }
            .prefix(Self.maxTargets).map { pulse in
                let phase = pulse.phase & 0xFFFF
                var status = pulse.sigma > 180 << 5 ? Status.sigma : .noWrapCheck
                if phase < lowest || phase > highest { status = .phase }
                return Target(
                    status: status, phase: phase, peakBin: pulse.peakBin ?? 1, distanceMm: distance(phase),
                    minMm: distance(pulse.phaseStart), maxMm: distance(pulse.phaseEnd), sigmaMm: pulse.sigma >> 7,
                    signalKcps: Self.kcps(pulse.signal, durationUs(timing.vcselWidth)),
                    ambientKcps: Self.kcps(pulse.ambient, durationUs(pulse.range.count << 4)))
            }
    }

    private func pulses(_ timing: Timing) -> [Pulse] {
        let n = bins.count
        let light = (ambient * 4157 + 2048) / 4096
        let over = bins.indices.map { i -> Bool in
            let sigma = (Self.isqrt(samples[i] * light) + samples[i] / 2) / samples[i]
            return bins[i] > max((sigma * 100 + 8) / 16 + light, 16)
        }
        let first = over.indices.first { !over[$0] && over[($0 + 1) % n] } ?? 0
        var pulses: [Pulse] = []
        var inside = false
        for bin in first..<(first + n) {
            let here = over[bin % n], next = over[(bin + 1) % n]
            if !here, next {
                if pulses.count == Self.maxPulses { pulses.removeLast() }
                pulses.append(Pulse(start: bin))
                inside = true
            } else if here, !next, inside {
                pulses[pulses.count - 1].end = bin + 1
                inside = false
            }
        }
        for i in pulses.indices { measure(&pulses[i], first, timing.pllPeriod) }
        return pulses
    }

    private func measure(_ pulse: inout Pulse, _ first: Int, _ pllPeriod: Int) {
        let n = bins.count
        pulse.total = pulse.range.reduce(0) { $0 + bins[$1 % n] }
        pulse.signal = pulse.total - pulse.range.count * ambient

        // The pulse alone, on the ambient light and on nothing.
        var onLight = bins, onZero = bins
        for bin in first..<(first + n) where !pulse.range.contains(bin) {
            (onLight[bin % n], onZero[bin % n]) = (ambient, 0)
        }
        let reach = min(pulse.range.count, (n - 1) >> 1)
        func around(_ data: [Int], _ bin: Int) -> (before: Int, at: Int, after: Int) {
            let i = bin % n
            var (before, after) = (0, 0)
            for d in stride(from: 1, through: reach, by: 1) {
                before += data[(i - d + n) % n]
                after += data[(i + d) % n]
            }
            return (before, data[i], after)
        }
        func slopes(_ bin: Int) -> (left: Int, right: Int) {
            let s = around(onLight, bin)
            return (s.before + s.at - s.after - ambient, s.at + s.after - s.before - ambient)
        }
        for bin in pulse.start..<max(pulse.start, pulse.end) {
            let here = slopes(bin), next = slopes(bin + 1)
            guard here != (0, 0), here.right >= 0, here.left >= 0 || (next.left >= 0 && next.right < 0) else { continue }
            pulse.peakBin = bin
            let s = around(onLight, bin)
            guard s.at != ambient else { continue }
            let half = 4096 * (s.at - ambient)
            let offset = (4096 * 4096 * (s.after - s.before) + half) / (half * 2)
            pulse.phase = min(max((offset + 2048 + 4096 * bin + 1) / 2, 0), Self.maxPhase) % (n * 2048)
        }

        let i = pulse.peakBin ?? 0xFF
        let s = around(onLight, i), z = around(onZero, i)
        pulse.sigma = sigma(s.before - s.after, s.at, z.before + z.after, pllPeriod)

        let peak = pulse.peakBin ?? 1
        let low = peak % n + pulse.start - peak, high = low + pulse.end - pulse.start
        let width = min(high - low, 3)
        let edges = [weightedPhase(low, low + width), weightedPhase(high - width, high)]
        pulse.phaseStart = min(edges.min()!, pulse.phase)
        pulse.phaseEnd = max(edges.max()!, pulse.phase)
    }

    /// The centre of the light over the ambient of these bins.
    private func weightedPhase(_ low: Int, _ high: Int) -> Int {
        var (events, weighted) = (0, 0)
        for bin in stride(from: low, through: high, by: 1) {
            let value = max(0, bins[(bin % bins.count + bins.count) % bins.count] - ambient)
            events += value
            weighted += value * (1024 + 2048 * bin)
        }
        return events == 0 ? Self.maxPhase : max((weighted + events / 2) / events, 0)
    }

    /// The error of the distance, mm in 9.7; 0xFFFF: not known.
    private func sigma(_ skew: Int, _ peak: Int, _ around: Int, _ pllPeriod: Int) -> Int {
        let pllMm = (Self.speedOfLight * (pllPeriod >> 2) + 1 << 15) >> 16
        let height = abs(ambient - peak), side = abs(skew)
        guard height != 0 else { return 0xFFFF }
        let most = 0xFF_FFFF_FFFF_FFFF
        let ratio = (side >= 1 << 24 ? most : min((side * side) << 8, most)) / height / height
        var v = min(ratio, 0x7F_FFFF_FFFF) * min(peak + ambient, 0xFF_FFFF) + min(around, 0xFF_FFFF) << 8
        for divisor in [1, 4] {
            // Big values divide first: 64 bits.
            if v > 0xFFFF_FFFF {
                let (product, overflow) = (v / height / divisor).multipliedReportingOverflow(by: pllMm)
                v = overflow ? .max : product
            } else {
                v = v * pllMm / height / divisor
            }
        }
        return Self.isqrt(min(min(v >> 2, 0xFFFF_FFFF) + 128 * 128, 0xFFFF_FFFF))
    }

    /// Photons in a time as a rate; the sensor's 9.7 Mcps on the way.
    private static func kcps(_ events: Int, _ us: Int) -> Int {
        let big = events > 1 << 24
        var rate = min(max(events, 0), 1 << 29 - 1)
        if us > 0 { rate = (rate << (big ? 3 : 7) + us / 2) / us }
        return min(big ? rate << 4 : rate, 0xFFFF) * 1000 / 128
    }
}
