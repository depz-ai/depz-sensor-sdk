namespace Depz.Sensor.Protocol;

/// <summary>When a sample was taken, µs on the host clock <c>DepzDevice.HostNowUs()</c> reads: within
/// ± <paramref name="UncertaintyUs"/> of <paramref name="Us"/>.</summary>
/// <param name="Us">The time, µs.</param>
/// <param name="UncertaintyUs">How far off it may be, µs.</param>
public readonly record struct HostTime(long Us, long UncertaintyUs);

/// <summary>
/// The time syncs of one board as a clock (contract 02 §5.1): the offset of the last one, carried on at the
/// rate the last few offsets moved at. A board has no crystal: its clock runs up to some hundred ppm off the
/// host's, and not evenly. Pure, no device; a device opened with <c>TimeSyncMode.Auto</c> keeps one by
/// itself. Not thread-safe.
/// </summary>
public sealed class HostClock
{
    /// <summary>From one automatic time sync to the next.</summary>
    internal static readonly TimeSpan SyncPeriod = TimeSpan.FromSeconds(2);

    /// <summary>The round trips of the first automatic time sync, and of each later one.</summary>
    internal const int SyncSamplesFirst = 5, SyncSamples = 3;

    /// <summary>A sync that took longer says nothing.</summary>
    internal static readonly TimeSpan LongestRtt = TimeSpan.FromSeconds(1);

    private const int RateSyncs = 7;            // the rate is taken over this many syncs,
    private const long RateHoldUs = 60_000_000; // and applied this far from the last sync, at most
    private const long LongestRttUs = 1_000_000;
    private const long DriftPpm = 500;          // the uncertainty grows so fast with the distance from the last sync
    private const long StrangeUs = 5_000_000;   // a sample this far before the first sync, or after its arrival, has no time
    private const long UsMax = 1L << 53;
    private const ulong DeviceMax = 1UL << 62;  // past any uptime: no such time (and no overflow below it)

    private readonly record struct Sync(long OffsetUs, long RttUs, long HostUs)
    {
        // Half the round trip bounds a sync's own error; the drift adds to it.
        public long Uncertainty(long distanceUs)
        {
            const long per = 1_000_000 / DriftPpm;
            return (RttUs + 1) / 2 + (distanceUs + per - 1) / per;
        }
    }

    private readonly List<Sync> _syncs = new(RateSyncs + 1);
    private readonly Dictionary<int, long> _lastUs = new(); // per stream: the last time given
    private long _startedUs; // host time of the first sync of this clock

    private static void CheckUs(string name, long v)
    {
        if (v <= -UsMax || v >= UsMax)
            throw new ArgumentOutOfRangeException(name, v, "a host clock value must be within ±2^53 µs");
    }

    /// <summary>Take a time sync: at <paramref name="hostUs"/> the board's clock was <paramref name="offsetUs"/>
    /// ahead, measured over a round trip of <paramref name="rttUs"/>. One that knows less than the clock does
    /// already (a round trip slowed by a busy link) is left out; one whose offset moved further than any clock
    /// drifts (over 1 %) starts the clock anew.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A value outside ±2^53; the clock is unchanged.</exception>
    public void Synced(long offsetUs, long rttUs, long hostUs)
    {
        CheckUs(nameof(offsetUs), offsetUs);
        CheckUs(nameof(rttUs), rttUs);
        CheckUs(nameof(hostUs), hostUs);
        rttUs = Math.Max(0, rttUs); // a coarse host clock may measure less than nothing
        if (rttUs > LongestRttUs)
            return;
        if (_syncs.Count > 0)
        {
            var last = _syncs[^1];
            long elapsed = hostUs - last.HostUs;
            long moved = Math.Abs(offsetUs - last.OffsetUs);
            if (elapsed <= 0 || moved > elapsed / 100 + (rttUs + last.RttUs) / 2)
                _syncs.Clear();
            else if ((rttUs + 1) / 2 > last.Uncertainty(elapsed))
                return;
        }
        if (_syncs.Count == 0)
            _startedUs = hostUs;
        _syncs.Add(new Sync(offsetUs, rttUs, hostUs));
        while (_syncs.Count > RateSyncs || hostUs - _syncs[0].HostUs > RateHoldUs)
            _syncs.RemoveAt(0);
    }

    /// <summary>Forget every sync: the board's clock starts again.</summary>
    public void Restart() => _syncs.Clear();

    /// <summary>The host time of the board's <paramref name="deviceUs"/>; null before the first sync, and for
    /// a value no board's clock reaches (2^62 µs).</summary>
    public long? ToHostUs(ulong deviceUs)
    {
        if (_syncs.Count == 0 || deviceUs >= DeviceMax)
            return null;
        Sync first = _syncs[0], last = _syncs[^1];
        long at = (long)deviceUs - last.OffsetUs;
        if (last.HostUs > first.HostUs)
        {
            long since = Math.Clamp(at - last.HostUs, -RateHoldUs, RateHoldUs);
            // The kept offsets are at most 1 % of 60 s and six round trips of 1 s apart (Synced): the
            // product stays under 2^49.
            at -= (last.OffsetUs - first.OffsetUs) * since / (last.HostUs - first.HostUs);
        }
        return at;
    }

    /// <summary>The time of a sample the board stamped <paramref name="deviceUs"/> and that is here at
    /// <paramref name="nowUs"/>: never after <paramref name="nowUs"/>, never before the one given before on the
    /// same <paramref name="stream"/>. Null before the first sync, and for a time that cannot be this clock's.</summary>
    /// <exception cref="ArgumentOutOfRangeException"><paramref name="nowUs"/> outside ±2^53.</exception>
    public HostTime? HostTimeOf(ulong deviceUs, long nowUs, int stream = 0)
    {
        CheckUs(nameof(nowUs), nowUs);
        if (ToHostUs(deviceUs) is not long at || at < _startedUs - StrangeUs || at > nowUs + StrangeUs)
            return null;
        long given = _lastUs.TryGetValue(stream, out long l) ? l : long.MinValue;
        long us = Math.Min(Math.Max(at, given), nowUs);
        _lastUs[stream] = Math.Max(us, given);
        var last = _syncs[^1];
        return new HostTime(us, last.Uncertainty(Math.Abs(at - last.HostUs)) + Math.Abs(us - at));
    }
}
