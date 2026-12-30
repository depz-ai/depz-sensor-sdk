<!-- generated from ../bno086/ — edit those pages -->
# BNO085 (IMU) — API reference

The public API for the BNO085 (IMU) sensor. Discovery, device-base,
transport and other cross-sensor symbols shared by every sensor
live in the [top-level API reference](../api.md).

Generated from the docstrings — edit them in the source, not
this file.

## Contents

- **BNO085 (IMU)**: [`Bno086`](#bno086), [`SensorId`](#sensorid), [`RotationVector`](#rotationvector), [`GyroIntegratedRV`](#gyrointegratedrv), [`Report`](#report), [`InputReport`](#inputreport), [`Acceleration`](#acceleration), [`Gyroscope`](#gyroscope), [`Magnetometer`](#magnetometer), [`MotionRequest`](#motionrequest), [`MotionIntent`](#motionintent), [`FlushCompleted`](#flushcompleted), [`FeatureResponse`](#featureresponse), [`FeatureFlag`](#featureflag), [`ExecutableCommand`](#executablecommand), [`ProductId`](#productid), [`CommandResponse`](#commandresponse), [`SensorMetadata`](#sensormetadata), [`TareAxis`](#tareaxis), [`TareBasis`](#tarebasis), [`Sh2Error`](#sh2error), [`CalibrationConfig`](#calibrationconfig), [`OscillatorType`](#oscillatortype), [`ErrorRecord`](#errorrecord), [`ErrorSource`](#errorsource), [`Counts`](#counts)

## BNO085 (IMU)

### Bno086

```python
class Bno086(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

BNO085 device: enable SH-2 sensors, stream typed reports.

Typical use::

    with Bno086(port) as imu:
        imu.enable(SensorId.ROTATION_VECTOR, hz=100)
        for r in imu.reports():
            print(r.i, r.j, r.k, r.real)

Callbacks run on the reader thread — never call blocking device methods
(enable/tare/...) from inside one.

#### Bno086.reports *(attribute)*

```python
reports: Stream[Report]
```

The typed-report stream: `reports.on(cb, where=...)` subscribes
(reader-thread context; don't block), `reports(maxsize, where=...)`
iterates (bounded, drop-oldest, subscribes eagerly — reports emitted
after the call are never missed), `reports.next(timeout)` waits for one;
`where` keeps the reports it accepts, e.g.
``lambda r: r.sensor_id == SensorId.ROTATION_VECTOR``. `dropped_counts`
and `parse_errors` (DATA reports shorter than their header) are its
counters.

#### Bno086.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Bno086.hardware_reset

```python
hardware_reset(self, timeout: float = 2.0) -> None
```

Hard-reset the sensor via nRST (0x32). All SHTP state (seq
counters, partial cargos) and cached features restart from zero.

The hub's RPT_STATUS OK ack for the 0x32 command is treated as the
reset confirmation. The SH-2 executable-channel reset-complete (which
the BNO08X SH-2 spec would emit) is only waited for best-effort:
older firmware (≤ v0.95) did **not** emit it (ERRATA E9, now fixed
in newer firmware); the best-effort wait
handles both, so its absence is *not* an error — the sensor is fully
usable without it.

#### Bno086.wake

```python
wake(self) -> None
```

Pulse WAKE (PS0): wakes the sensor from sleep, no state loss.

This is the board's hardware pin pulse (board command 0x33), not an
SH-2 command; the SH-2 "On" command that ends `sleep()` is
`power_on()`.

#### Bno086.sleep

```python
sleep(self) -> None
```

Put the hub to sleep: SH-2 "Sleep" (0x03 on SHTP channel 1).

Every report stops, except those enabled with
``flags=FeatureFlag.WAKEUP | FeatureFlag.ALWAYS_ON``, which keep their
rate; the configuration (enabled sensors, rates) is kept. The hub
sends no response. `power_on()` ends it.

On a DEPZ BNO085 (SH-2 3.12.6, 2026-10-16): all reports stopped
within one sample; a WAKEUP|ALWAYS_ON report kept streaming at full
rate on channel 4.

#### Bno086.power_on

```python
power_on(self) -> None
```

End `sleep()`: SH-2 "On" (0x02 on SHTP channel 1).

Every report that was enabled comes back at its rate — no need to
re-enable. The hub sends no response. Not to be confused with
`wake()`, which pulses the WAKE pin (board command 0x33) instead of
sending an SH-2 command.

#### Bno086.advertisement *(property)*

Raw SHTP channel-0 advertisement bytes seen since open/reset.

#### Bno086.product_id

```python
product_id(self, timeout: float = 1.0) -> depz_sensor_sdk.bno086.sh2.ProductId
```

The SH-2 application's Product ID — the first of `product_ids()`.

#### Bno086.product_ids

```python
product_ids(self, timeout: float = 1.0, settle: float = 0.15) -> list[depz_sensor_sdk.bno086.sh2.ProductId]
```

Product ID Request → every component's response, in the sensor's
order (the SH-2 application first). Collects until no response came
for `settle` s, so the late ones can't answer the next request (they
arrive in a second cargo; taking only the first once returned the
bootloader's version on a back-to-back call).

#### Bno086.enable

```python
enable(self, sensor: int, hz: float | None = None, *, interval_us: int | None = None, batch_us: int = 0, sensitivity: int = 0, flags: int = 0, cfg_word: int = 0, verify: bool = True, timeout: float = 1.0) -> depz_sensor_sdk.bno086.sh2.FeatureResponse | None
```

Enable `sensor` at the requested rate via Set Feature (0xFD).

Give either `hz` or `interval_us`. The hub rounds to its 1 kHz/2^n
grid; with `verify` the granted rate is read back via Get Feature and
a result outside 0.9–2.1× the request emits a UserWarning (contract
05 §7 — warn, never raise). Returns the FeatureResponse (None when
`verify=False`).

#### Bno086.disable

```python
disable(self, sensor: int) -> None
```

Disable `sensor` (Set Feature with interval 0).

#### Bno086.get_feature

```python
get_feature(self, sensor: int, timeout: float = 1.0) -> depz_sensor_sdk.bno086.sh2.FeatureResponse
```

Get Feature Request/Response round trip for `sensor`.

#### Bno086.tare_now

```python
tare_now(self, axes: int = <TareAxis.ALL: 7>, basis: int = <TareBasis.ROTATION_VECTOR: 0>) -> None
```

Tare the selected axes against `basis` (no response per SH-2).

#### Bno086.persist_tare

```python
persist_tare(self) -> None
```

Persist the current tare into FRS (no response per SH-2).

#### Bno086.set_reorientation

```python
set_reorientation(self, x: float, y: float, z: float, w: float) -> None
```

Set the runtime reorientation quaternion (Q14 on the wire; all
zeros clears). No response per SH-2.

The rotation is applied on the board's side (new = report * r) and is
given in the hub's own axes: x and y swapped and z negated relative
to the axes of the reports — a rotation about x here turns the
reports about y (bench, 2026-10-22, SH-2 3.12.6). The System
Orientation record (FRS 0x2D3E) uses the same axes and is read only
when the hub starts.

#### Bno086.set_calibration

```python
set_calibration(self, accel: bool = True, gyro: bool = True, mag: bool = True, planar: bool = False, timeout: float = 1.0) -> None
```

Configure ME calibration; raises Sh2Error on non-zero status.

#### Bno086.get_calibration

```python
get_calibration(self, timeout: float = 1.0) -> depz_sensor_sdk.bno086.CalibrationConfig
```

Read back which ME calibrations are running.

#### Bno086.save_dcd

```python
save_dcd(self, timeout: float = 1.0) -> None
```

Save the dynamic calibration data to flash (DCD Save Now).

#### Bno086.configure_periodic_dcd

```python
configure_periodic_dcd(self, enable: bool) -> None
```

Enable/disable the hub's periodic DCD autosave (no response).

#### Bno086.set_motion_intent

```python
set_motion_intent(self, intent: int) -> None
```

Tell the hub how the device is about to move (Interactive
Calibration, command 0x0E, see MotionIntent), so it can refine the
gyro zero-rate offset while the device is still. No response per
SH-2; a BNO085 ignores it. The hub's answer, if it wants the device to
stop, arrives as a MotionRequest report (enable SensorId.MOTION_REQUEST).

#### Bno086.enable_motion_request

```python
enable_motion_request(self, hz: float = 1, **kw: Any) -> depz_sensor_sdk.bno086.sh2.FeatureResponse | None
```

Enable MotionRequest (0x2B) reports. The hub sends one when its
request changes, not at `hz`; it reads the rate back late, so the
granted rate is not checked.

#### Bno086.flush

```python
flush(self, sensor: int, timeout: float = 1.0) -> None
```

Force Sensor Flush (0xF0): have the hub send `sensor`'s batched
reports now instead of when its batch interval runs out. Returns once
the hub's Flush Completed (0xEF) for `sensor` arrives — every report
batched before the call has been emitted by then.

#### Bno086.frs_read

```python
frs_read(self, record_id: int, timeout: float = 2.0) -> tuple[int, ...]
```

Read a whole FRS record; returns its 32-bit words.

#### Bno086.frs_write

```python
frs_write(self, record_id: int, words: Iterable[int], timeout: float = 2.0) -> None
```

Write a whole FRS record (word list); raises Sh2Error on failure.

#### Bno086.get_metadata

```python
get_metadata(self, sensor: int, timeout: float = 2.0) -> depz_sensor_sdk.bno086.sh2.SensorMetadata
```

Read + parse the sensor's FRS metadata record.

#### Bno086.get_oscillator_type

```python
get_oscillator_type(self, timeout: float = 1.0) -> depz_sensor_sdk.bno086.sh2.OscillatorType | int
```

Get Oscillator Type (command 0x0A). r[0] is the type directly; a
value the enum does not know comes back as the raw int.

#### Bno086.clear_dcd_and_reset

```python
clear_dcd_and_reset(self, timeout: float = 2.0) -> None
```

Clear the in-RAM dynamic calibration and reset the sensor
(command 0x0B). There is no command response — the hub resets, so this
waits for the executable reset-complete like hardware_reset().

#### Bno086.get_errors

```python
get_errors(self, severity: int = 0, timeout: float = 1.0) -> list[depz_sensor_sdk.bno086.sh2.ErrorRecord]
```

Read the error queue (command 0x01), filtered to `severity` or
greater. Records stream until one with source == 255 (no more).

#### Bno086.get_counts

```python
get_counts(self, sensor: int, timeout: float = 1.0) -> depz_sensor_sdk.bno086.sh2.Counts
```

Read a sensor's event counts (command 0x02). The hub answers with
two responses (response_seq 0 then 1).

#### Bno086.clear_counts

```python
clear_counts(self, sensor: int, timeout: float = 1.0) -> None
```

Clear a sensor's event counts (command 0x02, subcommand 1).

#### Bno086.close

```python
close(self) -> None
```

#### Bno086.port *(property)*

#### Bno086.closed *(property)*

#### Bno086.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Bno086.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Bno086.request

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

#### Bno086.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Bno086.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Bno086.get_device_name

```python
get_device_name(self) -> str
```

#### Bno086.get_software_name

```python
get_software_name(self) -> str
```

#### Bno086.get_serial_number

```python
get_serial_number(self) -> str
```

#### Bno086.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Bno086.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Bno086.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Bno086.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Bno086.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Bno086.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Bno086.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Bno086.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Bno086.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Bno086.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Bno086.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Bno086.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Bno086.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### SensorId

```python
class SensorId(*values)
```

SH-2 input report IDs (datasheet §1.3.5, sh2 reference driver).

#### SensorId.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### SensorId.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### SensorId.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### SensorId.to_bytes

```python
to_bytes(self, /, length=1, byteorder='big', *, signed=False)
```

Return an array of bytes representing an integer.

length
  Length of bytes object to use.  An OverflowError is raised if
  the integer is not representable with the given number of bytes.
  Default is length 1.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Determines whether two's complement is used to represent the
  integer.  If signed is False and a negative integer is given,
  an OverflowError is raised.

#### SensorId.from_bytes

```python
from_bytes(type, /, bytes, byteorder='big', *, signed=False)
```

Return the integer represented by the given array of bytes.

bytes
  Holds the array of bytes to convert.  The argument must either
  support the buffer protocol or be an iterable object producing
  bytes.  Bytes and bytearray are examples of built-in objects that
  support the buffer protocol.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Indicates whether two's complement is used to represent the
  integer.

#### SensorId.as_integer_ratio

```python
as_integer_ratio(self, /)
```

Return a pair of integers, whose ratio is equal to the original int.

The ratio is in lowest terms and has a positive denominator.

>>> (10).as_integer_ratio()
(10, 1)
>>> (-10).as_integer_ratio()
(-10, 1)
>>> (0).as_integer_ratio()
(0, 1)

#### SensorId.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### RotationVector

```python
class RotationVector(*, sensor_id: int, timestamp_us: int, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None, seq: int, accuracy: int, delay_us: int, i_raw: int, j_raw: int, k_raw: int, real_raw: int, accuracy_raw: int | None = None) -> None
```

Quaternion reports 0x05/0x08/0x09/0x28/0x29 (unit quaternion, Q14).

`accuracy_raw` (Q12, radians) is present only for 0x05/0x09/0x28.

#### RotationVector.i *(property)*

#### RotationVector.j *(property)*

#### RotationVector.k *(property)*

#### RotationVector.real *(property)*

#### RotationVector.accuracy_rad *(property)*

Estimated heading accuracy in radians (None for game variants).

### GyroIntegratedRV

```python
class GyroIntegratedRV(*, sensor_id: int, timestamp_us: int, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None, i_raw: int, j_raw: int, k_raw: int, real_raw: int, vx_raw: int, vy_raw: int, vz_raw: int) -> None
```

0x2A gyro-integrated rotation vector (channel 5, dense — no SH-2
header). Quaternion Q14, angular velocity Q10 rad/s.

#### GyroIntegratedRV.i *(property)*

#### GyroIntegratedRV.j *(property)*

#### GyroIntegratedRV.k *(property)*

#### GyroIntegratedRV.real *(property)*

#### GyroIntegratedRV.angular_velocity *(property)*

### Report

```python
class Report(*, sensor_id: int, timestamp_us: int, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None) -> None
```

Base for anything the sensor pushes; `timestamp_us` is absolute in the
MCU clock domain (bridge capture time corrected by timebase + delay).

### InputReport

```python
class InputReport(*, sensor_id: int, timestamp_us: int, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None, seq: int, accuracy: int, delay_us: int) -> None
```

Channel-3/4 report with the common SH-2 header fields.

### Acceleration

```python
class Acceleration(*, sensor_id: int, timestamp_us: int, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None, seq: int, accuracy: int, delay_us: int, x_raw: int, y_raw: int, z_raw: int) -> None
```

0x01 accelerometer / 0x04 linear acceleration / 0x06 gravity (Q8).

#### Acceleration.x *(property)*

#### Acceleration.y *(property)*

#### Acceleration.z *(property)*

### Gyroscope

```python
class Gyroscope(*, sensor_id: int, timestamp_us: int, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None, seq: int, accuracy: int, delay_us: int, x_raw: int, y_raw: int, z_raw: int) -> None
```

0x02 calibrated gyroscope (Q9).

#### Gyroscope.x *(property)*

#### Gyroscope.y *(property)*

#### Gyroscope.z *(property)*

### Magnetometer

```python
class Magnetometer(*, sensor_id: int, timestamp_us: int, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None, seq: int, accuracy: int, delay_us: int, x_raw: int, y_raw: int, z_raw: int) -> None
```

0x03 calibrated magnetic field (Q4).

#### Magnetometer.x *(property)*

#### Magnetometer.y *(property)*

#### Magnetometer.z *(property)*

### MotionRequest

```python
class MotionRequest(*, sensor_id: int, timestamp_us: int, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None, seq: int, accuracy: int, delay_us: int, intent: int, request: int) -> None
```

0x2B motion request (BNO085 interactive calibration): the motion
intent the hub was last told, and what it asks of the device. Sent when
the request changes, not periodically, whatever the granted rate.

#### MotionRequest.intent_name *(property)*

#### MotionRequest.request_name *(property)*

#### MotionRequest.wants_stillness *(property)*

True when the hub asks the device to stop (the deprecated
optional request 2 does not count).

### MotionIntent

```python
class MotionIntent(*values)
```

P0 of the Interactive Calibration command (0x0E), SH-2 §6.4.12.1 —
what the host knows about the device's motion. UNKNOWN is the hub's
initial state.

#### MotionIntent.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### MotionIntent.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### MotionIntent.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### MotionIntent.to_bytes

```python
to_bytes(self, /, length=1, byteorder='big', *, signed=False)
```

Return an array of bytes representing an integer.

length
  Length of bytes object to use.  An OverflowError is raised if
  the integer is not representable with the given number of bytes.
  Default is length 1.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Determines whether two's complement is used to represent the
  integer.  If signed is False and a negative integer is given,
  an OverflowError is raised.

#### MotionIntent.from_bytes

```python
from_bytes(type, /, bytes, byteorder='big', *, signed=False)
```

Return the integer represented by the given array of bytes.

bytes
  Holds the array of bytes to convert.  The argument must either
  support the buffer protocol or be an iterable object producing
  bytes.  Bytes and bytearray are examples of built-in objects that
  support the buffer protocol.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Indicates whether two's complement is used to represent the
  integer.

#### MotionIntent.as_integer_ratio

```python
as_integer_ratio(self, /)
```

Return a pair of integers, whose ratio is equal to the original int.

The ratio is in lowest terms and has a positive denominator.

>>> (10).as_integer_ratio()
(10, 1)
>>> (-10).as_integer_ratio()
(-10, 1)
>>> (0).as_integer_ratio()
(0, 1)

#### MotionIntent.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### FlushCompleted

```python
class FlushCompleted(*, sensor_id: int, timestamp_us: int, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None, flushed_sensor: int) -> None
```

0xEF Flush Completed: every batched report of `flushed_sensor` as of
the matching Force Sensor Flush has been sent. `sensor_id` is 0xEF.

### FeatureResponse

```python
class FeatureResponse(*, sensor_id: int, flags: int, sensitivity: int, interval_us: int, batch_us: int, cfg_word: int) -> None
```

Get Feature Response (0xFC), 17 bytes — the rates in effect.

#### FeatureResponse.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'FeatureResponse'
```

### FeatureFlag

```python
class FeatureFlag(*values)
```

Set Feature `flags` bits (SH-2 §6.5.4) for `Bno086.enable(flags=...)`.

WAKEUP | ALWAYS_ON keeps a sensor reporting through `Bno086.sleep()`: on a
DEPZ BNO085 (SH-2 3.12.6, 2026-10-16) such a report kept its full rate
during sleep, delivered on SHTP channel 4 (wake input), while every other
report stopped.

#### FeatureFlag.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### FeatureFlag.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### FeatureFlag.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### FeatureFlag.to_bytes

```python
to_bytes(self, /, length=1, byteorder='big', *, signed=False)
```

Return an array of bytes representing an integer.

length
  Length of bytes object to use.  An OverflowError is raised if
  the integer is not representable with the given number of bytes.
  Default is length 1.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Determines whether two's complement is used to represent the
  integer.  If signed is False and a negative integer is given,
  an OverflowError is raised.

#### FeatureFlag.from_bytes

```python
from_bytes(type, /, bytes, byteorder='big', *, signed=False)
```

Return the integer represented by the given array of bytes.

bytes
  Holds the array of bytes to convert.  The argument must either
  support the buffer protocol or be an iterable object producing
  bytes.  Bytes and bytearray are examples of built-in objects that
  support the buffer protocol.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Indicates whether two's complement is used to represent the
  integer.

#### FeatureFlag.as_integer_ratio

```python
as_integer_ratio(self, /)
```

Return a pair of integers, whose ratio is equal to the original int.

The ratio is in lowest terms and has a positive denominator.

>>> (10).as_integer_ratio()
(10, 1)
>>> (-10).as_integer_ratio()
(-10, 1)
>>> (0).as_integer_ratio()
(0, 1)

#### FeatureFlag.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### ExecutableCommand

```python
class ExecutableCommand(*values)
```

One-byte host writes on the executable channel (SHTP channel 1).

The hub answers none of them. RESET restarts the hub (answered later by
the 0x01 reset-complete on the same channel); SLEEP stops every report
except those enabled with FeatureFlag.WAKEUP | ALWAYS_ON, keeping the
configuration; ON ends SLEEP and every report resumes at its rate.

#### ExecutableCommand.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### ExecutableCommand.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### ExecutableCommand.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### ExecutableCommand.to_bytes

```python
to_bytes(self, /, length=1, byteorder='big', *, signed=False)
```

Return an array of bytes representing an integer.

length
  Length of bytes object to use.  An OverflowError is raised if
  the integer is not representable with the given number of bytes.
  Default is length 1.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Determines whether two's complement is used to represent the
  integer.  If signed is False and a negative integer is given,
  an OverflowError is raised.

#### ExecutableCommand.from_bytes

```python
from_bytes(type, /, bytes, byteorder='big', *, signed=False)
```

Return the integer represented by the given array of bytes.

bytes
  Holds the array of bytes to convert.  The argument must either
  support the buffer protocol or be an iterable object producing
  bytes.  Bytes and bytearray are examples of built-in objects that
  support the buffer protocol.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Indicates whether two's complement is used to represent the
  integer.

#### ExecutableCommand.as_integer_ratio

```python
as_integer_ratio(self, /)
```

Return a pair of integers, whose ratio is equal to the original int.

The ratio is in lowest terms and has a positive denominator.

>>> (10).as_integer_ratio()
(10, 1)
>>> (-10).as_integer_ratio()
(-10, 1)
>>> (0).as_integer_ratio()
(0, 1)

#### ExecutableCommand.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### ProductId

```python
class ProductId(*, reset_cause: int, sw_version_major: int, sw_version_minor: int, sw_part_number: int, sw_build_number: int, sw_version_patch: int) -> None
```

Product ID Response (0xF8), 16 bytes. The sensor sends one response
per software component (a BNO085 sends four: the SH-2 application first,
then the bootloader and two support components); reset_cause per SH-2
§6.4.5.2, set on the first only.

#### ProductId.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'ProductId'
```

#### ProductId.version *(property)*

### CommandResponse

```python
class CommandResponse(*, seq: int, command: int, command_seq: int, response_seq: int, r: tuple[int, ...]) -> None
```

Command Response (0xF1), 16 bytes.

`command_seq` echoes the request's sequence number (correlate on it plus
`command`); `response_seq` counts multiple responses to one request.
R0 is the status word for most commands (0 = success).

#### CommandResponse.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'CommandResponse'
```

#### CommandResponse.status *(property)*

### SensorMetadata

```python
class SensorMetadata(*, me_version: int, mh_version: int, sh_version: int, range_raw: int, resolution_raw: int, revision: int, power_ma_q10: int, min_period_us: int, max_period_us: int, fifo_max: int, fifo_reserved: int, batch_buffer_bytes: int, q_point_1: int, q_point_2: int, q_point_3: int, raw_words: tuple[int, ...]) -> None
```

Parsed sensor metadata FRS record; `raw_words` is authoritative.

Field packing follows the sh2 reference driver (revision-gated fields
are 0 when the record predates them).

#### SensorMetadata.from_words *(classmethod)*

```python
from_words(cls, words: list[int] | tuple[int, ...]) -> 'SensorMetadata'
```

### TareAxis

```python
class TareAxis(*values)
```

#### TareAxis.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### TareAxis.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### TareAxis.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### TareAxis.to_bytes

```python
to_bytes(self, /, length=1, byteorder='big', *, signed=False)
```

Return an array of bytes representing an integer.

length
  Length of bytes object to use.  An OverflowError is raised if
  the integer is not representable with the given number of bytes.
  Default is length 1.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Determines whether two's complement is used to represent the
  integer.  If signed is False and a negative integer is given,
  an OverflowError is raised.

#### TareAxis.from_bytes

```python
from_bytes(type, /, bytes, byteorder='big', *, signed=False)
```

Return the integer represented by the given array of bytes.

bytes
  Holds the array of bytes to convert.  The argument must either
  support the buffer protocol or be an iterable object producing
  bytes.  Bytes and bytearray are examples of built-in objects that
  support the buffer protocol.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Indicates whether two's complement is used to represent the
  integer.

#### TareAxis.as_integer_ratio

```python
as_integer_ratio(self, /)
```

Return a pair of integers, whose ratio is equal to the original int.

The ratio is in lowest terms and has a positive denominator.

>>> (10).as_integer_ratio()
(10, 1)
>>> (-10).as_integer_ratio()
(-10, 1)
>>> (0).as_integer_ratio()
(0, 1)

#### TareAxis.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### TareBasis

```python
class TareBasis(*values)
```

Rotation vector used as the tare reference (Tare Now P2).

#### TareBasis.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### TareBasis.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### TareBasis.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### TareBasis.to_bytes

```python
to_bytes(self, /, length=1, byteorder='big', *, signed=False)
```

Return an array of bytes representing an integer.

length
  Length of bytes object to use.  An OverflowError is raised if
  the integer is not representable with the given number of bytes.
  Default is length 1.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Determines whether two's complement is used to represent the
  integer.  If signed is False and a negative integer is given,
  an OverflowError is raised.

#### TareBasis.from_bytes

```python
from_bytes(type, /, bytes, byteorder='big', *, signed=False)
```

Return the integer represented by the given array of bytes.

bytes
  Holds the array of bytes to convert.  The argument must either
  support the buffer protocol or be an iterable object producing
  bytes.  Bytes and bytearray are examples of built-in objects that
  support the buffer protocol.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Indicates whether two's complement is used to represent the
  integer.

#### TareBasis.as_integer_ratio

```python
as_integer_ratio(self, /)
```

Return a pair of integers, whose ratio is equal to the original int.

The ratio is in lowest terms and has a positive denominator.

>>> (10).as_integer_ratio()
(10, 1)
>>> (-10).as_integer_ratio()
(-10, 1)
>>> (0).as_integer_ratio()
(0, 1)

#### TareBasis.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### Sh2Error

```python
class Sh2Error
```

SH-2 level failure (bad response status, FRS error, ...).

#### Sh2Error.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### Sh2Error.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### CalibrationConfig

```python
class CalibrationConfig(*, accel: bool, gyro: bool, mag: bool, planar: bool) -> None
```

ME calibration enables as reported by the sensor.

### OscillatorType

```python
class OscillatorType(*values)
```

Get-Oscillator-Type (command 0x0A) result (r[0]).

#### OscillatorType.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### OscillatorType.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### OscillatorType.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### OscillatorType.to_bytes

```python
to_bytes(self, /, length=1, byteorder='big', *, signed=False)
```

Return an array of bytes representing an integer.

length
  Length of bytes object to use.  An OverflowError is raised if
  the integer is not representable with the given number of bytes.
  Default is length 1.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Determines whether two's complement is used to represent the
  integer.  If signed is False and a negative integer is given,
  an OverflowError is raised.

#### OscillatorType.from_bytes

```python
from_bytes(type, /, bytes, byteorder='big', *, signed=False)
```

Return the integer represented by the given array of bytes.

bytes
  Holds the array of bytes to convert.  The argument must either
  support the buffer protocol or be an iterable object producing
  bytes.  Bytes and bytearray are examples of built-in objects that
  support the buffer protocol.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Indicates whether two's complement is used to represent the
  integer.

#### OscillatorType.as_integer_ratio

```python
as_integer_ratio(self, /)
```

Return a pair of integers, whose ratio is equal to the original int.

The ratio is in lowest terms and has a positive denominator.

>>> (10).as_integer_ratio()
(10, 1)
>>> (-10).as_integer_ratio()
(-10, 1)
>>> (0).as_integer_ratio()
(0, 1)

#### OscillatorType.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### ErrorRecord

```python
class ErrorRecord(*, severity: int, seq: int, source: int, error: int, module: int, code: int) -> None
```

One error queue entry (command 0x01 response, r[0..5]).

#### ErrorRecord.from_response *(classmethod)*

```python
from_response(cls, resp: 'CommandResponse') -> 'ErrorRecord'
```

### ErrorSource

```python
class ErrorSource(*values)
```

`source` field of an error record (SH-2 §6.4.1).

#### ErrorSource.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### ErrorSource.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### ErrorSource.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### ErrorSource.to_bytes

```python
to_bytes(self, /, length=1, byteorder='big', *, signed=False)
```

Return an array of bytes representing an integer.

length
  Length of bytes object to use.  An OverflowError is raised if
  the integer is not representable with the given number of bytes.
  Default is length 1.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Determines whether two's complement is used to represent the
  integer.  If signed is False and a negative integer is given,
  an OverflowError is raised.

#### ErrorSource.from_bytes

```python
from_bytes(type, /, bytes, byteorder='big', *, signed=False)
```

Return the integer represented by the given array of bytes.

bytes
  Holds the array of bytes to convert.  The argument must either
  support the buffer protocol or be an iterable object producing
  bytes.  Bytes and bytearray are examples of built-in objects that
  support the buffer protocol.
byteorder
  The byte order used to represent the integer.  If byteorder is
  'big', the most significant byte is at the beginning of the byte
  array.  If byteorder is 'little', the most significant byte is at
  the end of the byte array.  To request the native byte order of
  the host system, use sys.byteorder as the byte order value.
  Default is to use 'big'.
signed
  Indicates whether two's complement is used to represent the
  integer.

#### ErrorSource.as_integer_ratio

```python
as_integer_ratio(self, /)
```

Return a pair of integers, whose ratio is equal to the original int.

The ratio is in lowest terms and has a positive denominator.

>>> (10).as_integer_ratio()
(10, 1)
>>> (-10).as_integer_ratio()
(-10, 1)
>>> (0).as_integer_ratio()
(0, 1)

#### ErrorSource.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### Counts

```python
class Counts(*, sensor_id: int, offered: int, accepted: int, on: int, attempted: int) -> None
```

Per-sensor event counts (command 0x02 get response, 2 messages).
