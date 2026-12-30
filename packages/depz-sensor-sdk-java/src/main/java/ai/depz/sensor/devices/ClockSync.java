package ai.depz.sensor.devices;

import ai.depz.sensor.protocol.Common;
import ai.depz.sensor.protocol.HostClock;
import ai.depz.sensor.protocol.HostTime;
import java.time.Duration;
import java.util.Objects;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.locks.ReentrantLock;
import java.util.logging.Level;
import java.util.logging.Logger;
import org.jspecify.annotations.Nullable;

/**
 * The time syncs of one connection and the {@link HostClock} they keep (contract 07 §3 "Host time").
 * Manual until {@link #start}: without the probe nobody knows that the board runs an application.
 */
final class ClockSync {
    /** From one automatic sync to the next; the tests shorten it. */
    static volatile long periodMs = HostClock.SYNC_PERIOD_MS;

    private static final Duration LONGEST_WAIT = Duration.ofMillis(HostClock.LONGEST_RTT_US / 1000);
    private static final Logger LOG = Logger.getLogger("ai.depz.sensor");

    private final DepzDevice.Core core;
    private final boolean live;
    private final @Nullable ReplayLink replay;
    private final HostClock clock = new HostClock(); // guarded by itself
    private final ReentrantLock turn = new ReentrantLock(); // one sync at a time, none during a reset
    private final CountDownLatch stop = new CountDownLatch(1);
    private volatile TimeSyncMode mode = TimeSyncMode.MANUAL;
    private volatile @Nullable TimeSync last;
    private volatile @Nullable Thread thread;

    ClockSync(DepzDevice.Core core) {
        this.core = core;
        live = RecordingLink.isLive(core.link);
        // A replay feeds the clock from its file, as the lines come up: hooked before the reader
        // starts, which may play them at once.
        replay = core.link instanceof ReplayLink r ? r : null;
        if (replay != null) {
            replay.onSync = this::feed;
        }
    }

    TimeSyncMode mode() {
        return mode;
    }

    boolean live() {
        return live;
    }

    @Nullable TimeSync last() {
        return last;
    }

    /** Called once by whoever probed the board and found an application: the first sync, then the others. */
    void start(TimeSyncMode wanted) {
        mode = wanted;
        if (wanted == TimeSyncMode.AUTO && live && auto(HostClock.SYNC_SAMPLES_FIRST)) {
            Thread t = new Thread(this::loop, "depz-sync-" + core.link.name());
            t.setDaemon(true);
            thread = t;
            t.start();
        }
    }

    /** No further automatic sync begins. */
    void stop() {
        stop.countDown();
    }

