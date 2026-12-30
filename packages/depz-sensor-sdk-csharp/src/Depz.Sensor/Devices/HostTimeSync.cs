using System.Diagnostics.CodeAnalysis;
using Depz.Sensor.Protocol;

namespace Depz.Sensor.Devices;

/// <summary>Who keeps the board's clock on the host's (contract 07 §3 "Host time"): the <c>timeSync</c> option
/// of every <c>DepzDevices.Open…</c> call.</summary>
public enum TimeSyncMode
{
    /// <summary>The SDK syncs at the opening and every 2 s; every sample has a <c>HostTime</c>.</summary>
    Auto,

    /// <summary>Nothing the program did not ask for is sent; <c>HostTime</c> is null. Call
    /// <see cref="DepzDevice.SyncTime"/> and <see cref="DepzDevice.ToHostTimeUs"/> yourself.</summary>
    Manual,
}

/// <summary>A link that keeps the automatic time syncs apart (contract 08 "Time syncs"): the SDK's recording
/// and replay links. A program's own link has nothing to do here.</summary>
internal interface ISyncLink
{
    /// <summary>False on a replay: there is no board to ask.</summary>
    bool Live { get; }

    /// <summary>Write the request of a sync whose result <see cref="SyncDone"/> gets.</summary>
    void WriteSync(byte[] data);

    void SyncDone(TimeSync sync);
}

/// <summary>The time syncs of one connection, the program's and the SDK's own (contract 02 §5, contract 07 §3
/// "Host time"), and the clock they make.</summary>
[SuppressMessage("Design", "CA1001", Justification = "_stop outlives the device: the sync thread may still wait on it")]
internal sealed class HostTimeSync
{
    /// <summary>From one automatic sync to the next; shorter in the tests.</summary>
    internal static TimeSpan Period = HostClock.SyncPeriod;

    private readonly DepzDevice.Core _core;
    private readonly ISyncLink? _link;
    private readonly HostClock _clock = new(); // guarded by itself
    private readonly object _one = new();      // one sync at a time, none during a reset
    private readonly ManualResetEventSlim _stop = new(false); // no automatic sync begins once this is set
    private volatile bool _auto; // manual until the probe has shown an application
    private long? _arrivalUs;    // a replay: when the chunk served last arrived; reader thread

    public HostTimeSync(DepzDevice.Core core)
    {
        _core = core;
        _link = core.Link as ISyncLink;
    }

    public volatile Thread? Thread;

    /// <summary>The last sync.</summary>
    public volatile TimeSync? Last;

    public bool Auto => _auto;

    public bool Live => _link is null || _link.Live;

    public TimeSync SyncTime(int samples)
    {
        lock (_one)
        {
            var best = Round(null);
            for (int i = 1; i < samples; i++)
                best = Better(best, Round(null));
            Synced(best);
            return best;
        }
    }

    /// <summary>Called once by whoever probed this device. The automatic sync is for applications: another
    /// program (a bootloader, an unknown name) may take its opcode for something else.</summary>
    public void Start(string softwareName, TimeSyncMode mode)
    {
        if (mode == TimeSyncMode.Manual || IdentityParser.ParseSoftwareName(softwareName).Mode != "app")
            return;
        _auto = true;
        if (!Live || !AutoSync(HostClock.SyncSamplesFirst))
            return;
        Thread = new System.Threading.Thread(() =>
        {
            while (!_stop.Wait(Period) && AutoSync(HostClock.SyncSamples)) { }
        })
        { IsBackground = true, Name = $"depz-sync-{_core.Link.Name}" };
        Thread.Start();
    }

    public void Stop() => _stop.Set();

    /// <summary>Wait for the sync thread, after <see cref="Stop"/> and the end of the link.</summary>
    public void Join()
    {
        if (Thread is { } t && t != System.Threading.Thread.CurrentThread)
            t.Join(TimeSpan.FromSeconds(2));
    }

