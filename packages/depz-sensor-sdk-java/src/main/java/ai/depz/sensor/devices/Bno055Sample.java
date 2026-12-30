package ai.depz.sensor.devices;

import ai.depz.sensor.protocol.HostTime;
import ai.depz.sensor.sensors.bno055.Bno055Regs;
import org.jspecify.annotations.Nullable;

/**
 * One decoded BNO055 register block (streamed or polled). A channel is null when the block did not
 * cover it; values are scaled by {@code units}, the units in effect when the stream started. Euler
 * is (heading, roll, pitch), the quaternion (w, x, y, z); linear acceleration and gravity are always
 * m/s². In non-fusion modes the fusion outputs read zero; in CONFIG everything does.
 *
 * <p>{@code hostTime} is when it was taken, on the clock {@link DepzDevice#hostNowUs} reads (contract 07
 * §3 "Host time"); null: not known.
 */
public record Bno055Sample(
        long timestampUs,
        int addr,
        byte[] raw,
        Bno055Regs.Units units,
        double @Nullable [] accel,
        double @Nullable [] mag,
        double @Nullable [] gyro,
        double @Nullable [] euler,
        double @Nullable [] quaternion,
        double @Nullable [] linearAccel,
        double @Nullable [] gravity,
        @Nullable Double temperature,
        Bno055Regs.@Nullable CalibStatus calibration,
        @Nullable HostTime hostTime) {
    /** Without a host time. */
    public Bno055Sample(long timestampUs, int addr, byte[] raw, Bno055Regs.Units units, double @Nullable [] accel,
            double @Nullable [] mag, double @Nullable [] gyro, double @Nullable [] euler,
            double @Nullable [] quaternion, double @Nullable [] linearAccel, double @Nullable [] gravity,
            @Nullable Double temperature, Bno055Regs.@Nullable CalibStatus calibration) {
        this(timestampUs, addr, raw, units, accel, mag, gyro, euler, quaternion, linearAccel, gravity, temperature,
                calibration, null);
    }

    /** This one with {@code hostTime} replaced. */
    Bno055Sample withHostTime(@Nullable HostTime time) {
        return new Bno055Sample(timestampUs, addr, raw, units, accel, mag, gyro, euler, quaternion, linearAccel,
                gravity, temperature, calibration, time);
    }

    /** Decode {@code data} read at {@code addr} with {@code units}. */
    public static Bno055Sample decode(long timestampUs, int addr, byte[] data, Bno055Regs.Units units) {
        Bno055Regs.RawBlock r = Bno055Regs.decodeBlock(addr, data);
        return new Bno055Sample(timestampUs, addr, data.clone(), units,
                scale(r.accel(), units.accelLsb()),
                scale(r.mag(), Bno055Regs.MAG_LSB),
                scale(r.gyro(), units.gyroLsb()),
                scale(r.euler(), units.eulerLsb()),
                scale(r.quaternion(), Bno055Regs.QUAT_LSB),
                scale(r.linearAccel(), Bno055Regs.FUSION_ACCEL_LSB),
                scale(r.gravity(), Bno055Regs.FUSION_ACCEL_LSB),
                r.temperature() == null ? null : r.temperature() / units.tempLsb(),
                r.calibStat() == null ? null : Bno055Regs.CalibStatus.unpack(r.calibStat()));
    }

    private static double @Nullable [] scale(int @Nullable [] v, double lsb) {
        if (v == null) {
            return null;
        }
        double[] out = new double[v.length];
        for (int i = 0; i < v.length; i++) {
            out[i] = v[i] / lsb;
        }
        return out;
    }
}
