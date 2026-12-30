package ai.depz.sensor.devices;

import java.io.IOException;
import java.nio.Buffer;
import java.nio.ByteBuffer;
import java.nio.channels.FileChannel;
import java.nio.channels.ReadableByteChannel;
import java.nio.channels.WritableByteChannel;
import java.nio.file.DirectoryStream;
import java.nio.file.Files;
import java.nio.file.InvalidPathException;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.time.Duration;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.RejectedExecutionException;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;
import org.jspecify.annotations.Nullable;

/**
 * A board over USB MIDI on Linux, through the kernel's own files (contract 17 §6):
 * {@code /dev/snd/umpC*D*} (MIDI 2.0, kernel 6.5 or newer) takes Mixed Data Sets, {@code /dev/snd/midiC*D*}
 * System Exclusive. For a user who may not open the serial port (outside the group {@code dialout})
 * but sits at the computer, whose MIDI devices are theirs.
 *
 * <p>While a program has the board's serial port open the board refuses the session, and a program
 * that opens the serial port ends it. Java has no poll for such files: a thread of the link reads,
 * another writes.
 *
 * <p>Each message opens the file for itself: closing it waits until the kernel has sent the message. The
 * kernel makes room in its buffer before it copies the data there, and a USB transfer that ends in between
 * takes the old bytes instead (contract 17 §6). The call that only waits needs an ioctl, which Java has not.
 */
final class MidiLink implements Link {
    /** Bytes of the stream in one message to the board. */
    private static final int CHUNK = 512;
    /**
     * DATA messages the board may have on the way. The kernel keeps 4096 bytes for a reader and drops
     * the rest: a System Exclusive takes at most 96 there, a Mixed Data Set up to 1936.
     */
    private final byte window;
    private static final int OPEN_TRIES = 4;
    private static final long OPEN_AGAIN_MS = 500;
    private static final long WRITE_TIMEOUT_MS = 2000;
    private static final byte[] END = {}; // no DATA message without data is kept

    private final String path;
    private final boolean mds;
    private final ReadableByteChannel in;
    private final Output out;
    private final ExecutorService writer;
    private final BlockingQueue<byte[]> data = new LinkedBlockingQueue<>();
    private final CountDownLatch answered = new CountDownLatch(1);
    private boolean opened; // the reader thread's, as the counts
    private int received; // DATA messages, modulo 256
    private int acked;
    private volatile @Nullable String lost;
    private volatile boolean closed;

    /** Opens the file for one message. */
    interface Output {
        WritableByteChannel open() throws IOException;
    }

    /** A session over the file {@code path}, open for reading as {@code in}. */
    private MidiLink(ReadableByteChannel in, Output out, boolean mds, String path) {
        this.in = in;
        this.out = out;
        this.mds = mds;
        window = (byte) (mds ? 2 : 32);
        this.path = path;
        writer = Executors.newSingleThreadExecutor(r -> daemon(r, "depz-midi-tx-" + path));
        daemon(this::readAll, "depz-midi-rx-" + path).start();
        try {
            for (int i = 0; i < OPEN_TRIES; i++) {
                send(MidiCodec.OPEN, new byte[] {window});
                if (answered.await(OPEN_AGAIN_MS, TimeUnit.MILLISECONDS)) {
                    break;
                }
            }
            String why = answered.getCount() > 0 ? path + ": no answer over MIDI" : lost;
            if (why != null) {
                throw new DeviceLostException(why);
            }
        } catch (InterruptedException e) {
            release();
            Thread.currentThread().interrupt();
            throw new DepzInterruptedException(e);
        } catch (RuntimeException e) {
            release();
            throw e;
        }
    }

    private static Thread daemon(Runnable run, String name) {
        Thread t = new Thread(run, name);
        t.setDaemon(true);
        return t;
    }

