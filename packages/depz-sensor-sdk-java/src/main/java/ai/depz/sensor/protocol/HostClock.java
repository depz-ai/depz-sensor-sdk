package ai.depz.sensor.protocol;

import java.util.ArrayDeque;
import java.util.HashMap;
import java.util.Map;
import org.jspecify.annotations.Nullable;

/**
 * A board's clock on the host's (contract 02 §5.1): pure integers, no device, no I/O, not thread-safe.
 *
 * <p>A board has no crystal: its clock runs up to some hundred ppm off the host's, and not evenly. This
 * class takes the time syncs of {@code DepzDevice.syncTime} and gives each sample its time on the host
 * clock, with how far that may be off: the offset of the last sync, carried on at the rate the last
 * {@link #RATE_SYNCS} offsets moved at. A device keeps one of its own; make one only to work on
 * recorded numbers.
 */
public final class HostClock {
    /** From one automatic time sync to the next, ms. */
    public static final long SYNC_PERIOD_MS = 2000;
    /** The round trips of the first automatic time sync. */
    public static final int SYNC_SAMPLES_FIRST = 5;
    /** The round trips of each later one. */
    public static final int SYNC_SAMPLES = 3;
    /** The rate is taken over this many syncs. */
    public static final int RATE_SYNCS = 7;
    /** The rate is applied this far from the last sync, at most. */
    public static final long RATE_HOLD_US = 60_000_000;
    /** A sync that took longer says nothing. */
    public static final long LONGEST_RTT_US = 1_000_000;
    /** How fast the uncertainty grows with the distance from the last sync. */
    public static final long DRIFT_PPM = 500;
    /** A sample this far before the first sync, or after its arrival, has no time. */
    public static final long STRANGE_US = 5_000_000;

    private static final long US_LIMIT = 1L << 53;
    private static final long DEVICE_LIMIT = 1L << 62; // past any uptime

    private record Sync(long offsetUs, long rttUs, long hostUs) {}

    private final ArrayDeque<Sync> syncs = new ArrayDeque<>();
    private final Map<Integer, Long> lastUs = new HashMap<>(); // per stream: the last time given
    private long startedUs; // host time of the first sync of this clock

    /** Whether {@code us} is a time this clock takes: strictly within ±2^53 µs. */
    public static boolean isTime(long us) {
        return us > -US_LIMIT && us < US_LIMIT;
    }

    private static void check(String name, long us) {
        if (!isTime(us)) {
            throw new IllegalArgumentException(name + ": " + us + " is not a time in µs");
        }
    }

    /**
     * Take a time sync: at {@code hostUs} the board's clock was {@code offsetUs} ahead, measured over a
     * round trip of {@code rttUs}. One that knows less than the clock does already (a round trip slowed
     * by a busy link) is left out; one whose offset moved further than any clock drifts (over 1 %)
     * starts the clock anew.
     *
     * @throws IllegalArgumentException a value is not strictly within ±2^53
     */
    public void synced(long offsetUs, long rttUs, long hostUs) {
        check("offsetUs", offsetUs);
        check("rttUs", rttUs);
        check("hostUs", hostUs);
        long rtt = Math.max(rttUs, 0); // a coarse host clock may measure less than nothing
        if (rtt > LONGEST_RTT_US) {
            return;
        }
        Sync last = syncs.peekLast();
        if (last != null) {
            long elapsed = hostUs - last.hostUs();
            long moved = Math.abs(offsetUs - last.offsetUs());
            if (elapsed <= 0 || moved > elapsed / 100 + (rtt + last.rttUs()) / 2) {
                syncs.clear();
            } else if ((rtt + 1) / 2 > uncertainty(last, elapsed)) {
                return;
            }
        }
        if (syncs.isEmpty()) {
            startedUs = hostUs;
        }
        syncs.addLast(new Sync(offsetUs, rtt, hostUs));
        while (syncs.size() > RATE_SYNCS || hostUs - syncs.getFirst().hostUs() > RATE_HOLD_US) {
            syncs.removeFirst();
        }
    }

    /** Forget every sync: the board's clock starts again. */
    public void restart() {
        syncs.clear();
    }

    /**
     * The host time of the board's {@code deviceUs} (a u64: a negative one is 2^63 or more); null before
     * the first sync, and for a value no board's clock reaches (2^62 µs).
     */
    public @Nullable Long toHostUs(long deviceUs) {
        if (syncs.isEmpty() || deviceUs < 0 || deviceUs >= DEVICE_LIMIT) {
            return null;
        }
        Sync first = syncs.getFirst();
        Sync last = syncs.getLast();
        long at = deviceUs - last.offsetUs();
        if (last.hostUs() > first.hostUs()) {
            long since = Math.max(-RATE_HOLD_US, Math.min(at - last.hostUs(), RATE_HOLD_US));
            // No overflow: synced() keeps syncs within 60 s whose offsets moved by less than 1 % of
            // that plus 1 s each, so the product stays below 2^50.
            at -= (last.offsetUs() - first.offsetUs()) * since / (last.hostUs() - first.hostUs());
        }
        return at;
    }

    /**
     * The time of a sample the board stamped {@code deviceUs} and that is here at {@code nowUs}: never
     * after {@code nowUs}, never before the one given before on the same {@code stream} (0..255, for
     * samples in an order of their own). Null before the first sync, and for a time that cannot be this
     * clock's.
     *
     * @throws IllegalArgumentException {@code nowUs} is not strictly within ±2^53, {@code stream} no u8
     */
    public @Nullable HostTime hostTime(long deviceUs, long nowUs, int stream) {
        Wire.checkUint("stream", stream, 8);
        check("nowUs", nowUs);
        Long at = toHostUs(deviceUs);
        if (at == null || at < startedUs - STRANGE_US || at > nowUs + STRANGE_US) {
            return null;
        }
        long before = lastUs.getOrDefault(stream, at);
        long us = Math.min(Math.max(at, before), nowUs);
        lastUs.put(stream, Math.max(us, before));
        Sync last = syncs.getLast();
        return new HostTime(us, uncertainty(last, Math.abs(at - last.hostUs())) + Math.abs(us - at));
    }

    /** Half the round trip bounds a sync's own error; the drift adds to it. */
    private static long uncertainty(Sync last, long distanceUs) {
        long per = 1_000_000 / DRIFT_PPM;
        return (last.rttUs() + 1) / 2 + (distanceUs + per - 1) / per;
    }
}
