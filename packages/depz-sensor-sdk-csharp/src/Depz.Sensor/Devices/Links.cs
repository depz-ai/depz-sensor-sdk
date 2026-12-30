using System.Diagnostics;
using System.Globalization;
using System.Text;
using Depz.Sensor.Json;

namespace Depz.Sensor.Devices;

/// <summary>
/// A blocking byte pipe to one device: a serial port, a <c>.depzrec</c>
/// record/replay wrapper, or anything a host supplies (in Unity, a port opened
/// with Unity's own System.IO.Ports). Device classes accept any link, which
/// keeps every layer above the port testable without hardware.
/// <para>How the SDK calls a link (contract 07 §3, "The host-supplied link") — what a link given
/// to <c>DepzDevices.OpenOnLink</c> or a device constructor has to cope with:</para>
/// <para>- <c>Read</c> runs only on the device's own background thread
/// <c>depz-reader-&lt;Name&gt;</c>, one call at a time, back to back, in short slices: the timeout
/// is 50 ms today, the SDK's choice, and it may change.</para>
/// <para>- <c>Write</c> runs on the thread of the call that sends (any program thread;
/// the reader thread when a callback sends; the device's own <c>depz-sync-&lt;Name&gt;</c> for the
/// automatic time syncs of <see cref="TimeSyncMode.Auto"/>), concurrently with a blocked <c>Read</c>. The SDK
/// serializes the writes of a device: one at a time, one whole frame per call.</para>
/// <para>- <c>Write</c> writes everything or throws, within a bounded time. The SDK
/// looks at no count, does not retry and passes no timeout: the link picks one. A <c>Write</c>
/// that never returns holds the device's write lock, so every later request of that device blocks
/// too, whatever its timeout.</para>
/// <para>- <c>Close</c> runs on the thread that closes the device, possibly during a
/// blocked <c>Read</c> or a <c>Write</c>, and after a loss on the reader thread and then again
/// from the program's own <c>Close()</c>: it must be idempotent. It must make a blocked
/// <c>Read</c> return or throw promptly, and so must a <c>Read</c> that starts just after it. The
/// device waits up to 2 s for the reader, then returns anyway and leaves that thread in the
/// <c>Read</c>.</para>
/// <para>- <c>IsClosed</c> and <c>Name</c> are read from any thread.</para>
/// <para>- What <c>Read</c> throws is a loss unless the program is closing the device:
/// the device closes, every later request fails with <c>DeviceLostException</c>. Meant for that:
/// <c>DeviceLostException</c>, <c>LinkClosedException</c>, <c>IOException</c>,
/// <c>ObjectDisposedException</c>, <c>InvalidOperationException</c>,
/// <c>UnauthorizedAccessException</c>. Any other exception is a loss too, reported through
/// <c>Trace</c>; none is rethrown on the reader thread.</para>
/// <para>- What <c>Write</c> throws fails only that call: the device ends when
/// <c>Read</c> reports the loss. <c>LinkClosedException</c> while the program has not closed the
/// device reaches the caller as <c>DeviceLostException</c>; anything else as it
/// is.</para>
/// <para>- What <c>Close</c> throws reaches the program from its own <c>Close()</c>
/// (the device still ends); on the reader's path it goes to <c>Trace</c> and is
/// dropped.</para>
/// </summary>
public interface ILink
{
    /// <summary>The next available chunk (one byte or more), or an empty array when nothing
    /// arrived within <paramref name="timeout"/>.</summary>
    /// <exception cref="LinkClosedException">The link is closed.</exception>
    /// <exception cref="DeviceLostException">The device is gone.</exception>
    byte[] Read(TimeSpan timeout);

    /// <exception cref="LinkClosedException">The link is closed.</exception>
    /// <exception cref="DeviceLostException">The device is gone.</exception>
    void Write(byte[] data);

    void Close();

    bool IsClosed { get; }

    /// <summary>A name for messages: the port path, or what the link wraps.</summary>
    string Name { get; }
}

/// <summary>
/// Wraps any link and tees both directions into a <c>.depzrec</c> file
/// (contract 08). TX is journaled before the physical write: a fast device reply
/// could otherwise reach the reader and be journaled ahead of its own request,
/// which breaks the causal rx gating replay relies on. The automatic time syncs of a
/// device (<see cref="TimeSyncMode.Auto"/>) are kept as <c>sync</c> lines instead of their
/// requests, so the capture plays without them and its items have the same
/// <c>HostTime</c>; for a strict replay record in the manual mode.
/// </summary>
public sealed class RecordingLink : ILink, ISyncLink, IDisposable
{
    public const string Schema = "depz.rec/1";

