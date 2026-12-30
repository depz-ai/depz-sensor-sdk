# SR04 — API reference

The public API for the SR04 sensor. Discovery, device-base,
transport and other cross-sensor symbols shared by every sensor
live in the [top-level API reference](../api.md).

Generated from the docstrings — edit them in the source, not
this file.

## Contents

- **SR04**: [`Sr04`](#sr04), [`Sr04Measurement`](#sr04measurement)

## SR04

### Sr04

```python
class Sr04(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

HC-SR04 ultrasonic ranging device.

Measurements stream through `measurements` (callbacks, iterator,
`next()`); it carries loop samples *and* unsolicited single shots
triggered by an AUX SYNC_IN edge.

#### Sr04.measurements *(attribute)*

```python
measurements: Stream[Sr04Measurement]
```

The measurement stream: `measurements.on(cb)` subscribes (reader-thread
context; don't block), `measurements(maxsize)` iterates (bounded,
drop-oldest, subscribes immediately), `measurements.next(timeout)` waits
for one; `dropped_counts` and `parse_errors` (reports shorter than a
measurement) are its counters.

#### Sr04.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Sr04.get_sample_period_us

```python
get_sample_period_us(self) -> int
```

Configured minimum interval between measurement starts, in µs
(default 50000). This is the stored value, not the effective rate.

#### Sr04.set_sample_period_us

```python
set_sample_period_us(self, period_us: int) -> None
```

Set the minimum interval between measurement starts, in µs.

The effective rate is auto-throttled by the echo window (contract 03
§3) — reading back returns the stored value, not the effective one.

Raises `ValueError` when `period_us` does not fit the u32 wire field
(the codec checks it before a byte is written).

#### Sr04.get_echo_decay_us

```python
get_echo_decay_us(self) -> int
```

Configured post-echo settle pause, in µs (4000–65000).

#### Sr04.set_echo_decay_us

```python
set_echo_decay_us(self, decay_us: int) -> int
```

Set the settle pause; the device clamps to 4000–65000 µs silently,
so this re-reads and returns the value actually in effect.

Values inside the u16 wire field but outside the clamp window are
legal to send — the device clamps them, which is why this re-reads.
A value that does not fit the wire field at all raises `ValueError`
(the codec checks it before a byte is written).

#### Sr04.measure_once

```python
measure_once(self, timeout: float = 1.0) -> depz_sensor_sdk.sr04.Sr04Measurement
```

Single shot. Raises BusyError while the loop is running. The reply
arrives only when the echo completes (or times out at ~65.5 ms), so
the default timeout is generous.

#### Sr04.start

```python
start(self) -> None
```

Start the measurement loop (idempotent).

#### Sr04.stop

```python
stop(self) -> None
```

Stop the measurement loop (idempotent).

#### Sr04.close

```python
close(self) -> None
```

#### Sr04.port *(property)*

#### Sr04.closed *(property)*

#### Sr04.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Sr04.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Sr04.request

```python
request(self, cmd: int, payload: bytes = b'', *, matcher: Callable[[depz_sensor_sdk.transport.framing.Packet], Any | depz_sensor_sdk.device._NoMatch] | None = None, ok_completes: bool = False, timeout: float | None = None) -> Any
```

Send `cmd` and wait for its correlated completion.

Exactly one of the completion paths must be configured:
- `ok_completes=True` — RPT_STATUS(cmd, OK) finishes with None;
- `matcher` — first packet for which `matcher(pkt) is not
  request.NO_MATCH` finishes with the matcher's return value.
Non-OK RPT_STATUS echoing `cmd` always raises (BusyError for
ERR_BUSY, StatusError otherwise); a matcher that raises on the packet
it claims (a reply shorter than its fields) raises InvalidReplyError
here, and the device stays usable. One in-flight request per opcode.

#### Sr04.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Sr04.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Sr04.get_device_name

```python
get_device_name(self) -> str
```

#### Sr04.get_software_name

```python
get_software_name(self) -> str
```

#### Sr04.get_serial_number

```python
get_serial_number(self) -> str
```

#### Sr04.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Sr04.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Sr04.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Sr04.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Sr04.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Sr04.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Sr04.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Sr04.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Sr04.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Sr04.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Sr04.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Sr04.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Sr04.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### Sr04Measurement

```python
class Sr04Measurement(*, timestamp_us: int, echo_time_us: int, source: str, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None) -> None
```

One ranging result. `valid` is False for the no-echo timeout.

#### Sr04Measurement.valid *(property)*

#### Sr04Measurement.distance_mm *(property)*

Distance at 343 m/s, or None when no echo was received.

#### Sr04Measurement.distance_mm_at

```python
distance_mm_at(self, air_temp_c: float) -> float | None
```

Distance with temperature-compensated speed of sound.
