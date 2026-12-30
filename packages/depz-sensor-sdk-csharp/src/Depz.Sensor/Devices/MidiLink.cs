#if NET
using System.Runtime.InteropServices;

namespace Depz.Sensor.Devices;

/// <summary>
/// A board over USB MIDI on Linux, through the kernel's own files (contract 17 §6):
/// <c>/dev/snd/umpC*D*</c> (MIDI 2.0, kernel 6.5 or newer) takes Mixed Data Sets,
/// <c>/dev/snd/midiC*D*</c> System Exclusive. For a user who may not open the serial port (outside
/// the group <c>dialout</c>) but sits at the computer, whose MIDI devices are theirs.
/// <para>While a program has the board's serial port open the board refuses the session, and a
/// program that opens the serial port ends it.</para>
/// </summary>
internal sealed class MidiLink : ILink
{
    private const int Chunk = 512; // bytes of the stream in one message to the board
    /// <summary>DATA messages the board may have on the way. The kernel keeps 4096 bytes for a reader and drops
    /// the rest: a System Exclusive takes at most 96 there, a Mixed Data Set up to 1936.</summary>
    private byte Window => (byte)(_mds ? 2 : 32);
    private const int OpenTries = 4, OpenAgainMs = 500, WriteTimeoutMs = 2000, SliceMs = 50;

    private readonly string _path;
    private readonly bool _mds;
    private readonly MidiCodec _decoder;
    private readonly List<byte> _data = new(); // of the stream, not read yet
    private readonly object _rx = new(), _tx = new(); // held while the file is in use
    private readonly byte[] _raw = new byte[4096];
    private int _fd;
    private byte _received, _acked; // DATA messages, modulo 256
    private bool _opened, _busy, _ended;
    private volatile bool _closed;

    /// <summary>A session over an open non-blocking file, which the link owns; for the tests a socket.</summary>
    internal MidiLink(int fd, bool mds, string path)
    {
        (_fd, _mds, _path, _decoder) = (fd, mds, path, new MidiCodec(mds));
        try
        {
            for (int i = 0; i < OpenTries && !_opened; i++)
            {
                Send(MidiCodec.Open, new[] { Window });
                long again = Environment.TickCount64 + OpenAgainMs;
                for (long left; !_opened && !_busy && (left = again - Environment.TickCount64) > 0;)
                    Receive((int)left);
                if (_busy)
                    throw new DeviceLostException($"{path}: another program has the serial port of this board open");
            }
            if (!_opened)
                throw new DeviceLostException($"{path}: no answer over MIDI");
        }
        catch
        {
            Release();
            throw;
        }
    }

    public string Name => _path;

    public bool IsClosed => _closed;

    private void Receive(int timeoutMs)
    {
        if (!Wait(PollIn, timeoutMs))
            return;
        nint n = read(_fd, _raw, _raw.Length);
        if (n <= 0)
        {
            if (n < 0 && Marshal.GetLastPInvokeError() is EAGAIN or EINTR)
                return;
            throw new DeviceLostException($"{_path}: the board is gone{(n < 0 ? ": " + LastError() : "")}");
        }
        foreach (var (kind, data) in _decoder.Feed(_raw.AsSpan(0, (int)n)))
        {
            if (kind == MidiCodec.Open) // to a repeated OPEN too: the board counts from zero again
                (_opened, _received, _acked) = (true, 0, 0);
            else if (!_opened) // data of a session somebody left open
                _busy |= kind == MidiCodec.Busy;
            else if (kind == MidiCodec.Close)
                _ended = true;
            else if (kind == MidiCodec.Data)
            {
                _data.AddRange(data);
                _received++;
                if ((byte)(_received - _acked) * 2 < Window)
                    continue;
                _acked = _received;
                Send(MidiCodec.Ack, new[] { _received, Window });
            }
        }
    }

    private bool Wait(short events, int timeoutMs)
    {
        var p = new PollFd { Fd = _fd, Events = events };
        int n = poll(ref p, 1, timeoutMs);
        if (n < 0 && Marshal.GetLastPInvokeError() != EINTR)
            throw new DeviceLostException($"{_path}: {LastError()}");
        return n > 0;
    }

    private void Send(byte kind, ReadOnlySpan<byte> data)
    {
        byte[] message = MidiCodec.Encode(_mds, kind, data);
        lock (_tx)
        {
            if (_closed)
                throw new LinkClosedException($"{Name} closed");
            long end = Environment.TickCount64 + WriteTimeoutMs;
            for (int at = 0; at < message.Length;)
            {
                // Wait until the kernel has sent what was written. It makes room in its buffer before it copies
                // the data there: a USB transfer that ends in between takes the old bytes instead (contract 17 §6).
                // Fails when the board is gone, which the write tells, and on the tests' sockets.
                int output = 0;
                _ = ioctl(_fd, RawMidiDrain, ref output);
                nint n = write(_fd, ref message[at], message.Length - at);
                if (n > 0)
                {
                    at += (int)n;
                    continue;
                }
                int e = Marshal.GetLastPInvokeError();
                long left = end - Environment.TickCount64;
                if (e == EAGAIN && left > 0)
                    Wait(PollOut, (int)left);
                else if (e != EINTR)
                    throw new DeviceLostException($"{Name}: write failed ({(e == EAGAIN ? "timed out" : LastError())})");
            }
        }
    }