    private void readAll() {
        MidiCodec decoder = new MidiCodec(mds, this::take);
        ByteBuffer raw = ByteBuffer.allocate(4096);
        String why = path + ": the board is gone";
        try {
            for (int n; (n = in.read(raw)) > 0; ((Buffer) raw).clear()) {
                decoder.feed(raw.array(), n);
            }
        } catch (IOException | RejectedExecutionException e) {
            why += " (" + e + ")";
        }
        end(why);
    }

    private void end(String why) {
        if (lost == null) {
            lost = why;
        }
        answered.countDown();
        data.add(END); // wakes a waiting read
    }

    private void take(int kind, byte[] payload) {
        if (kind == MidiCodec.OPEN) { // to a repeated OPEN too: the board counts from zero again
            opened = true;
            received = acked = 0;
            answered.countDown();
        } else if (!opened) { // data of a session somebody left open
            if (kind == MidiCodec.BUSY) {
                end(path + ": another program has the serial port of this board open");
            }
        } else if (kind == MidiCodec.CLOSE) {
            end(path + ": a program opened the serial port of this board");
        } else if (kind == MidiCodec.DATA && payload.length > 0) {
            data.add(payload);
            received = received + 1 & 0xFF;
            if ((received - acked & 0xFF) * 2 >= window) {
                acked = received;
                Future<?> unused = submit(MidiCodec.ACK, new byte[] {(byte) received, window});
            }
        }
    }

    private Future<?> submit(int kind, byte[] payload) {
        ByteBuffer message = ByteBuffer.wrap(MidiCodec.encode(mds, kind, payload));
        return writer.submit(() -> {
            try (WritableByteChannel file = out.open()) {
                while (message.hasRemaining()) {
                    file.write(message);
                }
            }
            return null;
        });
    }

    private void send(int kind, byte[] payload) {
        try {
            submit(kind, payload).get(WRITE_TIMEOUT_MS, TimeUnit.MILLISECONDS);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new DepzInterruptedException(e);
        } catch (ExecutionException | TimeoutException e) {
            Throwable why = e instanceof ExecutionException ? e.getCause() : e;
            throw new DeviceLostException(path + ": write failed (" + why + ")", e);
        } catch (RejectedExecutionException e) {
            throw new LinkClosedException(path + " closed");
        }
    }

    @Override
    public byte[] read(Duration timeout) {
        if (closed) {
            throw new LinkClosedException(path + " closed");
        }
        byte[] got;
        try {
            got = data.poll(Math.max(0, timeout.toMillis()), TimeUnit.MILLISECONDS);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            return new byte[0];
        }
        if (closed) {
            throw new LinkClosedException(path + " closed");
        }
        if (got != null && got.length == 0) {
            data.add(END); // for the next read
            throw new DeviceLostException(String.valueOf(lost));
        }
        return got == null ? new byte[0] : got;
    }

    @Override
    public void write(byte[] bytes) {
        if (closed) {
            throw new LinkClosedException(path + " closed");
        }
        for (int i = 0; i < bytes.length; i += CHUNK) {
            send(MidiCodec.DATA, java.util.Arrays.copyOfRange(bytes, i, Math.min(bytes.length, i + CHUNK)));
        }
    }

    @Override
    public synchronized void close() {
        if (closed) {
            return;
        }
        if (lost == null) {
            try {
                send(MidiCodec.CLOSE, new byte[0]);
            } catch (DepzException e) {
                // the board is gone, or this thread was interrupted
            }
        }
        release();
    }

    private void release() {
        closed = true;
        data.add(END);
        writer.shutdownNow(); // ends a write in progress
        try {
            in.close(); // ends a read in progress
        } catch (IOException e) {
            // gone already
        }
    }

    @Override
    public boolean isClosed() {
        return closed;
    }

    @Override
    public String name() {
        return path;
    }

    // ── which files are the board's ──────────────────────────────────────────

    /** The link of a port path: a MIDI file or a serial port. */
    static Link openPort(String port) {
        return isMidiPath(port) ? open(port) : new SerialPortLink(port);
    }

