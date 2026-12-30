package ai.depz.sensor.devices;

import ai.depz.sensor.internal.Streams;
import ai.depz.sensor.internal.Waits;
import ai.depz.sensor.json.JsonText;
import ai.depz.sensor.protocol.HostClock;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.ByteBuffer;
import java.nio.charset.CharacterCodingException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.function.Consumer;
import org.jspecify.annotations.Nullable;

/**
 * Replays the rx side of a {@code .depzrec} capture causally (contract 08): an rx chunk is
 * served only after the host has written as many tx bytes as preceded it in the capture. With
 * {@code strictTx} every written byte must also equal the recorded tx stream
 * ({@link ReplayMismatchException}).
 *
 * <p>Time syncs in the capture give the samples of a device opened on it ({@code
 * DepzDevices.openOnLink}) the {@code hostTime()} they had, on the host clock of the recording.
 */
public final class ReplayLink implements Link {
    private record Rx(long tUs, byte[] data, long txPrefix) {}

    private final List<Rx> rx = new ArrayList<>();
    private final byte[] tx;
    private final boolean strictTx;
    private final boolean realtime;
    private final long t0 = System.nanoTime();
    private final String name;
    private final Map<String, Object> header;
    /** The time syncs to hand to the device before the rx chunk of that index. */
    private final Map<Integer, List<TimeSync>> syncs = new HashMap<>();
    private final @Nullable Long hostT0Us;
    /** Where the device takes them; set before its reader starts. */
    @Nullable Consumer<TimeSync> onSync;
    /** When the chunk served last arrived, on the recording's host clock. */
    volatile long arrivalUs;
    private int rxIdx;
    private long txWritten;
    private boolean closed;

    /**
     * @param path     a {@code .depzrec} file
     * @param strictTx fail a write that differs from the recorded tx stream
     * @param realtime pace rx chunks by their recorded timestamps
     */
    public ReplayLink(Path path, boolean strictTx, boolean realtime) {
        this(readFile(path), "replay:" + path.getFileName(), path.toString(), strictTx, realtime);
    }

    /**
     * Replay a capture the caller opened — an Android {@code ContentResolver} stream, an asset — as the
     * {@code Path} constructor replays a file. {@code in} is read to its end here and left open: it stays
     * the caller's to close.
     *
     * @param in       the {@code .depzrec} content
     * @param name     what the capture is called in {@link #name()} ({@code "replay:" + name}) and in errors
     * @param strictTx fail a write that differs from the recorded tx stream
     * @param realtime pace rx chunks by their recorded timestamps
     */
    public ReplayLink(InputStream in, String name, boolean strictTx, boolean realtime) {
        this(readStream(Objects.requireNonNull(in, "in")), "replay:" + Objects.requireNonNull(name, "name"), name,
                strictTx, realtime);
    }

    public ReplayLink(InputStream in, String name) {
        this(in, name, false, false);
    }

    // `source` names the capture in errors: the path, or the caller's name for a stream.
    private ReplayLink(byte[] raw, String name, String source, boolean strictTx, boolean realtime) {
        this.name = name;
        this.strictTx = strictTx;
        this.realtime = realtime;
        String content;
        try {
            // not new String(raw, UTF_8): a fresh decoder reports malformed input instead of replacing it
            content = StandardCharsets.UTF_8.newDecoder().decode(ByteBuffer.wrap(raw)).toString();
        } catch (CharacterCodingException e) {
            // not UTF-8 (a gzip container, ERRATA A6) is a damaged capture, not an I/O failure
            throw new IllegalArgumentException(source + ": not UTF-8 text: " + e, e);
        }
        if (content.isEmpty()) {
            throw new IllegalArgumentException(source + ": empty, not a .depzrec capture (no header line)");
        }
        // contract 08 «Line rules»: LF ends a line (readAllLines would also cut at a lone CR)
        List<String> lines = List.of(content.split("\n", -1));
        header = jsonObject(source, 1, lines.get(0));
        hostT0Us = time(header, "host_t0_us");
        ByteArrayOutputStream txs = new ByteArrayOutputStream();
        for (int i = 1; i < lines.size(); i++) {
            if (JsonText.isBlankLine(lines.get(i))) {
                continue;
            }
            int lineno = i + 1;
            Map<String, Object> ev = jsonObject(source, lineno, lines.get(i));
            Object t = ev.get("t");
            if (!(t instanceof Long tUs) || tUs < 0) {
                throw new IllegalArgumentException(source + ":" + lineno + ": 't' must be a non-negative integer, got " + t);
            }
            Object dir = ev.get("dir");
            if (!(dir instanceof String)) {
                throw new IllegalArgumentException(source + ":" + lineno + ": 'dir' must be a string, got " + dir);
            }
            Object hex = ev.get("data");
            if (!(hex instanceof String h)) {
                throw new IllegalArgumentException(source + ":" + lineno + ": 'data' must be a hex string, got " + hex);
            }
            byte[] data;
            try {
                data = JsonText.unhex(h);
            } catch (IllegalArgumentException e) {
                throw new IllegalArgumentException(source + ":" + lineno + ": 'data' is not hex: " + h);
            }
            if ("sync".equals(dir) && hostT0Us != null) {
                Long offset = time(ev, "offset_us");
                Long rtt = time(ev, "rtt_us");
                Long host = time(ev, "host_us");
                if (offset != null && rtt != null && host != null) {
                    syncs.computeIfAbsent(rx.size(), k -> new ArrayList<>()).add(new TimeSync(offset, rtt, host));
                }
            }
            if ("rx".equals(dir)) {
                rx.add(new Rx(tUs, data, txs.size()));
            } else {
                txs.write(data, 0, data.length);
            }
        }
        tx = txs.toByteArray();
    }