    private readonly ILink _inner;
    private readonly StreamWriter _file;
    private readonly object _lock = new();
    private readonly long _t0Us = DepzDevice.HostNowUs();
    private bool _fileClosed;

    /// <param name="inner">The link to record; closing this one closes it.</param>
    /// <param name="path">The <c>.depzrec</c> file to write (overwritten).</param>
    /// <param name="headerExtra">More header fields (contract 08), e.g. <c>"device"</c>.</param>
    public RecordingLink(ILink inner, string path, IDictionary<string, object?>? headerExtra = null)
    {
        _inner = inner ?? throw new ArgumentNullException(nameof(inner));
        var header = new Dictionary<string, object?>
        {
            ["schema"] = Schema,
            ["created_utc"] = DateTime.UtcNow.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", CultureInfo.InvariantCulture),
            ["host_t0_us"] = _t0Us,
        };
        if (headerExtra != null)
            foreach (var kv in headerExtra)
                header[kv.Key] = kv.Value;
        // before the file is touched: refused, it stays as it was and no handle is left open
        string line = JsonText.FileLine(header);
        _file = new StreamWriter(path, false, new UTF8Encoding(false)) { NewLine = "\n" };
        _file.WriteLine(line);
    }

    public string Name => _inner.Name;

    public bool IsClosed => _inner.IsClosed;

    private void Emit(string dir, byte[] data)
    {
        if (data.Length != 0)
            Emit(new Dictionary<string, object?> { ["t"] = 0L, ["dir"] = dir, ["data"] = data });
    }

    private void Emit(Dictionary<string, object?> line)
    {
        lock (_lock)
        {
            if (_fileClosed)
                return;
            line["t"] = DepzDevice.HostNowUs() - _t0Us;
            _file.WriteLine(JsonText.Serialize(line));
        }
    }

    bool ISyncLink.Live => !(_inner is ISyncLink link) || link.Live;

    void ISyncLink.WriteSync(byte[] data) => _inner.Write(data);

    void ISyncLink.SyncDone(TimeSync sync) =>
        Emit(new Dictionary<string, object?>
        {
            ["t"] = 0L, ["dir"] = "sync", ["data"] = "",
            ["offset_us"] = sync.OffsetUs, ["rtt_us"] = sync.RttUs, ["host_us"] = sync.SyncedAtHostUs,
        });

    public byte[] Read(TimeSpan timeout)
    {
        byte[] data = _inner.Read(timeout);
        Emit("rx", data);
        return data;
    }

    public void Write(byte[] data)
    {
        Emit("tx", data); // journal first — see the class summary
        _inner.Write(data);
    }

    public void Dispose() => Close();

    // The inner link first, as the reference: the reader stops reading, and a journal that cannot be flushed
    // (a full disk) leaves no port open. The journal under the lock: a chunk the reader holds finds it closed.
    public void Close()
    {
        try
        {
            _inner.Close();
        }
        finally
        {
            lock (_lock)
            {
                if (!_fileClosed)
                {
                    _fileClosed = true;
                    _file.Dispose();
                }
            }
        }
    }
}

/// <summary>
/// Replays the rx side of a <c>.depzrec</c> capture causally (contract 08): an
/// rx chunk is served only after the host has written as many tx bytes as
/// preceded it in the capture. With <c>strictTx</c> every written byte must
/// also equal the recorded tx stream (<see cref="ReplayMismatchException"/>).
/// Time syncs in the capture give the items of a device opened on it
/// (<see cref="DepzDevices.OpenOnLink"/>) the <c>HostTime</c> they had, on the recording's
/// host clock.
/// </summary>
public sealed class ReplayLink : ILink, ISyncLink
{
    private readonly List<(long TUs, byte[] Data, long TxPrefix)> _rx = new();
    private readonly List<(int RxBefore, TimeSync Sync)> _syncs = new(); // the capture's time syncs
    private readonly long? _hostT0Us;
    private readonly byte[] _tx;
    private readonly bool _strictTx;
    private readonly bool _realtime;
    private readonly Stopwatch _clock = Stopwatch.StartNew();
    private readonly object _cv = new();
    private int _rxIdx;
    private int _syncIdx;
    private long _txWritten;
    private bool _closed;

    /// <summary>The capture's header object (contract 08).</summary>
    public IReadOnlyDictionary<string, object?> Header { get; }

