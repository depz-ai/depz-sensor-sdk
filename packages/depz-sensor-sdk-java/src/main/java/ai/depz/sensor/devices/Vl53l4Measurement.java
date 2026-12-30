package ai.depz.sensor.devices;

import ai.depz.sensor.protocol.HostTime;
import ai.depz.sensor.sensors.vl53l4.Vl53l4Uld;
import org.jspecify.annotations.Nullable;

/**
 * One VL53L4CD ranging result ({@code VL53L4CD_ResultsData_t} plus the MCU timestamp: of the INT
 * edge when streamed, of the result read when polled).
 *
 * <p>{@code hostTime} is when it was taken, on the clock {@link DepzDevice#hostNowUs} reads (contract 07
 * §3 "Host time"); null: not known.
 */
public record Vl53l4Measurement(
        long timestampUs,
        int rangeStatus,
        int distanceMm,
        int sigmaMm,
        int signalRateKcps,
        int ambientRateKcps,
        int signalPerSpadKcps,
        int ambientPerSpadKcps,
        int numberOfSpad,
        int streamCount,
        @Nullable HostTime hostTime) {
    /** Without a host time. */
    public Vl53l4Measurement(long timestampUs, int rangeStatus, int distanceMm, int sigmaMm, int signalRateKcps,
            int ambientRateKcps, int signalPerSpadKcps, int ambientPerSpadKcps, int numberOfSpad, int streamCount) {
        this(timestampUs, rangeStatus, distanceMm, sigmaMm, signalRateKcps, ambientRateKcps, signalPerSpadKcps,
                ambientPerSpadKcps, numberOfSpad, streamCount, null);
    }

    /** This one with {@code hostTime} replaced. */
    Vl53l4Measurement withHostTime(@Nullable HostTime time) {
        return new Vl53l4Measurement(timestampUs, rangeStatus, distanceMm, sigmaMm, signalRateKcps, ambientRateKcps,
                signalPerSpadKcps, ambientPerSpadKcps, numberOfSpad, streamCount, time);
    }

    public boolean valid() {
        return rangeStatus == 0;
    }

    /** What {@link #rangeStatus()} means ({@link Vl53l4Uld#RANGE_STATUS_NAMES}). */
    public String statusText() {
        String s = Vl53l4Uld.RANGE_STATUS_NAMES.get(rangeStatus);
        return s != null ? s : "unknown (" + rangeStatus + ")";
    }

    static Vl53l4Measurement from(long timestampUs, Vl53l4Uld.Results r) {
        return new Vl53l4Measurement(timestampUs, r.rangeStatus(), r.distanceMm(), r.sigmaMm(), r.signalRateKcps(),
                r.ambientRateKcps(), r.signalPerSpadKcps(), r.ambientPerSpadKcps(), r.numberOfSpad(), r.streamCount());
    }
}
