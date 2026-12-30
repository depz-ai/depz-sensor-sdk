# VL53L4CX (ToF) — API reference

The public API for the VL53L4CX (ToF) sensor. Discovery, device-base,
transport and other cross-sensor symbols shared by every sensor
live in the [top-level API reference](../api.md).

`Vl53l4cx` fixes the product on the family class `Vl53lx`; the family
surface (`Vl53lx`, `Vl53lxMeasurement`, constants) follows it and
is identical on every VL53L0X / L1CX / L1CB / L3CX / L4CX page.

Generated from the docstrings — edit them in the source, not
this file.

## Contents

- **VL53L4CX (ToF)**: [`Vl53l4cx`](#vl53l4cx), [`Vl53lx`](#vl53lx), [`Vl53lxMeasurement`](#vl53lxmeasurement), [`Target`](#target), [`Vl53Error`](#vl53error), [`ProtocolError`](#protocolerror), [`PRODUCTS`](#products), [`DRIVER_KINDS`](#driver_kinds), [`PLOTTABLE_STATUSES`](#plottable_statuses), [`primary_target`](#primary_target), [`plot_distances`](#plot_distances), [`Vl53lxInfo`](#vl53lxinfo)

## VL53L4CX (ToF)

### Vl53l4cx

```python
class Vl53l4cx(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

VL53L4CX (6 m): the histogram driver only — to run it light, borrow a
sibling's with ``init(product="VL53L4CD")`` (~1.4 m, full calibrations).

#### Vl53l4cx.measurements *(attribute)*

```python
measurements: Stream[Vl53lxMeasurement]
```

The measurement stream: `measurements.on(cb)` subscribes (reader-thread
context; don't block), `measurements(maxsize)` iterates (bounded,
drop-oldest, subscribes immediately — call before or after
`start_ranging()`), `measurements.next(timeout)` waits for one;
`dropped_counts` and `parse_errors` (reports the driver failed to decode)
are its counters.

#### Vl53l4cx.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Vl53l4cx.board_name *(property)*

The board's device name (bootloader metablock), e.g.
``DEPZ ToF Sensor VL53L4CX USB v2.1 TEXAMPLE03``.

#### Vl53l4cx.detected *(property)*

The product the device name carries, or None on an unstamped
board (then pass ``product=`` to init).

#### Vl53l4cx.product *(property)*

The product init() bound (None before init).

#### Vl53l4cx.driver_kind *(property)*

#### Vl53l4cx.driver *(property)*

The ULD port in use — escape hatch for product-specific calls
(L0X reference SPADs, L1 distance modes by register...).

unstable — not covered by the 1.0 freeze.

#### Vl53l4cx.initialized *(property)*

#### Vl53l4cx.driver_kinds

```python
driver_kinds(self, product: str | None = None) -> tuple[str, ...]
```

The driver kinds a product has (default: this board's).

#### Vl53l4cx.init

```python
init(self, driver: str | None = None, *, product: str | None = None) -> None
```

Bind the (product, driver kind) pair and initialise the sensor.

`product` defaults to this class's product, else the board's device
name; `driver` defaults to the product's first kind in DRIVER_KINDS
order (``uld``, else ``ulp``, else ``histogram``). A pair the table has
no row for raises NotImplementedError naming what the product has.

#### Vl53l4cx.identify_product

```python
identify_product(self) -> dict[str, typing.Any]
```

Everything about what is connected (needs init()). `model_id_ok`
is a cross-check only: L1CX/L1CB and L4CD/L4CX share their ids.
(Until 0.7.0 this was `identify()`, which now is the base class's
parsed firmware name, as on every device.)

#### Vl53l4cx.notes

```python
notes(self) -> list[str]
```

The lines a UI should show about the chosen pair: product named by
hand, a borrowed driver, a pair that reaches less than the board is
rated for, the driver's caveat.

#### Vl53l4cx.supports

```python
supports(self, group: str) -> bool
```

Whether this product/driver serves an optional capability group:
mode, timing, offset, calib_offset, xtalk, calib_xtalk, thresholds,
signal_thresh, sigma_thresh, roi, temp_update, refspad.

#### Vl53l4cx.modes *(property)*

Named ranging modes, first = what init leaves; () if none.

#### Vl53l4cx.xshut

```python
xshut(self, action: int) -> None
```

Drive XSHUT: XSHUT_OFF / XSHUT_ON / XSHUT_RESET (1 ms pulse + 5 ms
wait; the host confirms the boot). OFF and RESET stop the stream; the
sensor then holds none of the configuration — init() again.

#### Vl53l4cx.bridge_info

```python
bridge_info(self) -> depz_sensor_sdk.protocol.vl53lx.Vl53lxInfo
```

RPT_VL53_INFO — the bridge's own counters and settings; touches no
sensor register, safe while streaming.

#### Vl53l4cx.configure

```python
configure(self, budget_ms: int = 50, inter_ms: int = 0, mode: str | None = None, offset_mm: int | None = None, xtalk_kcps: int | None = None, signal_kcps: int | None = None) -> None
```

Re-initialise the sensor and apply a ranging configuration.

The re-init is deliberate: it is the only way to know what the
configuration registers hold, and it puts the bus at the product's
ceiling. `mode` (one of `modes`) goes on before the budget — a mode
change rewrites the timing. `offset_mm` / `xtalk_kcps` re-apply a stored
calibration (the sensor keeps those only until a reset).
`signal_kcps` replaces the blob's signal threshold — the re-init puts
it back to the default, so a lowered one goes here rather than in a
`set_signal_threshold_kcps()` before configure: frames past the default
threshold come back status 2 with the distance right (L1 long at ~4 m,
a light driver borrowed onto a die without the lens it was tuned for).
`inter_ms=0` = continuous; otherwise the period between measurements
(must exceed the budget). An unsupported group is refused before the
re-init.

#### Vl53l4cx.get_range_timing

```python
get_range_timing(self) -> tuple[int, int]
```

→ (timing_budget_ms, inter_measurement_ms) read back from the
sensor; 0 for the period means continuous.

#### Vl53l4cx.get_mode

```python
get_mode(self) -> str | None
```

The ranging mode in use, or None on a product without modes.

#### Vl53l4cx.budget_choices

```python
budget_choices(self) -> tuple[int, ...]
```

The only budgets accepted right now (ascending), or () when any
integer in ``identify_product()['budget_ms']`` will do. Can move with the mode
(VL53L1: 15 ms exists in short mode only).

#### Vl53l4cx.snap_budget

```python
snap_budget(self, budget_ms: int) -> int
```

The nearest budget this product will actually accept.

#### Vl53l4cx.get_offset_mm

```python
get_offset_mm(self) -> int
```

#### Vl53l4cx.set_offset_mm

```python
set_offset_mm(self, offset_mm: int) -> None
```

#### Vl53l4cx.get_xtalk_kcps

```python
get_xtalk_kcps(self) -> int
```

#### Vl53l4cx.set_xtalk_kcps

```python
set_xtalk_kcps(self, xtalk_kcps: int) -> None
```

#### Vl53l4cx.calibrate_offset

```python
calibrate_offset(self, target_dist_mm: int, nb_samples: int | None = None) -> int
```

Offset calibration against a flat target at `target_dist_mm`;
returns the offset now programmed. Store it on the host: it lives in
sensor RAM and is lost on reset.

#### Vl53l4cx.calibrate_xtalk

```python
calibrate_xtalk(self, target_dist_mm: int, nb_samples: int | None = None) -> int
```

Crosstalk calibration against a target at `target_dist_mm`;
returns the xtalk now programmed (kcps). Store it on the host.

#### Vl53l4cx.get_detection_thresholds

```python
get_detection_thresholds(self) -> tuple[int, int, int]
```

→ (distance_low_mm, distance_high_mm, window).

#### Vl53l4cx.set_detection_thresholds

```python
set_detection_thresholds(self, distance_low_mm: int, distance_high_mm: int, window: int) -> None
```

Arm the distance-window interrupt: INT (and so the stream) only on
a qualifying event. Stays armed until the next init/configure. The
distances are u16 registers, the window a u8 one: a value outside is
refused before anything is written, never masked (contract 07 §3).

#### Vl53l4cx.get_signal_threshold_kcps

```python
get_signal_threshold_kcps(self) -> int
```

#### Vl53l4cx.set_signal_threshold_kcps

```python
set_signal_threshold_kcps(self, signal_kcps: int) -> None
```

#### Vl53l4cx.get_sigma_threshold_mm

```python
get_sigma_threshold_mm(self) -> int
```

#### Vl53l4cx.set_sigma_threshold_mm

```python
set_sigma_threshold_mm(self, sigma_mm: int) -> None
```

#### Vl53l4cx.get_roi

```python
get_roi(self) -> tuple[int, int]
```

→ (x, y) SPAD window size.

#### Vl53l4cx.set_roi

```python
set_roi(self, x: int, y: int) -> None
```

#### Vl53l4cx.get_roi_center

```python
get_roi_center(self) -> int
```

#### Vl53l4cx.set_roi_center

```python
set_roi_center(self, center_spad: int) -> None
```

The ROI centre SPAD, a u8 register: a value outside 0..255 is
refused before anything is written, never masked (contract 07 §3).

#### Vl53l4cx.start_temperature_update

```python
start_temperature_update(self) -> None
```

Re-run VHV after an ambient change over 8 °C.

#### Vl53l4cx.perform_ref_spad_management

```python
perform_ref_spad_management(self) -> tuple[int, int]
```

VL53L0X: re-measure the reference SPADs.

#### Vl53l4cx.start_ranging

```python
start_ranging(self) -> None
```

Start the sensor's ranging loop and arm the MCU stream: one
RPT_VL53_STREAM per INT edge, followed on the MCU by the driver's
interrupt-release writes.

#### Vl53l4cx.stop_ranging

```python
stop_ranging(self) -> None
```

#### Vl53l4cx.ranging *(property)*

#### Vl53l4cx.measure_once

```python
measure_once(self, timeout: float = 1.0) -> depz_sensor_sdk.vl53lx.Vl53lxMeasurement
```

Single poll-mode measurement: start ranging, wait for data-ready,
read, release the interrupt, stop. Raises while the stream runs.

#### Vl53l4cx.close

```python
close(self) -> None
```

#### Vl53l4cx.port *(property)*

#### Vl53l4cx.closed *(property)*

#### Vl53l4cx.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Vl53l4cx.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Vl53l4cx.request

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

#### Vl53l4cx.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Vl53l4cx.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Vl53l4cx.get_device_name

```python
get_device_name(self) -> str
```

#### Vl53l4cx.get_software_name

```python
get_software_name(self) -> str
```

#### Vl53l4cx.get_serial_number

```python
get_serial_number(self) -> str
```

#### Vl53l4cx.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Vl53l4cx.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Vl53l4cx.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Vl53l4cx.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Vl53l4cx.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Vl53l4cx.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Vl53l4cx.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Vl53l4cx.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Vl53l4cx.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Vl53l4cx.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Vl53l4cx.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Vl53l4cx.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Vl53l4cx.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### Vl53lx

```python
class Vl53lx(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

A board of the VL53L 1D family (firmware ``APP_VL53L0_4``).

``init()`` binds the (product, driver kind) pair and runs the ULD's
sensor_init; ``configure()`` re-initialises and applies the ranging
configuration — call it before every run. Then ``start_ranging()`` arms
the MCU stream and measurements arrive through ``measurements``.
Configuration must not change while ranging: the stream owns the bus
(contract 12).

This generic class serves any product (the product is read from the board's
device name); the per-product subclasses (`Vl53l0x`...) fix it.

#### Vl53lx.measurements *(attribute)*

```python
measurements: Stream[Vl53lxMeasurement]
```

The measurement stream: `measurements.on(cb)` subscribes (reader-thread
context; don't block), `measurements(maxsize)` iterates (bounded,
drop-oldest, subscribes immediately — call before or after
`start_ranging()`), `measurements.next(timeout)` waits for one;
`dropped_counts` and `parse_errors` (reports the driver failed to decode)
are its counters.

#### Vl53lx.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Vl53lx.board_name *(property)*

The board's device name (bootloader metablock), e.g.
``DEPZ ToF Sensor VL53L4CX USB v2.1 TEXAMPLE03``.

#### Vl53lx.detected *(property)*

The product the device name carries, or None on an unstamped
board (then pass ``product=`` to init).

#### Vl53lx.product *(property)*

The product init() bound (None before init).

#### Vl53lx.driver_kind *(property)*

#### Vl53lx.driver *(property)*

The ULD port in use — escape hatch for product-specific calls
(L0X reference SPADs, L1 distance modes by register...).

unstable — not covered by the 1.0 freeze.

#### Vl53lx.initialized *(property)*

#### Vl53lx.driver_kinds

```python
driver_kinds(self, product: str | None = None) -> tuple[str, ...]
```

The driver kinds a product has (default: this board's).

#### Vl53lx.init

```python
init(self, driver: str | None = None, *, product: str | None = None) -> None
```

Bind the (product, driver kind) pair and initialise the sensor.

`product` defaults to this class's product, else the board's device
name; `driver` defaults to the product's first kind in DRIVER_KINDS
order (``uld``, else ``ulp``, else ``histogram``). A pair the table has
no row for raises NotImplementedError naming what the product has.

#### Vl53lx.identify_product

```python
identify_product(self) -> dict[str, typing.Any]
```

Everything about what is connected (needs init()). `model_id_ok`
is a cross-check only: L1CX/L1CB and L4CD/L4CX share their ids.
(Until 0.7.0 this was `identify()`, which now is the base class's
parsed firmware name, as on every device.)

#### Vl53lx.notes

```python
notes(self) -> list[str]
```

The lines a UI should show about the chosen pair: product named by
hand, a borrowed driver, a pair that reaches less than the board is
rated for, the driver's caveat.

#### Vl53lx.supports

```python
supports(self, group: str) -> bool
```

Whether this product/driver serves an optional capability group:
mode, timing, offset, calib_offset, xtalk, calib_xtalk, thresholds,
signal_thresh, sigma_thresh, roi, temp_update, refspad.

#### Vl53lx.modes *(property)*

Named ranging modes, first = what init leaves; () if none.

#### Vl53lx.xshut

```python
xshut(self, action: int) -> None
```

Drive XSHUT: XSHUT_OFF / XSHUT_ON / XSHUT_RESET (1 ms pulse + 5 ms
wait; the host confirms the boot). OFF and RESET stop the stream; the
sensor then holds none of the configuration — init() again.

#### Vl53lx.bridge_info

```python
bridge_info(self) -> depz_sensor_sdk.protocol.vl53lx.Vl53lxInfo
```

RPT_VL53_INFO — the bridge's own counters and settings; touches no
sensor register, safe while streaming.

#### Vl53lx.configure

```python
configure(self, budget_ms: int = 50, inter_ms: int = 0, mode: str | None = None, offset_mm: int | None = None, xtalk_kcps: int | None = None, signal_kcps: int | None = None) -> None
```

Re-initialise the sensor and apply a ranging configuration.

The re-init is deliberate: it is the only way to know what the
configuration registers hold, and it puts the bus at the product's
ceiling. `mode` (one of `modes`) goes on before the budget — a mode
change rewrites the timing. `offset_mm` / `xtalk_kcps` re-apply a stored
calibration (the sensor keeps those only until a reset).
`signal_kcps` replaces the blob's signal threshold — the re-init puts
it back to the default, so a lowered one goes here rather than in a
`set_signal_threshold_kcps()` before configure: frames past the default
threshold come back status 2 with the distance right (L1 long at ~4 m,
a light driver borrowed onto a die without the lens it was tuned for).
`inter_ms=0` = continuous; otherwise the period between measurements
(must exceed the budget). An unsupported group is refused before the
re-init.

#### Vl53lx.get_range_timing

```python
get_range_timing(self) -> tuple[int, int]
```

→ (timing_budget_ms, inter_measurement_ms) read back from the
sensor; 0 for the period means continuous.

#### Vl53lx.get_mode

```python
get_mode(self) -> str | None
```

The ranging mode in use, or None on a product without modes.

#### Vl53lx.budget_choices

```python
budget_choices(self) -> tuple[int, ...]
```

The only budgets accepted right now (ascending), or () when any
integer in ``identify_product()['budget_ms']`` will do. Can move with the mode
(VL53L1: 15 ms exists in short mode only).

#### Vl53lx.snap_budget

```python
snap_budget(self, budget_ms: int) -> int
```

The nearest budget this product will actually accept.

#### Vl53lx.get_offset_mm

```python
get_offset_mm(self) -> int
```

#### Vl53lx.set_offset_mm

```python
set_offset_mm(self, offset_mm: int) -> None
```

#### Vl53lx.get_xtalk_kcps

```python
get_xtalk_kcps(self) -> int
```

#### Vl53lx.set_xtalk_kcps

```python
set_xtalk_kcps(self, xtalk_kcps: int) -> None
```

#### Vl53lx.calibrate_offset

```python
calibrate_offset(self, target_dist_mm: int, nb_samples: int | None = None) -> int
```

Offset calibration against a flat target at `target_dist_mm`;
returns the offset now programmed. Store it on the host: it lives in
sensor RAM and is lost on reset.

#### Vl53lx.calibrate_xtalk

```python
calibrate_xtalk(self, target_dist_mm: int, nb_samples: int | None = None) -> int
```

Crosstalk calibration against a target at `target_dist_mm`;
returns the xtalk now programmed (kcps). Store it on the host.

#### Vl53lx.get_detection_thresholds

```python
get_detection_thresholds(self) -> tuple[int, int, int]
```

→ (distance_low_mm, distance_high_mm, window).

#### Vl53lx.set_detection_thresholds

```python
set_detection_thresholds(self, distance_low_mm: int, distance_high_mm: int, window: int) -> None
```

Arm the distance-window interrupt: INT (and so the stream) only on
a qualifying event. Stays armed until the next init/configure. The
distances are u16 registers, the window a u8 one: a value outside is
refused before anything is written, never masked (contract 07 §3).

#### Vl53lx.get_signal_threshold_kcps

```python
get_signal_threshold_kcps(self) -> int
```

#### Vl53lx.set_signal_threshold_kcps

```python
set_signal_threshold_kcps(self, signal_kcps: int) -> None
```

#### Vl53lx.get_sigma_threshold_mm

```python
get_sigma_threshold_mm(self) -> int
```

#### Vl53lx.set_sigma_threshold_mm

```python
set_sigma_threshold_mm(self, sigma_mm: int) -> None
```

#### Vl53lx.get_roi

```python
get_roi(self) -> tuple[int, int]
```

→ (x, y) SPAD window size.

#### Vl53lx.set_roi

```python
set_roi(self, x: int, y: int) -> None
```

#### Vl53lx.get_roi_center

```python
get_roi_center(self) -> int
```

#### Vl53lx.set_roi_center

```python
set_roi_center(self, center_spad: int) -> None
```

The ROI centre SPAD, a u8 register: a value outside 0..255 is
refused before anything is written, never masked (contract 07 §3).

#### Vl53lx.start_temperature_update

```python
start_temperature_update(self) -> None
```

Re-run VHV after an ambient change over 8 °C.

#### Vl53lx.perform_ref_spad_management

```python
perform_ref_spad_management(self) -> tuple[int, int]
```

VL53L0X: re-measure the reference SPADs.

#### Vl53lx.start_ranging

```python
start_ranging(self) -> None
```

Start the sensor's ranging loop and arm the MCU stream: one
RPT_VL53_STREAM per INT edge, followed on the MCU by the driver's
interrupt-release writes.

#### Vl53lx.stop_ranging

```python
stop_ranging(self) -> None
```

#### Vl53lx.ranging *(property)*

#### Vl53lx.measure_once

```python
measure_once(self, timeout: float = 1.0) -> depz_sensor_sdk.vl53lx.Vl53lxMeasurement
```

Single poll-mode measurement: start ranging, wait for data-ready,
read, release the interrupt, stop. Raises while the stream runs.

#### Vl53lx.close

```python
close(self) -> None
```

#### Vl53lx.port *(property)*

#### Vl53lx.closed *(property)*

#### Vl53lx.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Vl53lx.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Vl53lx.request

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

#### Vl53lx.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Vl53lx.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Vl53lx.get_device_name

```python
get_device_name(self) -> str
```

#### Vl53lx.get_software_name

```python
get_software_name(self) -> str
```

#### Vl53lx.get_serial_number

```python
get_serial_number(self) -> str
```

#### Vl53lx.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Vl53lx.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Vl53lx.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Vl53lx.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Vl53lx.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Vl53lx.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Vl53lx.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Vl53lx.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Vl53lx.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Vl53lx.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Vl53lx.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Vl53lx.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Vl53lx.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### Vl53lxMeasurement

```python
class Vl53lxMeasurement(*, timestamp_us: int, distance_mm: float, status: int, status_text: str, signal_kcps: float, ambient_kcps: float, sigma_mm: float, spads: float, targets: tuple[depz_sensor_sdk.vl53lx.uld.base.Target, ...] = (), extra: dict[str, typing.Any] = <factory>, bins: Any = None, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None) -> None
```

One ranging result, the same shape for every product of the family.

On the histogram driver `targets` holds every return of the frame,
strongest signal first, and the top-level fields repeat ``targets[0]``;
`bins` carries the raw 24-bin histogram. On the light drivers `targets` is
empty and `bins` is None. `extra` is driver-specific (stream count,
per-SPAD rates...) — show it, don't branch on it.

#### Vl53lxMeasurement.valid *(property)*

``status == 0``. On histogram products prefer `plottable`.

#### Vl53lxMeasurement.plottable *(property)*

The frame has a usable range (PLOTTABLE_STATUSES).

### Target

```python
class Target(distance_mm: float, status: int, status_text: str, signal_kcps: float, ambient_kcps: float, sigma_mm: float, min_range_mm: float, max_range_mm: float)
```

One return of a multi-target frame, in the terms the CLI and the GUI
already print. `min_range_mm`/`max_range_mm` are the edges of the target's
own pulse, which only the histogram parts know; the others repeat them from
`distance_mm`.

#### Target.index

```python
index(self, value, start=0, stop=9223372036854775807, /)
```

Return first index of value.

Raises ValueError if the value is not present.

#### Target.count

```python
count(self, value, /)
```

Return number of occurrences of value.

### Vl53Error

```python
class Vl53Error
```

A ULD-level failure: the sensor did not do what the driver needed
(timeout waiting for data-ready or boot, a calibration that failed...).

#### Vl53Error.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### Vl53Error.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### ProtocolError

```python
class ProtocolError
```

The bridge refused a register command or did not answer it — the
firmware repo's single error for both. The ports catch it where the sensor
legitimately NACKs for a while (e.g. right after a soft reset).

#### ProtocolError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### ProtocolError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### PRODUCTS

`tuple` constant.

Built-in immutable sequence.

If no argument is given, the constructor returns an empty tuple.
If iterable is specified the tuple is initialized from iterable's items.

If the argument is a tuple, the return value is the same object.

### DRIVER_KINDS

`tuple` constant.

Built-in immutable sequence.

If no argument is given, the constructor returns an empty tuple.
If iterable is specified the tuple is initialized from iterable's items.

If the argument is a tuple, the return value is the same object.

### PLOTTABLE_STATUSES

`tuple` constant.

Built-in immutable sequence.

If no argument is given, the constructor returns an empty tuple.
If iterable is specified the tuple is initialized from iterable's items.

If the argument is a tuple, the return value is the same object.

### primary_target

```python
primary_target(m: depz_sensor_sdk.vl53lx.Vl53lxMeasurement) -> depz_sensor_sdk.vl53lx.uld.base.Target | None
```

The one target a single-number readout should show — the first
plottable one — or None when the frame produced nothing usable.

### plot_distances

```python
plot_distances(m: depz_sensor_sdk.vl53lx.Vl53lxMeasurement) -> list[float]
```

The distances a chart should draw for one measurement: the plottable
targets in driver order (invalid ones dropped, not holding a slot), or the
single distance on a light driver. On the short/medium histogram presets
slot 0 alternates between a real target and a phase artefact — use this
instead of ``targets[0]``.

### Vl53lxInfo

```python
class Vl53lxInfo(*, int_edges: int, slots_skipped: int, i2c_errors: int, last_i2c_error: int, xshut_level: int, int_level: int, i2c_khz: int, addr_width: int, n_clear: int, frames_dropped: int) -> None
```

RPT_VL53_INFO (v2.00 and v2.01, 23 bytes) — bridge state only; the bridge reads
no sensor register. Counters are free-running (wrap silently): watch
increments. `slots_skipped` = a slot that never got the bus, `i2c_errors`
= a bus that answered badly (since power-up, the last XSHUT reset or
VL53_CLEAR_I2C_ERRORS — the SDK sends that at the end of every sensor
init, so the NACKs of a resetting die are not counted), `frames_dropped` =
a good sample the USB TX ring had no room for (since the stream was armed).

#### Vl53lxInfo.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'Vl53lxInfo'
```
