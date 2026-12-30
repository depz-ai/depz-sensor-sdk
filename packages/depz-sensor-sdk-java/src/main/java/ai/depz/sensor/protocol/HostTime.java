package ai.depz.sensor.protocol;

/**
 * When a sample was taken, on the clock {@code DepzDevice.hostNowUs()} reads: within ±
 * {@code uncertaintyUs} of {@code us} (contract 07 §3 "Host time").
 */
public record HostTime(long us, long uncertaintyUs) {}