    /// <summary>Send the command that ends the running program, between two syncs; none follows it.</summary>
    public void EndAfter(Action command, bool restart)
    {
        lock (_one)
        {
            command();
            Stop();
            if (!restart || !_auto)
                return;
            lock (_clock)
                _clock.Restart();
            Last = null;
        }
    }

    public long? ToHostUs(ulong deviceUs)
    {
        lock (_clock)
            return _auto ? _clock.ToHostUs(deviceUs) : null;
    }

    /// <summary>When a sample the board stamped <paramref name="deviceUs"/> was taken (it has just arrived);
    /// <paramref name="stream"/> as in <see cref="HostClock.HostTimeOf"/>.</summary>
    public HostTime? HostTimeOf(ulong deviceUs, int stream)
    {
        if (!_auto)
            return null;
        lock (_clock) // the clock is read under the lock: a time never lies after the arrival of a later sample
            return _clock.HostTimeOf(deviceUs, _arrivalUs ?? DepzDevice.HostNowUs(), stream);
    }

    /// <summary>On the reader thread, after each read of a replay: the capture's syncs up to the chunk just read,
    /// and when that chunk arrived.</summary>
    public void Replayed(IReadOnlyList<TimeSync> syncs, long arrivalUs)
    {
        lock (_clock)
        {
            foreach (var s in syncs)
                _clock.Synced(s.OffsetUs, s.RttUs, s.SyncedAtHostUs);
            _arrivalUs = arrivalUs;
        }
    }

    private static TimeSync Better(TimeSync best, TimeSync sync) => sync.RttUs < best.RttUs ? sync : best;

    // One round trip; _one is held. `timeout`: null for the device's own.
    private TimeSync Round(TimeSpan? timeout)
    {
        bool live = Live;
        long t1 = DepzDevice.HostNowUs();
        return (TimeSync)_core.Request((int)Cmd.SyncTime, Common.PackSyncTime((ulong)t1), p =>
        {
            if (p.Cmd != (int)Rpt.SyncTime)
                return null;
            long t4 = DepzDevice.HostNowUs();
            var rep = SyncTimeReport.Unpack(p.Payload);
            if (live && rep.PcTimestampUs != (ulong)t1)
                return null; // the late answer to a request that timed out
            var (offset, rtt) = Common.SyncTimeOffsetRtt(t1, (long)rep.McuRxUs, (long)rep.McuTxUs, t4);
            return new TimeSync(offset, rtt, t4);
        }, okCompletes: false, timeout, sync: _auto)!;
    }

    private void Synced(TimeSync sync)
    {
        Last = sync;
        if (!_auto || !Live)
            return;
        try
        {
            lock (_clock)
                _clock.Synced(sync.OffsetUs, sync.RttUs, sync.SyncedAtHostUs);
        }
        catch (ArgumentOutOfRangeException)
        {
            return; // no clock can have it (a board that answers nonsense): it says nothing
        }
        _link?.SyncDone(sync);
    }

    // One automatic sync; a failed one only costs accuracy. False when no other shall follow.
    [SuppressMessage("Design", "CA1031:Do not catch general exception types",
        Justification = "whatever a link throws: it must fail neither the opening nor, on the sync thread, the process")]
    private bool AutoSync(int samples)
    {
        lock (_one)
        {
            // a longer round trip says nothing, and a silent board must not hold up the opening
            var timeout = _core.Timeout;
            if (timeout > HostClock.LongestRtt || timeout < TimeSpan.Zero) // below: Timeout.InfiniteTimeSpan
                timeout = HostClock.LongestRtt;
            TimeSync? best = null;
            bool goOn = true;
            try
            {
                for (int i = 0; i < samples; i++)
                {
                    if (_stop.IsSet)
                        return false;
                    var sync = Round(timeout);
                    best = best is null ? sync : Better(best, sync);
                }
            }
            catch (StatusException e)
            {
                goOn = e.Status != (int)Status.ErrInvalidCmd && e.Status != (int)Status.ErrCmdNotSupported;
            }
            catch (Exception)
            {
                // the reader names a loss; anything else is a missed sync
            }
            if (best is not null)
                Synced(best);
            return goOn;
        }
    }
}