    private static MidiLink open(String path) {
        // Opening waits, without a limit, while another program has the file: so on a thread of its own.
        BlockingQueue<Object> done = new LinkedBlockingQueue<>();
        boolean[] late = {false};
        daemon(() -> {
            Object result;
            try {
                result = FileChannel.open(Paths.get(path), StandardOpenOption.READ);
            } catch (IOException | RuntimeException e) {
                result = e;
            }
            synchronized (late) {
                if (late[0] && result instanceof FileChannel file) {
                    closeQuietly(file);
                }
                done.add(result);
            }
        }, "depz-midi-open").start();
        Object result;
        try {
            result = done.poll(WRITE_TIMEOUT_MS, TimeUnit.MILLISECONDS);
            if (result == null) {
                synchronized (late) {
                    late[0] = true;
                    result = done.poll();
                }
            }
        } catch (InterruptedException e) {
            synchronized (late) {
                late[0] = true;
                if (done.poll() instanceof FileChannel file) {
                    closeQuietly(file);
                }
            }
            Thread.currentThread().interrupt();
            throw new DepzInterruptedException(e);
        }
        if (result instanceof FileChannel file) {
            return new MidiLink(file, () -> FileChannel.open(Paths.get(path), StandardOpenOption.WRITE), isUmp(path), path);
        }
        throw new DeviceLostException("cannot open " + path + ": " + (result == null ? "in use by another program" : result));
    }

    private static void closeQuietly(FileChannel file) {
        try {
            file.close();
        } catch (IOException e) {
            // nothing to keep
        }
    }

    private static @Nullable Path real(String path) {
        try {
            return Paths.get(path).toRealPath();
        } catch (IOException | InvalidPathException e) {
            return null;
        }
    }

    private static boolean isUmp(String path) {
        return String.valueOf(real(path)).startsWith("/dev/snd/umpC");
    }

    static boolean isMidiPath(String path) {
        return "Linux".equals(System.getProperty("os.name"))
                && (isUmp(path) || String.valueOf(real(path)).startsWith("/dev/snd/midiC"));
    }

    /** The sysfs directory of the USB device a MIDI file or a serial port belongs to. */
    private static @Nullable Path usbDir(String path) {
        Path file = real(path);
        if (file == null || file.getFileName() == null) {
            return null;
        }
        Path dir = real("/sys/class/" + (isMidiPath(path) ? "sound/" : "tty/") + file.getFileName());
        while (dir != null && !Files.exists(dir.resolve("idVendor"))) {
            dir = dir.getParent();
        }
        return dir;
    }

    /** {@code midi} is a MIDI file of the board with the serial port {@code port}. */
    static boolean sameBoard(String midi, String port) {
        Path usb = isMidiPath(midi) ? usbDir(midi) : null;
        return usb != null && usb.equals(usbDir(port));
    }

    private static boolean mayOpen(Path p) {
        return Files.isReadable(p) && Files.isWritable(p);
    }

    /**
     * {@code port}, or — when it is a serial port this user may not open — a MIDI file of the same
     * board (MIDI 2.0 before 1.0), if this user may open one. For the ports discovery finds; a port
     * the program names is opened as it is.
     */
    static String usablePort(String port) {
        if (!"Linux".equals(System.getProperty("os.name")) || !Files.exists(Paths.get(port)) || mayOpen(Paths.get(port))) {
            return port;
        }
        String found = port;
        try (DirectoryStream<Path> files = Files.newDirectoryStream(Paths.get("/dev/snd"))) {
            for (Path p : files) {
                String path = p.toString();
                if (mayOpen(p) && sameBoard(path, port) && (found.equals(port) || path.compareTo(found) > 0)) {
                    found = path; // "umpC…" before "midiC…"
                }
            }
        } catch (IOException e) {
            // no sound devices
        }
        return found;
    }
}
