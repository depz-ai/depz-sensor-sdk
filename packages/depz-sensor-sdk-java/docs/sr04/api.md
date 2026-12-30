# SR04 — API reference

The public API for the SR04 sensor. Transport, USB identity, the common
protocol codecs and other cross-sensor symbols shared by every sensor
live in the [top-level API reference](../api.md).

Generated from the Javadoc of the Java sources.

## Contents

- **SR04**: [`Sr04Device`](#sr04device), [`Sr04Measurement`](#sr04measurement), [`Sr04`](#sr04), [`Sr04.Sr04Cmd`](#sr04sr04cmd), [`Sr04.Sr04Rpt`](#sr04sr04rpt), [`Sr04.Sr04Data`](#sr04sr04data)

## SR04

### Sr04Device

```java
public final class Sr04Device extends DepzDevice
```

HC-SR04 ultrasonic ranger (contract 03). Measurements — loop samples and the single shots an AUX
SYNC_IN edge triggers — are the `measurements()` stream.

#### Sr04Device.getSamplePeriodUs

```java
public long getSamplePeriodUs()
```

The stored minimum interval between measurement starts, µs (default 50000) — not the
effective rate, which the echo window throttles (contract 03 §3).

#### Sr04Device.setSamplePeriodUs

```java
public void setSamplePeriodUs(long periodUs)
```

Set the minimum interval between measurement starts, µs (u32 wire field).

#### Sr04Device.getEchoDecayUs

```java
public int getEchoDecayUs()
```

The post-echo settle pause, µs (4000–65000).

#### Sr04Device.setEchoDecayUs

```java
public int setEchoDecayUs(int decayUs)
```

Set the settle pause. The device clamps it to 4000–65000 µs silently, so this reads it back
and returns the value in effect. Must fit the u16 wire field.

#### Sr04Device.measureOnce

```java
public Sr04Measurement measureOnce(@Nullable Duration timeout)
```

One shot. The reply comes when the echo completes (or times out at ~65.5 ms), hence the 1 s
default. `BusyException` while the loop runs.

#### Sr04Device.measureOnce

```java
public Sr04Measurement measureOnce()
```

#### Sr04Device.start

```java
public void start()
```

Start the measurement loop (idempotent).

#### Sr04Device.stop

```java
public void stop()
```

Stop the measurement loop (idempotent).

#### Sr04Device.measurements

```java
public SensorStream<Sr04Measurement> measurements()
```

The measurement stream (contract 07 §3): `measurements().on(cb)` subscribes (reader
thread; don't block), `measurements().subscribe(capacity)` queues (bounded, drop-oldest,
subscribed when it returns — subscribe before `start()` and nothing is missed),
`measurements().next(timeout)` waits for one; `parseErrors()` counts the RPT_DATA
reports shorter than their 11 bytes (contract 07 §2).

### Sr04Measurement

```java
public record Sr04Measurement(long timestampUs, int echoTimeUs, String source, @Nullable HostTime hostTime)
```

One SR04 ranging result. `source` is `"once"` (a host command or a SYNC_IN edge) or
`"loop"`; `valid()` is false for the no-echo timeout.

`hostTime` is when it was taken, on the clock `DepzDevice#hostNowUs` reads (contract 07
§3 "Host time"); null: not known.

#### Sr04Measurement.valid

```java
public boolean valid()
```

#### Sr04Measurement.distanceMm

```java
public @Nullable Double distanceMm()
```

Distance at 343 m/s, or null when no echo came back.

#### Sr04Measurement.distanceMmAt

```java
public @Nullable Double distanceMmAt(double airTempC)
```

Distance with the speed of sound for `airTempC` °C.

### Sr04

```java
public final class Sr04
```

SR04 wire codecs (contract 03).

#### Sr04.ECHO_TIMEOUT *(field)*

```java
public static final int ECHO_TIMEOUT = 0xFFFF
```

echo_time_us sentinel: no echo received.

#### Sr04.SAMPLE_PERIOD_DEFAULT_US *(field)*

```java
public static final long SAMPLE_PERIOD_DEFAULT_US = 50_000L
```

#### Sr04.ECHO_DECAY_DEFAULT_US *(field)*

```java
public static final int ECHO_DECAY_DEFAULT_US = 5_000
```

#### Sr04.ECHO_DECAY_MIN_US *(field)*

```java
public static final int ECHO_DECAY_MIN_US = 4_000
```

#### Sr04.ECHO_DECAY_MAX_US *(field)*

```java
public static final int ECHO_DECAY_MAX_US = 65_000
```

#### Sr04.packSamplePeriod

```java
public static byte[] packSamplePeriod(long periodUs)
```

`periodUs`: u32; outside 0..2^32-1 → IllegalArgumentException.

#### Sr04.unpackSamplePeriod

```java
public static long unpackSamplePeriod(byte[] p)
```

Reads the u32 sample period as an unsigned value in a long.

#### Sr04.packEchoDecay

```java
public static byte[] packEchoDecay(int decayUs)
```

`decayUs`: u16; outside 0..65535 → IllegalArgumentException.

#### Sr04.unpackEchoDecay

```java
public static int unpackEchoDecay(byte[] p)
```

#### Sr04.distanceMmFromEcho

```java
public static @Nullable Double distanceMmFromEcho(int echoTimeUs, @Nullable Double airTempC)
```

Round-trip echo time → distance in mm; `null` for the timeout
sentinel. Default speed of sound 343 m/s; with `airTempC` uses
c = 331.3 + 0.606·T (m/s).

### Sr04.Sr04Cmd

```java
public enum Sr04Cmd
```

#### Sr04.Sr04Cmd — constants

`GET_SAMPLE_PERIOD`(0x32), `SET_SAMPLE_PERIOD`(0x33), `GET_ECHO_DECAY`(0x34), `SET_ECHO_DECAY`(0x35), `MEASURE_ONCE`(0x36), `START_MEASUREMENT_LOOP`(0x37), `STOP_MEASUREMENT_LOOP`(0x38)

#### Sr04.Sr04Cmd.value *(field)*

```java
public final int value
```

### Sr04.Sr04Rpt

```java
public enum Sr04Rpt
```

#### Sr04.Sr04Rpt — constants

`DATA`(0x91), `SAMPLE_PERIOD`(0x92), `ECHO_DECAY`(0x93)

#### Sr04.Sr04Rpt.value *(field)*

```java
public final int value
```

### Sr04.Sr04Data

```java
public record Sr04Data(int sourceCmd, long timestampUs, int echoTimeUs)
```

`sourceCmd`: 0x36 single shot (host or SYNC_IN), 0x37 loop sample.

#### Sr04.Sr04Data.unpack

```java
public static Sr04Data unpack(byte[] p)
```