    /** After {@link #stop} and the end of the reader, which failed a sync in flight. */
    void join() {
        Thread t = thread;
        if (t != null && !Thread.currentThread().equals(t)) {
            try {
                t.join(2000);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }
    }

    /** The program's sync: waits for one in progress. */
    TimeSync sync(int samples) {
        takeTurn();
        try {
            TimeSync best = round(null);
            for (int i = 1; i < samples; i++) {
                best = better(best, round(null));
            }
            synced(best);
            return best;
        } finally {
            turn.unlock();
        }
    }

    /** {@code request} makes the board leave the application: no sync during it, and none once it was acknowledged. */
    void leave(Runnable request, boolean clockRestarts) {
        takeTurn();
        try {
            request.run();
            stop();
            if (clockRestarts && mode == TimeSyncMode.AUTO) {
                synchronized (clock) {
                    clock.restart();
                }
                last = null;
            }
        } finally {
            turn.unlock();
        }
    }

    /** Device µs → host µs; null when nothing was synced. */
    @Nullable Long toHostUs(long deviceUs) {
        if (mode == TimeSyncMode.AUTO) {
            synchronized (clock) {
                Long at = clock.toHostUs(deviceUs);
                if (at != null) {
                    return at;
                }
            }
        }
        TimeSync s = last;
        return s == null ? null : deviceUs - s.offsetUs();
    }

    /** The time of a sample that has just arrived; {@code stream} as in {@link HostClock#hostTime}. */
    @Nullable HostTime hostTime(long deviceUs, int stream) {
        if (mode == TimeSyncMode.MANUAL) {
            return null;
        }
        long now = replay == null ? DepzDevice.hostNowUs() : replay.arrivalUs;
        if (!HostClock.isTime(now)) {
            return null; // a capture with a time of its own making
        }
        synchronized (clock) {
            return clock.hostTime(deviceUs, now, stream);
        }
    }

    private void takeTurn() {
        try {
            turn.lockInterruptibly();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new DepzInterruptedException(e);
        }
    }

    private void loop() {
        try {
            while (!stop.await(periodMs, TimeUnit.MILLISECONDS)) {
                if (!auto(HostClock.SYNC_SAMPLES)) {
                    return;
                }
            }
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt(); // nobody interrupts this thread; ending it is all there is to do
        }
    }

    /** One automatic sync; a failed one only costs accuracy. False when no other shall follow. */
    private boolean auto(int samples) {
        turn.lock();
        try {
            // A later answer would say nothing, and a silent board must not hold the opening.
            Duration patience = core.timeout.compareTo(LONGEST_WAIT) < 0 ? core.timeout : LONGEST_WAIT;
            TimeSync best = null;
            boolean goOn = true;
            for (int i = 0; i < samples; i++) {
                if (stop.getCount() == 0) {
                    return false;
                }
                try {
                    best = better(best, round(patience));
                } catch (Exception e) { // whatever a link's write throws
                    LOG.log(Level.FINE, "time sync missed on " + core.link.name(), e);
                    goOn = !(e instanceof StatusException s && (s.status() == Common.Status.ERR_INVALID_CMD.value
                            || s.status() == Common.Status.ERR_CMD_NOT_SUPPORTED.value));
                    break;
                }
            }
            if (best != null) {
                synced(best);
            }
            return goOn;
        } finally {
            turn.unlock();
        }
    }

    /** One round trip; {@code timeout} null: the device's. */
    private TimeSync round(@Nullable Duration timeout) {
        long t1 = DepzDevice.hostNowUs();
        Object reply = core.request(Common.Cmd.SYNC_TIME.value, Common.packSyncTime(t1), p -> {
            if (p.cmd() != Common.Rpt.SYNC_TIME.value) {
                return null;
            }
            long t4 = DepzDevice.hostNowUs(); // here, not where the waiting caller wakes
            Common.SyncTimeReport rep = Common.SyncTimeReport.unpack(p.payload());
            if (rep.pcTimestampUs() != t1 && live) {
                return null; // the late answer to a request that timed out
            }
            long[] or = Common.syncTimeOffsetRtt(t1, rep.mcuRxUs(), rep.mcuTxUs(), t4);
            return new TimeSync(or[0], or[1], t4);
        }, false, timeout, mode == TimeSyncMode.AUTO ? d -> RecordingLink.writeSync(core.link, d) : core.link::write);
        return (TimeSync) Objects.requireNonNull(reply);
    }

    private static TimeSync better(@Nullable TimeSync best, TimeSync sync) {
        return best == null || sync.rttUs() < best.rttUs() ? sync : best;
    }

    private void synced(TimeSync s) {
        last = s;
        if (mode == TimeSyncMode.AUTO && live && feed(s)) {
            RecordingLink.syncDone(core.link, s);
        }
    }

    /** False for numbers no clock has: a board that answers nonsense gives no host time, and no error. */
    private boolean feed(TimeSync s) {
        if (!HostClock.isTime(s.offsetUs()) || !HostClock.isTime(s.rttUs()) || !HostClock.isTime(s.syncedAtHostUs())) {
            return false;
        }
        synchronized (clock) {
            clock.synced(s.offsetUs(), s.rttUs(), s.syncedAtHostUs());
        }
        return true;
    }
}
