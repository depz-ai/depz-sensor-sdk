package ai.depz.sensor.devices;

import java.io.ByteArrayOutputStream;
import java.nio.Buffer; // Android 12 has clear() and rewind() on Buffer only: hence the casts
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.Arrays;
import org.jspecify.annotations.Nullable;

/**
 * The messages of the byte link over MIDI (contract 17 §2), as System Exclusive or as Mixed Data
 * Sets, whose words are in the machine's byte order. Internal: public for the SDK's own tests.
 */
public final class MidiCodec {
    static final int DATA = 1;
    static final int OPEN = 2;
    static final int CLOSE = 3;
    static final int BUSY = 4;
    static final int ACK = 5;

    private static final byte[] HEAD = {0x7D, 0x44, 0x5A}; // the "development" manufacturer id, "DZ"
    private static final int[] SET_HEAD = {0x0001_0001, 0x007D_0000, 0x445A_0000};
    private static final int[] WORDS = {1, 1, 1, 2, 2, 4, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4}; // of a packet, by type

    /** Takes the messages of a stream. */
    public interface Sink {
        void message(int kind, byte[] data);
    }

    private final boolean mds;
    private final Sink sink;
    /** System Exclusive: what came after F0; a set: its data. Null outside a message. */
    private @Nullable ByteArrayOutputStream body;
    private final ByteBuffer packet = ByteBuffer.allocate(16).order(ByteOrder.nativeOrder());
    private int id;
    private int kind;
    private int size;

    /** A decoder of Mixed Data Sets ({@code mds}) or System Exclusive. */
    public MidiCodec(boolean mds, Sink sink) {
        this.mds = mds;
        this.sink = sink;
    }

    /** One message; at most 65519 bytes of data. */
    public static byte[] encode(boolean mds, int kind, byte[] data) {
        return mds ? encodeSet(kind, data) : encodeSysex(kind, data);
    }

    private static byte[] encodeSysex(int kind, byte[] data) {
        ByteArrayOutputStream out = new ByteArrayOutputStream(data.length * 8 / 7 + 8);
        out.write(0xF0);
        out.write(HEAD, 0, HEAD.length);
        out.write(kind);
        for (int i = 0; i < data.length; i += 7) {
            int n = Math.min(7, data.length - i);
            int high = 0;
            for (int k = 0; k < n; k++) {
                high |= (data[i + k] >> 7 & 1) << k;
            }
            out.write(high);
            for (int k = 0; k < n; k++) {
                out.write(data[i + k] & 0x7F);
            }
        }
        out.write(0xF7);
        return out.toByteArray();
    }

    private static byte[] encodeSet(int kind, byte[] data) {
        ByteBuffer out = ByteBuffer.allocate(16 + (data.length + 13) / 14 * 16).order(ByteOrder.nativeOrder());
        out.putInt(0x5080_0000 | data.length + 16).putInt(SET_HEAD[0]).putInt(SET_HEAD[1]).putInt(SET_HEAD[2] | kind);
        for (int i = 0; i < data.length; i += 14) {
            ByteBuffer part = ByteBuffer.allocate(16).put((byte) 0x50).put((byte) 0x90);
            ((Buffer) part.put(data, i, Math.min(14, data.length - i))).rewind();
            for (int k = 0; k < 4; k++) {
                out.putInt(part.getInt());
            }
        }
        return out.array();
    }

    /** The next {@code n} bytes of the stream, a piece of any size. */
    public void feed(byte[] chunk, int n) {
        for (int i = 0; i < n; i++) {
            if (mds) {
                packet.put(chunk[i]);
                int at = packet.position();
                if (at % 4 == 0 && at == 4 * WORDS[packet.getInt(0) >>> 28]) {
                    ((Buffer) packet).clear();
                    if (packet.getInt(0) >>> 28 == 5) {
                        setPacket();
                    }
                }
            } else {
                sysexByte(chunk[i]);
            }
        }
    }

    private void sysexByte(byte b) {
        int v = b & 0xFF;
        if (v >= 0xF8) {
            return; // real-time messages may stand inside a System Exclusive
        }
        ByteArrayOutputStream open = body;
        if (v == 0xF0) {
            body = new ByteArrayOutputStream();
        } else if (v >= 0x80) {
            body = null;
            if (v == 0xF7 && open != null) {
                sysex(open.toByteArray());
            }
        } else if (open != null) {
            open.write(v);
        }
    }

    private void sysex(byte[] m) {
        if (m.length < 4 || !Arrays.equals(Arrays.copyOf(m, 3), Arrays.copyOf(HEAD, 3))) {
            return;
        }
        ByteArrayOutputStream data = new ByteArrayOutputStream();
        for (int i = 4; i < m.length; i += 8) {
            for (int k = 1; k < 8 && i + k < m.length; k++) {
                data.write(m[i + k] | (m[i] >> (k - 1) & 1) << 7);
            }
        }
        sink.message(m[3], data.toByteArray());
    }

    private void setPacket() {
        int w0 = packet.getInt(0);
        int status = w0 >> 20 & 15;
        if (status == 8) {
            size = (w0 & 0xFFFF) - 16; // it counts the header
            int w3 = packet.getInt(12);
            boolean ours = size >= 0 && packet.getInt(4) == SET_HEAD[0] && packet.getInt(8) == SET_HEAD[1]
                    && (w3 & 0xFFFF_FF00) == SET_HEAD[2];
            body = ours ? new ByteArrayOutputStream() : null;
            id = w0 >> 16 & 15;
            kind = w3 & 0xFF;
        } else if (status == 9 && body != null && (w0 >> 16 & 15) == id) {
            for (int i = 2; i < 16 && body.size() < size; i++) {
                body.write(packet.getInt(i / 4 * 4) >> (24 - 8 * (i % 4)));
            }
        } else {
            return;
        }
        ByteArrayOutputStream open = body;
        if (open != null && open.size() == size) {
            body = null;
            sink.message(kind, open.toByteArray());
        }
    }
}
