# BNO055 (IMU) — API reference

The public API for the BNO055 (IMU) sensor. Discovery, device-base,
transport and other cross-sensor symbols shared by every sensor
live in the [top-level API reference](../api.md).

Generated from the docstrings — edit them in the source, not
this file.

## Contents

- **BNO055 (IMU)**: [`Bno055`](#bno055), [`Bno055Sample`](#bno055sample), [`OprMode`](#oprmode), [`Units`](#units), [`AxisRemap`](#axisremap), [`CalibStatus`](#calibstatus), [`CalibrationProfile`](#calibrationprofile), [`PwrMode`](#pwrmode), [`TempSource`](#tempsource), [`SystemStatus`](#systemstatus), [`AccelConfig`](#accelconfig), [`GyroConfig`](#gyroconfig), [`MagConfig`](#magconfig), [`RawBlock`](#rawblock), [`decode_block`](#decode_block), [`FULL_BLOCK`](#full_block), [`QUAT_BLOCK`](#quat_block), [`PLACEMENTS`](#placements), [`SIC_IDENTITY`](#sic_identity), [`I2C_ERROR_NAMES`](#i2c_error_names), [`Bno055Info`](#bno055info)

## BNO055 (IMU)

### Bno055

```python
class Bno055(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

BNO055 absolute-orientation IMU.

Typical use: `configure()` (CONFIG → units → axis remap → optional
calibration profile → NDOF), then `start_stream(period_ms=10)` and read
`samples`, or poll `read_sample()`. The sensor fuses on
chip at 100 Hz; the stream is timer-driven because the data-ready
interrupt does not exist on the sensor firmware these boards carry
(03.11).

Page 1 (sensor configs, interrupts, unique id) is reached by switching
PAGE_ID; the driver always switches back to page 0 and refuses page 1
while a stream runs — the bridge would read the wrong registers.

#### Bno055.samples *(attribute)*

```python
samples: Stream[Bno055Sample]
```

The streamed-sample stream: `samples.on(cb)` subscribes (reader-thread
context; don't block), `samples(maxsize)` iterates (bounded, drop-oldest,
subscribes immediately), `samples.next(timeout)` waits for one;
`dropped_counts` and `parse_errors` (short blocks) are its counters.

#### Bno055.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Bno055.bridge_info

```python
bridge_info(self) -> depz_sensor_sdk.protocol.bno055.Bno055Info
```

RPT_BNO_INFO: chip ids, sensor firmware revision and bridge
counters. Safe to call while streaming.

#### Bno055.is_alive

```python
is_alive(self) -> bool
```

True when the bridge passed the chip-ID handshake and the sensor
answers with the BNO055 ids.

#### Bno055.reset_sensor

```python
reset_sensor(self) -> None
```

Hardware reset via nRESET (the bridge answers after the ~0.5 s boot
handshake). Stops any stream; the sensor comes back in CONFIG mode
with power-on units and no calibration — call configure() again, or
restore_configuration().

#### Bno055.read_registers

```python
read_registers(self, addr: int, length: int, page: int = 0) -> bytes
```

Read `length` bytes starting at `addr` on `page` (split into
128-byte transfers). Page 1 is refused while streaming.

#### Bno055.write_registers

```python
write_registers(self, addr: int, data: bytes, page: int = 0) -> None
```

Write `data` starting at `addr` on `page`. Most configuration
registers only accept writes in CONFIG mode — the sensor silently
ignores the rest; the typed setters handle that for you.

#### Bno055.read_register

```python
read_register(self, addr: int, page: int = 0) -> int
```

#### Bno055.write_register

```python
write_register(self, addr: int, value: int, page: int = 0) -> None
```

Write one register; a `value` outside 0..255 is refused (`ValueError`).

#### Bno055.get_operation_mode

```python
get_operation_mode(self) -> depz_sensor_sdk.bno055.regs.OprMode
```

#### Bno055.set_operation_mode

```python
set_operation_mode(self, mode: depz_sensor_sdk.bno055.regs.OprMode | int) -> None
```

Switch OPR_MODE and wait out the datasheet switching time
(7 ms from CONFIG, 19 ms into CONFIG). Into a fusion mode it also
waits (up to 1 s) for the fusion outputs, which read zero for
~70 ms after every CONFIG → fusion transition.

The sensor only switches between CONFIG and another mode: a direct
write from one operating mode to another is silently ignored
(measured: NDOF → AMG stays NDOF). Such a switch goes through CONFIG.

#### Bno055.get_power_mode

```python
get_power_mode(self) -> depz_sensor_sdk.bno055.regs.PwrMode
```

#### Bno055.set_power_mode

```python
set_power_mode(self, mode: depz_sensor_sdk.bno055.regs.PwrMode | int) -> None
```

Normal / low power (accelerometer only until motion) / suspend.
Written in CONFIG mode; the operating mode is restored after.

A suspended chip ignores OPR_MODE writes and stays in CONFIG
(measured 19.10.2026), so the operating mode is kept here and put
back on wake-up — NDOF if the chip was already asleep when we
connected (contract 13 §4.6).

#### Bno055.get_units

```python
get_units(self) -> depz_sensor_sdk.bno055.regs.Units
```

#### Bno055.set_units

```python
set_units(self, units: depz_sensor_sdk.bno055.regs.Units) -> None
```

#### Bno055.get_axis_remap

```python
get_axis_remap(self) -> depz_sensor_sdk.bno055.regs.AxisRemap
```

#### Bno055.set_axis_remap

```python
set_axis_remap(self, remap: depz_sensor_sdk.bno055.regs.AxisRemap | str) -> None
```

Remap output axes for the board's mounting: an AxisRemap, or a
datasheet placement name "P0".."P7" (P1 = default).

#### Bno055.get_temperature_source

```python
get_temperature_source(self) -> depz_sensor_sdk.bno055.regs.TempSource
```

#### Bno055.set_temperature_source

```python
set_temperature_source(self, source: depz_sensor_sdk.bno055.regs.TempSource | int) -> None
```

#### Bno055.configure

```python
configure(self, mode: depz_sensor_sdk.bno055.regs.OprMode | int = <OprMode.NDOF: 12>, units: depz_sensor_sdk.bno055.regs.Units | None = None, axis_remap: depz_sensor_sdk.bno055.regs.AxisRemap | str | None = None, calibration: depz_sensor_sdk.bno055.regs.CalibrationProfile | None = None) -> None
```

The usual session setup: CONFIG → units → axis remap →
calibration profile → `mode`. In a fusion mode it returns once the
fusion outputs are live (~70 ms). Remembered for
restore_configuration().

#### Bno055.restore_configuration

```python
restore_configuration(self) -> None
```

Re-apply the last configure() — after reset_sensor(), or when
bridge_info().sensor_resets rose (the bridge's bus recovery pulses
nRESET and the sensor comes back in CONFIG mode). A running stream
keeps running across it.

#### Bno055.system_status

```python
system_status(self) -> depz_sensor_sdk.bno055.regs.SystemStatus
```

ST_RESULT, SYS_CLK_STATUS, SYS_STATUS, SYS_ERR (INT_STA skipped —
it clears on read).

#### Bno055.self_test

```python
self_test(self) -> depz_sensor_sdk.bno055.regs.SystemStatus
```

Built-in self-test (datasheet §3.9.2): CONFIG mode, SYS_TRIGGER
SELF_TEST, ~400 ms, then SYS_ERR = 3 and a cleared ST_RESULT bit on
failure. The operating mode is restored after. Not while streaming.

#### Bno055.calibration_status

```python
calibration_status(self) -> depz_sensor_sdk.bno055.regs.CalibStatus
```

CALIB_STAT: per-sensor 0..3. In NDOF the sensor calibrates in the
background; see the datasheet §3.11 for the motions each needs.

#### Bno055.read_calibration_profile

```python
read_calibration_profile(self) -> depz_sensor_sdk.bno055.regs.CalibrationProfile
```

Offsets and radii (0x55..0x6A). The sensor only exposes them in
CONFIG mode — the driver switches there and back.

#### Bno055.write_calibration_profile

```python
write_calibration_profile(self, profile: depz_sensor_sdk.bno055.regs.CalibrationProfile) -> None
```

Restore a stored profile (datasheet §3.11.5): CONFIG, write all 22
bytes, back to the previous mode. It is a starting point, not a lock:
the background calibration refines it as soon as fusion resumes —
measured on an uncalibrated magnetometer, NDOF rewrites the mag
radius at once and the gyro offsets within ~0.5 s. Read it back
without leaving CONFIG to verify the write itself.

#### Bno055.get_sic_matrix

```python
get_sic_matrix(self) -> tuple[int, ...]
```

Soft-iron compensation matrix, 9 × i16 row-major, 1.0 = 16384.

#### Bno055.set_sic_matrix

```python
set_sic_matrix(self, matrix: tuple[int, ...] = (16384, 0, 0, 0, 16384, 0, 0, 0, 16384)) -> None
```

#### Bno055.get_accel_config

```python
get_accel_config(self) -> depz_sensor_sdk.bno055.regs.AccelConfig
```

#### Bno055.set_accel_config

```python
set_accel_config(self, config: depz_sensor_sdk.bno055.regs.AccelConfig) -> None
```

Range / bandwidth / power of the accelerometer. Fusion modes
override it — effective in non-fusion modes only.

#### Bno055.get_gyro_config

```python
get_gyro_config(self) -> depz_sensor_sdk.bno055.regs.GyroConfig
```

#### Bno055.set_gyro_config

```python
set_gyro_config(self, config: depz_sensor_sdk.bno055.regs.GyroConfig) -> None
```

#### Bno055.get_mag_config

```python
get_mag_config(self) -> depz_sensor_sdk.bno055.regs.MagConfig
```

#### Bno055.set_mag_config

```python
set_mag_config(self, config: depz_sensor_sdk.bno055.regs.MagConfig) -> None
```

#### Bno055.unique_id

```python
unique_id(self) -> bytes
```

The chip's 16-byte unique id (page 1, 0x50..0x5F).

#### Bno055.get_interrupt_enable

```python
get_interrupt_enable(self) -> int
```

#### Bno055.set_interrupt_enable

```python
set_interrupt_enable(self, mask: int) -> None
```

INT_EN: which interrupt engines run (INT_* bits in regs).

#### Bno055.get_interrupt_mask

```python
get_interrupt_mask(self) -> int
```

#### Bno055.set_interrupt_mask

```python
set_interrupt_mask(self, mask: int) -> None
```

INT_MSK: which enabled interrupts drive the INT pin.

#### Bno055.set_interrupt_setting

```python
set_interrupt_setting(self, register: int, value: int) -> None
```

Write one motion-interrupt setting register (page 1, 0x11..0x1F:
thresholds, durations, axis selects — datasheet §3.8.2), as a raw
byte. Not while streaming.

#### Bno055.read_interrupt_status

```python
read_interrupt_status(self) -> int
```

INT_STA — which interrupts fired. Clears on read.

#### Bno055.clear_interrupt

```python
clear_interrupt(self) -> None
```

SYS_TRIGGER RST_INT: reset the interrupt status bits and the INT
pin (the bridge does this itself on an INT-triggered stream).

#### Bno055.read_sample

```python
read_sample(self, block: tuple[int, int] = (8, 46)) -> depz_sensor_sdk.bno055.Bno055Sample
```

Poll one register block (default the full 46-byte 0x08..0x35) and
decode it. Works alongside a stream.

#### Bno055.read_quaternion

```python
read_quaternion(self) -> tuple[float, float, float, float]
```

(w, x, y, z) — the cheapest orientation read (8 bytes).

#### Bno055.start_stream

```python
start_stream(self, period_ms: int = 10, block: tuple[int, int] = (8, 46), trigger: int = 0) -> None
```

Arm the bridge: read `block` every `period_ms` (TIMER) and push it.
Fusion runs at 100 Hz, so 10 ms is the useful floor; the 46-byte
block costs ~3.2 ms of bus in NDOF. TRIGGER_INT reads on the INT
edge instead (motion interrupts only on SW 03.11) with `period_ms`
as a missed-edge watchdog (0 = none). Replaces a running stream.

#### Bno055.stop_stream

```python
stop_stream(self) -> None
```

#### Bno055.streaming *(property)*

#### Bno055.close

```python
close(self) -> None
```

#### Bno055.port *(property)*

#### Bno055.closed *(property)*

#### Bno055.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Bno055.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Bno055.request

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

#### Bno055.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Bno055.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Bno055.get_device_name

```python
get_device_name(self) -> str
```

#### Bno055.get_software_name

```python
get_software_name(self) -> str
```

#### Bno055.get_serial_number

```python
get_serial_number(self) -> str
```

#### Bno055.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Bno055.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Bno055.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Bno055.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Bno055.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Bno055.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Bno055.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Bno055.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Bno055.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Bno055.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Bno055.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Bno055.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Bno055.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### Bno055Sample

```python
class Bno055Sample(*, timestamp_us: int, addr: int, raw: bytes, units: depz_sensor_sdk.bno055.regs.Units, accel: tuple[float, float, float] | None, mag: tuple[float, float, float] | None, gyro: tuple[float, float, float] | None, euler: tuple[float, float, float] | None, quaternion: tuple[float, float, float, float] | None, linear_accel: tuple[float, float, float] | None, gravity: tuple[float, float, float] | None, temperature: float | None, calibration: depz_sensor_sdk.bno055.regs.CalibStatus | None, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None) -> None
```

One decoded register block (streamed or polled).

Every channel is None when the block did not cover it; values are scaled
by the units the sensor was set to when the stream started (`units`).
In non-fusion modes Euler / quaternion / linear accel / gravity read
zero; in CONFIG mode everything does.

#### Bno055Sample.decode

```python
decode(timestamp_us: int, addr: int, data: bytes, units: depz_sensor_sdk.bno055.regs.Units) -> 'Bno055Sample'
```

### OprMode

```python
class OprMode(*values)
```

OPR_MODE (0x3D) bits 3:0.

#### OprMode.is_fusion *(property)*

#### OprMode.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### OprMode.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### OprMode.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### OprMode.to_bytes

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

#### OprMode.from_bytes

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

#### OprMode.as_integer_ratio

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

#### OprMode.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### Units

```python
class Units(*, accel_mg: bool = False, gyro_rps: bool = False, euler_rad: bool = False, temp_f: bool = False, android: bool = False) -> None
```

Output units. The default is SI-ish: m/s², dps, degrees, °C, Windows
orientation (UNIT_SEL = 0x00). The sensor's own power-on value is 0x80
(Android orientation), so a fresh sensor must be told.

#### Units.pack

```python
pack(self) -> int
```

#### Units.unpack *(classmethod)*

```python
unpack(cls, value: int) -> 'Units'
```

#### Units.accel_lsb *(property)*

#### Units.gyro_lsb *(property)*

#### Units.euler_lsb *(property)*

#### Units.temp_lsb *(property)*

### AxisRemap

```python
class AxisRemap(*, x: int = 0, y: int = 1, z: int = 2, x_negative: bool = False, y_negative: bool = False, z_negative: bool = False) -> None
```

Which physical axis feeds each output axis, and its sign.

`x = AXIS_Y` means "output X is the chip's Y axis". The sensor rejects a
mapping that uses one axis twice and silently keeps the old one, so
`pack()` refuses it instead.

#### AxisRemap.pack

```python
pack(self) -> tuple[int, int]
```

→ (AXIS_MAP_CONFIG, AXIS_MAP_SIGN).

#### AxisRemap.unpack *(classmethod)*

```python
unpack(cls, config: int, sign: int) -> 'AxisRemap'
```

#### AxisRemap.placement *(classmethod)*

```python
placement(cls, name: str) -> 'AxisRemap'
```

Datasheet §3.4 mounting presets P0..P7 (P1 is the default).

### CalibStatus

```python
class CalibStatus(*, system: int, gyro: int, accel: int, mag: int) -> None
```

CALIB_STAT (0x35): 0 = not calibrated … 3 = fully calibrated.

#### CalibStatus.unpack *(classmethod)*

```python
unpack(cls, value: int) -> 'CalibStatus'
```

#### CalibStatus.pack

```python
pack(self) -> int
```

#### CalibStatus.fully_calibrated *(property)*

### CalibrationProfile

```python
class CalibrationProfile(*, accel_offset: tuple[int, int, int], mag_offset: tuple[int, int, int], gyro_offset: tuple[int, int, int], accel_radius: int, mag_radius: int) -> None
```

Sensor offsets and radii, registers 0x55..0x6A (22 bytes, all i16 LE).

Read it after a full calibration (sensor in CONFIG mode), store it, and
write it back after every power-on reset to skip the calibration dance
(datasheet §3.11.5). Offsets are in the sensor's LSB — the value does not
depend on UNIT_SEL once written back.

#### CalibrationProfile.pack

```python
pack(self) -> bytes
```

#### CalibrationProfile.unpack *(classmethod)*

```python
unpack(cls, data: bytes) -> 'CalibrationProfile'
```

#### CalibrationProfile.to_dict

```python
to_dict(self) -> dict[str, typing.Any]
```

#### CalibrationProfile.from_dict *(classmethod)*

```python
from_dict(cls, d: Mapping[str, Any]) -> 'CalibrationProfile'
```

### PwrMode

```python
class PwrMode(*values)
```

PWR_MODE (0x3E) bits 1:0.

#### PwrMode.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### PwrMode.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### PwrMode.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### PwrMode.to_bytes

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

#### PwrMode.from_bytes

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

#### PwrMode.as_integer_ratio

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

#### PwrMode.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### TempSource

```python
class TempSource(*values)
```

TEMP_SOURCE (0x40) bits 1:0.

#### TempSource.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### TempSource.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### TempSource.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### TempSource.to_bytes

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

#### TempSource.from_bytes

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

#### TempSource.as_integer_ratio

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

#### TempSource.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### SystemStatus

```python
class SystemStatus(*, self_test: int, clk_status: int, status: int, error: int) -> None
```

ST_RESULT (0x36) + SYS_CLK_STATUS/SYS_STATUS/SYS_ERR (0x38..0x3A).
INT_STA (0x37) sits in between and clears on read, so it is not here.

#### SystemStatus.status_text *(property)*

#### SystemStatus.error_text *(property)*

#### SystemStatus.self_test_passed *(property)*

### AccelConfig

```python
class AccelConfig(*, range: int = 1, bandwidth: int = 3, power: int = 0) -> None
```

ACC_CONFIG (page 1, 0x08) as register codes: `range` indexes
ACC_RANGE_G, `bandwidth` ACC_BANDWIDTH_HZ, `power` ACC_POWER_NAMES.
Power-on value 0x0D = ±4 g, 62.5 Hz, normal.

#### AccelConfig.pack

```python
pack(self) -> int
```

#### AccelConfig.unpack *(classmethod)*

```python
unpack(cls, value: int) -> 'AccelConfig'
```

### GyroConfig

```python
class GyroConfig(*, range: int = 0, bandwidth: int = 7, power: int = 0) -> None
```

GYR_CONFIG_0/1 (page 1, 0x0A/0x0B): `range` indexes GYR_RANGE_DPS,
`bandwidth` GYR_BANDWIDTH_HZ, `power` GYR_POWER_NAMES. Power-on value
0x38/0x00 = 2000 dps, 32 Hz, normal.

#### GyroConfig.pack

```python
pack(self) -> bytes
```

#### GyroConfig.unpack *(classmethod)*

```python
unpack(cls, data: bytes) -> 'GyroConfig'
```

### MagConfig

```python
class MagConfig(*, rate: int = 3, mode: int = 1, power: int = 0) -> None
```

MAG_CONFIG (page 1, 0x09): `rate` indexes MAG_RATE_HZ, `mode`
MAG_OPR_NAMES, `power` MAG_POWER_NAMES. Power-on value 0x0B = 10 Hz,
regular, normal.

#### MagConfig.pack

```python
pack(self) -> int
```

#### MagConfig.unpack *(classmethod)*

```python
unpack(cls, value: int) -> 'MagConfig'
```

### RawBlock

```python
class RawBlock(*, accel: tuple[int, int, int] | None = None, mag: tuple[int, int, int] | None = None, gyro: tuple[int, int, int] | None = None, euler: tuple[int, int, int] | None = None, quaternion: tuple[int, int, int, int] | None = None, linear_accel: tuple[int, int, int] | None = None, gravity: tuple[int, int, int] | None = None, temperature: int | None = None, calib_stat: int | None = None) -> None
```

Raw register values found in one block read. A channel is None when the
window `addr..addr+len` does not cover it completely.

### decode_block

```python
decode_block(addr: int, data: bytes) -> depz_sensor_sdk.bno055.regs.RawBlock
```

Unpack whatever channels the register window starting at `addr` holds.

### FULL_BLOCK

`tuple` constant.

Built-in immutable sequence.

If no argument is given, the constructor returns an empty tuple.
If iterable is specified the tuple is initialized from iterable's items.

If the argument is a tuple, the return value is the same object.

### QUAT_BLOCK

`tuple` constant.

Built-in immutable sequence.

If no argument is given, the constructor returns an empty tuple.
If iterable is specified the tuple is initialized from iterable's items.

If the argument is a tuple, the return value is the same object.

### PLACEMENTS

`mappingproxy` constant.

Read-only proxy of a mapping.

### SIC_IDENTITY

`tuple` constant.

Built-in immutable sequence.

If no argument is given, the constructor returns an empty tuple.
If iterable is specified the tuple is initialized from iterable's items.

If the argument is a tuple, the return value is the same object.

### I2C_ERROR_NAMES

`mappingproxy` constant.

Read-only proxy of a mapping.

### Bno055Info

```python
class Bno055Info(*, i2c_addr: int, chip_id: int, acc_id: int, mag_id: int, gyr_id: int, sw_rev: int, bl_rev: int, initialized: int, int_level: int, int_edges: int, read_min_us: int, read_max_us: int, read_avg_us: int, tx_dropped: int, i2c_errors: int, slots_skipped: int, bus_recoveries: int, last_i2c_error: int, sensor_resets: int, loop_max_us: int) -> None
```

RPT_BNO_INFO — sensor identity (registers 0x00..0x06) plus bridge
diagnostics. Counters wrap silently; watch increments, not absolute
values. `i2c_errors` is cleared by every successful reset handshake, the
read timings and `slots_skipped` at START_STREAM. A rising `sensor_resets` means the
bridge pulsed nRESET to recover the bus: the sensor is back in CONFIG
mode and the host must restore its configuration.

#### Bno055Info.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'Bno055Info'
```

#### Bno055Info.ids_ok *(property)*

#### Bno055Info.sw_rev_text *(property)*

Sensor firmware revision as Bosch writes it: 0x0311 → "03.11".
