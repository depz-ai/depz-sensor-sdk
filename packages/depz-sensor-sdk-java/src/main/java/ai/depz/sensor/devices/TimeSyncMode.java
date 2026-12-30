package ai.depz.sensor.devices;

/**
 * Who keeps the board's clock on the host's (contract 07 §3 "Host time"): the last argument of the
 * {@code DepzDevices.open…} calls.
 */
public enum TimeSyncMode {
    /**
     * The default: the SDK syncs at the opening and every 2 s, and every sample has a
     * {@code hostTime()}.
     */
    AUTO,
    /**
     * Nothing the program did not ask for is sent and {@code hostTime()} is null: {@link
     * DepzDevice#syncTime()} and {@link DepzDevice#toHostTimeUs} are the program's to call.
     */
    MANUAL
}