    /**
     * {@code line} as the JSON object a capture line must be (contract 08), else
     * {@link IllegalArgumentException} naming the file and line — a damaged capture is the
     * caller's bad argument, never a crash.
     */
    @SuppressWarnings("unchecked")
    private static Map<String, Object> jsonObject(String source, int lineno, String line) {
        Object obj;
        try {
            obj = JsonText.parse(line);
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException(source + ":" + lineno + ": not JSON: " + e.getMessage());
        }
        if (!(obj instanceof Map)) {
            throw new IllegalArgumentException(source + ":" + lineno + ": not a JSON object");
        }
        return (Map<String, Object>) obj;
    }

    /** The integer {@code key} of a time sync, or null: a line without its values has no meaning (contract 08). */
    private static @Nullable Long time(Map<String, Object> line, String key) {
        return line.get(key) instanceof Long us && HostClock.isTime(us) ? us : null;
    }

    private static byte[] readFile(Path path) {
        try {
            return Files.readAllBytes(path);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    private static byte[] readStream(InputStream in) {
        try {
            return Streams.readAll(in);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    public ReplayLink(Path path) {
        this(path, false, false);
    }

    /** The capture's header object (contract 08). */
    public Map<String, Object> header() {
        return Collections.unmodifiableMap(header);
    }

    @Override
    public String name() {
        return name;
    }

    @Override
    public synchronized boolean isClosed() {
        return closed;
    }

    /** Every rx chunk was delivered. */
    public synchronized boolean rxExhausted() {
        return rxIdx >= rx.size();
    }

    /** Recorded rx chunks not delivered yet. */
    public synchronized int rxRemaining() {
        return rx.size() - rxIdx;
    }

    /** Recorded tx bytes the host has not written yet. */
    public synchronized long txRemaining() {
        return tx.length - txWritten;
    }

    @Override
    public byte[] read(Duration timeout) {
        long deadline = Waits.deadline(timeout);
        Rx ev;
        synchronized (this) {
            while (true) {
                if (closed) {
                    throw new LinkClosedException("replay link closed");
                }
                // exhausted: wait like a quiet port (until the timeout or close()), else the reader spins a core
                if (rxIdx < rx.size() && txWritten >= rx.get(rxIdx).txPrefix()) {
                    break;
                }
                long left = Waits.left(deadline);
                if (left <= 0) {
                    return new byte[0];
                }
                try {
                    wait(Math.max(1, left / 1_000_000));
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                    return new byte[0];
                }
            }
            ev = rx.get(rxIdx);
        }
        if (realtime) {
            long now = System.nanoTime();
            long due = t0 + ev.tUs() * 1000;
            if (due > now) {
                long budget = Waits.left(deadline);
                if (due - now > budget) {
                    sleepNanos(Math.max(0, budget));
                    return new byte[0];
                }
                sleepNanos(due - now);
            }
        }
        Consumer<TimeSync> device = onSync;
        if (device != null) {
            syncs.getOrDefault(rxIdx, List.of()).forEach(device);
        }
        if (hostT0Us != null) {
            arrivalUs = hostT0Us + ev.tUs();
        }
        synchronized (this) {
            rxIdx++;
        }
        return ev.data();
    }

    private static void sleepNanos(long nanos) {
        try {
            Thread.sleep(nanos / 1_000_000, (int) (nanos % 1_000_000));
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }

    @Override
    public synchronized void write(byte[] data) {
        if (closed) {
            throw new LinkClosedException("replay link closed");
        }
        if (strictTx) {
            for (int i = 0; i < data.length; i++) {
                long at = txWritten + i;
                if (at >= tx.length || tx[(int) at] != data[i]) {
                    int from = (int) Math.min(txWritten, tx.length);
                    int n = (int) Math.max(0, Math.min(data.length, tx.length - txWritten));
                    byte[] expected = java.util.Arrays.copyOfRange(tx, from, from + n);
                    throw new ReplayMismatchException("replay strict_tx mismatch at offset " + txWritten
                            + ": expected " + JsonText.hex(expected) + ", got " + JsonText.hex(data));
                }
            }
        }
        txWritten += data.length;
        notifyAll();
    }

    @Override
    public synchronized void close() {
        closed = true;
        notifyAll();
    }
}
