# TMF8829 (dToF) — API reference

The public API for the TMF8829 (dToF) sensor. Discovery, device-base,
transport and other cross-sensor symbols shared by every sensor
live in the [top-level API reference](../api.md).

Generated from the docstrings — edit them in the source, not
this file.

## Contents

- **TMF8829 (dToF)**: [`Tmf8829`](#tmf8829), [`Tmf8829Config`](#tmf8829config), [`Tmf8829Measurement`](#tmf8829measurement), [`Tmf8829Error`](#tmf8829error), [`Tmf8829InterruptEvent`](#tmf8829interruptevent), [`PixelResults`](#pixelresults), [`FrameInfo`](#frameinfo), [`FrameTime`](#frametime), [`HistogramFrame`](#histogramframe), [`MeasurementBuilder`](#measurementbuilder), [`SensorClock`](#sensorclock), [`CaptureTimer`](#capturetimer), [`PRESETS`](#presets), [`CFG_FIELDS`](#cfg_fields), [`FP_GRID`](#fp_grid), [`FT_NAMES`](#ft_names), [`cfg_get`](#cfg_get), [`cfg_set`](#cfg_set), [`config_fields`](#config_fields), [`distance_mm`](#distance_mm), [`flag_names`](#flag_names), [`merge_halves`](#merge_halves), [`parse_frame`](#parse_frame), [`parse_results`](#parse_results), [`FIRMWARE_LOAD_ADDR`](#firmware_load_addr), [`firmware_image`](#firmware_image), [`Tmf8829Info`](#tmf8829info)

## TMF8829 (dToF)

### Tmf8829

```python
class Tmf8829(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

TMF8829 ToF device (8×8 … 48×32 zones, up to 4 peaks per zone,
histograms). `init()` downloads the 14.4 KB sensor firmware (~0.15 s),
`configure(preset, …)` writes the config page, `start()` streams
measurements to `measurements`, `stop()` ends it.

The sensor's EN pin is wired high: there is no sleep, and recovery from
any state is `init()` (it starts with a soft reset).

#### Tmf8829.measurements *(attribute)*

```python
measurements: Stream[Tmf8829Measurement]
```

The measurement stream: `measurements.on(cb)` subscribes (reader-thread
context; don't block), `measurements(maxsize)` iterates (bounded,
drop-oldest, subscribes immediately — call before or after `start()`),
`measurements.next(timeout)` waits for one; `dropped_counts` and
`parse_errors` (a FRAME chunk or EVENT shorter than its header, reset by
`start()`; `frame_parse_errors` adds the builder's) are its counters.

#### Tmf8829.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Tmf8829.read_registers

```python
read_registers(self, addr: int, length: int) -> bytes
```

Read `length` bytes from `addr` in ≤1024-byte requests; reads that
reach the FIFO port 0xFF stay there (the sensor does not auto-increment it).
A reply shorter or longer than asked raises `DepzError`.

#### Tmf8829.read_register

```python
read_register(self, addr: int) -> int
```

#### Tmf8829.write_registers

```python
write_registers(self, addr: int, data: bytes, progress: Callable[[int, int], NoneType] | None = None) -> None
```

Write `data` from `addr` in ≤1023-byte requests (writes to 0xFF stay at 0xFF).

#### Tmf8829.write_register

```python
write_register(self, addr: int, value: int) -> None
```

Write one register; a `value` outside 0..255 is refused (`ValueError`).

#### Tmf8829.sensor_state

```python
sensor_state(self) -> dict[str, int]
```

Raw host-interface registers, for diagnostics.

#### Tmf8829.get_bridge_info

```python
get_bridge_info(self) -> depz_sensor_sdk.protocol.tmf8829.Tmf8829Info
```

Bridge counters (never touches the sensor, safe mid-stream).

#### Tmf8829.init

```python
init(self, *, progress: Callable[[int, int], NoneType] | None = None) -> tuple[str, int]
```

Bring the sensor from any state to its running RAM application:
soft reset, bootloader, firmware download, start. Returns
(application version, sensor serial). Stops a running stream first.
`progress(done, total)` tracks the image download.

#### Tmf8829.config_page

```python
config_page(self) -> bytes
```

LOAD_CONFIG_PAGE → the 190-byte page 0x22..0xDF now in the sensor.

#### Tmf8829.configure

```python
configure(self, preset: str = '8x8', *, period_ms: int = 33, kilo_iterations: int | None = None, nr_peaks: int = 1, signal_strength: bool = False, noise_strength: bool = False, xtalk: bool = False, histograms: bool = False, ref_frame: bool = False, fields: dict[str, int] | None = None) -> depz_sensor_sdk.tmf8829.Tmf8829Config
```

Load `preset` and write the config page. Every field a preset does
not reset is written (contract 14 §4), so the result never depends on
an earlier config. `fields` sets any other page field by name.
Raises `Tmf8829Error` when the sensor refuses the page (e.g.
ERR_CONFIG_RESULT_SIZE: the result format is too big for the grid)
or a written field does not read back. Not while streaming.

#### Tmf8829.config *(property)*

The last `configure()` result (None after `init()`).

#### Tmf8829.streaming *(property)*

#### Tmf8829.start

```python
start(self) -> None
```

MEASURE with the bridge stream armed. Configures the default 8x8
preset first when `configure()` was not called since `init()`. A no-op
while streaming — on an open device: a lost one says so (contract 07 §3).

#### Tmf8829.stop

```python
stop(self) -> None
```

Sensor STOP, then the bridge stream (the frames already queued
drain). The bad-header event a STOP raises mid histogram dump is
expected and swallowed.

#### Tmf8829.close

```python
close(self) -> None
```

#### Tmf8829.frames_dropped *(property)*

Frames the bridge dropped (frame_seq gaps) in this stream.

#### Tmf8829.frames_discarded *(property)*

Frames lost to reassembly (incomplete, out-of-order chunks) in this stream.

#### Tmf8829.frame_parse_errors *(property)*

Reports of this class dropped because they failed to decode: a
FRAME chunk or EVENT shorter than its header (contract 07 §2), or a
frame the builder could not parse. Reset by `start()`.

#### Tmf8829.clock_ratio_q16 *(property)*

Current sensor-vs-board clock ratio in Q16 (contract 14 §5; nominal
8 << 16 = 8 µs per SYSTICK), for diagnostics.

#### Tmf8829.port *(property)*

#### Tmf8829.closed *(property)*

#### Tmf8829.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Tmf8829.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Tmf8829.request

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

#### Tmf8829.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Tmf8829.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Tmf8829.get_device_name

```python
get_device_name(self) -> str
```

#### Tmf8829.get_software_name

```python
get_software_name(self) -> str
```

#### Tmf8829.get_serial_number

```python
get_serial_number(self) -> str
```

#### Tmf8829.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Tmf8829.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Tmf8829.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Tmf8829.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Tmf8829.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Tmf8829.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Tmf8829.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Tmf8829.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Tmf8829.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Tmf8829.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Tmf8829.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Tmf8829.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Tmf8829.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### Tmf8829Config

```python
class Tmf8829Config(*, preset: str, page: bytes, histograms: bool, ref_frame: bool, fields: dict[str, int] = <factory>) -> None
```

The config written by `configure()`, as read back from the sensor.

#### Tmf8829Config.grid *(property)*

(rows, cols) of a measurement.

### Tmf8829Measurement

```python
class Tmf8829Measurement(*, timestamp_us: int, flags: int, fp_mode: int, f_number: int, results: depz_sensor_sdk.tmf8829.frames.PixelResults, distance_mm: numpy.ndarray | None, frames: list[depz_sensor_sdk.tmf8829.frames.FrameInfo], times: list[depz_sensor_sdk.tmf8829.clock.FrameTime], histograms: list[depz_sensor_sdk.tmf8829.frames.HistogramFrame] = <factory>, ref_frames: list[bytes] = <factory>, problems: list[str] = <factory>, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None) -> None
```

One measurement: its results frame (8x8, 16x16) or both half-frames
(32x32, 48x32) merged, with the histogram / ref-SPAD frames before it.

`distance_mm` is [peaks, rows, cols], clock-corrected, in mm (None when
the result format has no peaks). `results` keeps the raw sensor integers.
`problems` lists what went wrong since the previous measurement.

#### Tmf8829Measurement.shape *(property)*

(rows, cols) of the full focal plane.

#### Tmf8829Measurement.peaks *(property)*

#### Tmf8829Measurement.temperature_c *(property)*

Sensor die temperature (header byte 0), °C.

### Tmf8829Error

```python
class Tmf8829Error
```

The sensor refused or did not answer (bootloader / application status).

#### Tmf8829Error.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### Tmf8829Error.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### Tmf8829InterruptEvent

```python
class Tmf8829InterruptEvent(*, event: depz_sensor_sdk.protocol.tmf8829.Tmf8829Event) -> None
```

RPT_TMF_EVENT that is not an expected stop artefact: a MOTION /
PROXIMITY interrupt (code 0) or a refused frame header (code 1 — the
sensor is lost, run `init()` again).

### PixelResults

```python
class PixelResults(*, peaks: int, distance: numpy.ndarray | None, snr: numpy.ndarray | None, signal: numpy.ndarray | None, noise: numpy.ndarray | None, xtalk: numpy.ndarray | None) -> None
```

Decoded results of one frame or of a merged measurement.

`distance`, `snr`, `signal` are [peaks, rows, cols]; `noise`, `xtalk`
[rows, cols]. Raw sensor integers: distance in 0.25 mm (or mm with the
footer flag), not yet clock-corrected. Absent fields are None.

#### PixelResults.shape *(property)*

### FrameInfo

```python
class FrameInfo(*, fifo_status: int, systick: int, id: int, layout: int, payload: int, f_number: int, temperature: tuple[int, int, int], bdv: int, ref_pos: tuple[int, int], t0_integration: int, t1_integration: int, frame_status: int, reserved: int, eof: int, size: int) -> None
```

Pre-header, header and footer of one frame (any kind).

#### FrameInfo.kind *(property)*

FID_RESULTS, FID_HISTOGRAMS or FID_REF_SPAD.

#### FrameInfo.fp_mode *(property)*

#### FrameInfo.is_second_half *(property)*

#### FrameInfo.distance_in_mm *(property)*

#### FrameInfo.problems

```python
problems(self) -> list[str]
```

What is wrong with the frame, human-readable; empty when fine.

### FrameTime

```python
class FrameTime(*, timestamp_us: int, flags: int, t1_len_us: int, t0_us: int, t1_us: int, edge_us: int, pair_us: int, ratio_q16: int) -> None
```

Capture time of one results frame, MCU µs.

### HistogramFrame

```python
class HistogramFrame(*, info: depz_sensor_sdk.tmf8829.frames.FrameInfo, raw: bytes) -> None
```

A raw histogram frame (25 377 B); decoding the bins is left to the
caller (ams histogram layout).

#### HistogramFrame.data *(property)*

### MeasurementBuilder

```python
class MeasurementBuilder() -> None
```

Histogram frames between two results frames belong to the second; a
ref-SPAD frame comes right before its results frame (each half-frame has
its own). 32x32/48x32: the first half (layout 0x40 clear) holds the even
rows. Call `reset()` at the start of every stream: the clock model and
T1 are per stream.

#### MeasurementBuilder.reset

```python
reset(self) -> None
```

#### MeasurementBuilder.add

```python
add(self, raw: bytes, timestamp_us: int, edge_us: int = 0) -> depz_sensor_sdk.tmf8829.builder.Tmf8829Measurement | None
```

One frame with the MCU time of its header read and its INT edge
(0 = none) → the measurement it completes, or None.

### SensorClock

```python
class SensorClock() -> None
```

Sensor SYSTICK (125 kHz) → MCU µs, fed one clock pair per frame (the
MCU time of the header read and the pre-header SYSTICK sampled by it).
The ratio is taken over a sliding 1..2 s window, first after 200 ms; it
is also the distance correction (ams tmf8829ClockCorrection).

#### SensorClock.reset

```python
reset(self) -> None
```

#### SensorClock.ratio *(property)*

MCU/sensor clock ratio (≈ 1.015): distances are scaled by it.

#### SensorClock.add

```python
add(self, us: int, tick: int) -> int
```

Add a pair → FT_CLOCK_RESET if it does not fit the model (which then
restarts from it), else 0.

#### SensorClock.to_us

```python
to_us(self, pair_us: int, pair_tick: int, tick: int) -> int
```

SYSTICK `tick` → MCU µs through the pair (pair_us, pair_tick).

### CaptureTimer

```python
class CaptureTimer(clock: depz_sensor_sdk.tmf8829.clock.SensorClock) -> None
```

When a results frame was captured. A results frame is N equal
sub-integrations back to back; the footer has the SYSTICK of the start of
the first (t0) and of the last (t1). The window is [t0, t1 + T1], T1 the
stream's shortest (t1 − t0)/(N − 1); its centre is the frame time.

#### CaptureTimer.reset

```python
reset(self) -> None
```

#### CaptureTimer.histograms

```python
histograms(self) -> None
```

A histogram frame was seen in the stream.

#### CaptureTimer.results

```python
results(self, fp_mode: int, systick: int, t0_tick: int, t1_tick: int, pair_us: int, edge_us: int, flags: int) -> depz_sensor_sdk.tmf8829.clock.FrameTime
```

#### CaptureTimer.results_frame

```python
results_frame(self, f: depz_sensor_sdk.tmf8829.frames.FrameInfo, pair_us: int, edge_us: int, flags: int) -> depz_sensor_sdk.tmf8829.clock.FrameTime
```

### PRESETS

`mappingproxy` constant.

Read-only proxy of a mapping.

### CFG_FIELDS

`mappingproxy` constant.

Read-only proxy of a mapping.

### FP_GRID

`mappingproxy` constant.

Read-only proxy of a mapping.

### FT_NAMES

`mappingproxy` constant.

Read-only proxy of a mapping.

### cfg_get

```python
cfg_get(page: bytes | bytearray, name: str) -> int
```

### cfg_set

```python
cfg_set(page: bytearray, name: str, value: int) -> None
```

### config_fields

```python
config_fields(page: bytes | bytearray) -> dict[str, int]
```

Every named field of a config page.

### distance_mm

```python
distance_mm(results: depz_sensor_sdk.tmf8829.frames.PixelResults, ratio: float, in_mm: bool) -> numpy.ndarray | None
```

Raw distances → mm, clock-corrected (×ratio; ÷4 for 0.25 mm units).

### flag_names

```python
flag_names(flags: int) -> list[str]
```

### merge_halves

```python
merge_halves(first: depz_sensor_sdk.tmf8829.frames.PixelResults, second: depz_sensor_sdk.tmf8829.frames.PixelResults) -> depz_sensor_sdk.tmf8829.frames.PixelResults
```

32x32/48x32: the first half-frame holds the even rows, the second the odd ones.

### parse_frame

```python
parse_frame(raw: bytes) -> depz_sensor_sdk.tmf8829.frames.FrameInfo
```

### parse_results

```python
parse_results(raw: bytes, info: depz_sensor_sdk.tmf8829.frames.FrameInfo | None = None) -> depz_sensor_sdk.tmf8829.frames.PixelResults
```

Pixel results of one results frame, row-major.

### FIRMWARE_LOAD_ADDR

`int` constant.

int(x, base=10) -> integer

Convert a number or string to an integer, or return 0 if no arguments
are given.  If x is a number, return x.__int__().  For floating-point
numbers, this truncates towards zero.

If x is not a number or if base is given, then x must be a string,
bytes, or bytearray instance representing an integer literal in the
given base.  The literal can be preceded by '+' or '-' and be surrounded
by whitespace.  The base defaults to 10.  Valid bases are 0 and 2-36.
Base 0 means to interpret the base from the string as an integer
iteral.
>>> int('0b100', base=0)
4

### firmware_image

```python
firmware_image() -> bytes
```

The sensor firmware image downloaded by `init()` (14 444 B).

### Tmf8829Info

```python
class Tmf8829Info(*, int_edges: int, frames: int, frames_aborted: int, frame_errors: int, spi_timeouts: int, int_level: int, streaming: bool, int_mask: int, last_int_status: int, last_fifo_status: int) -> None
```

RPT_TMF_INFO: bridge state only, the sensor is never touched. Carries
no echoed command byte. `int_edges` runs from MCU power-up; the frame
counters restart at TMF_START_STREAM.

#### Tmf8829Info.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'Tmf8829Info'
```
