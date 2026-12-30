using System.Buffers.Binary;
using System.Runtime.InteropServices;

namespace Depz.Sensor.Devices;

/// <summary>
/// The messages of the byte link over MIDI (contract 17 §2), as System Exclusive or as Mixed Data
/// Sets, whose words are in the machine's byte order.
/// </summary>
internal sealed class MidiCodec
{
    public const byte Data = 1, Open = 2, Close = 3, Busy = 4, Ack = 5;

    private static readonly byte[] Head = { 0x7D, 0x44, 0x5A }; // the "development" manufacturer id, "DZ"
    private static readonly uint[] SetHead = { 0x0001_0001, 0x007D_0000, 0x445A_0000 };
    private static readonly int[] Words = { 1, 1, 1, 2, 2, 4, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4 }; // of a packet, by type

    private readonly bool _mds;
    private readonly byte[] _packet = new byte[16];
    private int _at;
    private List<byte>? _body; // System Exclusive: what came after F0; a set: its data
    private uint _id;
    private byte _kind;
    private int _size;

    public MidiCodec(bool mds) => _mds = mds;

    /// <summary>One message; at most 65519 bytes of data.</summary>
    public static byte[] Encode(bool mds, byte kind, ReadOnlySpan<byte> data)
    {
        if (mds)
        {
            var words = new List<uint> { 0x5080_0000 | (uint)(data.Length + 16), SetHead[0], SetHead[1], SetHead[2] | kind };
            Span<byte> part = stackalloc byte[16];
            for (int i = 0; i < data.Length; i += 14)
            {
                part.Clear();
                part[0] = 0x50;
                part[1] = 0x90;
                data.Slice(i, Math.Min(14, data.Length - i)).CopyTo(part.Slice(2));
                for (int k = 0; k < 16; k += 4)
                    words.Add(BinaryPrimitives.ReadUInt32BigEndian(part.Slice(k)));
            }
            return MemoryMarshal.AsBytes<uint>(words.ToArray()).ToArray();
        }
        var o = new List<byte> { 0xF0, Head[0], Head[1], Head[2], kind };
        for (int i = 0; i < data.Length; i += 7)
        {
            int high = o.Count;
            o.Add(0);
            for (int k = 0; k < 7 && i + k < data.Length; k++)
            {
                o[high] |= (byte)(data[i + k] >> 7 << k);
                o.Add((byte)(data[i + k] & 0x7F));
            }
        }
        o.Add(0xF7);
        return o.ToArray();
    }

    /// <summary>The messages that end in the next piece of the stream, a piece of any size.</summary>
    public List<(byte Kind, byte[] Data)> Feed(ReadOnlySpan<byte> chunk)
    {
        var found = new List<(byte, byte[])>();
        foreach (byte b in chunk)
        {
            if (!_mds)
            {
                SysexByte(b, found);
                continue;
            }
            _packet[_at++] = b;
            if (_at % 4 != 0 || _at < 4 * Words[Word(0) >> 28])
                continue;
            _at = 0;
            if (Word(0) >> 28 == 5)
                SetPacket(found);
        }
        return found;
    }

    private uint Word(int i) => MemoryMarshal.Read<uint>(_packet.AsSpan(4 * i));

    private void SysexByte(byte b, List<(byte, byte[])> found)
    {
        if (b >= 0xF8)
            return; // real-time messages may stand inside a System Exclusive
        var m = _body;
        if (b < 0x80)
        {
            m?.Add(b);
            return;
        }
        _body = b == 0xF0 ? new List<byte>() : null;
        if (b != 0xF7 || m is null || m.Count < 4 || m[0] != Head[0] || m[1] != Head[1] || m[2] != Head[2])
            return;
        var data = new List<byte>(m.Count);
        for (int i = 4; i < m.Count; i += 8)
            for (int k = 1; k < 8 && i + k < m.Count; k++)
                data.Add((byte)(m[i + k] | (m[i] >> (k - 1) & 1) << 7));
        found.Add((m[3], data.ToArray()));
    }

    private void SetPacket(List<(byte, byte[])> found)
    {
        uint w0 = Word(0), status = w0 >> 20 & 15, id = w0 >> 16 & 15;
        if (status == 8)
        {
            _size = (int)(w0 & 0xFFFF) - 16; // it counts the header
            bool ours = _size >= 0 && Word(1) == SetHead[0] && Word(2) == SetHead[1] && (Word(3) & 0xFFFF_FF00) == SetHead[2];
            _body = ours ? new List<byte>() : null;
            _id = id;
            _kind = (byte)Word(3);
        }
        else if (status == 9 && _body != null && id == _id)
        {
            for (int i = 2; i < 16 && _body.Count < _size; i++)
                _body.Add((byte)(Word(i / 4) >> (24 - 8 * (i % 4))));
        }
        else
        {
            return;
        }
        if (_body is null || _body.Count != _size)
            return;
        found.Add((_kind, _body.ToArray()));
        _body = null;
    }
}