    public byte[] Read(TimeSpan timeout)
    {
        long end = Environment.TickCount64 + (long)Math.Clamp(timeout.TotalMilliseconds, 0, int.MaxValue);
        while (true)
        {
            lock (_rx)
            {
                if (_closed)
                    throw new LinkClosedException($"{Name} closed");
                long left = Math.Max(0, end - Environment.TickCount64);
                if (_data.Count == 0)
                {
                    if (_ended)
                        throw new DeviceLostException($"{_path}: a program opened the serial port of this board");
                    Receive((int)Math.Min(left, SliceMs));
                }
                if (_data.Count > 0 || left == 0)
                {
                    byte[] got = _data.ToArray();
                    _data.Clear();
                    return got;
                }
            }
        }
    }

    public void Write(byte[] data)
    {
        for (int i = 0; i < data.Length; i += Chunk)
            Send(MidiCodec.Data, data.AsSpan(i, Math.Min(Chunk, data.Length - i)));
    }

    public void Close()
    {
        try
        {
            Send(MidiCodec.Close, default);
        }
        catch (DepzException)
        {
            // closed already, or the board is gone
        }
        Release();
    }

    private void Release()
    {
        _closed = true;
        lock (_rx) // a read in progress ends within one slice
        lock (_tx)
        {
            if (_fd >= 0)
                _ = close(_fd);
            _fd = -1;
        }
    }

    // ── which files are the board's ──────────────────────────────────────────

    /// <summary>The link of a port path: a MIDI file or a serial port.</summary>
    public static ILink OpenPort(string port) => IsMidiPath(port) ? OpenFile(port) : new SerialPortLink(port);

    /// <summary><paramref name="port"/>, or — when it is a serial port this user may not open — a MIDI
    /// file of the same board (MIDI 2.0 before 1.0), if this user may open one. For the ports discovery
    /// finds; a port the program names is opened as it is.</summary>
    public static string UsablePort(string port)
    {
        if (!OperatingSystem.IsLinux() || !File.Exists(port) || access(port, ReadWrite) == 0 || !Directory.Exists("/dev/snd"))
            return port;
        return Directory.GetFiles("/dev/snd").Where(p => access(p, ReadWrite) == 0 && SameBoard(p, port))
            .Max(StringComparer.Ordinal) ?? port; // "umpC…" before "midiC…"
    }

    private static MidiLink OpenFile(string path)
    {
        int fd = open(path, OpenFlags);
        if (fd < 0)
            throw new DeviceLostException($"cannot open {path}: {LastError()}");
        return new MidiLink(fd, SerialPorts.TryRealPath(path)!.StartsWith("/dev/snd/umpC", StringComparison.Ordinal), path);
    }

    private static bool IsMidiPath(string path) =>
        OperatingSystem.IsLinux() && SerialPorts.TryRealPath(path) is { } p
        && (p.StartsWith("/dev/snd/umpC", StringComparison.Ordinal) || p.StartsWith("/dev/snd/midiC", StringComparison.Ordinal));

    /// <summary><paramref name="midi"/> is a MIDI file of the board with the serial port <paramref name="port"/>.</summary>
    internal static bool SameBoard(string midi, string port) =>
        IsMidiPath(midi) && UsbDir(midi) is { } usb && usb == UsbDir(port);

    // The sysfs directory of the USB device a MIDI file or a serial port belongs to.
    private static string? UsbDir(string path)
    {
        string name = Path.GetFileName(SerialPorts.TryRealPath(path) ?? path);
        string? dir = SerialPorts.TryRealPath($"/sys/class/{(IsMidiPath(path) ? "sound" : "tty")}/{name}");
        while (dir != null && !File.Exists(Path.Combine(dir, "idVendor")))
            dir = Path.GetDirectoryName(dir);
        return dir;
    }

    // ── libc: .NET's own files cannot wait for a device with a limit ─────────

    private const int OpenFlags = 2 | 0x800 | 0x80000; // O_RDWR | O_NONBLOCK | O_CLOEXEC, the same on x86 and Arm
    private const int ReadWrite = 6; // R_OK | W_OK
    private const int EINTR = 4, EAGAIN = 11;
    private const short PollIn = 1, PollOut = 4;
    private const nuint RawMidiDrain = 0x40045731; // SNDRV_RAWMIDI_IOCTL_DRAIN

    private static string LastError() => Marshal.GetPInvokeErrorMessage(Marshal.GetLastPInvokeError());

    [StructLayout(LayoutKind.Sequential)]
    private struct PollFd
    {
        public int Fd;
        public short Events, Revents;
    }

    [DllImport("libc", SetLastError = true, CharSet = CharSet.Ansi, BestFitMapping = false, ThrowOnUnmappableChar = true)]
    private static extern int open([MarshalAs(UnmanagedType.LPUTF8Str)] string path, int flags);

    [DllImport("libc", SetLastError = true, CharSet = CharSet.Ansi, BestFitMapping = false, ThrowOnUnmappableChar = true)]
    private static extern int access([MarshalAs(UnmanagedType.LPUTF8Str)] string path, int mode);

    [DllImport("libc", SetLastError = true)]
    private static extern nint read(int fd, byte[] buf, nint count);

    [DllImport("libc", SetLastError = true)]
    private static extern nint write(int fd, ref byte buf, nint count);

    [DllImport("libc", SetLastError = true)]
    private static extern int poll(ref PollFd fds, nuint count, int timeoutMs);

    [DllImport("libc")]
    private static extern int ioctl(int fd, nuint request, ref int arg);

    [DllImport("libc")]
    private static extern int close(int fd);
}
#endif
