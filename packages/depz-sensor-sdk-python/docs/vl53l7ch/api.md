# VL53L7CH (ToF + CNH) — API reference

The public API for the VL53L7CH (ToF + CNH) sensor. Discovery, device-base,
transport and other cross-sensor symbols shared by every sensor
live in the [top-level API reference](../api.md).

This class subclasses the VL53L7CX and inherits its whole surface —
see the [VL53L7CX API reference](../vl53l7cx/api.md) (and, for
everything shared with the VL53L8, the
[VL53L8CX API reference](../vl53l8cx/api.md)).

Generated from the docstrings — edit them in the source, not
this file.

## Contents

- **VL53L7CH (ToF + CNH)**: [`Vl53l7ch`](#vl53l7ch), [`CnhConfig`](#cnhconfig)

## VL53L7CH (ToF + CNH)

### Vl53l7ch

```python
class Vl53l7ch(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

VL53L7CH ToF device: the VL53L7CX superset. `init()` downloads the CH
firmware blob (VL53LMZ ULD 2.0.16, the same blob as VL53L8CH) and adds
Compact-Network-Histogram output (`configure_cnh`). CNH frames up to
~7.6 KB stream in chunks (≤ 8192 B total).

#### Vl53l7ch.frames *(attribute)*

```python
frames: Stream[Vl53l8Frame]
```

The parsed-frame stream: `frames.on(cb)` subscribes (reader-thread
context; don't block), `frames(maxsize)` iterates (bounded, drop-oldest,
subscribes immediately — call before or after `start_ranging()`),
`frames.next(timeout)` waits for one; `dropped_counts` and `parse_errors`
(frames ULD parsing refused: corrupt frame, bad size — distinct from
`reassembler_discards`) are its counters.

#### Vl53l7ch.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Vl53l7ch.configure_cnh

```python
configure_cnh(self, config: depz_sensor_sdk.vl53l8.cnh.CnhConfig) -> None
```

Arm the CNH histogram block for the next start_ranging(). CH only —
this method does not exist on Vl53l8cx.

CNH and the motion indicator share one DCI struct (0xBFAC): this
disarms the motion indicator (frames carry no `.motion`).

#### Vl53l7ch.cnh_config *(property)*

The CNH config armed by :meth:`configure_cnh`, or ``None``.
Recorders read this to persist decode parameters next to raw blocks.

#### Vl53l7ch.init

```python
init(self, *, progress: Callable[[str], NoneType] | None = None, write_progress: Callable[[int, int], NoneType] | None = None) -> None
```

Initialize the sensor: firmware blob download + default config.

Refuses non-L5/L7 silicon. After the sensor firmware runs, its
`module_type` tells L5 (MZ) from L7 (MZEVO); a mismatch with this
class (a board labelled L7 carrying an L5, or vice versa) is reported
as a warning — ranging still works, since the blob is shared.

#### Vl53l7ch.module_type *(property)*

Sensor module type read at init(): MODULE_TYPE_MZ (0) = VL53L5CX,
MODULE_TYPE_MZEVO (1) = VL53L7CX/CH. None before init().

#### Vl53l7ch.get_bridge_info

```python
get_bridge_info(self) -> depz_sensor_sdk.protocol.vl53l7.Vl53l7Info
```

Bridge counters and pin levels (never touches the sensor). Read it
before and after a run, not during one: each call takes the bus from
the stream and can itself cost a frame.

#### Vl53l7ch.set_i2c_speed_khz

```python
set_i2c_speed_khz(self, khz: int) -> int
```

Set the sensor-bus SCL frequency; the board snaps to the nearest of
100, 200, 400, 500 … 1000 kHz. Returns the value now in effect. Raises
`BusyError` mid-transfer — stop ranging first.

#### Vl53l7ch.pin_ctrl

```python
pin_ctrl(self, action: int) -> None
```

Drive the sensor's LPn / I2C_RST pins (`PinAction`). LPN_OFF and
SOFT_CYCLE drop the sensor's state: run `init()` again afterwards.

#### Vl53l7ch.xtalk_calibration_failed *(property)*

True when the last calibrate_xtalk() found nothing to calibrate (ST
XTALK_FAILED: "coverglass too good") — the sensor keeps its default
xtalk data.

#### Vl53l7ch.uld *(property)*

The underlying ULD driver (escape hatch for advanced DCI access).

unstable — not covered by the 1.0 freeze.

#### Vl53l7ch.variant *(property)*

'cx' | 'ch' (valid after init()).

#### Vl53l7ch.is_alive

```python
is_alive(self) -> bool
```

True when the sensor answers with its own silicon ids (a bus
error or a foreign id: False).

#### Vl53l7ch.get_resolution

```python
get_resolution(self) -> int
```

Active zone count: 16 (4×4) or 64 (8×8).

#### Vl53l7ch.set_resolution

```python
set_resolution(self, zones: int) -> None
```

Select the zone grid: RESOLUTION_4X4 (16) or RESOLUTION_8X8 (64).
Not while ranging.

#### Vl53l7ch.get_ranging_frequency_hz

```python
get_ranging_frequency_hz(self) -> int
```

Configured ranging frequency in Hz.

#### Vl53l7ch.set_ranging_frequency_hz

```python
set_ranging_frequency_hz(self, hz: int) -> None
```

Set the ranging frequency in Hz. Not while ranging.

At least 2 Hz on the VL53L8 (below that the sensor never enters its
ranging loop and streams nothing, contract 04), 1 Hz on L5/L7; at
most 60 Hz at 4×4 and 15 Hz at 8×8 (contract 11 §3) — judged by the
resolution last set or read through this class (4×4 after init).
Refused host-side, nothing reaches the bus.

#### Vl53l7ch.get_ranging_mode

```python
get_ranging_mode(self) -> int
```

RANGING_MODE_CONTINUOUS or RANGING_MODE_AUTONOMOUS.

#### Vl53l7ch.set_ranging_mode

```python
set_ranging_mode(self, mode: int) -> None
```

Set CONTINUOUS (free-running) or AUTONOMOUS (integrate-then-idle)
ranging. Not while ranging.

#### Vl53l7ch.get_integration_time_ms

```python
get_integration_time_ms(self) -> int
```

Configured integration time in ms.

#### Vl53l7ch.set_integration_time_ms

```python
set_integration_time_ms(self, ms: int) -> None
```

Set the integration time, 2–1000 ms. Autonomous mode only (no
effect in continuous ranging). Not while ranging.

#### Vl53l7ch.get_sharpener_percent

```python
get_sharpener_percent(self) -> int
```

Configured edge-sharpener strength, 0–99 %.

#### Vl53l7ch.set_sharpener_percent

```python
set_sharpener_percent(self, pct: int) -> None
```

Set the edge sharpener, 0–99 % (0 disables). Not while ranging.

#### Vl53l7ch.get_target_order

```python
get_target_order(self) -> int
```

TARGET_ORDER_CLOSEST or TARGET_ORDER_STRONGEST.

#### Vl53l7ch.set_target_order

```python
set_target_order(self, order: int) -> None
```

Order multi-target zones by CLOSEST or STRONGEST return. Not while
ranging.

#### Vl53l7ch.get_power_mode

```python
get_power_mode(self) -> int
```

POWER_MODE_SLEEP/WAKEUP/DEEP_SLEEP (uld constants).

#### Vl53l7ch.set_power_mode

```python
set_power_mode(self, mode: int) -> None
```

Enter sleep / wake / deep-sleep. Not while ranging. Waking from
DEEP_SLEEP re-downloads the firmware blob (init()).

#### Vl53l7ch.get_xtalk_margin

```python
get_xtalk_margin(self) -> int
```

Xtalk margin, whole kcps/SPAD (as ST).

#### Vl53l7ch.set_xtalk_margin

```python
set_xtalk_margin(self, margin_kcps: int) -> None
```

Xtalk margin, a whole number of kcps/SPAD, 0..10000 (as ST).

#### Vl53l7ch.calibrate_xtalk

```python
calibrate_xtalk(self, reflectance_percent: int, nb_samples: int, distance_mm: int) -> None
```

Run on-device crosstalk calibration against a flat target at
`distance_mm` with the given `reflectance_percent` (1..99) averaging
`nb_samples` (1..16). The result is captured into the xtalk buffer;
read it back with get_caldata_xtalk(). Blocks several seconds.

#### Vl53l7ch.get_caldata_xtalk

```python
get_caldata_xtalk(self) -> bytes
```

Read back the 776-byte xtalk calibration blob (save/restore).

#### Vl53l7ch.set_caldata_xtalk

```python
set_caldata_xtalk(self, blob: bytes) -> None
```

Restore a previously saved 776-byte xtalk calibration blob.

#### Vl53l7ch.get_detection_thresholds_enable

```python
get_detection_thresholds_enable(self) -> int
```

#### Vl53l7ch.set_detection_thresholds_enable

```python
set_detection_thresholds_enable(self, enabled: bool) -> None
```

#### Vl53l7ch.get_detection_thresholds

```python
get_detection_thresholds(self) -> list[depz_sensor_sdk.vl53l8.uld.DetectionThreshold]
```

#### Vl53l7ch.set_detection_thresholds

```python
set_detection_thresholds(self, thresholds: list[depz_sensor_sdk.vl53l8.uld.DetectionThreshold]) -> None
```

Program the 64 detection thresholds (interrupt-on-threshold). Each
entry is a dict: low_thresh, high_thresh, measurement, type, zone_num,
operation (see uld THRESH_* constants).

#### Vl53l7ch.set_detection_thresholds_auto_stop

```python
set_detection_thresholds_auto_stop(self, auto_stop: bool) -> None
```

#### Vl53l7ch.configure_motion_indicator

```python
configure_motion_indicator(self, distance_min_mm: int = 400, distance_max_mm: int = 1500) -> depz_sensor_sdk.vl53l8.uld.MotionConfig
```

Enable the motion indicator over [distance_min_mm, distance_max_mm]
and surface motion output in each frame's `.motion`. Returns the
underlying uld MotionConfig for advanced tuning.

On CH firmware the motion indicator and CNH share one DCI struct
(0xBFAC): this disarms CNH (`cnh_config` → None, no `cnh_raw`).

#### Vl53l7ch.start_ranging

```python
start_ranging(self) -> None
```

Configure the output list, start the sensor and the MCU stream.

#### Vl53l7ch.stop_ranging

```python
stop_ranging(self) -> None
```

#### Vl53l7ch.ranging *(property)*

#### Vl53l7ch.reassembler_discards *(property)*

Chunked frames discarded by the reassembler (gaps / offset errors).
Distinct from `frames.parse_errors` (ULD parsing failed).

#### Vl53l7ch.close

```python
close(self) -> None
```

#### Vl53l7ch.port *(property)*

#### Vl53l7ch.closed *(property)*

#### Vl53l7ch.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Vl53l7ch.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Vl53l7ch.request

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

#### Vl53l7ch.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Vl53l7ch.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Vl53l7ch.get_device_name

```python
get_device_name(self) -> str
```

#### Vl53l7ch.get_software_name

```python
get_software_name(self) -> str
```

#### Vl53l7ch.get_serial_number

```python
get_serial_number(self) -> str
```

#### Vl53l7ch.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Vl53l7ch.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Vl53l7ch.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Vl53l7ch.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Vl53l7ch.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Vl53l7ch.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Vl53l7ch.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Vl53l7ch.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Vl53l7ch.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Vl53l7ch.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Vl53l7ch.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Vl53l7ch.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Vl53l7ch.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### CnhConfig

```python
class CnhConfig() -> None
```

Mirror of VL53LMZ_Motion_Configuration plus the helpers that fill it.
Build with init_config()/create_agg_map(), check size with
required_memory(), then pack() the 156-byte struct for cnh_send_config.

#### CnhConfig.init_config

```python
init_config(self, start_bin: int, num_bins: int, sub_sample: int) -> None
```

start_bin: first device-histogram bin; num_bins: CNH bins;
sub_sample: bins of the device histogram summed per CNH bin.

#### CnhConfig.create_agg_map

```python
create_agg_map(self, resolution: int, start_x: int, start_y: int, merge_x: int, merge_y: int, cols: int, rows: int) -> None
```

Map device zones to CNH aggregates. resolution: 16 (4x4) or 64 (8x8)
— must match the value passed to set_resolution().

#### CnhConfig.required_memory

```python
required_memory(self) -> int
```

On-device CNH buffer size in bytes for this config. Raises if the
config is blank or the size exceeds CNH_MAX_DATA_BYTES.

#### CnhConfig.min_max_distance_mm

```python
min_max_distance_mm(self) -> tuple[int, int]
```

(min, max) target distance, in mm, fully captured by the histogram.

#### CnhConfig.bin_center_mm

```python
bin_center_mm(self, bin_idx: int) -> float
```

Distance (mm) at the centre of CNH histogram bin `bin_idx`.

#### CnhConfig.pack

```python
pack(self) -> bytes
```
