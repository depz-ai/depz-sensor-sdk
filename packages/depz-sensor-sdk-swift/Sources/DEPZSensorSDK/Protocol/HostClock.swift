/// When a sample was taken, on the clock `DepzDevice.hostNowUs()` reads: within ± `uncertaintyUs` of `us`.
public struct HostTime: Sendable, Equatable {
    public let us: Int
    public let uncertaintyUs: Int

    public init(us: Int, uncertaintyUs: Int) { (self.us, self.uncertaintyUs) = (us, uncertaintyUs) }
}

/// A board's clock on the host's: integers in, integers out. A board has no crystal, so its clock runs
/// up to some hundred ppm off; this takes the time syncs and gives each sample its host time.
struct HostClock {
    static let syncPeriod = 2.0  // s, from one automatic sync to the next
    static let syncSamplesFirst = 5
    static let syncSamples = 3
    static let rateSyncs = 7  // the rate is taken over this many
    static let rateHoldUs = 60_000_000  // and applied this far from the last, at most
    static let longestRttUs = 1_000_000
    static let driftPpm = 500
    static let strangeUs = 5_000_000  // a sample this far off has no time
    private static let usLimit = 1 << 53
    private static let deviceLimit: UInt64 = 1 << 62

    private struct Sync { let offsetUs, rttUs, hostUs: Int }

    private var syncs: [Sync] = []
    private var lastUs: [Int: Int] = [:]  // per stream: the last time given
    private var startedUs = 0

    static func isTime(_ us: Int) -> Bool { us > -usLimit && us < usLimit }

    private static func check(_ name: String, _ us: Int) throws {
        guard isTime(us) else { throw DepzError.invalidArgument("\(name): \(us) is not a time in µs") }
    }

    /// At `hostUs` the board's clock was `offsetUs` ahead, measured over a round trip of `rttUs`.
    mutating func synced(offsetUs: Int, rttUs: Int, hostUs: Int) throws {
        try Self.check("offsetUs", offsetUs)
        try Self.check("rttUs", rttUs)
        try Self.check("hostUs", hostUs)
        let rtt = max(rttUs, 0)
        if rtt > Self.longestRttUs { return }
        if let last = syncs.last {
            let elapsed = hostUs - last.hostUs
            let moved = abs(offsetUs - last.offsetUs)
            if elapsed <= 0 || moved > elapsed / 100 + (rtt + last.rttUs) / 2 {
                syncs.removeAll()  // no clock drifts that far: this is another one
            } else if (rtt + 1) / 2 > Self.uncertainty(last, elapsed) {
                return  // knows less than the clock does already
            }
        }
        if syncs.isEmpty { startedUs = hostUs }
        syncs.append(Sync(offsetUs: offsetUs, rttUs: rtt, hostUs: hostUs))
        while syncs.count > Self.rateSyncs || hostUs - syncs[0].hostUs > Self.rateHoldUs { syncs.removeFirst() }
    }

    /// The board's clock starts again.
    mutating func restart() { syncs.removeAll() }

    /// Nil before the first sync, and for a value no board's clock reaches.
    func toHostUs(_ deviceUs: UInt64) -> Int? {
        guard let first = syncs.first, let last = syncs.last, deviceUs < Self.deviceLimit else { return nil }
        var at = Int(deviceUs) - last.offsetUs
        if last.hostUs > first.hostUs {
            let since = max(-Self.rateHoldUs, min(at - last.hostUs, Self.rateHoldUs))
            at -= (last.offsetUs - first.offsetUs) * since / (last.hostUs - first.hostUs)
        }
        return at
    }

    /// The time of a sample that is here at `nowUs`: never after it, never before the one given before
    /// on the same `stream`.
    mutating func hostTime(_ deviceUs: UInt64, nowUs: Int, stream: Int = 0) throws -> HostTime? {
        try Wire.checkUint("stream", stream, 8)
        try Self.check("nowUs", nowUs)
        guard let at = toHostUs(deviceUs), let last = syncs.last, at >= startedUs - Self.strangeUs,
            at <= nowUs + Self.strangeUs
        else { return nil }
        let before = lastUs[stream] ?? at
        let us = min(max(at, before), nowUs)
        lastUs[stream] = max(us, before)
        return HostTime(us: us, uncertaintyUs: Self.uncertainty(last, abs(at - last.hostUs)) + abs(us - at))
    }

    private static func uncertainty(_ last: Sync, _ distanceUs: Int) -> Int {
        let per = 1_000_000 / driftPpm
        return (last.rttUs + 1) / 2 + (distanceUs + per - 1) / per
    }
}