    /// <param name="path">A <c>.depzrec</c> file.</param>
    /// <param name="strictTx">Fail a write that differs from the recorded tx stream.</param>
    /// <param name="realtime">Pace rx chunks by their recorded timestamps.</param>
    /// <exception cref="ArgumentException">A damaged capture (contract 08): an empty file, bytes that are not
    /// UTF-8, a line
    /// that is not a JSON object, an event without a string <c>dir</c>, a non-hex <c>data</c>, a
    /// <c>t</c> that is not a non-negative integer — the message names the line.</exception>
    public ReplayLink(string path, bool strictTx = false, bool realtime = false)
    {
        Name = $"replay:{Path.GetFileName(path)}";
        _strictTx = strictTx;
        _realtime = realtime;
        // GetString keeps a BOM (ReadAllText would drop it): a BOM is no JSON, as in every SDK
        string text;
        try
        {
            text = StrictUtf8.GetString(File.ReadAllBytes(path));
        }
        catch (DecoderFallbackException e)
        {
            // contract 08: UTF-8; a damaged capture is the caller's bad argument, not silently other text
            throw new ArgumentException($"{path}: not UTF-8 text: {e.Message}", e);
        }
        if (text.Length == 0)
            throw new ArgumentException($"{path}: empty, not a .depzrec capture (no header line)");
        string[] lines = text.Split(LineBreaks, StringSplitOptions.None);
        Header = JsonObjectLine(path, 1, lines[0]);
        _hostT0Us = SyncInt(Header, "host_t0_us");
        var tx = new List<byte>();
        for (int i = 1; i < lines.Length; i++)
        {
            if (JsonText.IsBlankLine(lines[i]))
                continue;
            var (tUs, direction, data, line) = Event(path, i + 1, lines[i]);
            if (direction == "sync" && _hostT0Us != null && SyncInt(line, "offset_us") is long offset
                && SyncInt(line, "rtt_us") is long rtt && SyncInt(line, "host_us") is long at)
                _syncs.Add((_rx.Count, new TimeSync(offset, rtt, at)));
            if (direction == "rx")
                _rx.Add((tUs, data, tx.Count));
            else
                tx.AddRange(data);
        }
        _tx = tx.ToArray();
    }

    private static readonly string[] LineBreaks = { "\r\n", "\n" };

    private static readonly UTF8Encoding StrictUtf8 = new(encoderShouldEmitUTF8Identifier: false, throwOnInvalidBytes: true);

    // `line` as the JSON object a capture line must be, else ArgumentException naming the file and
    // line (a damaged capture is the caller's bad argument, contract 07 §3 — never a cast / key error).
    private static Dictionary<string, object?> JsonObjectLine(string path, int lineno, string line)
    {
        object? obj;
        try
        {
            obj = JsonText.Parse(line);
        }
        catch (FormatException bad)
        {
            throw new ArgumentException($"{path}:{lineno}: not JSON: {bad.Message}");
        }
        return obj as Dictionary<string, object?>
            ?? throw new ArgumentException($"{path}:{lineno}: not a JSON object");
    }

    // An integer of a time sync (contract 08 "Time syncs"): within ±2^53, else the line or field has no meaning.
    private static long? SyncInt(IReadOnlyDictionary<string, object?> line, string key) =>
        line.TryGetValue(key, out object? v) && v is long n && n > -(1L << 53) && n < 1L << 53 ? n : null;

    // One capture event line (contract 08) as (t_us, dir, data, the whole line).
    private static (long TUs, string Dir, byte[] Data, Dictionary<string, object?> Line) Event(string path, int lineno, string line)
    {
        var ev = JsonObjectLine(path, lineno, line);
        ev.TryGetValue("t", out object? t);
        ev.TryGetValue("dir", out object? direction);
        ev.TryGetValue("data", out object? data);
        if (t is not long tUs || tUs < 0)
            throw new ArgumentException($"{path}:{lineno}: 't' must be a non-negative integer, got {JsonText.Serialize(t)}");
        if (direction is not string dir)
            throw new ArgumentException($"{path}:{lineno}: 'dir' must be a string, got {JsonText.Serialize(direction)}");
        if (data is not string hex)
            throw new ArgumentException($"{path}:{lineno}: 'data' must be a hex string, got {JsonText.Serialize(data)}");
        if (!IsHex(hex))
            throw new ArgumentException($"{path}:{lineno}: 'data' is not hex: {JsonText.Serialize(hex)}");
        return (tUs, dir, FromHex(hex), ev);
    }

    private static bool IsHex(string s)
    {
        if ((s.Length & 1) != 0)
            return false;
        foreach (char c in s)
            if (!(c is >= '0' and <= '9' or >= 'a' and <= 'f' or >= 'A' and <= 'F'))
                return false;
        return true;
    }

