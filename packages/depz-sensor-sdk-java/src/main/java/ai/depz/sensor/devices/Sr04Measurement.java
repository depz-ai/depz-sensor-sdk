package ai.depz.sensor.devices;

import ai.depz.sensor.protocol.HostTime;
import ai.depz.sensor.protocol.Sr04;
import org.jspecify.annotations.Nullable;

/**
 * One SR04 ranging result. {@code source} is {@code "once"} (a host command or a SYNC_IN edge) or
 * {@code "loop"}; {@link #valid()} is false for the no-echo timeout.
 *
 * <p>{@code hostTime} is when it was taken, on the clock {@link DepzDevice#hostNowUs} reads (contract 07
 * §3 "Host time"); null: not known.
 */
public record Sr04Measurement(long timestampUs, int echoTimeUs, String source, @Nullable HostTime hostTime) {
    /** Without a host time. */
    public Sr04Measurement(long timestampUs, int echoTimeUs, String source) {
        this(timestampUs, echoTimeUs, source, null);
    }

    /** This one with {@code hostTime} replaced. */
    Sr04Measurement withHostTime(@Nullable HostTime time) {
        return new Sr04Measurement(timestampUs, echoTimeUs, source, time);
    }

    public boolean valid() {
        return echoTimeUs != Sr04.ECHO_TIMEOUT;
    }

    /** Distance at 343 m/s, or null when no echo came back. */
    public @Nullable Double distanceMm() {
        return Sr04.distanceMmFromEcho(echoTimeUs, null);
    }

    /** Distance with the speed of sound for {@code airTempC} °C. */
    public @Nullable Double distanceMmAt(double airTempC) {
        return Sr04.distanceMmFromEcho(echoTimeUs, airTempC);
    }

    /**
     * Null for a source cmd contract 03 §2 does not define (0x36 / 0x37 only, ERRATA B11): not a
     * measurement, it falls through to the hex text event.
     */
    static @Nullable Sr04Measurement from(Sr04.Sr04Data d) {
        String source;
        if (d.sourceCmd() == Sr04.Sr04Cmd.MEASURE_ONCE.value) {
            source = "once";
        } else if (d.sourceCmd() == Sr04.Sr04Cmd.START_MEASUREMENT_LOOP.value) {
            source = "loop";
        } else {
            return null;
        }
        return new Sr04Measurement(d.timestampUs(), d.echoTimeUs(), source);
    }
}
