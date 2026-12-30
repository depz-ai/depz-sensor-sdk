package ai.depz.sensor.devices;

import ai.depz.sensor.json.JsonText;
import java.io.BufferedWriter;
import java.io.IOException;
import java.io.OutputStream;
import java.io.OutputStreamWriter;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Duration;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Objects;
import org.jspecify.annotations.Nullable;

/**
 * Wraps any link and tees both directions into a {@code .depzrec} file (contract 08). TX is
 * journaled before the physical write: a fast device reply could otherwise reach the reader and
 * be journaled ahead of its own request, which breaks the causal rx gating replay relies on.
 *
 * <p>The automatic time syncs of a device ({@link TimeSyncMode#AUTO}) are kept as {@code sync} lines
 * instead of their requests, so the capture plays without them and its samples have the {@code
 * hostTime()} they had. A capture meant for a strict replay is made with {@link TimeSyncMode#MANUAL}.
 */
public final class RecordingLink implements Link {
    public static final String SCHEMA = "depz.rec/1";

    private final Link inner;
    private final BufferedWriter file;
    private final long t0Us;
    private boolean fileClosed;

    /**
     * @param inner       the link to record; closing this one closes it
     * @param path        the {@code .depzrec} file to write (overwritten)
     * @param headerExtra more header fields (contract 08), e.g. {@code "device"}; may be null
     */
    public RecordingLink(Link inner, Path path, @Nullable Map<String, Object> headerExtra) {
        // the header before the file is touched: refused, it stays as it was and no handle is left open
        this(Objects.requireNonNull(inner, "inner"), header(headerExtra), open(path));
    }

    public RecordingLink(Link inner, Path path) {
        this(inner, path, null);
    }

    /**
     * Record into a stream the caller opened — an Android {@code ContentResolver} stream, a socket — as
     * the {@code Path} constructor records into a file: UTF-8 lines, buffered.
     *
     * @param inner       the link to record; closing this one closes it
     * @param out         where the {@code .depzrec} lines go; closing this link closes it
     * @param headerExtra more header fields (contract 08), e.g. {@code "device"}; may be null
     */
    public RecordingLink(Link inner, OutputStream out, @Nullable Map<String, Object> headerExtra) {
        this(Objects.requireNonNull(inner, "inner"), header(headerExtra),
                new BufferedWriter(new OutputStreamWriter(Objects.requireNonNull(out, "out"), StandardCharsets.UTF_8)));
    }

    public RecordingLink(Link inner, OutputStream out) {
        this(inner, out, null);
    }

    private RecordingLink(Link inner, Header header, BufferedWriter file) {
        this.inner = inner;
        this.file = file;
        t0Us = header.t0Us();
        try {
            file.write(header.line());
            file.write('\n');
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    /** The first line, and what the host clock read at {@code t} = 0. */
    private record Header(String line, long t0Us) {}

    private static Header header(@Nullable Map<String, Object> headerExtra) {
        Map<String, Object> header = new LinkedHashMap<>();
        header.put("schema", SCHEMA);
        header.put("created_utc", Instant.now().truncatedTo(ChronoUnit.SECONDS).toString());
        long t0Us = DepzDevice.hostNowUs();
        header.put("host_t0_us", t0Us);
        if (headerExtra != null) {
            header.putAll(headerExtra);
        }
        return new Header(JsonText.serialize(header), t0Us);
    }

    private static BufferedWriter open(Path path) {
        try {
            return Files.newBufferedWriter(path, StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    @Override
    public String name() {
        return inner.name();
    }

    @Override
    public boolean isClosed() {
        return inner.isClosed();
    }

    private void emit(String dir, byte[] data) {
        if (data.length > 0) {
            emit(dir, data, Map.of());
        }
    }

    private synchronized void emit(String dir, byte[] data, Map<String, Object> more) {
        if (fileClosed) {
            return;
        }
        Map<String, Object> ev = new LinkedHashMap<>();
        ev.put("t", DepzDevice.hostNowUs() - t0Us);
        ev.put("dir", dir);
        ev.put("data", data);
        ev.putAll(more);
        try {
            file.write(JsonText.serialize(ev));
            file.write('\n');
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    @Override
    public byte[] read(Duration timeout) {
        byte[] data = inner.read(timeout);
        emit("rx", data);
        return data;
    }

    @Override
    public void write(byte[] data) {
        emit("tx", data); // journal first: see the class comment
        inner.write(data);
    }

    // ── time syncs (contract 08 "Time syncs") ────────────────────────────────

    /** False on a replay: there is no board to ask. */
    static boolean isLive(Link link) {
        return link instanceof RecordingLink r ? isLive(r.inner) : !(link instanceof ReplayLink);
    }

    /** Write the request of a sync the SDK makes for its own clock: a recording leaves it out. */
    static void writeSync(Link link, byte[] data) {
        if (link instanceof RecordingLink r) {
            writeSync(r.inner, data);
        } else {
            link.write(data);
        }
    }

    /** The result of that sync: a recording writes it as a line of its own. */
    static void syncDone(Link link, TimeSync s) {
        if (link instanceof RecordingLink r) {
            Map<String, Object> values = new LinkedHashMap<>();
            values.put("offset_us", s.offsetUs());
            values.put("rtt_us", s.rttUs());
            values.put("host_us", s.syncedAtHostUs());
            r.emit("sync", new byte[0], values);
            syncDone(r.inner, s);
        }
    }

    @Override
    public void close() {
        synchronized (this) {
            if (!fileClosed) {
                fileClosed = true;
                try {
                    file.close();
                } catch (IOException e) {
                    // the capture is as complete as it gets
                }
            }
        }
        inner.close();
    }
}