    public string Name { get; }

    public bool IsClosed
    {
        get { lock (_cv) return _closed; }
    }

    /// <summary>Every rx chunk was delivered.</summary>
    public bool RxExhausted
    {
        get { lock (_cv) return _rxIdx >= _rx.Count; }
    }

    /// <summary>Recorded rx chunks not delivered yet.</summary>
    public int RxRemaining
    {
        get { lock (_cv) return _rx.Count - _rxIdx; }
    }

    /// <summary>Recorded tx bytes the host has not written yet.</summary>
    public long TxRemaining
    {
        get { lock (_cv) return _tx.Length - _txWritten; }
    }

    bool ISyncLink.Live => false;

    void ISyncLink.WriteSync(byte[] data) => Write(data);

    void ISyncLink.SyncDone(TimeSync sync) { }

    /// <summary>The capture's syncs up to the chunk <see cref="Read"/> returned last, each once, and when that
    /// chunk arrived on the recording's clock.</summary>
    internal IReadOnlyList<TimeSync> TakeSyncs(out long arrivalUs)
    {
        lock (_cv)
        {
            arrivalUs = _hostT0Us is long t0 && _rxIdx > 0 ? t0 + _rx[_rxIdx - 1].TUs : 0;
            // the ones after that chunk come up with the next
            if (_syncIdx == _syncs.Count || _syncs[_syncIdx].RxBefore >= _rxIdx)
                return Array.Empty<TimeSync>();
            var taken = new List<TimeSync>();
            while (_syncIdx < _syncs.Count && _syncs[_syncIdx].RxBefore < _rxIdx)
                taken.Add(_syncs[_syncIdx++].Sync);
            return taken;
        }
    }

    public byte[] Read(TimeSpan timeout)
    {
        var deadline = _clock.Elapsed + Waits.Capped(timeout);
        long tEv;
        byte[] data;
        lock (_cv)
        {
            while (true)
            {
                if (_closed)
                    throw new LinkClosedException("replay link closed");
                // exhausted: wait like a quiet port (until the timeout or Close()), else the reader spins a core
                if (_rxIdx < _rx.Count && _txWritten >= _rx[_rxIdx].TxPrefix)
                    break;
                var remaining = deadline - _clock.Elapsed;
                if (remaining <= TimeSpan.Zero)
                    return Array.Empty<byte>();
                Monitor.Wait(_cv, remaining);
            }
            (tEv, data, _) = _rx[_rxIdx];
        }
        if (_realtime)
        {
            var due = TimeSpan.FromTicks(tEv * 10);
            var wait = due - _clock.Elapsed;
            if (wait > TimeSpan.Zero)
            {
                var budget = deadline - _clock.Elapsed;
                if (wait > budget)
                {
                    if (budget > TimeSpan.Zero)
                        Thread.Sleep(budget);
                    return Array.Empty<byte>();
                }
                Thread.Sleep(wait);
            }
        }
        lock (_cv)
            _rxIdx++;
        return data;
    }

    public void Write(byte[] data)
    {
        lock (_cv)
        {
            if (_closed)
                throw new LinkClosedException("replay link closed");
            if (_strictTx)
            {
                for (int i = 0; i < data.Length; i++)
                {
                    long at = _txWritten + i;
                    if (at >= _tx.Length || _tx[at] != data[i])
                    {
                        int n = (int)Math.Max(0, Math.Min(data.Length, _tx.Length - _txWritten));
                        string expected = ToHex(_tx, (int)Math.Min(_txWritten, _tx.Length), n);
                        throw new ReplayMismatchException(
                            $"replay strict_tx mismatch at offset {_txWritten}: expected {expected}, got {ToHex(data, 0, data.Length)}");
                    }
                }
            }
            _txWritten += data.Length;
            Monitor.PulseAll(_cv);
        }
    }

    public void Close()
    {
        lock (_cv)
        {
            _closed = true;
            Monitor.PulseAll(_cv);
        }
    }

    private static string ToHex(byte[] b, int offset, int count) =>
        count == 0 ? "" : BitConverter.ToString(b, offset, count).Replace("-", "").ToLowerInvariant();

    private static byte[] FromHex(string hex)
    {
        var b = new byte[hex.Length / 2];
        for (int i = 0; i < b.Length; i++)
            b[i] = byte.Parse(hex.AsSpan(2 * i, 2), NumberStyles.AllowHexSpecifier, CultureInfo.InvariantCulture);
        return b;
    }
}
