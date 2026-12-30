# API reference

Generated from the docstrings of the package's public surface (the
union of `__all__` across `depz_sensor_sdk` and its subpackages).
Edit the docstrings in the source, not this file.

Each sensor also has a focused reference with just its own symbols:
[SR04](sr04/api.md) · [VL53L0X](vl53l0x/api.md) · [VL53L1CX](vl53l1cx/api.md) · [VL53L1CB](vl53l1cb/api.md) · [VL53L3CX](vl53l3cx/api.md) · [VL53L4CD](vl53l4cd/api.md) · [VL53L4CX](vl53l4cx/api.md) · [VL53L5CX](vl53l5cx/api.md) · [VL53L7CX](vl53l7cx/api.md) · [VL53L7CH](vl53l7ch/api.md) · [VL53L8CX](vl53l8cx/api.md) · [VL53L8CH](vl53l8ch/api.md) · [TMF8829](tmf8829/api.md) · [BNO055](bno055/api.md) · [BNO085](bno085/api.md) · [BNO086](bno086/api.md).

## Contents

- **Discovery**: [`DeviceInfo`](#deviceinfo), [`list_depz_devices`](#list_depz_devices), [`probe_port`](#probe_port), [`open_device`](#open_device), [`open_on_link`](#open_on_link), [`resolve_sensor_class`](#resolve_sensor_class), [`attach_sensor_class`](#attach_sensor_class)
- **Device core**: [`DepzDevice`](#depzdevice), [`TimeSync`](#timesync), [`TimeSyncMode`](#timesyncmode), [`LinkStats`](#linkstats), [`host_now_us`](#host_now_us), [`DeviceEvent`](#deviceevent), [`SeqGapEvent`](#seqgapevent), [`SequenceErrorEvent`](#sequenceerrorevent), [`LinkCrcErrorEvent`](#linkcrcerrorevent), [`TrashEvent`](#trashevent), [`UnsolicitedStatusEvent`](#unsolicitedstatusevent), [`TextEvent`](#textevent), [`TemperatureEvent`](#temperatureevent), [`DisconnectedEvent`](#disconnectedevent), [`Stream`](#stream), [`StreamIterator`](#streamiterator)
- **SR04**: [`Sr04`](#sr04), [`Sr04Measurement`](#sr04measurement)
- **VL53L4CD (ToF)**: [`Vl53l4cd`](#vl53l4cd), [`Vl53l4Measurement`](#vl53l4measurement), [`Vl53l4cdError`](#vl53l4cderror), [`MODEL_ID_VL53L4CD`](#model_id_vl53l4cd), [`RANGE_STATUS_NAMES`](#range_status_names), [`WINDOW_ABOVE`](#window_above), [`WINDOW_OUT`](#window_out), [`WINDOW_IN`](#window_in), [`I2C_KHZ_BOOT`](#i2c_khz_boot), [`I2C_KHZ_DEFAULT`](#i2c_khz_default), [`I2C_KHZ_STEPS`](#i2c_khz_steps)
- **VL53L8 (ToF)**: [`Vl53l8cx`](#vl53l8cx), [`Vl53l8ch`](#vl53l8ch), [`Vl53l8Frame`](#vl53l8frame), [`CnhConfig`](#cnhconfig), [`Vl53l8cxError`](#vl53l8cxerror), [`RESOLUTION_4X4`](#resolution_4x4), [`RESOLUTION_8X8`](#resolution_8x8)
- **VL53L5CX / VL53L7CX / VL53L7CH (ToF)**: [`Vl53l5cx`](#vl53l5cx), [`Vl53l7cx`](#vl53l7cx), [`Vl53l7ch`](#vl53l7ch)
- **VL53L0X / L1CX / L1CB / L3CX / L4CX (ToF)**: [`Vl53lx`](#vl53lx), [`Vl53l0x`](#vl53l0x), [`Vl53l1cx`](#vl53l1cx), [`Vl53l1cb`](#vl53l1cb), [`Vl53l3cx`](#vl53l3cx), [`Vl53l4cx`](#vl53l4cx), [`Vl53lxMeasurement`](#vl53lxmeasurement), [`Target`](#target), [`Vl53Error`](#vl53error), [`ProtocolError`](#protocolerror), [`PRODUCTS`](#products), [`DRIVER_KINDS`](#driver_kinds), [`PLOTTABLE_STATUSES`](#plottable_statuses), [`primary_target`](#primary_target), [`plot_distances`](#plot_distances)
- **TMF8829 (dToF)**: [`Tmf8829`](#tmf8829), [`Tmf8829Config`](#tmf8829config), [`Tmf8829Measurement`](#tmf8829measurement), [`Tmf8829Error`](#tmf8829error), [`Tmf8829InterruptEvent`](#tmf8829interruptevent), [`PixelResults`](#pixelresults), [`FrameInfo`](#frameinfo), [`FrameTime`](#frametime), [`HistogramFrame`](#histogramframe), [`MeasurementBuilder`](#measurementbuilder), [`SensorClock`](#sensorclock), [`CaptureTimer`](#capturetimer), [`PRESETS`](#presets), [`CFG_FIELDS`](#cfg_fields), [`FP_GRID`](#fp_grid), [`FT_NAMES`](#ft_names), [`cfg_get`](#cfg_get), [`cfg_set`](#cfg_set), [`config_fields`](#config_fields), [`distance_mm`](#distance_mm), [`flag_names`](#flag_names), [`merge_halves`](#merge_halves), [`parse_frame`](#parse_frame), [`parse_results`](#parse_results), [`FIRMWARE_LOAD_ADDR`](#firmware_load_addr), [`firmware_image`](#firmware_image)
- **BNO086 (IMU)**: [`Bno086`](#bno086), [`SensorId`](#sensorid), [`RotationVector`](#rotationvector), [`GyroIntegratedRV`](#gyrointegratedrv), [`Report`](#report), [`InputReport`](#inputreport), [`Acceleration`](#acceleration), [`Gyroscope`](#gyroscope), [`Magnetometer`](#magnetometer), [`MotionRequest`](#motionrequest), [`MotionIntent`](#motionintent), [`FlushCompleted`](#flushcompleted), [`FeatureResponse`](#featureresponse), [`FeatureFlag`](#featureflag), [`ExecutableCommand`](#executablecommand), [`ProductId`](#productid), [`CommandResponse`](#commandresponse), [`SensorMetadata`](#sensormetadata), [`TareAxis`](#tareaxis), [`TareBasis`](#tarebasis), [`Sh2Error`](#sh2error), [`CalibrationConfig`](#calibrationconfig), [`OscillatorType`](#oscillatortype), [`ErrorRecord`](#errorrecord), [`ErrorSource`](#errorsource), [`Counts`](#counts)
- **BNO055 (IMU)**: [`Bno055`](#bno055), [`Bno055Sample`](#bno055sample), [`OprMode`](#oprmode), [`Units`](#units), [`AxisRemap`](#axisremap), [`CalibStatus`](#calibstatus), [`CalibrationProfile`](#calibrationprofile), [`PwrMode`](#pwrmode), [`TempSource`](#tempsource), [`SystemStatus`](#systemstatus), [`AccelConfig`](#accelconfig), [`GyroConfig`](#gyroconfig), [`MagConfig`](#magconfig), [`RawBlock`](#rawblock), [`decode_block`](#decode_block), [`FULL_BLOCK`](#full_block), [`QUAT_BLOCK`](#quat_block), [`PLACEMENTS`](#placements), [`SIC_IDENTITY`](#sic_identity), [`I2C_ERROR_NAMES`](#i2c_error_names)
- **Bootloader / firmware update**: [`BootloaderDevice`](#bootloaderdevice), [`update_firmware`](#update_firmware), [`find_bootloader_port`](#find_bootloader_port)
- **Datasets (record & replay)**: [`SessionRecorder`](#sessionrecorder), [`DatasetReader`](#datasetreader), [`DatasetRecord`](#datasetrecord), [`DatasetPlayer`](#datasetplayer), [`PlayerState`](#playerstate)
- **Transport**: [`MAGIC`](#magic), [`HEADER_SIZE`](#header_size), [`MAX_PAYLOAD`](#max_payload), [`CrcType`](#crctype), [`Packet`](#packet), [`Trash`](#trash), [`CrcError`](#crcerror), [`ParserEvent`](#parserevent), [`PacketParser`](#packetparser), [`build_packet`](#build_packet), [`payload_crc_bytes`](#payload_crc_bytes), [`crc8_maxim`](#crc8_maxim), [`crc16_modbus`](#crc16_modbus), [`crc32_iso_hdlc`](#crc32_iso_hdlc), [`crc16_ccitt_false`](#crc16_ccitt_false), [`Link`](#link), [`LoopbackLink`](#loopbacklink)
- **Protocol codecs**: [`HostTime`](#hosttime), [`Vl53l4Info`](#vl53l4info), [`Vl53l7Info`](#vl53l7info), [`Vl53lxInfo`](#vl53lxinfo), [`Bno055Info`](#bno055info), [`FwDepzImage`](#fwdepzimage), [`Cmd`](#cmd), [`Rpt`](#rpt), [`Status`](#status), [`SyncPinMode`](#syncpinmode), [`SyncPinPolarity`](#syncpinpolarity), [`SyncPinConfig`](#syncpinconfig), [`StatusReport`](#statusreport), [`TextReport`](#textreport), [`SyncTimeReport`](#synctimereport), [`TemperatureReport`](#temperaturereport), [`SequenceErrorReport`](#sequenceerrorreport), [`UNSOLICITED`](#unsolicited), [`pack_set_payload_crc_type`](#pack_set_payload_crc_type), [`pack_sync_time`](#pack_sync_time), [`sync_time_offset_rtt`](#sync_time_offset_rtt), [`strip_device_string`](#strip_device_string), [`HostClock`](#hostclock), [`Identity`](#identity), [`SensorType`](#sensortype), [`parse_software_name`](#parse_software_name), [`PinAction`](#pinaction), [`I2cError`](#i2cerror), [`Tmf8829Info`](#tmf8829info)
- **Errors**: [`DepzError`](#depzerror), [`DepzTimeoutError`](#depztimeouterror), [`StatusError`](#statuserror), [`BusyError`](#busyerror), [`DeviceLostError`](#devicelosterror), [`InvalidReplyError`](#invalidreplyerror), [`InvalidStateError`](#invalidstateerror), [`LinkClosedError`](#linkclosederror), [`NoDepzDeviceError`](#nodepzdeviceerror), [`BootloaderModeError`](#bootloadermodeerror), [`ReplayMismatchError`](#replaymismatcherror)
- **Top level**: [`SENSOR_CLASS_NAMES`](#sensor_class_names), [`DEPZ_USB_VID`](#depz_usb_vid), [`DEPZ_PID_MODEL`](#depz_pid_model), [`__version__`](#__version__)
- **Usb_Ids**: [`is_known_depz_usb`](#is_known_depz_usb), [`usb_model_hint`](#usb_model_hint)

## Discovery

### DeviceInfo

```python
class DeviceInfo(*, port: str, mode: Literal['app', 'bootloader', 'unknown'], sensor_type: depz_sensor_sdk.protocol.identity.SensorType | None, software_name: str, fw_version: str, device_name: str, serial_number: str, usb_vid: int | None = None, usb_pid: int | None = None, usb_serial: str | None = None) -> None
```

#### DeviceInfo.usb_model_hint *(property)*

### list_depz_devices

```python
list_depz_devices(*, ports: list[str] | None = None, timeout: float = 0.2, match_usb: bool = True) -> list[depz_sensor_sdk.discovery.DeviceInfo]
```

Probe candidate serial ports and return every DEPZ device found.

With `match_usb` (default) only ports whose USB (vid, pid) is a known DEPZ
identity are probed — fast, and it avoids poking unrelated devices. Pass
`match_usb=False` for the legacy probe-every-port behavior. `ports`
overrides enumeration with an explicit list (still USB-annotated when the
OS knows the port). Results are ordered by USB iSerial.

### probe_port

```python
probe_port(port: str, *, timeout: float = 0.2, raise_open: bool = False) -> depz_sensor_sdk.discovery.DeviceInfo | None
```

Open `port`, run the contract 02 §4.4 probe (GET_NAME_ACTIVE_SOFTWARE,
GET_DEVICE_NAME, GET_SERIAL), close.

Returns None when nothing DEPZ-shaped answers. A port that cannot be
opened (busy, no permission, gone) is None too, unless `raise_open`: then
the open failure propagates, so `open_device` can name it (contract 07
§3). Note: probing opens the port — skip ports owned by other software
via the `ports=` argument of `list_depz_devices`.

### open_device

```python
open_device(target: str | int | depz_sensor_sdk.discovery.DeviceInfo | depz_sensor_sdk.transport.link.Link | None = None, *, serial: str | None = None, timeout: float = 0.2, time_sync: depz_sensor_sdk.device.TimeSyncMode | str = <TimeSyncMode.AUTO: 'auto'>) -> depz_sensor_sdk.device.DepzDevice
```

Open the right sensor class for `target` (contract 02 §4.3, §4.4).

- ``None`` (default): the DEPZ candidate port with the alphabetically
  smallest USB serial (index 0); with ``serial=`` the candidate whose USB
  serial matches. No candidate → `NoDepzDeviceError`.
- ``int N``: the Nth DEPZ candidate, candidates sorted by USB serial
  (0-based). Out of range → `NoDepzDeviceError`.
- ``str`` (a port path): open exactly that port; its USB (vid, pid) is
  that of the enumerated port the path names under any alias
  (`/dev/serial/by-id/…`, a symlink, another name of the same device
  node). If it is not a known DEPZ id — or the OS does not list the
  port — warn but proceed. Nothing DEPZ answering the probe there →
  `NoDepzDeviceError`, as on a link.
- ``DeviceInfo``: its ``.port``, the class resolved from its probe answers.
- ``Link``/transport: `open_on_link` (probe and continue on that link).

On a port the probe runs on a connection of its own (`probe_port`), which
is closed; the resolved class then opens the port afresh, so host packet
sequence numbers restart at 0. A device running its bootloader raises
`BootloaderModeError` (use the contract 06 client).

`time_sync`: with ``"auto"`` (the default) the SDK keeps the board's clock
on the host's — a short exchange now and every 2 s — and every sample
carries its `host_time`; ``"manual"`` sends nothing by itself and leaves
`host_time` None (`sync_time()` and `to_host_time_us()` are yours).

### open_on_link

```python
open_on_link(link: depz_sensor_sdk.transport.link.Link, usb_vid: int | None = None, usb_pid: int | None = None, *, timeout: float = 0.2, time_sync: depz_sensor_sdk.device.TimeSyncMode | str = <TimeSyncMode.AUTO: 'auto'>) -> depz_sensor_sdk.device.DepzDevice
```

Open a device on an already-open `link` that cannot be reopened (a
replay or recording link, an adopted transport) — contract 02 §4.4.

Runs the same probe as `probe_port` on that link (GET_NAME_ACTIVE_SOFTWARE,
GET_DEVICE_NAME, GET_SERIAL), resolves the class with
`resolve_sensor_class` from the answers and the port's USB (vid, pid) —
which the caller supplies, a link knows none — and continues as that class
on the same connection (`attach_sensor_class`); host sequence numbers run
on from the probe. The returned device owns `link`: on failure it is
closed. No answer to GET_NAME_ACTIVE_SOFTWARE → `NoDepzDeviceError`;
a bootloader → `BootloaderModeError`. `time_sync` as in `open_device`; on
a replay ``"auto"`` sends nothing and gives each item the `host_time` it
had, on the recording's clock, when the capture holds time syncs.

### resolve_sensor_class

```python
resolve_sensor_class(software_name: str, device_name: str = '', usb_vid: int | None = None, usb_pid: int | None = None) -> str
```

The canonical class name for a device's probe answers and its port's
USB (vid, pid) — contract 02 §4.4, pure. One of `SENSOR_CLASS_NAMES`.

`software_name` is the GET_NAME_ACTIVE_SOFTWARE answer, `device_name` the
GET_DEVICE_NAME answer ("" when there was none); the USB id is None when
unknown (a replay, a bridge). Pinned by the golden probe vectors.

### attach_sensor_class

```python
attach_sensor_class(dev: depz_sensor_sdk.device.DepzDevice, class_name: str) -> depz_sensor_sdk.device.DepzDevice
```

Continue the open base device `dev` as `class_name` on the same
connection — no reopen, sequence numbers and reader run on (contract 02
§4.4). `dev` must be a plain `DepzDevice` (no subclass yet); returns it,
now an instance of that class. "bootloader" raises `BootloaderModeError`.

The class and its state change together, under the lock the reader
thread holds while it dispatches a report: the state hook sees its own
class (its table of constants), and no report meets the new class without
the state.

## Device core

### DepzDevice

```python
class DepzDevice(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

Connection to one DEPZ device in application mode.

Accepts a port name or any `Link` (loopback/replay for tests). Starts a
reader thread on construction; use as a context manager or call
`close()`.

#### DepzDevice.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### DepzDevice.close

```python
close(self) -> None
```

#### DepzDevice.port *(property)*

#### DepzDevice.closed *(property)*

#### DepzDevice.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### DepzDevice.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### DepzDevice.request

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

#### DepzDevice.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### DepzDevice.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### DepzDevice.get_device_name

```python
get_device_name(self) -> str
```

#### DepzDevice.get_software_name

```python
get_software_name(self) -> str
```

#### DepzDevice.get_serial_number

```python
get_serial_number(self) -> str
```

#### DepzDevice.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### DepzDevice.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### DepzDevice.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### DepzDevice.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### DepzDevice.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### DepzDevice.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### DepzDevice.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### DepzDevice.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### DepzDevice.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### DepzDevice.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### DepzDevice.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### DepzDevice.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### DepzDevice.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### TimeSync

```python
class TimeSync(*, offset_us: int, rtt_us: int, synced_at_host_us: int) -> None
```

### TimeSyncMode

```python
class TimeSyncMode(*values)
```

Who keeps the board's clock on the host's (contract 07 §3 "Host time"):
the `time_sync` option of `open_device` / `open_on_link`, as a member or
its value (`"auto"`, `"manual"`).

#### TimeSyncMode.encode

```python
encode(self, /, encoding='utf-8', errors='strict')
```

Encode the string using the codec registered for encoding.

encoding
  The encoding in which to encode the string.
errors
  The error handling scheme to use for encoding errors.
  The default is 'strict' meaning that encoding errors raise a
  UnicodeEncodeError.  Other possible values are 'ignore', 'replace'
  and 'xmlcharrefreplace' as well as any other name registered with
  codecs.register_error that can handle UnicodeEncodeErrors.

#### TimeSyncMode.replace

```python
replace(self, old, new, /, count=-1)
```

Return a copy with all occurrences of substring old replaced by new.

  count
    Maximum number of occurrences to replace.
    -1 (the default value) means replace all occurrences.

If the optional argument count is given, only the first count occurrences are
replaced.

#### TimeSyncMode.split

```python
split(self, /, sep=None, maxsplit=-1)
```

Return a list of the substrings in the string, using sep as the separator string.

  sep
    The separator used to split the string.

    When set to None (the default value), will split on any
    whitespace character (including \n \r \t \f and spaces) and
    will discard empty strings from the result.
  maxsplit
    Maximum number of splits.
    -1 (the default value) means no limit.

Splitting starts at the front of the string and works to the end.

Note, str.split() is mainly useful for data that has been
intentionally delimited.  With natural text that includes
punctuation, consider using the regular expression module.

#### TimeSyncMode.rsplit

```python
rsplit(self, /, sep=None, maxsplit=-1)
```

Return a list of the substrings in the string, using sep as the separator string.

  sep
    The separator used to split the string.

    When set to None (the default value), will split on any
    whitespace character (including \n \r \t \f and spaces) and
    will discard empty strings from the result.
  maxsplit
    Maximum number of splits.
    -1 (the default value) means no limit.

Splitting starts at the end of the string and works to the front.

#### TimeSyncMode.join

```python
join(self, iterable, /)
```

Concatenate any number of strings.

The string whose method is called is inserted in between each given
string.  The result is returned as a new string.

Example: '.'.join(['ab', 'pq', 'rs']) -> 'ab.pq.rs'

#### TimeSyncMode.capitalize

```python
capitalize(self, /)
```

Return a capitalized version of the string.

More specifically, make the first character have upper case and the
rest lower case.

#### TimeSyncMode.casefold

```python
casefold(self, /)
```

Return a version of the string suitable for caseless comparisons.

#### TimeSyncMode.title

```python
title(self, /)
```

Return a version of the string where each word is titlecased.

More specifically, words start with uppercased characters and all
remaining cased characters have lower case.

#### TimeSyncMode.center

```python
center(self, width, fillchar=' ', /)
```

Return a centered string of length width.

Padding is done using the specified fill character (default is
a space).

#### TimeSyncMode.count

```python
count
```

Return the number of non-overlapping occurrences of substring sub in string S[start:end].

Optional arguments start and end are interpreted as in slice
notation.

#### TimeSyncMode.expandtabs

```python
expandtabs(self, /, tabsize=8)
```

Return a copy where all tab characters are expanded using spaces.

If tabsize is not given, a tab size of 8 characters is assumed.

#### TimeSyncMode.find

```python
find
```

Return the lowest index in S where substring sub is found, such that sub is contained within S[start:end].

Optional arguments start and end are interpreted as in slice
notation.  Return -1 on failure.

#### TimeSyncMode.partition

```python
partition(self, sep, /)
```

Partition the string into three parts using the given separator.

This will search for the separator in the string.  If the separator
is found, returns a 3-tuple containing the part before the
separator, the separator itself, and the part after it.

If the separator is not found, returns a 3-tuple containing
the original string and two empty strings.

#### TimeSyncMode.index

```python
index
```

Return the lowest index in S where substring sub is found, such that sub is contained within S[start:end].

Optional arguments start and end are interpreted as in slice
notation.  Raises ValueError when the substring is not found.

#### TimeSyncMode.ljust

```python
ljust(self, width, fillchar=' ', /)
```

Return a left-justified string of length width.

Padding is done using the specified fill character (default is
a space).

#### TimeSyncMode.lower

```python
lower(self, /)
```

Return a copy of the string converted to lowercase.

#### TimeSyncMode.lstrip

```python
lstrip(self, chars=None, /)
```

Return a copy of the string with leading whitespace removed.

If chars is given and not None, remove characters in chars instead.

#### TimeSyncMode.rfind

```python
rfind
```

Return the highest index in S where substring sub is found, such that sub is contained within S[start:end].

Optional arguments start and end are interpreted as in slice
notation.  Return -1 on failure.

#### TimeSyncMode.rindex

```python
rindex
```

Return the highest index in S where substring sub is found, such that sub is contained within S[start:end].

Optional arguments start and end are interpreted as in slice
notation.  Raises ValueError when the substring is not found.

#### TimeSyncMode.rjust

```python
rjust(self, width, fillchar=' ', /)
```

Return a right-justified string of length width.

Padding is done using the specified fill character (default is
a space).

#### TimeSyncMode.rstrip

```python
rstrip(self, chars=None, /)
```

Return a copy of the string with trailing whitespace removed.

If chars is given and not None, remove characters in chars instead.

#### TimeSyncMode.rpartition

```python
rpartition(self, sep, /)
```

Partition the string into three parts using the given separator.

This will search for the separator in the string, starting at the
end.  If the separator is found, returns a 3-tuple containing the
part before the separator, the separator itself, and the part after
it.

If the separator is not found, returns a 3-tuple containing two
empty strings and the original string.

#### TimeSyncMode.splitlines

```python
splitlines(self, /, keepends=False)
```

Return a list of the lines in the string, breaking at line boundaries.

Line breaks are not included in the resulting list unless keepends
is given and true.

#### TimeSyncMode.strip

```python
strip(self, chars=None, /)
```

Return a copy of the string with leading and trailing whitespace removed.

If chars is given and not None, remove characters in chars instead.

#### TimeSyncMode.swapcase

```python
swapcase(self, /)
```

Convert uppercase characters to lowercase and lowercase characters to uppercase.

#### TimeSyncMode.translate

```python
translate(self, table, /)
```

Replace each character in the string using the given translation table.

  table
    Translation table, which must be a mapping of Unicode ordinals
    to Unicode ordinals, strings, or None.

The table must implement lookup/indexing via __getitem__, for
instance a dictionary or list.  If this operation raises
LookupError, the character is left untouched.  Characters mapped to
None are deleted.

#### TimeSyncMode.upper

```python
upper(self, /)
```

Return a copy of the string converted to uppercase.

#### TimeSyncMode.startswith

```python
startswith
```

Return True if the string starts with the specified prefix, False otherwise.

prefix
  A string or a tuple of strings to try.
start
  Optional start position. Default: start of the string.
end
  Optional stop position. Default: end of the string.

#### TimeSyncMode.endswith

```python
endswith
```

Return True if the string ends with the specified suffix, False otherwise.

suffix
  A string or a tuple of strings to try.
start
  Optional start position. Default: start of the string.
end
  Optional stop position. Default: end of the string.

#### TimeSyncMode.removeprefix

```python
removeprefix(self, prefix, /)
```

Return a str with the given prefix string removed if present.

If the string starts with the prefix string, return
string[len(prefix):].  Otherwise, return a copy of the original
string.

#### TimeSyncMode.removesuffix

```python
removesuffix(self, suffix, /)
```

Return a str with the given suffix string removed if present.

If the string ends with the suffix string and that suffix is not
empty, return string[:-len(suffix)].  Otherwise, return a copy of
the original string.

#### TimeSyncMode.isascii

```python
isascii(self, /)
```

Return True if all characters in the string are ASCII, False otherwise.

ASCII characters have code points in the range U+0000-U+007F.
Empty string is ASCII too.

#### TimeSyncMode.islower

```python
islower(self, /)
```

Return True if the string is a lowercase string, False otherwise.

A string is lowercase if all cased characters in the string are
lowercase and there is at least one cased character in the string.

#### TimeSyncMode.isupper

```python
isupper(self, /)
```

Return True if the string is an uppercase string, False otherwise.

A string is uppercase if all cased characters in the string are
uppercase and there is at least one cased character in the string.

#### TimeSyncMode.istitle

```python
istitle(self, /)
```

Return True if the string is a title-cased string, False otherwise.

In a title-cased string, upper- and title-case characters may only
follow uncased characters and lowercase characters only cased ones.

#### TimeSyncMode.isspace

```python
isspace(self, /)
```

Return True if the string is a whitespace string, False otherwise.

A string is whitespace if all characters in the string are
whitespace and there is at least one character in the string.

#### TimeSyncMode.isdecimal

```python
isdecimal(self, /)
```

Return True if the string is a decimal string, False otherwise.

A string is a decimal string if all characters in the string are
decimal and there is at least one character in the string.

#### TimeSyncMode.isdigit

```python
isdigit(self, /)
```

Return True if the string is a digit string, False otherwise.

A string is a digit string if all characters in the string are
digits and there is at least one character in the string.

#### TimeSyncMode.isnumeric

```python
isnumeric(self, /)
```

Return True if the string is a numeric string, False otherwise.

A string is numeric if all characters in the string are numeric and
there is at least one character in the string.

#### TimeSyncMode.isalpha

```python
isalpha(self, /)
```

Return True if the string is an alphabetic string, False otherwise.

A string is alphabetic if all characters in the string are
alphabetic and there is at least one character in the string.

#### TimeSyncMode.isalnum

```python
isalnum(self, /)
```

Return True if the string is an alpha-numeric string, False otherwise.

A string is alpha-numeric if all characters in the string are
alpha-numeric and there is at least one character in the string.

#### TimeSyncMode.isidentifier

```python
isidentifier(self, /)
```

Return True if the string is a valid Python identifier, False otherwise.

Call keyword.iskeyword(s) to test whether string s is a reserved
identifier, such as "def" or "class".

#### TimeSyncMode.isprintable

```python
isprintable(self, /)
```

Return True if all characters in the string are printable, False otherwise.

A character is printable if repr() may use it in its output.

#### TimeSyncMode.zfill

```python
zfill(self, width, /)
```

Pad a numeric string with zeros on the left, to fill a field of the given width.

The string is never truncated.

#### TimeSyncMode.format

```python
format(self, /, *args, **kwargs)
```

Return a formatted version of the string, using substitutions from args and kwargs.
The substitutions are identified by braces ('{' and '}').

#### TimeSyncMode.format_map

```python
format_map(self, mapping, /)
```

Return a formatted version of the string, using substitutions from mapping.
The substitutions are identified by braces ('{' and '}').

#### TimeSyncMode.maketrans

```python
maketrans
```

Return a translation table usable for str.translate().

If there is only one argument, it must be a dictionary mapping
Unicode ordinals (integers) or characters to Unicode ordinals,
strings or None.  Character keys will be then converted to ordinals.
If there are two arguments, they must be strings of equal length,
and in the resulting dictionary, each character in x will be mapped
to the character at the same position in y.  If there is a third
argument, it must be a string, whose characters will be mapped to
None in the result.

### LinkStats

```python
class LinkStats(*, tx_packets: int = 0, rx_packets: int = 0, tx_bytes: int = 0, rx_bytes: int = 0, crc_errors: int = 0, header_errors: int = 0, trash_bytes: int = 0, seq_gaps: int = 0, device_seq_errors: int = 0, callback_errors: int = 0, report_errors: int = 0) -> None
```

### host_now_us

```python
host_now_us() -> int
```

Monotonic host clock in µs — the host side of all time-sync math.

perf_counter, not monotonic: before Python 3.13 Windows' monotonic is
GetTickCount64, in 15.6 ms steps — coarser than a sync round trip. Both
are CLOCK_MONOTONIC on Linux; perf_counter is QueryPerformanceCounter on
Windows, as in the C SDK.

### DeviceEvent

```python
class DeviceEvent() -> None
```

Base for unsolicited/diagnostic events (contract 07 §2).

### SeqGapEvent

```python
class SeqGapEvent(*, expected_seq: int, received_seq: int, missed: int) -> None
```

A gap the host saw in the device->host seq (contract 01 §5 step 5):
the packet still arrives, `missed` packets before it did not. Counted in
`LinkStats.seq_gaps`; the device-reported gap (RPT 0x84) is
`SequenceErrorEvent`.

### SequenceErrorEvent

```python
class SequenceErrorEvent(*, expected_seq: int, received_seq: int, reported_by_device: bool) -> None
```

### LinkCrcErrorEvent

```python
class LinkCrcErrorEvent(*, cmd: int, seq: int) -> None
```

### TrashEvent

```python
class TrashEvent(*, data: bytes) -> None
```

### UnsolicitedStatusEvent

```python
class UnsolicitedStatusEvent(*, status: int) -> None
```

#### UnsolicitedStatusEvent.is_hardware_fault *(property)*

### TextEvent

```python
class TextEvent(*, cmd: int, text: str) -> None
```

### TemperatureEvent

```python
class TemperatureEvent(*, timestamp_us: int, celsius: float) -> None
```

### DisconnectedEvent

```python
class DisconnectedEvent(*, reason: str) -> None
```

### Stream

```python
class Stream(dev: 'DepzDevice', *, maxsize: 'int', what: 'int | None' = None) -> 'None'
```

The subscribers, the pull queues and the counters of one kind of item.

Consumer side: `on(cb)` subscribes a callback (reader-thread context),
calling the stream makes an eager bounded drop-oldest iterator,
`next(timeout)` waits for one item and is released by `close()`,
`dropped_counts` and `parse_errors` are its counters. Owner side (the
sensor class): the reader calls `_emit(item)` once per decoded item and
bumps `parse_errors` for a report it could not decode. Subscribers are held as
copy-on-write tuples: the reader iterates an immutable snapshot while
callers replace the tuple under `_lock` — nothing is mutated under the
reader (rule 5 by structure, not by convention).

#### Stream.parse_errors *(attribute)*

```python
parse_errors: int
```

Reports of this stream dropped because they did not decode (contract
07 §2) — a report shorter than its header, or a value the decoder refuses.
Monotonic over the device's life, except where a sensor contract resets
it (TMF8829 `start()`).

#### Stream.on

```python
on(self, cb: Callable[[~T], NoneType], *, where: Callable[[~T], bool] | None = None) -> Callable[[], NoneType]
```

Subscribe `cb` to every item (`where` keeps only the items it
accepts). Returns an unsubscribe function; calling it twice is a
no-op.

#### Stream.__call__

```python
__call__(self, maxsize: int | None = None, *, where: Callable[[~T], bool] | None = None) -> depz_sensor_sdk.stream.StreamIterator[~T]
```

Blocking iterator over the items (bounded, drop-oldest;
`dropped_count` on the returned iterator). Subscribes immediately —
items emitted after this call are never missed.

#### Stream.next

```python
next(self, timeout: float = 2.0) -> ~T
```

Wait for the next item.

Raises `DepzTimeoutError(what, timeout)` when nothing arrives in time.
As soon as the device ends, before or while waiting, raises
`LinkClosedError` after the program's own `close()` and
`DeviceLostError` (carrying the cause) after a loss (contract 07 §3) —
a caller blocked here is released instead of sitting out the full
timeout on a link that can never deliver again. An item already queued
wins over a concurrent close; only an *empty* queue on an ended device
ends the wait.

The `events` stream offers no `next` (contract 07 §3: no single
report to name): there the call is refused with `InvalidStateError`
before anything is subscribed.

#### Stream.dropped_counts *(property)*

Drop-oldest counters of all live pull queues (diagnostics).

### StreamIterator

```python
class StreamIterator(stream: depz_sensor_sdk.stream.Stream[~T], maxsize: int, where: Callable[[~T], bool] | None = None) -> None
```

Iterator over a StreamQueue that registers **eagerly** at construction.

A lazy generator would subscribe only on the first `next()`, losing
everything emitted in between (a real race on instant replay links).
Ends quietly (StopIteration) when the device closes, after the program's
own `close()` and after a loss alike; the device's `lost` then tells them
apart (contract 07 §3). Deregisters on GC/close().

#### StreamIterator.dropped_count *(property)*

#### StreamIterator.close

```python
close(self) -> None
```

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

## VL53L4CD (ToF)

### Vl53l4cd

```python
class Vl53l4cd(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

VL53L4CD single-zone ToF device.

`init()` runs the ULD boot sequence (no firmware blob — the sensor carries
its own), then configure and `start_ranging()`. Configuration methods must
not be called while ranging: the INT-driven stream owns the register bank
(contract 10). Measurements stream through `measurements`.

#### Vl53l4cd.measurements *(attribute)*

```python
measurements: Stream[Vl53l4Measurement]
```

The measurement stream: `measurements.on(cb)` subscribes (reader-thread
context; don't block), `measurements(maxsize)` iterates (bounded,
drop-oldest, subscribes immediately), `measurements.next(timeout)` waits
for one; `dropped_counts` and `parse_errors` (result blocks that failed
to decode: short block from a reconfigured stream, corrupt read) are its
counters.

#### Vl53l4cd.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Vl53l4cd.uld *(property)*

The underlying ULD driver (escape hatch for raw register access).

unstable — not covered by the 1.0 freeze.

#### Vl53l4cd.initialized *(property)*

True after a successful init(). Cleared by reset_sensor() and
xshut() — a power-cycled sensor holds none of the ULD configuration.

#### Vl53l4cd.is_alive

```python
is_alive(self) -> bool
```

True when the sensor answers with the VL53L4CD model id (0xEBAA).

#### Vl53l4cd.init

```python
init(self, bus_khz: int = 1000) -> None
```

Initialise the sensor: default configuration block + VHV calibration
(ULD sensor_init). Takes well under a second; the bus is left at
`bus_khz` (one of I2C_KHZ_STEPS).

#### Vl53l4cd.xshut

```python
xshut(self, action: int) -> None
```

Drive the XSHUT pin: XSHUT_OFF / XSHUT_ON / XSHUT_RESET. OFF and
RESET stop any active stream on the bridge; a power-cycled sensor
needs init() again.

#### Vl53l4cd.reset_sensor

```python
reset_sensor(self) -> None
```

Hardware sensor reset via XSHUT (blocks ≤ 20 ms on the MCU, typ.
~2 ms; the reply is awaited up to 2 s). The ULD
configuration is wiped — call init() again.

#### Vl53l4cd.bridge_info

```python
bridge_info(self) -> depz_sensor_sdk.protocol.vl53l4.Vl53l4Info
```

RPT_VL53_INFO: sensor identity, pin levels and bridge counters.
Counters wrap silently — watch increments; `i2c_errors` is cleared by
a successful XSHUT reset. Safe to call while streaming.

#### Vl53l4cd.set_i2c_speed_khz

```python
set_i2c_speed_khz(self, khz: int) -> None
```

Re-time the bridge's I2C bus to the nominal step nearest `khz`
(I2C_KHZ_STEPS). Not while ranging — re-timing refuses a transfer in
flight (ERR_BUSY). Read back the programmed step via bridge_info().

#### Vl53l4cd.get_range_timing

```python
get_range_timing(self) -> tuple[int, int]
```

→ (timing_budget_ms, inter_measurement_ms). inter_measurement 0
means continuous mode.

#### Vl53l4cd.set_range_timing

```python
set_range_timing(self, timing_budget_ms: int, inter_measurement_ms: int = 0) -> None
```

Set the timing budget (10–200 ms) and inter-measurement period.
`inter_measurement_ms=0` selects continuous ranging; a value larger
than the budget selects autonomous low-power mode. Not while ranging.

#### Vl53l4cd.get_offset_mm

```python
get_offset_mm(self) -> int
```

Configured ranging offset in mm (signed).

#### Vl53l4cd.set_offset_mm

```python
set_offset_mm(self, offset_mm: int) -> None
```

Set the ranging offset correction in mm. Not while ranging.

#### Vl53l4cd.get_xtalk_kcps

```python
get_xtalk_kcps(self) -> int
```

Configured crosstalk compensation in kcps (0 = disabled).

#### Vl53l4cd.set_xtalk_kcps

```python
set_xtalk_kcps(self, xtalk_kcps: int) -> None
```

Set the crosstalk compensation in kcps. Not while ranging.

#### Vl53l4cd.get_detection_thresholds

```python
get_detection_thresholds(self) -> tuple[int, int, int]
```

→ (distance_low_mm, distance_high_mm, window). Window is one of
WINDOW_BELOW / WINDOW_ABOVE / WINDOW_OUT / WINDOW_IN.

#### Vl53l4cd.set_detection_thresholds

```python
set_detection_thresholds(self, distance_low_mm: int, distance_high_mm: int, window: int) -> None
```

Program the distance-window interrupt (INT only fires when the
window condition holds). Not while ranging. The distances are u16
registers, the window a u8 one: a value outside is refused before
anything is written, never masked (contract 07 §3).

#### Vl53l4cd.get_signal_threshold_kcps

```python
get_signal_threshold_kcps(self) -> int
```

#### Vl53l4cd.set_signal_threshold_kcps

```python
set_signal_threshold_kcps(self, signal_kcps: int) -> None
```

Discard measurements whose return signal is below `signal_kcps`.
Not while ranging.

#### Vl53l4cd.get_sigma_threshold_mm

```python
get_sigma_threshold_mm(self) -> int
```

#### Vl53l4cd.set_sigma_threshold_mm

```python
set_sigma_threshold_mm(self, sigma_mm: int) -> None
```

Discard measurements whose sigma exceeds `sigma_mm` (≤ 16383).
Not while ranging.

#### Vl53l4cd.start_temperature_update

```python
start_temperature_update(self) -> None
```

Re-run VHV calibration; recommended after a >8 °C ambient change.
Not while ranging (runs a short ranging burst internally).

#### Vl53l4cd.calibrate_offset

```python
calibrate_offset(self, target_dist_mm: int, nb_samples: int = 20) -> int
```

Offset calibration against a target at `target_dist_mm` (10–1000).
Blocks for the sample burst; returns the offset now programmed.

#### Vl53l4cd.calibrate_xtalk

```python
calibrate_xtalk(self, target_dist_mm: int, nb_samples: int = 20) -> int
```

Crosstalk calibration against a target at `target_dist_mm` (10–5000).
Blocks for the sample burst; returns the xtalk now programmed (kcps).

#### Vl53l4cd.start_ranging

```python
start_ranging(self) -> None
```

Start the sensor's ranging loop and arm the MCU stream: one
RPT_VL53_STREAM per INT edge carrying the 17-byte result block.

#### Vl53l4cd.stop_ranging

```python
stop_ranging(self) -> None
```

#### Vl53l4cd.ranging *(property)*

#### Vl53l4cd.measure_once

```python
measure_once(self, timeout: float = 1.0) -> depz_sensor_sdk.vl53l4.Vl53l4Measurement
```

Single poll-mode measurement: start ranging, wait for data-ready,
read the result block, stop. Raises while the stream is running.

#### Vl53l4cd.close

```python
close(self) -> None
```

#### Vl53l4cd.port *(property)*

#### Vl53l4cd.closed *(property)*

#### Vl53l4cd.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Vl53l4cd.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Vl53l4cd.request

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

#### Vl53l4cd.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Vl53l4cd.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Vl53l4cd.get_device_name

```python
get_device_name(self) -> str
```

#### Vl53l4cd.get_software_name

```python
get_software_name(self) -> str
```

#### Vl53l4cd.get_serial_number

```python
get_serial_number(self) -> str
```

#### Vl53l4cd.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Vl53l4cd.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Vl53l4cd.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Vl53l4cd.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Vl53l4cd.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Vl53l4cd.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Vl53l4cd.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Vl53l4cd.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Vl53l4cd.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Vl53l4cd.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Vl53l4cd.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Vl53l4cd.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Vl53l4cd.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### Vl53l4Measurement

```python
class Vl53l4Measurement(*, timestamp_us: int, range_status: int, distance_mm: int, sigma_mm: int, signal_rate_kcps: int, ambient_rate_kcps: int, signal_per_spad_kcps: int, ambient_per_spad_kcps: int, number_of_spad: int, stream_count: int, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None) -> None
```

One decoded ranging result (VL53L4CD_ResultsData_t + MCU timestamp).

#### Vl53l4Measurement.valid *(property)*

#### Vl53l4Measurement.status_text *(property)*

### Vl53l4cdError

```python
class Vl53l4cdError
```

What the sensor did, not what the caller asked: a boot or data-ready
timeout, a short result block, an oscillator word of 0, a failed xtalk
calibration. A refused argument is a ValueError (contract 07 §3).

#### Vl53l4cdError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### Vl53l4cdError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### MODEL_ID_VL53L4CD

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

### RANGE_STATUS_NAMES

`mappingproxy` constant.

Read-only proxy of a mapping.

### WINDOW_ABOVE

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

### WINDOW_OUT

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

### WINDOW_IN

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

### I2C_KHZ_BOOT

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

### I2C_KHZ_DEFAULT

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

### I2C_KHZ_STEPS

`tuple` constant.

Built-in immutable sequence.

If no argument is given, the constructor returns an empty tuple.
If iterable is specified the tuple is initialized from iterable's items.

If the argument is a tuple, the return value is the same object.

## VL53L8 (ToF)

### Vl53l8cx

```python
class Vl53l8cx(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

VL53L8CX ToF device: `init()` downloads the ~84 KB sensor firmware
(~1 s over the CDC link), then configure and `start_ranging()`.

This is the base class for both silicon variants. The VL53L8CH superset
(compact-network-histogram output) lives in `Vl53l8ch`, which inherits
every method here. All configuration methods require `init()` first and
must not be called while ranging (the ULD talks to the current register
bank; the stream owns it — contract 04).

#### Vl53l8cx.frames *(attribute)*

```python
frames: Stream[Vl53l8Frame]
```

The parsed-frame stream: `frames.on(cb)` subscribes (reader-thread
context; don't block), `frames(maxsize)` iterates (bounded, drop-oldest,
subscribes immediately — call before or after `start_ranging()`),
`frames.next(timeout)` waits for one; `dropped_counts` and `parse_errors`
(frames ULD parsing refused: corrupt frame, bad size — distinct from
`reassembler_discards`) are its counters.

#### Vl53l8cx.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Vl53l8cx.uld *(property)*

The underlying ULD driver (escape hatch for advanced DCI access).

unstable — not covered by the 1.0 freeze.

#### Vl53l8cx.variant *(property)*

'cx' | 'ch' (valid after init()).

#### Vl53l8cx.is_alive

```python
is_alive(self) -> bool
```

True when the sensor answers with its own silicon ids (a bus
error or a foreign id: False).

#### Vl53l8cx.init

```python
init(self, *, progress: Callable[[str], NoneType] | None = None, write_progress: Callable[[int, int], NoneType] | None = None) -> None
```

Initialize the sensor: firmware blob download + default config.

The blob variant is fixed by the class (`Vl53l8cx` → 'cx',
`Vl53l8ch` → 'ch'). `progress` receives phase strings;
`write_progress(done, total)` tracks the big blob writes.

#### Vl53l8cx.get_resolution

```python
get_resolution(self) -> int
```

Active zone count: 16 (4×4) or 64 (8×8).

#### Vl53l8cx.set_resolution

```python
set_resolution(self, zones: int) -> None
```

Select the zone grid: RESOLUTION_4X4 (16) or RESOLUTION_8X8 (64).
Not while ranging.

#### Vl53l8cx.get_ranging_frequency_hz

```python
get_ranging_frequency_hz(self) -> int
```

Configured ranging frequency in Hz.

#### Vl53l8cx.set_ranging_frequency_hz

```python
set_ranging_frequency_hz(self, hz: int) -> None
```

Set the ranging frequency in Hz. Not while ranging.

At least 2 Hz on the VL53L8 (below that the sensor never enters its
ranging loop and streams nothing, contract 04), 1 Hz on L5/L7; at
most 60 Hz at 4×4 and 15 Hz at 8×8 (contract 11 §3) — judged by the
resolution last set or read through this class (4×4 after init).
Refused host-side, nothing reaches the bus.

#### Vl53l8cx.get_ranging_mode

```python
get_ranging_mode(self) -> int
```

RANGING_MODE_CONTINUOUS or RANGING_MODE_AUTONOMOUS.

#### Vl53l8cx.set_ranging_mode

```python
set_ranging_mode(self, mode: int) -> None
```

Set CONTINUOUS (free-running) or AUTONOMOUS (integrate-then-idle)
ranging. Not while ranging.

#### Vl53l8cx.get_integration_time_ms

```python
get_integration_time_ms(self) -> int
```

Configured integration time in ms.

#### Vl53l8cx.set_integration_time_ms

```python
set_integration_time_ms(self, ms: int) -> None
```

Set the integration time, 2–1000 ms. Autonomous mode only (no
effect in continuous ranging). Not while ranging.

#### Vl53l8cx.get_sharpener_percent

```python
get_sharpener_percent(self) -> int
```

Configured edge-sharpener strength, 0–99 %.

#### Vl53l8cx.set_sharpener_percent

```python
set_sharpener_percent(self, pct: int) -> None
```

Set the edge sharpener, 0–99 % (0 disables). Not while ranging.

#### Vl53l8cx.get_target_order

```python
get_target_order(self) -> int
```

TARGET_ORDER_CLOSEST or TARGET_ORDER_STRONGEST.

#### Vl53l8cx.set_target_order

```python
set_target_order(self, order: int) -> None
```

Order multi-target zones by CLOSEST or STRONGEST return. Not while
ranging.

#### Vl53l8cx.get_power_mode

```python
get_power_mode(self) -> int
```

POWER_MODE_SLEEP/WAKEUP/DEEP_SLEEP (uld constants).

#### Vl53l8cx.set_power_mode

```python
set_power_mode(self, mode: int) -> None
```

Enter sleep / wake / deep-sleep. Not while ranging. Waking from
DEEP_SLEEP re-downloads the firmware blob (init()).

#### Vl53l8cx.get_xtalk_margin

```python
get_xtalk_margin(self) -> int
```

Xtalk margin, whole kcps/SPAD (as ST).

#### Vl53l8cx.set_xtalk_margin

```python
set_xtalk_margin(self, margin_kcps: int) -> None
```

Xtalk margin, a whole number of kcps/SPAD, 0..10000 (as ST).

#### Vl53l8cx.calibrate_xtalk

```python
calibrate_xtalk(self, reflectance_percent: int, nb_samples: int, distance_mm: int) -> None
```

Run on-device crosstalk calibration against a flat target at
`distance_mm` with the given `reflectance_percent` (1..99) averaging
`nb_samples` (1..16). The result is captured into the xtalk buffer;
read it back with get_caldata_xtalk(). Blocks several seconds.

#### Vl53l8cx.get_caldata_xtalk

```python
get_caldata_xtalk(self) -> bytes
```

Read back the 776-byte xtalk calibration blob (save/restore).

#### Vl53l8cx.set_caldata_xtalk

```python
set_caldata_xtalk(self, blob: bytes) -> None
```

Restore a previously saved 776-byte xtalk calibration blob.

#### Vl53l8cx.get_detection_thresholds_enable

```python
get_detection_thresholds_enable(self) -> int
```

#### Vl53l8cx.set_detection_thresholds_enable

```python
set_detection_thresholds_enable(self, enabled: bool) -> None
```

#### Vl53l8cx.get_detection_thresholds

```python
get_detection_thresholds(self) -> list[depz_sensor_sdk.vl53l8.uld.DetectionThreshold]
```

#### Vl53l8cx.set_detection_thresholds

```python
set_detection_thresholds(self, thresholds: list[depz_sensor_sdk.vl53l8.uld.DetectionThreshold]) -> None
```

Program the 64 detection thresholds (interrupt-on-threshold). Each
entry is a dict: low_thresh, high_thresh, measurement, type, zone_num,
operation (see uld THRESH_* constants).

#### Vl53l8cx.set_detection_thresholds_auto_stop

```python
set_detection_thresholds_auto_stop(self, auto_stop: bool) -> None
```

#### Vl53l8cx.configure_motion_indicator

```python
configure_motion_indicator(self, distance_min_mm: int = 400, distance_max_mm: int = 1500) -> depz_sensor_sdk.vl53l8.uld.MotionConfig
```

Enable the motion indicator over [distance_min_mm, distance_max_mm]
and surface motion output in each frame's `.motion`. Returns the
underlying uld MotionConfig for advanced tuning.

On CH firmware the motion indicator and CNH share one DCI struct
(0xBFAC): this disarms CNH (`cnh_config` → None, no `cnh_raw`).

#### Vl53l8cx.start_ranging

```python
start_ranging(self) -> None
```

Configure the output list, start the sensor and the MCU stream.

#### Vl53l8cx.stop_ranging

```python
stop_ranging(self) -> None
```

#### Vl53l8cx.ranging *(property)*

#### Vl53l8cx.reassembler_discards *(property)*

Chunked frames discarded by the reassembler (gaps / offset errors).
Distinct from `frames.parse_errors` (ULD parsing failed).

#### Vl53l8cx.close

```python
close(self) -> None
```

#### Vl53l8cx.port *(property)*

#### Vl53l8cx.closed *(property)*

#### Vl53l8cx.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Vl53l8cx.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Vl53l8cx.request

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

#### Vl53l8cx.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Vl53l8cx.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Vl53l8cx.get_device_name

```python
get_device_name(self) -> str
```

#### Vl53l8cx.get_software_name

```python
get_software_name(self) -> str
```

#### Vl53l8cx.get_serial_number

```python
get_serial_number(self) -> str
```

#### Vl53l8cx.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Vl53l8cx.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Vl53l8cx.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Vl53l8cx.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Vl53l8cx.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Vl53l8cx.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Vl53l8cx.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Vl53l8cx.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Vl53l8cx.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Vl53l8cx.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Vl53l8cx.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Vl53l8cx.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Vl53l8cx.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### Vl53l8ch

```python
class Vl53l8ch(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

VL53L8CH device: the VL53L8CX superset. Inherits every CX method and
adds Compact-Network-Histogram (CNH) output. `init()` downloads the CH
firmware blob (VL53LMZ ULD 2.0.16). CNH is the reason to run CH firmware:
each frame can additionally carry a per-aggregate distance histogram.

#### Vl53l8ch.frames *(attribute)*

```python
frames: Stream[Vl53l8Frame]
```

The parsed-frame stream: `frames.on(cb)` subscribes (reader-thread
context; don't block), `frames(maxsize)` iterates (bounded, drop-oldest,
subscribes immediately — call before or after `start_ranging()`),
`frames.next(timeout)` waits for one; `dropped_counts` and `parse_errors`
(frames ULD parsing refused: corrupt frame, bad size — distinct from
`reassembler_discards`) are its counters.

#### Vl53l8ch.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Vl53l8ch.configure_cnh

```python
configure_cnh(self, config: depz_sensor_sdk.vl53l8.cnh.CnhConfig) -> None
```

Arm the CNH histogram block for the next start_ranging(). CH only —
this method does not exist on Vl53l8cx.

CNH and the motion indicator share one DCI struct (0xBFAC): this
disarms the motion indicator (frames carry no `.motion`).

#### Vl53l8ch.cnh_config *(property)*

The CNH config armed by :meth:`configure_cnh`, or ``None``.
Recorders read this to persist decode parameters next to raw blocks.

#### Vl53l8ch.uld *(property)*

The underlying ULD driver (escape hatch for advanced DCI access).

unstable — not covered by the 1.0 freeze.

#### Vl53l8ch.variant *(property)*

'cx' | 'ch' (valid after init()).

#### Vl53l8ch.is_alive

```python
is_alive(self) -> bool
```

True when the sensor answers with its own silicon ids (a bus
error or a foreign id: False).

#### Vl53l8ch.init

```python
init(self, *, progress: Callable[[str], NoneType] | None = None, write_progress: Callable[[int, int], NoneType] | None = None) -> None
```

Initialize the sensor: firmware blob download + default config.

The blob variant is fixed by the class (`Vl53l8cx` → 'cx',
`Vl53l8ch` → 'ch'). `progress` receives phase strings;
`write_progress(done, total)` tracks the big blob writes.

#### Vl53l8ch.get_resolution

```python
get_resolution(self) -> int
```

Active zone count: 16 (4×4) or 64 (8×8).

#### Vl53l8ch.set_resolution

```python
set_resolution(self, zones: int) -> None
```

Select the zone grid: RESOLUTION_4X4 (16) or RESOLUTION_8X8 (64).
Not while ranging.

#### Vl53l8ch.get_ranging_frequency_hz

```python
get_ranging_frequency_hz(self) -> int
```

Configured ranging frequency in Hz.

#### Vl53l8ch.set_ranging_frequency_hz

```python
set_ranging_frequency_hz(self, hz: int) -> None
```

Set the ranging frequency in Hz. Not while ranging.

At least 2 Hz on the VL53L8 (below that the sensor never enters its
ranging loop and streams nothing, contract 04), 1 Hz on L5/L7; at
most 60 Hz at 4×4 and 15 Hz at 8×8 (contract 11 §3) — judged by the
resolution last set or read through this class (4×4 after init).
Refused host-side, nothing reaches the bus.

#### Vl53l8ch.get_ranging_mode

```python
get_ranging_mode(self) -> int
```

RANGING_MODE_CONTINUOUS or RANGING_MODE_AUTONOMOUS.

#### Vl53l8ch.set_ranging_mode

```python
set_ranging_mode(self, mode: int) -> None
```

Set CONTINUOUS (free-running) or AUTONOMOUS (integrate-then-idle)
ranging. Not while ranging.

#### Vl53l8ch.get_integration_time_ms

```python
get_integration_time_ms(self) -> int
```

Configured integration time in ms.

#### Vl53l8ch.set_integration_time_ms

```python
set_integration_time_ms(self, ms: int) -> None
```

Set the integration time, 2–1000 ms. Autonomous mode only (no
effect in continuous ranging). Not while ranging.

#### Vl53l8ch.get_sharpener_percent

```python
get_sharpener_percent(self) -> int
```

Configured edge-sharpener strength, 0–99 %.

#### Vl53l8ch.set_sharpener_percent

```python
set_sharpener_percent(self, pct: int) -> None
```

Set the edge sharpener, 0–99 % (0 disables). Not while ranging.

#### Vl53l8ch.get_target_order

```python
get_target_order(self) -> int
```

TARGET_ORDER_CLOSEST or TARGET_ORDER_STRONGEST.

#### Vl53l8ch.set_target_order

```python
set_target_order(self, order: int) -> None
```

Order multi-target zones by CLOSEST or STRONGEST return. Not while
ranging.

#### Vl53l8ch.get_power_mode

```python
get_power_mode(self) -> int
```

POWER_MODE_SLEEP/WAKEUP/DEEP_SLEEP (uld constants).

#### Vl53l8ch.set_power_mode

```python
set_power_mode(self, mode: int) -> None
```

Enter sleep / wake / deep-sleep. Not while ranging. Waking from
DEEP_SLEEP re-downloads the firmware blob (init()).

#### Vl53l8ch.get_xtalk_margin

```python
get_xtalk_margin(self) -> int
```

Xtalk margin, whole kcps/SPAD (as ST).

#### Vl53l8ch.set_xtalk_margin

```python
set_xtalk_margin(self, margin_kcps: int) -> None
```

Xtalk margin, a whole number of kcps/SPAD, 0..10000 (as ST).

#### Vl53l8ch.calibrate_xtalk

```python
calibrate_xtalk(self, reflectance_percent: int, nb_samples: int, distance_mm: int) -> None
```

Run on-device crosstalk calibration against a flat target at
`distance_mm` with the given `reflectance_percent` (1..99) averaging
`nb_samples` (1..16). The result is captured into the xtalk buffer;
read it back with get_caldata_xtalk(). Blocks several seconds.

#### Vl53l8ch.get_caldata_xtalk

```python
get_caldata_xtalk(self) -> bytes
```

Read back the 776-byte xtalk calibration blob (save/restore).

#### Vl53l8ch.set_caldata_xtalk

```python
set_caldata_xtalk(self, blob: bytes) -> None
```

Restore a previously saved 776-byte xtalk calibration blob.

#### Vl53l8ch.get_detection_thresholds_enable

```python
get_detection_thresholds_enable(self) -> int
```

#### Vl53l8ch.set_detection_thresholds_enable

```python
set_detection_thresholds_enable(self, enabled: bool) -> None
```

#### Vl53l8ch.get_detection_thresholds

```python
get_detection_thresholds(self) -> list[depz_sensor_sdk.vl53l8.uld.DetectionThreshold]
```

#### Vl53l8ch.set_detection_thresholds

```python
set_detection_thresholds(self, thresholds: list[depz_sensor_sdk.vl53l8.uld.DetectionThreshold]) -> None
```

Program the 64 detection thresholds (interrupt-on-threshold). Each
entry is a dict: low_thresh, high_thresh, measurement, type, zone_num,
operation (see uld THRESH_* constants).

#### Vl53l8ch.set_detection_thresholds_auto_stop

```python
set_detection_thresholds_auto_stop(self, auto_stop: bool) -> None
```

#### Vl53l8ch.configure_motion_indicator

```python
configure_motion_indicator(self, distance_min_mm: int = 400, distance_max_mm: int = 1500) -> depz_sensor_sdk.vl53l8.uld.MotionConfig
```

Enable the motion indicator over [distance_min_mm, distance_max_mm]
and surface motion output in each frame's `.motion`. Returns the
underlying uld MotionConfig for advanced tuning.

On CH firmware the motion indicator and CNH share one DCI struct
(0xBFAC): this disarms CNH (`cnh_config` → None, no `cnh_raw`).

#### Vl53l8ch.start_ranging

```python
start_ranging(self) -> None
```

Configure the output list, start the sensor and the MCU stream.

#### Vl53l8ch.stop_ranging

```python
stop_ranging(self) -> None
```

#### Vl53l8ch.ranging *(property)*

#### Vl53l8ch.reassembler_discards *(property)*

Chunked frames discarded by the reassembler (gaps / offset errors).
Distinct from `frames.parse_errors` (ULD parsing failed).

#### Vl53l8ch.close

```python
close(self) -> None
```

#### Vl53l8ch.port *(property)*

#### Vl53l8ch.closed *(property)*

#### Vl53l8ch.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Vl53l8ch.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Vl53l8ch.request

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

#### Vl53l8ch.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Vl53l8ch.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Vl53l8ch.get_device_name

```python
get_device_name(self) -> str
```

#### Vl53l8ch.get_software_name

```python
get_software_name(self) -> str
```

#### Vl53l8ch.get_serial_number

```python
get_serial_number(self) -> str
```

#### Vl53l8ch.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Vl53l8ch.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Vl53l8ch.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Vl53l8ch.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Vl53l8ch.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Vl53l8ch.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Vl53l8ch.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Vl53l8ch.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Vl53l8ch.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Vl53l8ch.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Vl53l8ch.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Vl53l8ch.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Vl53l8ch.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### Vl53l8Frame

```python
class Vl53l8Frame(*, timestamp_us: int, resolution: int, distance_mm: NDArray[numpy.int32], target_status: NDArray[numpy.uint8], nb_target_detected: NDArray[numpy.uint8], signal_per_spad: NDArray[numpy.float64], ambient_per_spad: NDArray[numpy.float64], nb_spads_enabled: NDArray[numpy.int32], range_sigma_mm: NDArray[numpy.float64], reflectance: NDArray[numpy.float64], silicon_temp_degc: int, cnh_raw: bytes | None = None, motion: depz_sensor_sdk.vl53l8.uld.MotionIndicator | None = None, host_time: depz_sensor_sdk.protocol.host_clock.HostTime | None = None) -> None
```

One parsed ranging frame. Arrays are sized to the active resolution
(16 or 64 zones); zone index runs row-major (see datasheet zone maps).

#### Vl53l8Frame.grid

```python
grid(self, field: str = 'distance_mm') -> NDArray[typing.Any]
```

Zone array reshaped to (4,4) or (8,8).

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

### Vl53l8cxError

```python
class Vl53l8cxError(code: int, where: str = '') -> None
```

#### Vl53l8cxError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### Vl53l8cxError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### RESOLUTION_4X4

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

### RESOLUTION_8X8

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

## VL53L5CX / VL53L7CX / VL53L7CH (ToF)

### Vl53l5cx

```python
class Vl53l5cx(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

VL53L5CX ToF device (8×8 zones, 63° field of view). Same board, blob
and API as `Vl53l7cx`; the sensor reports module type MZ.

#### Vl53l5cx.frames *(attribute)*

```python
frames: Stream[Vl53l8Frame]
```

The parsed-frame stream: `frames.on(cb)` subscribes (reader-thread
context; don't block), `frames(maxsize)` iterates (bounded, drop-oldest,
subscribes immediately — call before or after `start_ranging()`),
`frames.next(timeout)` waits for one; `dropped_counts` and `parse_errors`
(frames ULD parsing refused: corrupt frame, bad size — distinct from
`reassembler_discards`) are its counters.

#### Vl53l5cx.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Vl53l5cx.init

```python
init(self, *, progress: Callable[[str], NoneType] | None = None, write_progress: Callable[[int, int], NoneType] | None = None) -> None
```

Initialize the sensor: firmware blob download + default config.

Refuses non-L5/L7 silicon. After the sensor firmware runs, its
`module_type` tells L5 (MZ) from L7 (MZEVO); a mismatch with this
class (a board labelled L7 carrying an L5, or vice versa) is reported
as a warning — ranging still works, since the blob is shared.

#### Vl53l5cx.module_type *(property)*

Sensor module type read at init(): MODULE_TYPE_MZ (0) = VL53L5CX,
MODULE_TYPE_MZEVO (1) = VL53L7CX/CH. None before init().

#### Vl53l5cx.get_bridge_info

```python
get_bridge_info(self) -> depz_sensor_sdk.protocol.vl53l7.Vl53l7Info
```

Bridge counters and pin levels (never touches the sensor). Read it
before and after a run, not during one: each call takes the bus from
the stream and can itself cost a frame.

#### Vl53l5cx.set_i2c_speed_khz

```python
set_i2c_speed_khz(self, khz: int) -> int
```

Set the sensor-bus SCL frequency; the board snaps to the nearest of
100, 200, 400, 500 … 1000 kHz. Returns the value now in effect. Raises
`BusyError` mid-transfer — stop ranging first.

#### Vl53l5cx.pin_ctrl

```python
pin_ctrl(self, action: int) -> None
```

Drive the sensor's LPn / I2C_RST pins (`PinAction`). LPN_OFF and
SOFT_CYCLE drop the sensor's state: run `init()` again afterwards.

#### Vl53l5cx.xtalk_calibration_failed *(property)*

True when the last calibrate_xtalk() found nothing to calibrate (ST
XTALK_FAILED: "coverglass too good") — the sensor keeps its default
xtalk data.

#### Vl53l5cx.uld *(property)*

The underlying ULD driver (escape hatch for advanced DCI access).

unstable — not covered by the 1.0 freeze.

#### Vl53l5cx.variant *(property)*

'cx' | 'ch' (valid after init()).

#### Vl53l5cx.is_alive

```python
is_alive(self) -> bool
```

True when the sensor answers with its own silicon ids (a bus
error or a foreign id: False).

#### Vl53l5cx.get_resolution

```python
get_resolution(self) -> int
```

Active zone count: 16 (4×4) or 64 (8×8).

#### Vl53l5cx.set_resolution

```python
set_resolution(self, zones: int) -> None
```

Select the zone grid: RESOLUTION_4X4 (16) or RESOLUTION_8X8 (64).
Not while ranging.

#### Vl53l5cx.get_ranging_frequency_hz

```python
get_ranging_frequency_hz(self) -> int
```

Configured ranging frequency in Hz.

#### Vl53l5cx.set_ranging_frequency_hz

```python
set_ranging_frequency_hz(self, hz: int) -> None
```

Set the ranging frequency in Hz. Not while ranging.

At least 2 Hz on the VL53L8 (below that the sensor never enters its
ranging loop and streams nothing, contract 04), 1 Hz on L5/L7; at
most 60 Hz at 4×4 and 15 Hz at 8×8 (contract 11 §3) — judged by the
resolution last set or read through this class (4×4 after init).
Refused host-side, nothing reaches the bus.

#### Vl53l5cx.get_ranging_mode

```python
get_ranging_mode(self) -> int
```

RANGING_MODE_CONTINUOUS or RANGING_MODE_AUTONOMOUS.

#### Vl53l5cx.set_ranging_mode

```python
set_ranging_mode(self, mode: int) -> None
```

Set CONTINUOUS (free-running) or AUTONOMOUS (integrate-then-idle)
ranging. Not while ranging.

#### Vl53l5cx.get_integration_time_ms

```python
get_integration_time_ms(self) -> int
```

Configured integration time in ms.

#### Vl53l5cx.set_integration_time_ms

```python
set_integration_time_ms(self, ms: int) -> None
```

Set the integration time, 2–1000 ms. Autonomous mode only (no
effect in continuous ranging). Not while ranging.

#### Vl53l5cx.get_sharpener_percent

```python
get_sharpener_percent(self) -> int
```

Configured edge-sharpener strength, 0–99 %.

#### Vl53l5cx.set_sharpener_percent

```python
set_sharpener_percent(self, pct: int) -> None
```

Set the edge sharpener, 0–99 % (0 disables). Not while ranging.

#### Vl53l5cx.get_target_order

```python
get_target_order(self) -> int
```

TARGET_ORDER_CLOSEST or TARGET_ORDER_STRONGEST.

#### Vl53l5cx.set_target_order

```python
set_target_order(self, order: int) -> None
```

Order multi-target zones by CLOSEST or STRONGEST return. Not while
ranging.

#### Vl53l5cx.get_power_mode

```python
get_power_mode(self) -> int
```

POWER_MODE_SLEEP/WAKEUP/DEEP_SLEEP (uld constants).

#### Vl53l5cx.set_power_mode

```python
set_power_mode(self, mode: int) -> None
```

Enter sleep / wake / deep-sleep. Not while ranging. Waking from
DEEP_SLEEP re-downloads the firmware blob (init()).

#### Vl53l5cx.get_xtalk_margin

```python
get_xtalk_margin(self) -> int
```

Xtalk margin, whole kcps/SPAD (as ST).

#### Vl53l5cx.set_xtalk_margin

```python
set_xtalk_margin(self, margin_kcps: int) -> None
```

Xtalk margin, a whole number of kcps/SPAD, 0..10000 (as ST).

#### Vl53l5cx.calibrate_xtalk

```python
calibrate_xtalk(self, reflectance_percent: int, nb_samples: int, distance_mm: int) -> None
```

Run on-device crosstalk calibration against a flat target at
`distance_mm` with the given `reflectance_percent` (1..99) averaging
`nb_samples` (1..16). The result is captured into the xtalk buffer;
read it back with get_caldata_xtalk(). Blocks several seconds.

#### Vl53l5cx.get_caldata_xtalk

```python
get_caldata_xtalk(self) -> bytes
```

Read back the 776-byte xtalk calibration blob (save/restore).

#### Vl53l5cx.set_caldata_xtalk

```python
set_caldata_xtalk(self, blob: bytes) -> None
```

Restore a previously saved 776-byte xtalk calibration blob.

#### Vl53l5cx.get_detection_thresholds_enable

```python
get_detection_thresholds_enable(self) -> int
```

#### Vl53l5cx.set_detection_thresholds_enable

```python
set_detection_thresholds_enable(self, enabled: bool) -> None
```

#### Vl53l5cx.get_detection_thresholds

```python
get_detection_thresholds(self) -> list[depz_sensor_sdk.vl53l8.uld.DetectionThreshold]
```

#### Vl53l5cx.set_detection_thresholds

```python
set_detection_thresholds(self, thresholds: list[depz_sensor_sdk.vl53l8.uld.DetectionThreshold]) -> None
```

Program the 64 detection thresholds (interrupt-on-threshold). Each
entry is a dict: low_thresh, high_thresh, measurement, type, zone_num,
operation (see uld THRESH_* constants).

#### Vl53l5cx.set_detection_thresholds_auto_stop

```python
set_detection_thresholds_auto_stop(self, auto_stop: bool) -> None
```

#### Vl53l5cx.configure_motion_indicator

```python
configure_motion_indicator(self, distance_min_mm: int = 400, distance_max_mm: int = 1500) -> depz_sensor_sdk.vl53l8.uld.MotionConfig
```

Enable the motion indicator over [distance_min_mm, distance_max_mm]
and surface motion output in each frame's `.motion`. Returns the
underlying uld MotionConfig for advanced tuning.

On CH firmware the motion indicator and CNH share one DCI struct
(0xBFAC): this disarms CNH (`cnh_config` → None, no `cnh_raw`).

#### Vl53l5cx.start_ranging

```python
start_ranging(self) -> None
```

Configure the output list, start the sensor and the MCU stream.

#### Vl53l5cx.stop_ranging

```python
stop_ranging(self) -> None
```

#### Vl53l5cx.ranging *(property)*

#### Vl53l5cx.reassembler_discards *(property)*

Chunked frames discarded by the reassembler (gaps / offset errors).
Distinct from `frames.parse_errors` (ULD parsing failed).

#### Vl53l5cx.close

```python
close(self) -> None
```

#### Vl53l5cx.port *(property)*

#### Vl53l5cx.closed *(property)*

#### Vl53l5cx.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Vl53l5cx.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Vl53l5cx.request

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

#### Vl53l5cx.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Vl53l5cx.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Vl53l5cx.get_device_name

```python
get_device_name(self) -> str
```

#### Vl53l5cx.get_software_name

```python
get_software_name(self) -> str
```

#### Vl53l5cx.get_serial_number

```python
get_serial_number(self) -> str
```

#### Vl53l5cx.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Vl53l5cx.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Vl53l5cx.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Vl53l5cx.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Vl53l5cx.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Vl53l5cx.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Vl53l5cx.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Vl53l5cx.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Vl53l5cx.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Vl53l5cx.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Vl53l5cx.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Vl53l5cx.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Vl53l5cx.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### Vl53l7cx

```python
class Vl53l7cx(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

VL53L7CX ToF device (8×8 zones, 90° field of view). `init()` downloads
the ~84 KB L5/L7 sensor firmware (~1.4 s at the board's default 1 MHz
I2C), then configure and `start_ranging()` exactly as on `Vl53l8cx`.

Base class of the I2C family: `Vl53l5cx` (same blob, MZ module) and
`Vl53l7ch` (CH blob, adds CNH) inherit it.

#### Vl53l7cx.frames *(attribute)*

```python
frames: Stream[Vl53l8Frame]
```

The parsed-frame stream: `frames.on(cb)` subscribes (reader-thread
context; don't block), `frames(maxsize)` iterates (bounded, drop-oldest,
subscribes immediately — call before or after `start_ranging()`),
`frames.next(timeout)` waits for one; `dropped_counts` and `parse_errors`
(frames ULD parsing refused: corrupt frame, bad size — distinct from
`reassembler_discards`) are its counters.

#### Vl53l7cx.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Vl53l7cx.init

```python
init(self, *, progress: Callable[[str], NoneType] | None = None, write_progress: Callable[[int, int], NoneType] | None = None) -> None
```

Initialize the sensor: firmware blob download + default config.

Refuses non-L5/L7 silicon. After the sensor firmware runs, its
`module_type` tells L5 (MZ) from L7 (MZEVO); a mismatch with this
class (a board labelled L7 carrying an L5, or vice versa) is reported
as a warning — ranging still works, since the blob is shared.

#### Vl53l7cx.module_type *(property)*

Sensor module type read at init(): MODULE_TYPE_MZ (0) = VL53L5CX,
MODULE_TYPE_MZEVO (1) = VL53L7CX/CH. None before init().

#### Vl53l7cx.get_bridge_info

```python
get_bridge_info(self) -> depz_sensor_sdk.protocol.vl53l7.Vl53l7Info
```

Bridge counters and pin levels (never touches the sensor). Read it
before and after a run, not during one: each call takes the bus from
the stream and can itself cost a frame.

#### Vl53l7cx.set_i2c_speed_khz

```python
set_i2c_speed_khz(self, khz: int) -> int
```

Set the sensor-bus SCL frequency; the board snaps to the nearest of
100, 200, 400, 500 … 1000 kHz. Returns the value now in effect. Raises
`BusyError` mid-transfer — stop ranging first.

#### Vl53l7cx.pin_ctrl

```python
pin_ctrl(self, action: int) -> None
```

Drive the sensor's LPn / I2C_RST pins (`PinAction`). LPN_OFF and
SOFT_CYCLE drop the sensor's state: run `init()` again afterwards.

#### Vl53l7cx.xtalk_calibration_failed *(property)*

True when the last calibrate_xtalk() found nothing to calibrate (ST
XTALK_FAILED: "coverglass too good") — the sensor keeps its default
xtalk data.

#### Vl53l7cx.uld *(property)*

The underlying ULD driver (escape hatch for advanced DCI access).

unstable — not covered by the 1.0 freeze.

#### Vl53l7cx.variant *(property)*

'cx' | 'ch' (valid after init()).

#### Vl53l7cx.is_alive

```python
is_alive(self) -> bool
```

True when the sensor answers with its own silicon ids (a bus
error or a foreign id: False).

#### Vl53l7cx.get_resolution

```python
get_resolution(self) -> int
```

Active zone count: 16 (4×4) or 64 (8×8).

#### Vl53l7cx.set_resolution

```python
set_resolution(self, zones: int) -> None
```

Select the zone grid: RESOLUTION_4X4 (16) or RESOLUTION_8X8 (64).
Not while ranging.

#### Vl53l7cx.get_ranging_frequency_hz

```python
get_ranging_frequency_hz(self) -> int
```

Configured ranging frequency in Hz.

#### Vl53l7cx.set_ranging_frequency_hz

```python
set_ranging_frequency_hz(self, hz: int) -> None
```

Set the ranging frequency in Hz. Not while ranging.

At least 2 Hz on the VL53L8 (below that the sensor never enters its
ranging loop and streams nothing, contract 04), 1 Hz on L5/L7; at
most 60 Hz at 4×4 and 15 Hz at 8×8 (contract 11 §3) — judged by the
resolution last set or read through this class (4×4 after init).
Refused host-side, nothing reaches the bus.

#### Vl53l7cx.get_ranging_mode

```python
get_ranging_mode(self) -> int
```

RANGING_MODE_CONTINUOUS or RANGING_MODE_AUTONOMOUS.

#### Vl53l7cx.set_ranging_mode

```python
set_ranging_mode(self, mode: int) -> None
```

Set CONTINUOUS (free-running) or AUTONOMOUS (integrate-then-idle)
ranging. Not while ranging.

#### Vl53l7cx.get_integration_time_ms

```python
get_integration_time_ms(self) -> int
```

Configured integration time in ms.

#### Vl53l7cx.set_integration_time_ms

```python
set_integration_time_ms(self, ms: int) -> None
```

Set the integration time, 2–1000 ms. Autonomous mode only (no
effect in continuous ranging). Not while ranging.

#### Vl53l7cx.get_sharpener_percent

```python
get_sharpener_percent(self) -> int
```

Configured edge-sharpener strength, 0–99 %.

#### Vl53l7cx.set_sharpener_percent

```python
set_sharpener_percent(self, pct: int) -> None
```

Set the edge sharpener, 0–99 % (0 disables). Not while ranging.

#### Vl53l7cx.get_target_order

```python
get_target_order(self) -> int
```

TARGET_ORDER_CLOSEST or TARGET_ORDER_STRONGEST.

#### Vl53l7cx.set_target_order

```python
set_target_order(self, order: int) -> None
```

Order multi-target zones by CLOSEST or STRONGEST return. Not while
ranging.

#### Vl53l7cx.get_power_mode

```python
get_power_mode(self) -> int
```

POWER_MODE_SLEEP/WAKEUP/DEEP_SLEEP (uld constants).

#### Vl53l7cx.set_power_mode

```python
set_power_mode(self, mode: int) -> None
```

Enter sleep / wake / deep-sleep. Not while ranging. Waking from
DEEP_SLEEP re-downloads the firmware blob (init()).

#### Vl53l7cx.get_xtalk_margin

```python
get_xtalk_margin(self) -> int
```

Xtalk margin, whole kcps/SPAD (as ST).

#### Vl53l7cx.set_xtalk_margin

```python
set_xtalk_margin(self, margin_kcps: int) -> None
```

Xtalk margin, a whole number of kcps/SPAD, 0..10000 (as ST).

#### Vl53l7cx.calibrate_xtalk

```python
calibrate_xtalk(self, reflectance_percent: int, nb_samples: int, distance_mm: int) -> None
```

Run on-device crosstalk calibration against a flat target at
`distance_mm` with the given `reflectance_percent` (1..99) averaging
`nb_samples` (1..16). The result is captured into the xtalk buffer;
read it back with get_caldata_xtalk(). Blocks several seconds.

#### Vl53l7cx.get_caldata_xtalk

```python
get_caldata_xtalk(self) -> bytes
```

Read back the 776-byte xtalk calibration blob (save/restore).

#### Vl53l7cx.set_caldata_xtalk

```python
set_caldata_xtalk(self, blob: bytes) -> None
```

Restore a previously saved 776-byte xtalk calibration blob.

#### Vl53l7cx.get_detection_thresholds_enable

```python
get_detection_thresholds_enable(self) -> int
```

#### Vl53l7cx.set_detection_thresholds_enable

```python
set_detection_thresholds_enable(self, enabled: bool) -> None
```

#### Vl53l7cx.get_detection_thresholds

```python
get_detection_thresholds(self) -> list[depz_sensor_sdk.vl53l8.uld.DetectionThreshold]
```

#### Vl53l7cx.set_detection_thresholds

```python
set_detection_thresholds(self, thresholds: list[depz_sensor_sdk.vl53l8.uld.DetectionThreshold]) -> None
```

Program the 64 detection thresholds (interrupt-on-threshold). Each
entry is a dict: low_thresh, high_thresh, measurement, type, zone_num,
operation (see uld THRESH_* constants).

#### Vl53l7cx.set_detection_thresholds_auto_stop

```python
set_detection_thresholds_auto_stop(self, auto_stop: bool) -> None
```

#### Vl53l7cx.configure_motion_indicator

```python
configure_motion_indicator(self, distance_min_mm: int = 400, distance_max_mm: int = 1500) -> depz_sensor_sdk.vl53l8.uld.MotionConfig
```

Enable the motion indicator over [distance_min_mm, distance_max_mm]
and surface motion output in each frame's `.motion`. Returns the
underlying uld MotionConfig for advanced tuning.

On CH firmware the motion indicator and CNH share one DCI struct
(0xBFAC): this disarms CNH (`cnh_config` → None, no `cnh_raw`).

#### Vl53l7cx.start_ranging

```python
start_ranging(self) -> None
```

Configure the output list, start the sensor and the MCU stream.

#### Vl53l7cx.stop_ranging

```python
stop_ranging(self) -> None
```

#### Vl53l7cx.ranging *(property)*

#### Vl53l7cx.reassembler_discards *(property)*

Chunked frames discarded by the reassembler (gaps / offset errors).
Distinct from `frames.parse_errors` (ULD parsing failed).

#### Vl53l7cx.close

```python
close(self) -> None
```

#### Vl53l7cx.port *(property)*

#### Vl53l7cx.closed *(property)*

#### Vl53l7cx.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Vl53l7cx.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Vl53l7cx.request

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

#### Vl53l7cx.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Vl53l7cx.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Vl53l7cx.get_device_name

```python
get_device_name(self) -> str
```

#### Vl53l7cx.get_software_name

```python
get_software_name(self) -> str
```

#### Vl53l7cx.get_serial_number

```python
get_serial_number(self) -> str
```

#### Vl53l7cx.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Vl53l7cx.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Vl53l7cx.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Vl53l7cx.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Vl53l7cx.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Vl53l7cx.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Vl53l7cx.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Vl53l7cx.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Vl53l7cx.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Vl53l7cx.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Vl53l7cx.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Vl53l7cx.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Vl53l7cx.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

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

## VL53L0X / L1CX / L1CB / L3CX / L4CX (ToF)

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

### Vl53l0x

```python
class Vl53l0x(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

VL53L0X (2 m, 1-byte register addresses, 400 kHz): ULD API 1.0.4 with
ranging profiles (default / long-range / high-speed / high-accuracy),
offset and crosstalk calibration, reference-SPAD management.

#### Vl53l0x.measurements *(attribute)*

```python
measurements: Stream[Vl53lxMeasurement]
```

The measurement stream: `measurements.on(cb)` subscribes (reader-thread
context; don't block), `measurements(maxsize)` iterates (bounded,
drop-oldest, subscribes immediately — call before or after
`start_ranging()`), `measurements.next(timeout)` waits for one;
`dropped_counts` and `parse_errors` (reports the driver failed to decode)
are its counters.

#### Vl53l0x.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Vl53l0x.board_name *(property)*

The board's device name (bootloader metablock), e.g.
``DEPZ ToF Sensor VL53L4CX USB v2.1 TEXAMPLE03``.

#### Vl53l0x.detected *(property)*

The product the device name carries, or None on an unstamped
board (then pass ``product=`` to init).

#### Vl53l0x.product *(property)*

The product init() bound (None before init).

#### Vl53l0x.driver_kind *(property)*

#### Vl53l0x.driver *(property)*

The ULD port in use — escape hatch for product-specific calls
(L0X reference SPADs, L1 distance modes by register...).

unstable — not covered by the 1.0 freeze.

#### Vl53l0x.initialized *(property)*

#### Vl53l0x.driver_kinds

```python
driver_kinds(self, product: str | None = None) -> tuple[str, ...]
```

The driver kinds a product has (default: this board's).

#### Vl53l0x.init

```python
init(self, driver: str | None = None, *, product: str | None = None) -> None
```

Bind the (product, driver kind) pair and initialise the sensor.

`product` defaults to this class's product, else the board's device
name; `driver` defaults to the product's first kind in DRIVER_KINDS
order (``uld``, else ``ulp``, else ``histogram``). A pair the table has
no row for raises NotImplementedError naming what the product has.

#### Vl53l0x.identify_product

```python
identify_product(self) -> dict[str, typing.Any]
```

Everything about what is connected (needs init()). `model_id_ok`
is a cross-check only: L1CX/L1CB and L4CD/L4CX share their ids.
(Until 0.7.0 this was `identify()`, which now is the base class's
parsed firmware name, as on every device.)

#### Vl53l0x.notes

```python
notes(self) -> list[str]
```

The lines a UI should show about the chosen pair: product named by
hand, a borrowed driver, a pair that reaches less than the board is
rated for, the driver's caveat.

#### Vl53l0x.supports

```python
supports(self, group: str) -> bool
```

Whether this product/driver serves an optional capability group:
mode, timing, offset, calib_offset, xtalk, calib_xtalk, thresholds,
signal_thresh, sigma_thresh, roi, temp_update, refspad.

#### Vl53l0x.modes *(property)*

Named ranging modes, first = what init leaves; () if none.

#### Vl53l0x.xshut

```python
xshut(self, action: int) -> None
```

Drive XSHUT: XSHUT_OFF / XSHUT_ON / XSHUT_RESET (1 ms pulse + 5 ms
wait; the host confirms the boot). OFF and RESET stop the stream; the
sensor then holds none of the configuration — init() again.

#### Vl53l0x.bridge_info

```python
bridge_info(self) -> depz_sensor_sdk.protocol.vl53lx.Vl53lxInfo
```

RPT_VL53_INFO — the bridge's own counters and settings; touches no
sensor register, safe while streaming.

#### Vl53l0x.configure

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

#### Vl53l0x.get_range_timing

```python
get_range_timing(self) -> tuple[int, int]
```

→ (timing_budget_ms, inter_measurement_ms) read back from the
sensor; 0 for the period means continuous.

#### Vl53l0x.get_mode

```python
get_mode(self) -> str | None
```

The ranging mode in use, or None on a product without modes.

#### Vl53l0x.budget_choices

```python
budget_choices(self) -> tuple[int, ...]
```

The only budgets accepted right now (ascending), or () when any
integer in ``identify_product()['budget_ms']`` will do. Can move with the mode
(VL53L1: 15 ms exists in short mode only).

#### Vl53l0x.snap_budget

```python
snap_budget(self, budget_ms: int) -> int
```

The nearest budget this product will actually accept.

#### Vl53l0x.get_offset_mm

```python
get_offset_mm(self) -> int
```

#### Vl53l0x.set_offset_mm

```python
set_offset_mm(self, offset_mm: int) -> None
```

#### Vl53l0x.get_xtalk_kcps

```python
get_xtalk_kcps(self) -> int
```

#### Vl53l0x.set_xtalk_kcps

```python
set_xtalk_kcps(self, xtalk_kcps: int) -> None
```

#### Vl53l0x.calibrate_offset

```python
calibrate_offset(self, target_dist_mm: int, nb_samples: int | None = None) -> int
```

Offset calibration against a flat target at `target_dist_mm`;
returns the offset now programmed. Store it on the host: it lives in
sensor RAM and is lost on reset.

#### Vl53l0x.calibrate_xtalk

```python
calibrate_xtalk(self, target_dist_mm: int, nb_samples: int | None = None) -> int
```

Crosstalk calibration against a target at `target_dist_mm`;
returns the xtalk now programmed (kcps). Store it on the host.

#### Vl53l0x.get_detection_thresholds

```python
get_detection_thresholds(self) -> tuple[int, int, int]
```

→ (distance_low_mm, distance_high_mm, window).

#### Vl53l0x.set_detection_thresholds

```python
set_detection_thresholds(self, distance_low_mm: int, distance_high_mm: int, window: int) -> None
```

Arm the distance-window interrupt: INT (and so the stream) only on
a qualifying event. Stays armed until the next init/configure. The
distances are u16 registers, the window a u8 one: a value outside is
refused before anything is written, never masked (contract 07 §3).

#### Vl53l0x.get_signal_threshold_kcps

```python
get_signal_threshold_kcps(self) -> int
```

#### Vl53l0x.set_signal_threshold_kcps

```python
set_signal_threshold_kcps(self, signal_kcps: int) -> None
```

#### Vl53l0x.get_sigma_threshold_mm

```python
get_sigma_threshold_mm(self) -> int
```

#### Vl53l0x.set_sigma_threshold_mm

```python
set_sigma_threshold_mm(self, sigma_mm: int) -> None
```

#### Vl53l0x.get_roi

```python
get_roi(self) -> tuple[int, int]
```

→ (x, y) SPAD window size.

#### Vl53l0x.set_roi

```python
set_roi(self, x: int, y: int) -> None
```

#### Vl53l0x.get_roi_center

```python
get_roi_center(self) -> int
```

#### Vl53l0x.set_roi_center

```python
set_roi_center(self, center_spad: int) -> None
```

The ROI centre SPAD, a u8 register: a value outside 0..255 is
refused before anything is written, never masked (contract 07 §3).

#### Vl53l0x.start_temperature_update

```python
start_temperature_update(self) -> None
```

Re-run VHV after an ambient change over 8 °C.

#### Vl53l0x.perform_ref_spad_management

```python
perform_ref_spad_management(self) -> tuple[int, int]
```

VL53L0X: re-measure the reference SPADs.

#### Vl53l0x.start_ranging

```python
start_ranging(self) -> None
```

Start the sensor's ranging loop and arm the MCU stream: one
RPT_VL53_STREAM per INT edge, followed on the MCU by the driver's
interrupt-release writes.

#### Vl53l0x.stop_ranging

```python
stop_ranging(self) -> None
```

#### Vl53l0x.ranging *(property)*

#### Vl53l0x.measure_once

```python
measure_once(self, timeout: float = 1.0) -> depz_sensor_sdk.vl53lx.Vl53lxMeasurement
```

Single poll-mode measurement: start ranging, wait for data-ready,
read, release the interrupt, stop. Raises while the stream runs.

#### Vl53l0x.close

```python
close(self) -> None
```

#### Vl53l0x.port *(property)*

#### Vl53l0x.closed *(property)*

#### Vl53l0x.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Vl53l0x.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Vl53l0x.request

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

#### Vl53l0x.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Vl53l0x.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Vl53l0x.get_device_name

```python
get_device_name(self) -> str
```

#### Vl53l0x.get_software_name

```python
get_software_name(self) -> str
```

#### Vl53l0x.get_serial_number

```python
get_serial_number(self) -> str
```

#### Vl53l0x.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Vl53l0x.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Vl53l0x.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Vl53l0x.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Vl53l0x.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Vl53l0x.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Vl53l0x.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Vl53l0x.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Vl53l0x.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Vl53l0x.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Vl53l0x.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Vl53l0x.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Vl53l0x.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### Vl53l1cx

```python
class Vl53l1cx(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

VL53L1CX (4 m): VL53L1X ULD (short / long distance modes, tabulated
budgets, calibrations, thresholds, ROI) or the histogram driver.

#### Vl53l1cx.measurements *(attribute)*

```python
measurements: Stream[Vl53lxMeasurement]
```

The measurement stream: `measurements.on(cb)` subscribes (reader-thread
context; don't block), `measurements(maxsize)` iterates (bounded,
drop-oldest, subscribes immediately — call before or after
`start_ranging()`), `measurements.next(timeout)` waits for one;
`dropped_counts` and `parse_errors` (reports the driver failed to decode)
are its counters.

#### Vl53l1cx.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Vl53l1cx.board_name *(property)*

The board's device name (bootloader metablock), e.g.
``DEPZ ToF Sensor VL53L4CX USB v2.1 TEXAMPLE03``.

#### Vl53l1cx.detected *(property)*

The product the device name carries, or None on an unstamped
board (then pass ``product=`` to init).

#### Vl53l1cx.product *(property)*

The product init() bound (None before init).

#### Vl53l1cx.driver_kind *(property)*

#### Vl53l1cx.driver *(property)*

The ULD port in use — escape hatch for product-specific calls
(L0X reference SPADs, L1 distance modes by register...).

unstable — not covered by the 1.0 freeze.

#### Vl53l1cx.initialized *(property)*

#### Vl53l1cx.driver_kinds

```python
driver_kinds(self, product: str | None = None) -> tuple[str, ...]
```

The driver kinds a product has (default: this board's).

#### Vl53l1cx.init

```python
init(self, driver: str | None = None, *, product: str | None = None) -> None
```

Bind the (product, driver kind) pair and initialise the sensor.

`product` defaults to this class's product, else the board's device
name; `driver` defaults to the product's first kind in DRIVER_KINDS
order (``uld``, else ``ulp``, else ``histogram``). A pair the table has
no row for raises NotImplementedError naming what the product has.

#### Vl53l1cx.identify_product

```python
identify_product(self) -> dict[str, typing.Any]
```

Everything about what is connected (needs init()). `model_id_ok`
is a cross-check only: L1CX/L1CB and L4CD/L4CX share their ids.
(Until 0.7.0 this was `identify()`, which now is the base class's
parsed firmware name, as on every device.)

#### Vl53l1cx.notes

```python
notes(self) -> list[str]
```

The lines a UI should show about the chosen pair: product named by
hand, a borrowed driver, a pair that reaches less than the board is
rated for, the driver's caveat.

#### Vl53l1cx.supports

```python
supports(self, group: str) -> bool
```

Whether this product/driver serves an optional capability group:
mode, timing, offset, calib_offset, xtalk, calib_xtalk, thresholds,
signal_thresh, sigma_thresh, roi, temp_update, refspad.

#### Vl53l1cx.modes *(property)*

Named ranging modes, first = what init leaves; () if none.

#### Vl53l1cx.xshut

```python
xshut(self, action: int) -> None
```

Drive XSHUT: XSHUT_OFF / XSHUT_ON / XSHUT_RESET (1 ms pulse + 5 ms
wait; the host confirms the boot). OFF and RESET stop the stream; the
sensor then holds none of the configuration — init() again.

#### Vl53l1cx.bridge_info

```python
bridge_info(self) -> depz_sensor_sdk.protocol.vl53lx.Vl53lxInfo
```

RPT_VL53_INFO — the bridge's own counters and settings; touches no
sensor register, safe while streaming.

#### Vl53l1cx.configure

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

#### Vl53l1cx.get_range_timing

```python
get_range_timing(self) -> tuple[int, int]
```

→ (timing_budget_ms, inter_measurement_ms) read back from the
sensor; 0 for the period means continuous.

#### Vl53l1cx.get_mode

```python
get_mode(self) -> str | None
```

The ranging mode in use, or None on a product without modes.

#### Vl53l1cx.budget_choices

```python
budget_choices(self) -> tuple[int, ...]
```

The only budgets accepted right now (ascending), or () when any
integer in ``identify_product()['budget_ms']`` will do. Can move with the mode
(VL53L1: 15 ms exists in short mode only).

#### Vl53l1cx.snap_budget

```python
snap_budget(self, budget_ms: int) -> int
```

The nearest budget this product will actually accept.

#### Vl53l1cx.get_offset_mm

```python
get_offset_mm(self) -> int
```

#### Vl53l1cx.set_offset_mm

```python
set_offset_mm(self, offset_mm: int) -> None
```

#### Vl53l1cx.get_xtalk_kcps

```python
get_xtalk_kcps(self) -> int
```

#### Vl53l1cx.set_xtalk_kcps

```python
set_xtalk_kcps(self, xtalk_kcps: int) -> None
```

#### Vl53l1cx.calibrate_offset

```python
calibrate_offset(self, target_dist_mm: int, nb_samples: int | None = None) -> int
```

Offset calibration against a flat target at `target_dist_mm`;
returns the offset now programmed. Store it on the host: it lives in
sensor RAM and is lost on reset.

#### Vl53l1cx.calibrate_xtalk

```python
calibrate_xtalk(self, target_dist_mm: int, nb_samples: int | None = None) -> int
```

Crosstalk calibration against a target at `target_dist_mm`;
returns the xtalk now programmed (kcps). Store it on the host.

#### Vl53l1cx.get_detection_thresholds

```python
get_detection_thresholds(self) -> tuple[int, int, int]
```

→ (distance_low_mm, distance_high_mm, window).

#### Vl53l1cx.set_detection_thresholds

```python
set_detection_thresholds(self, distance_low_mm: int, distance_high_mm: int, window: int) -> None
```

Arm the distance-window interrupt: INT (and so the stream) only on
a qualifying event. Stays armed until the next init/configure. The
distances are u16 registers, the window a u8 one: a value outside is
refused before anything is written, never masked (contract 07 §3).

#### Vl53l1cx.get_signal_threshold_kcps

```python
get_signal_threshold_kcps(self) -> int
```

#### Vl53l1cx.set_signal_threshold_kcps

```python
set_signal_threshold_kcps(self, signal_kcps: int) -> None
```

#### Vl53l1cx.get_sigma_threshold_mm

```python
get_sigma_threshold_mm(self) -> int
```

#### Vl53l1cx.set_sigma_threshold_mm

```python
set_sigma_threshold_mm(self, sigma_mm: int) -> None
```

#### Vl53l1cx.get_roi

```python
get_roi(self) -> tuple[int, int]
```

→ (x, y) SPAD window size.

#### Vl53l1cx.set_roi

```python
set_roi(self, x: int, y: int) -> None
```

#### Vl53l1cx.get_roi_center

```python
get_roi_center(self) -> int
```

#### Vl53l1cx.set_roi_center

```python
set_roi_center(self, center_spad: int) -> None
```

The ROI centre SPAD, a u8 register: a value outside 0..255 is
refused before anything is written, never masked (contract 07 §3).

#### Vl53l1cx.start_temperature_update

```python
start_temperature_update(self) -> None
```

Re-run VHV after an ambient change over 8 °C.

#### Vl53l1cx.perform_ref_spad_management

```python
perform_ref_spad_management(self) -> tuple[int, int]
```

VL53L0X: re-measure the reference SPADs.

#### Vl53l1cx.start_ranging

```python
start_ranging(self) -> None
```

Start the sensor's ranging loop and arm the MCU stream: one
RPT_VL53_STREAM per INT edge, followed on the MCU by the driver's
interrupt-release writes.

#### Vl53l1cx.stop_ranging

```python
stop_ranging(self) -> None
```

#### Vl53l1cx.ranging *(property)*

#### Vl53l1cx.measure_once

```python
measure_once(self, timeout: float = 1.0) -> depz_sensor_sdk.vl53lx.Vl53lxMeasurement
```

Single poll-mode measurement: start ranging, wait for data-ready,
read, release the interrupt, stop. Raises while the stream runs.

#### Vl53l1cx.close

```python
close(self) -> None
```

#### Vl53l1cx.port *(property)*

#### Vl53l1cx.closed *(property)*

#### Vl53l1cx.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Vl53l1cx.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Vl53l1cx.request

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

#### Vl53l1cx.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Vl53l1cx.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Vl53l1cx.get_device_name

```python
get_device_name(self) -> str
```

#### Vl53l1cx.get_software_name

```python
get_software_name(self) -> str
```

#### Vl53l1cx.get_serial_number

```python
get_serial_number(self) -> str
```

#### Vl53l1cx.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Vl53l1cx.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Vl53l1cx.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Vl53l1cx.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Vl53l1cx.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Vl53l1cx.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Vl53l1cx.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Vl53l1cx.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Vl53l1cx.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Vl53l1cx.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Vl53l1cx.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Vl53l1cx.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Vl53l1cx.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### Vl53l1cb

```python
class Vl53l1cb(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

VL53L1CB (8 m, cover-glass module): same die and drivers as VL53L1CX;
usually the one that needs a crosstalk calibration.

#### Vl53l1cb.measurements *(attribute)*

```python
measurements: Stream[Vl53lxMeasurement]
```

The measurement stream: `measurements.on(cb)` subscribes (reader-thread
context; don't block), `measurements(maxsize)` iterates (bounded,
drop-oldest, subscribes immediately — call before or after
`start_ranging()`), `measurements.next(timeout)` waits for one;
`dropped_counts` and `parse_errors` (reports the driver failed to decode)
are its counters.

#### Vl53l1cb.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Vl53l1cb.board_name *(property)*

The board's device name (bootloader metablock), e.g.
``DEPZ ToF Sensor VL53L4CX USB v2.1 TEXAMPLE03``.

#### Vl53l1cb.detected *(property)*

The product the device name carries, or None on an unstamped
board (then pass ``product=`` to init).

#### Vl53l1cb.product *(property)*

The product init() bound (None before init).

#### Vl53l1cb.driver_kind *(property)*

#### Vl53l1cb.driver *(property)*

The ULD port in use — escape hatch for product-specific calls
(L0X reference SPADs, L1 distance modes by register...).

unstable — not covered by the 1.0 freeze.

#### Vl53l1cb.initialized *(property)*

#### Vl53l1cb.driver_kinds

```python
driver_kinds(self, product: str | None = None) -> tuple[str, ...]
```

The driver kinds a product has (default: this board's).

#### Vl53l1cb.init

```python
init(self, driver: str | None = None, *, product: str | None = None) -> None
```

Bind the (product, driver kind) pair and initialise the sensor.

`product` defaults to this class's product, else the board's device
name; `driver` defaults to the product's first kind in DRIVER_KINDS
order (``uld``, else ``ulp``, else ``histogram``). A pair the table has
no row for raises NotImplementedError naming what the product has.

#### Vl53l1cb.identify_product

```python
identify_product(self) -> dict[str, typing.Any]
```

Everything about what is connected (needs init()). `model_id_ok`
is a cross-check only: L1CX/L1CB and L4CD/L4CX share their ids.
(Until 0.7.0 this was `identify()`, which now is the base class's
parsed firmware name, as on every device.)

#### Vl53l1cb.notes

```python
notes(self) -> list[str]
```

The lines a UI should show about the chosen pair: product named by
hand, a borrowed driver, a pair that reaches less than the board is
rated for, the driver's caveat.

#### Vl53l1cb.supports

```python
supports(self, group: str) -> bool
```

Whether this product/driver serves an optional capability group:
mode, timing, offset, calib_offset, xtalk, calib_xtalk, thresholds,
signal_thresh, sigma_thresh, roi, temp_update, refspad.

#### Vl53l1cb.modes *(property)*

Named ranging modes, first = what init leaves; () if none.

#### Vl53l1cb.xshut

```python
xshut(self, action: int) -> None
```

Drive XSHUT: XSHUT_OFF / XSHUT_ON / XSHUT_RESET (1 ms pulse + 5 ms
wait; the host confirms the boot). OFF and RESET stop the stream; the
sensor then holds none of the configuration — init() again.

#### Vl53l1cb.bridge_info

```python
bridge_info(self) -> depz_sensor_sdk.protocol.vl53lx.Vl53lxInfo
```

RPT_VL53_INFO — the bridge's own counters and settings; touches no
sensor register, safe while streaming.

#### Vl53l1cb.configure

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

#### Vl53l1cb.get_range_timing

```python
get_range_timing(self) -> tuple[int, int]
```

→ (timing_budget_ms, inter_measurement_ms) read back from the
sensor; 0 for the period means continuous.

#### Vl53l1cb.get_mode

```python
get_mode(self) -> str | None
```

The ranging mode in use, or None on a product without modes.

#### Vl53l1cb.budget_choices

```python
budget_choices(self) -> tuple[int, ...]
```

The only budgets accepted right now (ascending), or () when any
integer in ``identify_product()['budget_ms']`` will do. Can move with the mode
(VL53L1: 15 ms exists in short mode only).

#### Vl53l1cb.snap_budget

```python
snap_budget(self, budget_ms: int) -> int
```

The nearest budget this product will actually accept.

#### Vl53l1cb.get_offset_mm

```python
get_offset_mm(self) -> int
```

#### Vl53l1cb.set_offset_mm

```python
set_offset_mm(self, offset_mm: int) -> None
```

#### Vl53l1cb.get_xtalk_kcps

```python
get_xtalk_kcps(self) -> int
```

#### Vl53l1cb.set_xtalk_kcps

```python
set_xtalk_kcps(self, xtalk_kcps: int) -> None
```

#### Vl53l1cb.calibrate_offset

```python
calibrate_offset(self, target_dist_mm: int, nb_samples: int | None = None) -> int
```

Offset calibration against a flat target at `target_dist_mm`;
returns the offset now programmed. Store it on the host: it lives in
sensor RAM and is lost on reset.

#### Vl53l1cb.calibrate_xtalk

```python
calibrate_xtalk(self, target_dist_mm: int, nb_samples: int | None = None) -> int
```

Crosstalk calibration against a target at `target_dist_mm`;
returns the xtalk now programmed (kcps). Store it on the host.

#### Vl53l1cb.get_detection_thresholds

```python
get_detection_thresholds(self) -> tuple[int, int, int]
```

→ (distance_low_mm, distance_high_mm, window).

#### Vl53l1cb.set_detection_thresholds

```python
set_detection_thresholds(self, distance_low_mm: int, distance_high_mm: int, window: int) -> None
```

Arm the distance-window interrupt: INT (and so the stream) only on
a qualifying event. Stays armed until the next init/configure. The
distances are u16 registers, the window a u8 one: a value outside is
refused before anything is written, never masked (contract 07 §3).

#### Vl53l1cb.get_signal_threshold_kcps

```python
get_signal_threshold_kcps(self) -> int
```

#### Vl53l1cb.set_signal_threshold_kcps

```python
set_signal_threshold_kcps(self, signal_kcps: int) -> None
```

#### Vl53l1cb.get_sigma_threshold_mm

```python
get_sigma_threshold_mm(self) -> int
```

#### Vl53l1cb.set_sigma_threshold_mm

```python
set_sigma_threshold_mm(self, sigma_mm: int) -> None
```

#### Vl53l1cb.get_roi

```python
get_roi(self) -> tuple[int, int]
```

→ (x, y) SPAD window size.

#### Vl53l1cb.set_roi

```python
set_roi(self, x: int, y: int) -> None
```

#### Vl53l1cb.get_roi_center

```python
get_roi_center(self) -> int
```

#### Vl53l1cb.set_roi_center

```python
set_roi_center(self, center_spad: int) -> None
```

The ROI centre SPAD, a u8 register: a value outside 0..255 is
refused before anything is written, never masked (contract 07 §3).

#### Vl53l1cb.start_temperature_update

```python
start_temperature_update(self) -> None
```

Re-run VHV after an ambient change over 8 °C.

#### Vl53l1cb.perform_ref_spad_management

```python
perform_ref_spad_management(self) -> tuple[int, int]
```

VL53L0X: re-measure the reference SPADs.

#### Vl53l1cb.start_ranging

```python
start_ranging(self) -> None
```

Start the sensor's ranging loop and arm the MCU stream: one
RPT_VL53_STREAM per INT edge, followed on the MCU by the driver's
interrupt-release writes.

#### Vl53l1cb.stop_ranging

```python
stop_ranging(self) -> None
```

#### Vl53l1cb.ranging *(property)*

#### Vl53l1cb.measure_once

```python
measure_once(self, timeout: float = 1.0) -> depz_sensor_sdk.vl53lx.Vl53lxMeasurement
```

Single poll-mode measurement: start ranging, wait for data-ready,
read, release the interrupt, stop. Raises while the stream runs.

#### Vl53l1cb.close

```python
close(self) -> None
```

#### Vl53l1cb.port *(property)*

#### Vl53l1cb.closed *(property)*

#### Vl53l1cb.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Vl53l1cb.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Vl53l1cb.request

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

#### Vl53l1cb.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Vl53l1cb.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Vl53l1cb.get_device_name

```python
get_device_name(self) -> str
```

#### Vl53l1cb.get_software_name

```python
get_software_name(self) -> str
```

#### Vl53l1cb.get_serial_number

```python
get_serial_number(self) -> str
```

#### Vl53l1cb.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Vl53l1cb.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Vl53l1cb.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Vl53l1cb.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Vl53l1cb.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Vl53l1cb.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Vl53l1cb.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Vl53l1cb.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Vl53l1cb.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Vl53l1cb.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Vl53l1cb.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Vl53l1cb.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Vl53l1cb.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

### Vl53l3cx

```python
class Vl53l3cx(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

VL53L3CX (3 m): ST's ULP driver (single target) or the histogram driver
(several targets per frame).

#### Vl53l3cx.measurements *(attribute)*

```python
measurements: Stream[Vl53lxMeasurement]
```

The measurement stream: `measurements.on(cb)` subscribes (reader-thread
context; don't block), `measurements(maxsize)` iterates (bounded,
drop-oldest, subscribes immediately — call before or after
`start_ranging()`), `measurements.next(timeout)` waits for one;
`dropped_counts` and `parse_errors` (reports the driver failed to decode)
are its counters.

#### Vl53l3cx.events *(attribute)*

```python
events: Stream[DeviceEvent]
```

The unsolicited / diagnostic events (contract 07 §2): `events.on(cb)`
subscribes (reader-thread context; do not block) and returns an
unsubscribe function, `events(maxsize)` is a bounded drop-oldest iterator
that subscribes immediately, `events.dropped_counts` its queues' drops.

#### Vl53l3cx.board_name *(property)*

The board's device name (bootloader metablock), e.g.
``DEPZ ToF Sensor VL53L4CX USB v2.1 TEXAMPLE03``.

#### Vl53l3cx.detected *(property)*

The product the device name carries, or None on an unstamped
board (then pass ``product=`` to init).

#### Vl53l3cx.product *(property)*

The product init() bound (None before init).

#### Vl53l3cx.driver_kind *(property)*

#### Vl53l3cx.driver *(property)*

The ULD port in use — escape hatch for product-specific calls
(L0X reference SPADs, L1 distance modes by register...).

unstable — not covered by the 1.0 freeze.

#### Vl53l3cx.initialized *(property)*

#### Vl53l3cx.driver_kinds

```python
driver_kinds(self, product: str | None = None) -> tuple[str, ...]
```

The driver kinds a product has (default: this board's).

#### Vl53l3cx.init

```python
init(self, driver: str | None = None, *, product: str | None = None) -> None
```

Bind the (product, driver kind) pair and initialise the sensor.

`product` defaults to this class's product, else the board's device
name; `driver` defaults to the product's first kind in DRIVER_KINDS
order (``uld``, else ``ulp``, else ``histogram``). A pair the table has
no row for raises NotImplementedError naming what the product has.

#### Vl53l3cx.identify_product

```python
identify_product(self) -> dict[str, typing.Any]
```

Everything about what is connected (needs init()). `model_id_ok`
is a cross-check only: L1CX/L1CB and L4CD/L4CX share their ids.
(Until 0.7.0 this was `identify()`, which now is the base class's
parsed firmware name, as on every device.)

#### Vl53l3cx.notes

```python
notes(self) -> list[str]
```

The lines a UI should show about the chosen pair: product named by
hand, a borrowed driver, a pair that reaches less than the board is
rated for, the driver's caveat.

#### Vl53l3cx.supports

```python
supports(self, group: str) -> bool
```

Whether this product/driver serves an optional capability group:
mode, timing, offset, calib_offset, xtalk, calib_xtalk, thresholds,
signal_thresh, sigma_thresh, roi, temp_update, refspad.

#### Vl53l3cx.modes *(property)*

Named ranging modes, first = what init leaves; () if none.

#### Vl53l3cx.xshut

```python
xshut(self, action: int) -> None
```

Drive XSHUT: XSHUT_OFF / XSHUT_ON / XSHUT_RESET (1 ms pulse + 5 ms
wait; the host confirms the boot). OFF and RESET stop the stream; the
sensor then holds none of the configuration — init() again.

#### Vl53l3cx.bridge_info

```python
bridge_info(self) -> depz_sensor_sdk.protocol.vl53lx.Vl53lxInfo
```

RPT_VL53_INFO — the bridge's own counters and settings; touches no
sensor register, safe while streaming.

#### Vl53l3cx.configure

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

#### Vl53l3cx.get_range_timing

```python
get_range_timing(self) -> tuple[int, int]
```

→ (timing_budget_ms, inter_measurement_ms) read back from the
sensor; 0 for the period means continuous.

#### Vl53l3cx.get_mode

```python
get_mode(self) -> str | None
```

The ranging mode in use, or None on a product without modes.

#### Vl53l3cx.budget_choices

```python
budget_choices(self) -> tuple[int, ...]
```

The only budgets accepted right now (ascending), or () when any
integer in ``identify_product()['budget_ms']`` will do. Can move with the mode
(VL53L1: 15 ms exists in short mode only).

#### Vl53l3cx.snap_budget

```python
snap_budget(self, budget_ms: int) -> int
```

The nearest budget this product will actually accept.

#### Vl53l3cx.get_offset_mm

```python
get_offset_mm(self) -> int
```

#### Vl53l3cx.set_offset_mm

```python
set_offset_mm(self, offset_mm: int) -> None
```

#### Vl53l3cx.get_xtalk_kcps

```python
get_xtalk_kcps(self) -> int
```

#### Vl53l3cx.set_xtalk_kcps

```python
set_xtalk_kcps(self, xtalk_kcps: int) -> None
```

#### Vl53l3cx.calibrate_offset

```python
calibrate_offset(self, target_dist_mm: int, nb_samples: int | None = None) -> int
```

Offset calibration against a flat target at `target_dist_mm`;
returns the offset now programmed. Store it on the host: it lives in
sensor RAM and is lost on reset.

#### Vl53l3cx.calibrate_xtalk

```python
calibrate_xtalk(self, target_dist_mm: int, nb_samples: int | None = None) -> int
```

Crosstalk calibration against a target at `target_dist_mm`;
returns the xtalk now programmed (kcps). Store it on the host.

#### Vl53l3cx.get_detection_thresholds

```python
get_detection_thresholds(self) -> tuple[int, int, int]
```

→ (distance_low_mm, distance_high_mm, window).

#### Vl53l3cx.set_detection_thresholds

```python
set_detection_thresholds(self, distance_low_mm: int, distance_high_mm: int, window: int) -> None
```

Arm the distance-window interrupt: INT (and so the stream) only on
a qualifying event. Stays armed until the next init/configure. The
distances are u16 registers, the window a u8 one: a value outside is
refused before anything is written, never masked (contract 07 §3).

#### Vl53l3cx.get_signal_threshold_kcps

```python
get_signal_threshold_kcps(self) -> int
```

#### Vl53l3cx.set_signal_threshold_kcps

```python
set_signal_threshold_kcps(self, signal_kcps: int) -> None
```

#### Vl53l3cx.get_sigma_threshold_mm

```python
get_sigma_threshold_mm(self) -> int
```

#### Vl53l3cx.set_sigma_threshold_mm

```python
set_sigma_threshold_mm(self, sigma_mm: int) -> None
```

#### Vl53l3cx.get_roi

```python
get_roi(self) -> tuple[int, int]
```

→ (x, y) SPAD window size.

#### Vl53l3cx.set_roi

```python
set_roi(self, x: int, y: int) -> None
```

#### Vl53l3cx.get_roi_center

```python
get_roi_center(self) -> int
```

#### Vl53l3cx.set_roi_center

```python
set_roi_center(self, center_spad: int) -> None
```

The ROI centre SPAD, a u8 register: a value outside 0..255 is
refused before anything is written, never masked (contract 07 §3).

#### Vl53l3cx.start_temperature_update

```python
start_temperature_update(self) -> None
```

Re-run VHV after an ambient change over 8 °C.

#### Vl53l3cx.perform_ref_spad_management

```python
perform_ref_spad_management(self) -> tuple[int, int]
```

VL53L0X: re-measure the reference SPADs.

#### Vl53l3cx.start_ranging

```python
start_ranging(self) -> None
```

Start the sensor's ranging loop and arm the MCU stream: one
RPT_VL53_STREAM per INT edge, followed on the MCU by the driver's
interrupt-release writes.

#### Vl53l3cx.stop_ranging

```python
stop_ranging(self) -> None
```

#### Vl53l3cx.ranging *(property)*

#### Vl53l3cx.measure_once

```python
measure_once(self, timeout: float = 1.0) -> depz_sensor_sdk.vl53lx.Vl53lxMeasurement
```

Single poll-mode measurement: start ranging, wait for data-ready,
read, release the interrupt, stop. Raises while the stream runs.

#### Vl53l3cx.close

```python
close(self) -> None
```

#### Vl53l3cx.port *(property)*

#### Vl53l3cx.closed *(property)*

#### Vl53l3cx.lost *(property)*

The loss that ended this device (its `__cause__` is what the link
raised), or None: still open, or ended by the program's own `close()`.
Set before `closed` shows the loss, so a pull iterator that has just
ended quietly tells a loss from its own close here (contract 07 §3).

#### Vl53l3cx.send

```python
send(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType | None = None) -> None
```

Fire-and-forget packet (escape hatch; prefer `request`).

#### Vl53l3cx.request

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

#### Vl53l3cx.expect_report

```python
expect_report(report_id: int, unpack: Callable[[bytes], ~T]) -> Callable[[depz_sensor_sdk.transport.framing.Packet], ~T | depz_sensor_sdk.device._NoMatch]
```

Matcher for a typed report identified by its report ID alone.

#### Vl53l3cx.expect_text

```python
expect_text(request_cmd: int) -> Callable[[depz_sensor_sdk.transport.framing.Packet], str | depz_sensor_sdk.device._NoMatch]
```

Matcher for RPT_TEXT echoing `request_cmd`.

#### Vl53l3cx.get_device_name

```python
get_device_name(self) -> str
```

#### Vl53l3cx.get_software_name

```python
get_software_name(self) -> str
```

#### Vl53l3cx.get_serial_number

```python
get_serial_number(self) -> str
```

#### Vl53l3cx.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``: the board's model and hardware version, the same
with and without an enclosure. Empty when it was not written (a bootloader before v1.30);
older firmware refuses the command.

#### Vl53l3cx.identify

```python
identify(self) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify the running firmware (contract 02 §4): the software name
parsed into mode, sensor type and version.

#### Vl53l3cx.read_mcu_temperature

```python
read_mcu_temperature(self) -> float
```

Last cached MCU temperature in °C (device refreshes ~2 Hz).

#### Vl53l3cx.sync_time

```python
sync_time(self, samples: int = 5) -> depz_sensor_sdk.device.TimeSync
```

NTP-style sync; keeps the lowest-RTT sample (contract 02 §5).

A device opened with `time_sync="auto"` (the default) does this by
itself every 2 s; a call here waits for the one in progress and feeds
the same clock.

#### Vl53l3cx.time_sync *(property)*

The last time sync, the program's or the SDK's own.

#### Vl53l3cx.time_sync_mode *(property)*

Who syncs: the `time_sync` option this device was opened with.

#### Vl53l3cx.to_host_time_us

```python
to_host_time_us(self, device_timestamp_us: int) -> int
```

Device µs → host monotonic µs (`host_now_us`); requires a time sync.

With `time_sync="auto"` it follows the board's clock as the SDK keeps
it; a sample carries the result as `host_time` already. With
`"manual"` it subtracts the one offset of the last `sync_time()`, which
is up to 24 ms off a minute later.

#### Vl53l3cx.get_report_payload_crc

```python
get_report_payload_crc(self) -> depz_sensor_sdk.transport.framing.CrcType
```

#### Vl53l3cx.set_report_payload_crc

```python
set_report_payload_crc(self, crc_type: depz_sensor_sdk.transport.framing.CrcType) -> None
```

Set the device→host payload CRC mode (host→device is per-packet).

#### Vl53l3cx.get_sync_pin

```python
get_sync_pin(self, pin: int) -> depz_sensor_sdk.protocol.common.SyncPinConfig
```

#### Vl53l3cx.set_sync_pin

```python
set_sync_pin(self, config: depz_sensor_sdk.protocol.common.SyncPinConfig) -> None
```

#### Vl53l3cx.reset

```python
reset(self) -> None
```

DEVICE_RESET: device ACKs then reboots; the link will drop.

#### Vl53l3cx.enter_bootloader_mode

```python
enter_bootloader_mode(self) -> None
```

Ask the device to reboot into the resident bootloader and close
this connection. Re-discovery/flash flow lives in the bootloader
module (contract 06).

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

## BNO086 (IMU)

### Bno086

```python
class Bno086(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 0.2, tx_crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> None
```

BNO086 device: enable SH-2 sensors, stream typed reports.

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

On a DEPZ BNO086 (SH-2 3.12.6, 2026-10-16): all reports stopped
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

0x2B motion request (BNO086 interactive calibration): the motion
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
DEPZ BNO086 (SH-2 3.12.6, 2026-10-16) such a report kept its full rate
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

## Bootloader / firmware update

### BootloaderDevice

```python
class BootloaderDevice(port_or_link: str | depz_sensor_sdk.transport.link.Link, *, timeout: float = 5.0)
```

Synchronous client for a device already in bootloader mode.

The bootloader protocol is strict request/response — no reader thread.

#### BootloaderDevice.close

```python
close(self) -> None
```

#### BootloaderDevice.transact

```python
transact(self, cmd: int, payload: bytes = b'', *, crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>, timeout: float | None = None, min_len: int = 2) -> depz_sensor_sdk.transport.framing.Packet
```

Send and wait for the reply to `cmd`: the report contract 06 §1
assigns to it (`reply_report`), echoing `cmd` in payload[0].

#### BootloaderDevice.get_firmware_name

```python
get_firmware_name(self) -> str
```

#### BootloaderDevice.get_device_name

```python
get_device_name(self) -> str
```

#### BootloaderDevice.get_serial_number

```python
get_serial_number(self) -> str
```

#### BootloaderDevice.get_board_slug

```python
get_board_slug(self) -> str
```

``"tof-sensor-vl53l8ch-usb_v2.1"``, also without an application (bootloader v1.30 on).

#### BootloaderDevice.get_flash_info

```python
get_flash_info(self) -> depz_sensor_sdk.protocol.bootloader.FlashInfo
```

#### BootloaderDevice.erase_app

```python
erase_app(self) -> None
```

#### BootloaderDevice.write_page

```python
write_page(self, addr: int, data: bytes) -> int
```

Write one page (payload CRC16 framing); returns the device-computed
page CRC32.

#### BootloaderDevice.verify_app_crc

```python
verify_app_crc(self) -> int
```

#### BootloaderDevice.boot_application

```python
boot_application(self) -> None
```

Fire-and-forget: the device jumps to the app and re-enumerates.

#### BootloaderDevice.flash

```python
flash(self, image: depz_sensor_sdk.protocol.bootloader.FwDepzImage, *, progress: Callable[[float, str], NoneType] | None = None, page_retries: int = 3) -> None
```

ERASE → WRITE_PAGE loop (per-page CRC32 check, retries) → VERIFY.

Does not boot the app — call `boot_application()` after.

#### BootloaderDevice.flash_sealed

```python
flash_sealed(self, firmware: depz_sensor_sdk.protocol.bootloader.SealedFirmware, *, progress: Callable[[float, str], NoneType] | None = None) -> None
```

`flash` for a closed board: the application comes encrypted for it.
The board checks who made it and for whom before anything is erased.

### update_firmware

```python
update_firmware(port: str, fwdepz_path: str, *, progress: Callable[[float, str], NoneType] | None = None, app_timeout: float = 10.0) -> str
```

Full app-mode → bootloader → flash → boot-app flow (contract 06 §3).

Returns the software name the application answers with on `port` after
the reboot (step 6); `ApplicationNotBackError` if it does not within
`app_timeout` seconds.

`fwdepz_path`: a `.fwdepz` file, or for boards with a closed chip an
encrypted firmware file from DEPZ, which holds the firmware of one or many
boards by their serial number. Neither needs the internet.

### find_bootloader_port

```python
find_bootloader_port(serial_number: str, *, timeout: float = 10.0, midi: bool = False) -> str
```

Poll the DEPZ candidate ports until a BOOTDEPZ device with
`serial_number` appears (after an app→bootloader reboot the USB serial
string is preserved). Only ports with a known DEPZ USB id are opened
(contract 02 §4.3), and of those only the ones whose USB iSerial is
`serial_number` or unknown to the OS. `midi`: the board's MIDI file
(contract 17 §6), not its serial port; a bootloader before v1.30 has none.

## Datasets (record & replay)

### SessionRecorder

```python
class SessionRecorder(path: str | pathlib.Path, *, note: str = '', vl53l8_layers: bool = False, temperature_hz: float | None = 1.0)
```

Record decoded data from several devices onto one host timeline.

Usage::

    with SessionRecorder("run.depzdata") as rec:
        rec.add(sr04)      # runs sync_time, hooks the measurement stream
        rec.add(vl53l8)    # hooks the frame stream
        sr04.start(); vl53l8.start_ranging()
        time.sleep(10)
    # exit unhooks and closes the file

Devices must already be open; the recorder never reconfigures them —
start/stop streaming yourself.

#### SessionRecorder.add

```python
add(self, device: depz_sensor_sdk.device.DepzDevice, *, device_id: str | None = None, sync_samples: int = 5) -> str
```

Register a device (before the first record is written). Runs
`sync_time` so its timestamps land on the shared host timeline. An
id given twice is the later device's.

#### SessionRecorder.start

```python
start(self) -> None
```

#### SessionRecorder.stop

```python
stop(self) -> None
```

#### SessionRecorder.records_written *(property)*

Records in the file being written, or in the last one after stop().

### DatasetReader

```python
class DatasetReader(path: str | pathlib.Path)
```

Read a `.depzdata` file; iterate records merged by host time.

#### DatasetReader.devices *(property)*

#### DatasetReader.records *(property)*

Every record, merged by host time (the order of iteration). Loaded
on first access and cached — the whole file is held in memory.

#### DatasetReader.duration_us *(property)*

Host-time span from the first record to the last (0 when the
dataset has fewer than two records).

### DatasetRecord

```python
class DatasetRecord(*, device_id: str, t_host_us: int, kind: str, value: dict[str, typing.Any]) -> None
```

### DatasetPlayer

```python
class DatasetPlayer(reader: 'DatasetReader | str | Path', *, speed: float = 1.0, clock: Callable[[], float] = <built-in function monotonic>, threaded: bool = True)
```

Timeline player over a dataset: paced delivery with play / pause /
seek / speed — the engine behind a viewer's playback mode
(contract 09 §Player; the TS SDK's `DatasetPlayer`).

Usage::

    player = DatasetPlayer(DatasetReader("run.depzdata"), speed=2.0)
    player.on_record(lambda r: print(r.device_id, r.kind, r.t_host_us))
    player.play()
    player.wait()            # until done (or paused)

Timing: playback runs on a media clock anchored to the host clock.
Record ``i`` is due at ``anchor_wall + (t_i - anchor_t) / speed``; the
anchor is (now, t of the last delivered record — or of the first record
when none was) at play / resume / seek, so the first record goes out at
once and every later one after its gap to the previous one. Pacing is
against the clock, not cumulative: a slow consumer gets overdue records
back to back and playback does not drift. ``speed=0`` delivers as fast as
possible.

Threads: by default records and the ``done`` state are delivered on a
player thread (started on the first `play`); state changes made by a
call (`play`, `pause`, `seek_us`) are reported on the calling thread
before it returns. Callbacks run under the player's lock, so they see a
consistent player, may call its methods, and once `pause` returns no
record callback is running or will start. Like device stream callbacks
(contract 07) they must not block — never wait in one for another thread
that uses this player. A callback that raises is logged (logger
``depz_sensor_sdk``), counted in `callback_errors` and dropped: the other
callbacks still get the record and playback goes on (contract 09).

``threaded=False`` starts no thread: the owner calls `tick` from its own
loop (a GUI timer, or a test with a fake ``clock``).

#### DatasetPlayer.state *(property)*

#### DatasetPlayer.duration_us *(property)*

Span of the timeline: last record's `t` minus the first's.

#### DatasetPlayer.position_us *(property)*

Current position, µs from the first record: the `t` of the last
delivered record (after a seek: of the record just before the
target). 0 before anything was delivered.

#### DatasetPlayer.callback_errors *(property)*

Record / state callbacks that raised and were dropped (contract 09).

#### DatasetPlayer.speed *(property)*

#### DatasetPlayer.on_record

```python
on_record(self, cb: Callable[[depz_sensor_sdk.dataset.DatasetRecord], NoneType]) -> Callable[[], NoneType]
```

Subscribe to delivered records. Returns an unsubscribe function
(idempotent).

#### DatasetPlayer.on_state

```python
on_state(self, cb: Callable[[depz_sensor_sdk.dataset.PlayerState], NoneType]) -> Callable[[], NoneType]
```

Subscribe to state changes (called with the new state on every
transition). Returns an unsubscribe function (idempotent).

#### DatasetPlayer.play

```python
play(self) -> None
```

Start, or resume after `pause`. No-op while playing. From `done`
(or after a seek past the end) playback restarts from the first
record. An empty dataset goes straight to `done`.

#### DatasetPlayer.pause

```python
pause(self) -> None
```

Stop delivering; `play` resumes from the next record, which then
waits its full gap again. No-op unless playing.

#### DatasetPlayer.seek_us

```python
seek_us(self, offset_us: float) -> None
```

Move to `offset_us` µs from the first record: the next record
delivered is the first one with ``t >= t_first + offset_us`` (a
negative offset means the start). Records between the old and the
new position are skipped, not delivered. The state does not change,
except that a seek past the end while playing ends playback
(`done`); while playing, delivery continues from the new position.

#### DatasetPlayer.tick

```python
tick(self) -> float | None
```

Deliver every record that is due now (on the calling thread).
Returns the seconds until the next one is due, or None when not
playing. For ``threaded=False``; harmless with a player thread.

#### DatasetPlayer.wait

```python
wait(self, timeout: float | None = None) -> bool
```

Block until the player is not playing (done, or paused by someone
else). True if so, False on timeout. Needs the player thread.

#### DatasetPlayer.close

```python
close(self) -> None
```

Stop playback and the player thread. Idempotent.

### PlayerState

```python
class PlayerState(*values)
```

`DatasetPlayer` state (contract 09 §Player). A `str` enum, so
`player.state == "playing"` works too.

#### PlayerState.encode

```python
encode(self, /, encoding='utf-8', errors='strict')
```

Encode the string using the codec registered for encoding.

encoding
  The encoding in which to encode the string.
errors
  The error handling scheme to use for encoding errors.
  The default is 'strict' meaning that encoding errors raise a
  UnicodeEncodeError.  Other possible values are 'ignore', 'replace'
  and 'xmlcharrefreplace' as well as any other name registered with
  codecs.register_error that can handle UnicodeEncodeErrors.

#### PlayerState.replace

```python
replace(self, old, new, /, count=-1)
```

Return a copy with all occurrences of substring old replaced by new.

  count
    Maximum number of occurrences to replace.
    -1 (the default value) means replace all occurrences.

If the optional argument count is given, only the first count occurrences are
replaced.

#### PlayerState.split

```python
split(self, /, sep=None, maxsplit=-1)
```

Return a list of the substrings in the string, using sep as the separator string.

  sep
    The separator used to split the string.

    When set to None (the default value), will split on any
    whitespace character (including \n \r \t \f and spaces) and
    will discard empty strings from the result.
  maxsplit
    Maximum number of splits.
    -1 (the default value) means no limit.

Splitting starts at the front of the string and works to the end.

Note, str.split() is mainly useful for data that has been
intentionally delimited.  With natural text that includes
punctuation, consider using the regular expression module.

#### PlayerState.rsplit

```python
rsplit(self, /, sep=None, maxsplit=-1)
```

Return a list of the substrings in the string, using sep as the separator string.

  sep
    The separator used to split the string.

    When set to None (the default value), will split on any
    whitespace character (including \n \r \t \f and spaces) and
    will discard empty strings from the result.
  maxsplit
    Maximum number of splits.
    -1 (the default value) means no limit.

Splitting starts at the end of the string and works to the front.

#### PlayerState.join

```python
join(self, iterable, /)
```

Concatenate any number of strings.

The string whose method is called is inserted in between each given
string.  The result is returned as a new string.

Example: '.'.join(['ab', 'pq', 'rs']) -> 'ab.pq.rs'

#### PlayerState.capitalize

```python
capitalize(self, /)
```

Return a capitalized version of the string.

More specifically, make the first character have upper case and the
rest lower case.

#### PlayerState.casefold

```python
casefold(self, /)
```

Return a version of the string suitable for caseless comparisons.

#### PlayerState.title

```python
title(self, /)
```

Return a version of the string where each word is titlecased.

More specifically, words start with uppercased characters and all
remaining cased characters have lower case.

#### PlayerState.center

```python
center(self, width, fillchar=' ', /)
```

Return a centered string of length width.

Padding is done using the specified fill character (default is
a space).

#### PlayerState.count

```python
count
```

Return the number of non-overlapping occurrences of substring sub in string S[start:end].

Optional arguments start and end are interpreted as in slice
notation.

#### PlayerState.expandtabs

```python
expandtabs(self, /, tabsize=8)
```

Return a copy where all tab characters are expanded using spaces.

If tabsize is not given, a tab size of 8 characters is assumed.

#### PlayerState.find

```python
find
```

Return the lowest index in S where substring sub is found, such that sub is contained within S[start:end].

Optional arguments start and end are interpreted as in slice
notation.  Return -1 on failure.

#### PlayerState.partition

```python
partition(self, sep, /)
```

Partition the string into three parts using the given separator.

This will search for the separator in the string.  If the separator
is found, returns a 3-tuple containing the part before the
separator, the separator itself, and the part after it.

If the separator is not found, returns a 3-tuple containing
the original string and two empty strings.

#### PlayerState.index

```python
index
```

Return the lowest index in S where substring sub is found, such that sub is contained within S[start:end].

Optional arguments start and end are interpreted as in slice
notation.  Raises ValueError when the substring is not found.

#### PlayerState.ljust

```python
ljust(self, width, fillchar=' ', /)
```

Return a left-justified string of length width.

Padding is done using the specified fill character (default is
a space).

#### PlayerState.lower

```python
lower(self, /)
```

Return a copy of the string converted to lowercase.

#### PlayerState.lstrip

```python
lstrip(self, chars=None, /)
```

Return a copy of the string with leading whitespace removed.

If chars is given and not None, remove characters in chars instead.

#### PlayerState.rfind

```python
rfind
```

Return the highest index in S where substring sub is found, such that sub is contained within S[start:end].

Optional arguments start and end are interpreted as in slice
notation.  Return -1 on failure.

#### PlayerState.rindex

```python
rindex
```

Return the highest index in S where substring sub is found, such that sub is contained within S[start:end].

Optional arguments start and end are interpreted as in slice
notation.  Raises ValueError when the substring is not found.

#### PlayerState.rjust

```python
rjust(self, width, fillchar=' ', /)
```

Return a right-justified string of length width.

Padding is done using the specified fill character (default is
a space).

#### PlayerState.rstrip

```python
rstrip(self, chars=None, /)
```

Return a copy of the string with trailing whitespace removed.

If chars is given and not None, remove characters in chars instead.

#### PlayerState.rpartition

```python
rpartition(self, sep, /)
```

Partition the string into three parts using the given separator.

This will search for the separator in the string, starting at the
end.  If the separator is found, returns a 3-tuple containing the
part before the separator, the separator itself, and the part after
it.

If the separator is not found, returns a 3-tuple containing two
empty strings and the original string.

#### PlayerState.splitlines

```python
splitlines(self, /, keepends=False)
```

Return a list of the lines in the string, breaking at line boundaries.

Line breaks are not included in the resulting list unless keepends
is given and true.

#### PlayerState.strip

```python
strip(self, chars=None, /)
```

Return a copy of the string with leading and trailing whitespace removed.

If chars is given and not None, remove characters in chars instead.

#### PlayerState.swapcase

```python
swapcase(self, /)
```

Convert uppercase characters to lowercase and lowercase characters to uppercase.

#### PlayerState.translate

```python
translate(self, table, /)
```

Replace each character in the string using the given translation table.

  table
    Translation table, which must be a mapping of Unicode ordinals
    to Unicode ordinals, strings, or None.

The table must implement lookup/indexing via __getitem__, for
instance a dictionary or list.  If this operation raises
LookupError, the character is left untouched.  Characters mapped to
None are deleted.

#### PlayerState.upper

```python
upper(self, /)
```

Return a copy of the string converted to uppercase.

#### PlayerState.startswith

```python
startswith
```

Return True if the string starts with the specified prefix, False otherwise.

prefix
  A string or a tuple of strings to try.
start
  Optional start position. Default: start of the string.
end
  Optional stop position. Default: end of the string.

#### PlayerState.endswith

```python
endswith
```

Return True if the string ends with the specified suffix, False otherwise.

suffix
  A string or a tuple of strings to try.
start
  Optional start position. Default: start of the string.
end
  Optional stop position. Default: end of the string.

#### PlayerState.removeprefix

```python
removeprefix(self, prefix, /)
```

Return a str with the given prefix string removed if present.

If the string starts with the prefix string, return
string[len(prefix):].  Otherwise, return a copy of the original
string.

#### PlayerState.removesuffix

```python
removesuffix(self, suffix, /)
```

Return a str with the given suffix string removed if present.

If the string ends with the suffix string and that suffix is not
empty, return string[:-len(suffix)].  Otherwise, return a copy of
the original string.

#### PlayerState.isascii

```python
isascii(self, /)
```

Return True if all characters in the string are ASCII, False otherwise.

ASCII characters have code points in the range U+0000-U+007F.
Empty string is ASCII too.

#### PlayerState.islower

```python
islower(self, /)
```

Return True if the string is a lowercase string, False otherwise.

A string is lowercase if all cased characters in the string are
lowercase and there is at least one cased character in the string.

#### PlayerState.isupper

```python
isupper(self, /)
```

Return True if the string is an uppercase string, False otherwise.

A string is uppercase if all cased characters in the string are
uppercase and there is at least one cased character in the string.

#### PlayerState.istitle

```python
istitle(self, /)
```

Return True if the string is a title-cased string, False otherwise.

In a title-cased string, upper- and title-case characters may only
follow uncased characters and lowercase characters only cased ones.

#### PlayerState.isspace

```python
isspace(self, /)
```

Return True if the string is a whitespace string, False otherwise.

A string is whitespace if all characters in the string are
whitespace and there is at least one character in the string.

#### PlayerState.isdecimal

```python
isdecimal(self, /)
```

Return True if the string is a decimal string, False otherwise.

A string is a decimal string if all characters in the string are
decimal and there is at least one character in the string.

#### PlayerState.isdigit

```python
isdigit(self, /)
```

Return True if the string is a digit string, False otherwise.

A string is a digit string if all characters in the string are
digits and there is at least one character in the string.

#### PlayerState.isnumeric

```python
isnumeric(self, /)
```

Return True if the string is a numeric string, False otherwise.

A string is numeric if all characters in the string are numeric and
there is at least one character in the string.

#### PlayerState.isalpha

```python
isalpha(self, /)
```

Return True if the string is an alphabetic string, False otherwise.

A string is alphabetic if all characters in the string are
alphabetic and there is at least one character in the string.

#### PlayerState.isalnum

```python
isalnum(self, /)
```

Return True if the string is an alpha-numeric string, False otherwise.

A string is alpha-numeric if all characters in the string are
alpha-numeric and there is at least one character in the string.

#### PlayerState.isidentifier

```python
isidentifier(self, /)
```

Return True if the string is a valid Python identifier, False otherwise.

Call keyword.iskeyword(s) to test whether string s is a reserved
identifier, such as "def" or "class".

#### PlayerState.isprintable

```python
isprintable(self, /)
```

Return True if all characters in the string are printable, False otherwise.

A character is printable if repr() may use it in its output.

#### PlayerState.zfill

```python
zfill(self, width, /)
```

Pad a numeric string with zeros on the left, to fill a field of the given width.

The string is never truncated.

#### PlayerState.format

```python
format(self, /, *args, **kwargs)
```

Return a formatted version of the string, using substitutions from args and kwargs.
The substitutions are identified by braces ('{' and '}').

#### PlayerState.format_map

```python
format_map(self, mapping, /)
```

Return a formatted version of the string, using substitutions from mapping.
The substitutions are identified by braces ('{' and '}').

#### PlayerState.maketrans

```python
maketrans
```

Return a translation table usable for str.translate().

If there is only one argument, it must be a dictionary mapping
Unicode ordinals (integers) or characters to Unicode ordinals,
strings or None.  Character keys will be then converted to ordinals.
If there are two arguments, they must be strings of equal length,
and in the resulting dictionary, each character in x will be mapped
to the character at the same position in y.  If there is a third
argument, it must be a string, whose characters will be mapped to
None in the result.

## Transport

### MAGIC

`bytes` constant.

bytes(string, encoding[, errors]) -> bytes
bytes(bytes_or_buffer) -> immutable copy of bytes_or_buffer
bytes(int) -> bytes object of size given by the parameter initialized with null bytes
bytes() -> empty bytes object

Construct an immutable array of bytes from:
  - an iterable yielding integers in range(256)
  - a text string encoded using the specified encoding
  - any object implementing the buffer API.
  - an integer

### HEADER_SIZE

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

### MAX_PAYLOAD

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

### CrcType

```python
class CrcType(*values)
```

#### CrcType.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### CrcType.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### CrcType.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### CrcType.to_bytes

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

#### CrcType.from_bytes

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

#### CrcType.as_integer_ratio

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

#### CrcType.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### Packet

```python
class Packet(*, cmd: int, seq: int, payload: bytes) -> None
```

### Trash

```python
class Trash(*, data: bytes) -> None
```

Bytes discarded while hunting for a valid frame. Boundaries between
consecutive Trash events depend on read chunking; only the concatenated
byte stream is deterministic.

### CrcError

```python
class CrcError(*, cmd: int, seq: int) -> None
```

A frame with a valid header whose payload CRC failed; dropped.

### ParserEvent

`Union` constant.

Represent a union type

E.g. for int | str

### PacketParser

```python
class PacketParser() -> None
```

Incremental frame parser. Feed arbitrary byte chunks; get events.

Event order is invariant to chunking (contract 01 §5) except Trash event
boundaries — concatenate Trash data when comparing streams.

#### PacketParser.feed

```python
feed(self, data: bytes) -> list[depz_sensor_sdk.transport.framing.Packet | depz_sensor_sdk.transport.framing.Trash | depz_sensor_sdk.transport.framing.CrcError]
```

### build_packet

```python
build_packet(cmd: int, payload: bytes = b'', seq: int = 0, crc_type: depz_sensor_sdk.transport.framing.CrcType = <CrcType.NONE: 0>) -> bytes
```

Frame one packet. `crc_type` bits are set in the header even for an
empty payload (matching device TX), but CRC bytes are only appended for
non-empty payloads.

### payload_crc_bytes

```python
payload_crc_bytes(crc_type: depz_sensor_sdk.transport.framing.CrcType, payload: bytes) -> bytes
```

CRC trailer for a payload; empty payloads never carry CRC bytes.

### crc8_maxim

```python
crc8_maxim(data: bytes) -> int
```

CRC-8/MAXIM: poly 0x31 reflected, init 0x00, xorout 0x00.

### crc16_modbus

```python
crc16_modbus(data: bytes) -> int
```

CRC-16/MODBUS: poly 0x8005 reflected, init 0xFFFF, xorout 0x0000.

### crc32_iso_hdlc

```python
crc32_iso_hdlc(data: bytes) -> int
```

CRC-32/ISO-HDLC: poly 0x04C11DB7 reflected, init/xorout 0xFFFFFFFF.

### crc16_ccitt_false

```python
crc16_ccitt_false(data: bytes) -> int
```

CRC-16/CCITT-FALSE: poly 0x1021, init 0xFFFF, not reflected.

Used only for the `.fwdepz` file header (contract 06), never on the wire.

### Link

```python
class Link()
```

Blocking byte pipe.

How the SDK calls a link (contract 07 §3, "The host-supplied link") — what
a link given to `open_on_link` or a device constructor has to cope with:

- `read` runs only on the device's own daemon thread
  `depz-reader-<link.port>` (`<link>` when the link has no `port`), one
  call at a time, back to back, in short slices: `timeout` is 0.05 s today,
  the SDK's choice, and may change. A device never passes None.
- `write` runs on the thread of the call that sends (any program thread;
  the reader thread when a callback sends), concurrently with a blocked
  `read`. The SDK serializes the writes of a device: one at a time, one
  whole frame per call.
- `write` writes everything or raises, within a bounded time. The SDK looks
  at no count, does not retry and passes no timeout: the link picks one. A
  `write` that never returns holds the device's write lock, so every later
  request of that device blocks too, whatever its timeout.
- `close` runs on the thread that closes the device, possibly during a
  blocked `read` or a `write`, and after a loss on the reader thread and
  then again from the program's own `close()`: it must be idempotent. It
  must make a blocked `read` return or raise promptly, and so must a `read`
  that starts just after it. The device waits up to 2 s for the reader,
  then returns anyway and leaves that thread in the `read`.
- `closed` is read from any thread.
- What `read` raises is a loss unless the program is closing the device:
  the device closes, every later request fails with `DeviceLostError`.
  Meant for that: `LinkClosedError`, `DeviceLostError`. Anything else is a
  loss too and is logged as the reader's failure, an `OSError` included (a
  link translates its errors). What is no `Exception` (`SystemExit`) closes
  the device and goes on to the thread's end.
- What `write` raises fails only that call: the device ends when `read`
  reports the loss. `LinkClosedError` while the program has not closed the
  device reaches the caller as `DeviceLostError`; anything else as it is.
- What `close` raises reaches the program from its own `close()` (the
  device still ends); on the reader's path it is logged and dropped.

`BootloaderDevice` has no reader thread: on a link it calls `read` (0.05 s)
and `write` on the caller's thread, one at a time.

#### Link.read

```python
read(self, timeout: float | None = None) -> bytes
```

Return the next available chunk (any size ≥1), or b"" on timeout.

#### Link.write

```python
write(self, data: bytes) -> None
```

#### Link.close

```python
close(self) -> None
```

#### Link.closed *(property)*

### LoopbackLink

```python
class LoopbackLink() -> None
```

In-memory link; `peer` sees what we write and vice versa.

Create with `LoopbackLink.pair()`.

#### LoopbackLink.pair *(classmethod)*

```python
pair(cls) -> tuple['LoopbackLink', 'LoopbackLink']
```

#### LoopbackLink.read

```python
read(self, timeout: float | None = None) -> bytes
```

#### LoopbackLink.write

```python
write(self, data: bytes) -> None
```

#### LoopbackLink.close

```python
close(self) -> None
```

#### LoopbackLink.closed *(property)*

## Protocol codecs

### HostTime

```python
class HostTime(*, us: int, uncertainty_us: int) -> None
```

When a sample was taken, on the host clock `host_now_us()` reads.

### Vl53l4Info

```python
class Vl53l4Info(*, int_edges: int, slots_skipped: int, i2c_errors: int, last_i2c_error: int, model_id: int, fw_status: int, initialized: int, xshut_level: int, int_level: int, i2c_khz: int) -> None
```

RPT_VL53_INFO — bridge diagnostics. Counters wrap silently; watch
increments, not absolute values. `i2c_errors` counts since the last
successful XSHUT reset (the bridge clears it there), not since power-up.

#### Vl53l4Info.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'Vl53l4Info'
```

### Vl53l7Info

```python
class Vl53l7Info(*, int_edges: int, frames_dropped: int, i2c_errors: int, last_i2c_error: int, lpn_level: int, int_level: int, i2c_khz: int, frame_size: int, streaming: bool) -> None
```

RPT_VL53_INFO: bridge state only (the sensor is never probed). All
counters run from power-up / DEVICE_RESET; SOFT_CYCLE clears the I2C ones.
Note the report carries no echoed command byte.

#### Vl53l7Info.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'Vl53l7Info'
```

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

### FwDepzImage

```python
class FwDepzImage(*, load_addr: int, fw_size: int, fw_crc32: int, cur_sec: int, tot_sec: int, payload: bytes) -> None
```

Parsed and validated `.fwdepz` firmware container.

#### FwDepzImage.parse *(classmethod)*

```python
parse(cls, blob: bytes) -> 'FwDepzImage'
```

#### FwDepzImage.load *(classmethod)*

```python
load(cls, path: str | pathlib.Path) -> 'FwDepzImage'
```

#### FwDepzImage.build *(classmethod)*

```python
build(cls, load_addr: int, payload: bytes, *, cur_sec: int = 0, tot_sec: int = 1) -> bytes
```

Assemble a container (a helper for tools; the fw_crc32 covers the
payload exactly as flashed). Sections are 0-based: a shipped file is
section 0 of 1, the only header parse() accepts.

#### FwDepzImage.payload_crc_ok *(property)*

### Cmd

```python
class Cmd(*values)
```

#### Cmd.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### Cmd.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### Cmd.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### Cmd.to_bytes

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

#### Cmd.from_bytes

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

#### Cmd.as_integer_ratio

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

#### Cmd.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### Rpt

```python
class Rpt(*values)
```

#### Rpt.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### Rpt.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### Rpt.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### Rpt.to_bytes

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

#### Rpt.from_bytes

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

#### Rpt.as_integer_ratio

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

#### Rpt.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### Status

```python
class Status(*values)
```

#### Status.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### Status.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### Status.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### Status.to_bytes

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

#### Status.from_bytes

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

#### Status.as_integer_ratio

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

#### Status.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### SyncPinMode

```python
class SyncPinMode(*values)
```

#### SyncPinMode.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### SyncPinMode.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### SyncPinMode.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### SyncPinMode.to_bytes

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

#### SyncPinMode.from_bytes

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

#### SyncPinMode.as_integer_ratio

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

#### SyncPinMode.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### SyncPinPolarity

```python
class SyncPinPolarity(*values)
```

#### SyncPinPolarity.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### SyncPinPolarity.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### SyncPinPolarity.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### SyncPinPolarity.to_bytes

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

#### SyncPinPolarity.from_bytes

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

#### SyncPinPolarity.as_integer_ratio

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

#### SyncPinPolarity.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### SyncPinConfig

```python
class SyncPinConfig(*, pin: int, mode: depz_sensor_sdk.protocol.common.SyncPinMode, polarity: depz_sensor_sdk.protocol.common.SyncPinPolarity) -> None
```

#### SyncPinConfig.pack

```python
pack(self) -> bytes
```

#### SyncPinConfig.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'SyncPinConfig'
```

### StatusReport

```python
class StatusReport(*, cmd: int, status: int) -> None
```

#### StatusReport.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'StatusReport'
```

### TextReport

```python
class TextReport(*, cmd: int, text: str) -> None
```

#### TextReport.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'TextReport'
```

### SyncTimeReport

```python
class SyncTimeReport(*, pc_timestamp_us: int, mcu_rx_us: int, mcu_tx_us: int) -> None
```

#### SyncTimeReport.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'SyncTimeReport'
```

### TemperatureReport

```python
class TemperatureReport(*, timestamp_us: int, raw_decidegrees: int) -> None
```

#### TemperatureReport.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'TemperatureReport'
```

#### TemperatureReport.celsius *(property)*

### SequenceErrorReport

```python
class SequenceErrorReport(*, expected_seq: int, received_seq: int) -> None
```

#### SequenceErrorReport.unpack *(classmethod)*

```python
unpack(cls, payload: bytes) -> 'SequenceErrorReport'
```

### UNSOLICITED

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

### pack_set_payload_crc_type

```python
pack_set_payload_crc_type(crc_type: int) -> bytes
```

SET_PAYLOAD_CRC_TYPE payload `crc_type u8`, 0..3 (contract 02 §2), else
ValueError — checked before anything is written (contract 07 §3).

### pack_sync_time

```python
pack_sync_time(pc_timestamp_us: int) -> bytes
```

### sync_time_offset_rtt

```python
sync_time_offset_rtt(t1: int, t2: int, t3: int, t4: int) -> tuple[int, int]
```

NTP-style clock math, all µs (contract 02 §5).

Returns (offset_us, rtt_us) where offset = device_clock - host_clock,
computed with floor division toward zero on the sum (integer parity rule
shared by all SDKs: offset = ((T2-T1)+(T3-T4)) // 2 with truncation).

### strip_device_string

```python
strip_device_string(raw: bytes) -> str
```

Decode an ASCII device string, dropping trailing NUL/0xFF filler.

### HostClock

```python
class HostClock() -> None
```

The time syncs of one board as a clock: the offset of the last one,
carried on at the rate the last `RATE_SYNCS` offsets moved at.

#### HostClock.synced

```python
synced(self, offset_us: int, rtt_us: int, host_us: int) -> None
```

Take a time sync: at `host_us` the board's clock was `offset_us`
ahead, measured over a round trip of `rtt_us`.

One that knows less than the clock does already (a round trip slowed
by a busy link) is left out; one whose offset moved further than any
clock drifts (over 1 %) starts the clock anew.

#### HostClock.restart

```python
restart(self) -> None
```

Forget every sync: the board's clock starts again.

#### HostClock.to_host_us

```python
to_host_us(self, device_us: int) -> int | None
```

The host time of the board's `device_us`; None before the first sync,
and for a value no board's clock reaches (2^62 µs).

#### HostClock.host_time

```python
host_time(self, device_us: int, now_us: int, stream: int = 0) -> depz_sensor_sdk.protocol.host_clock.HostTime | None
```

The time of a sample the board stamped `device_us` and that is here
at `now_us`: never after `now_us`, never before the one given before on
the same `stream`. None before the first sync, and for a time that
cannot be this clock's.

### Identity

```python
class Identity(*, mode: Literal['app', 'bootloader', 'unknown'], sensor_type: depz_sensor_sdk.protocol.identity.SensorType | None, software_name: str, version: str) -> None
```

### SensorType

```python
class SensorType(*values)
```

#### SensorType.encode

```python
encode(self, /, encoding='utf-8', errors='strict')
```

Encode the string using the codec registered for encoding.

encoding
  The encoding in which to encode the string.
errors
  The error handling scheme to use for encoding errors.
  The default is 'strict' meaning that encoding errors raise a
  UnicodeEncodeError.  Other possible values are 'ignore', 'replace'
  and 'xmlcharrefreplace' as well as any other name registered with
  codecs.register_error that can handle UnicodeEncodeErrors.

#### SensorType.replace

```python
replace(self, old, new, /, count=-1)
```

Return a copy with all occurrences of substring old replaced by new.

  count
    Maximum number of occurrences to replace.
    -1 (the default value) means replace all occurrences.

If the optional argument count is given, only the first count occurrences are
replaced.

#### SensorType.split

```python
split(self, /, sep=None, maxsplit=-1)
```

Return a list of the substrings in the string, using sep as the separator string.

  sep
    The separator used to split the string.

    When set to None (the default value), will split on any
    whitespace character (including \n \r \t \f and spaces) and
    will discard empty strings from the result.
  maxsplit
    Maximum number of splits.
    -1 (the default value) means no limit.

Splitting starts at the front of the string and works to the end.

Note, str.split() is mainly useful for data that has been
intentionally delimited.  With natural text that includes
punctuation, consider using the regular expression module.

#### SensorType.rsplit

```python
rsplit(self, /, sep=None, maxsplit=-1)
```

Return a list of the substrings in the string, using sep as the separator string.

  sep
    The separator used to split the string.

    When set to None (the default value), will split on any
    whitespace character (including \n \r \t \f and spaces) and
    will discard empty strings from the result.
  maxsplit
    Maximum number of splits.
    -1 (the default value) means no limit.

Splitting starts at the end of the string and works to the front.

#### SensorType.join

```python
join(self, iterable, /)
```

Concatenate any number of strings.

The string whose method is called is inserted in between each given
string.  The result is returned as a new string.

Example: '.'.join(['ab', 'pq', 'rs']) -> 'ab.pq.rs'

#### SensorType.capitalize

```python
capitalize(self, /)
```

Return a capitalized version of the string.

More specifically, make the first character have upper case and the
rest lower case.

#### SensorType.casefold

```python
casefold(self, /)
```

Return a version of the string suitable for caseless comparisons.

#### SensorType.title

```python
title(self, /)
```

Return a version of the string where each word is titlecased.

More specifically, words start with uppercased characters and all
remaining cased characters have lower case.

#### SensorType.center

```python
center(self, width, fillchar=' ', /)
```

Return a centered string of length width.

Padding is done using the specified fill character (default is
a space).

#### SensorType.count

```python
count
```

Return the number of non-overlapping occurrences of substring sub in string S[start:end].

Optional arguments start and end are interpreted as in slice
notation.

#### SensorType.expandtabs

```python
expandtabs(self, /, tabsize=8)
```

Return a copy where all tab characters are expanded using spaces.

If tabsize is not given, a tab size of 8 characters is assumed.

#### SensorType.find

```python
find
```

Return the lowest index in S where substring sub is found, such that sub is contained within S[start:end].

Optional arguments start and end are interpreted as in slice
notation.  Return -1 on failure.

#### SensorType.partition

```python
partition(self, sep, /)
```

Partition the string into three parts using the given separator.

This will search for the separator in the string.  If the separator
is found, returns a 3-tuple containing the part before the
separator, the separator itself, and the part after it.

If the separator is not found, returns a 3-tuple containing
the original string and two empty strings.

#### SensorType.index

```python
index
```

Return the lowest index in S where substring sub is found, such that sub is contained within S[start:end].

Optional arguments start and end are interpreted as in slice
notation.  Raises ValueError when the substring is not found.

#### SensorType.ljust

```python
ljust(self, width, fillchar=' ', /)
```

Return a left-justified string of length width.

Padding is done using the specified fill character (default is
a space).

#### SensorType.lower

```python
lower(self, /)
```

Return a copy of the string converted to lowercase.

#### SensorType.lstrip

```python
lstrip(self, chars=None, /)
```

Return a copy of the string with leading whitespace removed.

If chars is given and not None, remove characters in chars instead.

#### SensorType.rfind

```python
rfind
```

Return the highest index in S where substring sub is found, such that sub is contained within S[start:end].

Optional arguments start and end are interpreted as in slice
notation.  Return -1 on failure.

#### SensorType.rindex

```python
rindex
```

Return the highest index in S where substring sub is found, such that sub is contained within S[start:end].

Optional arguments start and end are interpreted as in slice
notation.  Raises ValueError when the substring is not found.

#### SensorType.rjust

```python
rjust(self, width, fillchar=' ', /)
```

Return a right-justified string of length width.

Padding is done using the specified fill character (default is
a space).

#### SensorType.rstrip

```python
rstrip(self, chars=None, /)
```

Return a copy of the string with trailing whitespace removed.

If chars is given and not None, remove characters in chars instead.

#### SensorType.rpartition

```python
rpartition(self, sep, /)
```

Partition the string into three parts using the given separator.

This will search for the separator in the string, starting at the
end.  If the separator is found, returns a 3-tuple containing the
part before the separator, the separator itself, and the part after
it.

If the separator is not found, returns a 3-tuple containing two
empty strings and the original string.

#### SensorType.splitlines

```python
splitlines(self, /, keepends=False)
```

Return a list of the lines in the string, breaking at line boundaries.

Line breaks are not included in the resulting list unless keepends
is given and true.

#### SensorType.strip

```python
strip(self, chars=None, /)
```

Return a copy of the string with leading and trailing whitespace removed.

If chars is given and not None, remove characters in chars instead.

#### SensorType.swapcase

```python
swapcase(self, /)
```

Convert uppercase characters to lowercase and lowercase characters to uppercase.

#### SensorType.translate

```python
translate(self, table, /)
```

Replace each character in the string using the given translation table.

  table
    Translation table, which must be a mapping of Unicode ordinals
    to Unicode ordinals, strings, or None.

The table must implement lookup/indexing via __getitem__, for
instance a dictionary or list.  If this operation raises
LookupError, the character is left untouched.  Characters mapped to
None are deleted.

#### SensorType.upper

```python
upper(self, /)
```

Return a copy of the string converted to uppercase.

#### SensorType.startswith

```python
startswith
```

Return True if the string starts with the specified prefix, False otherwise.

prefix
  A string or a tuple of strings to try.
start
  Optional start position. Default: start of the string.
end
  Optional stop position. Default: end of the string.

#### SensorType.endswith

```python
endswith
```

Return True if the string ends with the specified suffix, False otherwise.

suffix
  A string or a tuple of strings to try.
start
  Optional start position. Default: start of the string.
end
  Optional stop position. Default: end of the string.

#### SensorType.removeprefix

```python
removeprefix(self, prefix, /)
```

Return a str with the given prefix string removed if present.

If the string starts with the prefix string, return
string[len(prefix):].  Otherwise, return a copy of the original
string.

#### SensorType.removesuffix

```python
removesuffix(self, suffix, /)
```

Return a str with the given suffix string removed if present.

If the string ends with the suffix string and that suffix is not
empty, return string[:-len(suffix)].  Otherwise, return a copy of
the original string.

#### SensorType.isascii

```python
isascii(self, /)
```

Return True if all characters in the string are ASCII, False otherwise.

ASCII characters have code points in the range U+0000-U+007F.
Empty string is ASCII too.

#### SensorType.islower

```python
islower(self, /)
```

Return True if the string is a lowercase string, False otherwise.

A string is lowercase if all cased characters in the string are
lowercase and there is at least one cased character in the string.

#### SensorType.isupper

```python
isupper(self, /)
```

Return True if the string is an uppercase string, False otherwise.

A string is uppercase if all cased characters in the string are
uppercase and there is at least one cased character in the string.

#### SensorType.istitle

```python
istitle(self, /)
```

Return True if the string is a title-cased string, False otherwise.

In a title-cased string, upper- and title-case characters may only
follow uncased characters and lowercase characters only cased ones.

#### SensorType.isspace

```python
isspace(self, /)
```

Return True if the string is a whitespace string, False otherwise.

A string is whitespace if all characters in the string are
whitespace and there is at least one character in the string.

#### SensorType.isdecimal

```python
isdecimal(self, /)
```

Return True if the string is a decimal string, False otherwise.

A string is a decimal string if all characters in the string are
decimal and there is at least one character in the string.

#### SensorType.isdigit

```python
isdigit(self, /)
```

Return True if the string is a digit string, False otherwise.

A string is a digit string if all characters in the string are
digits and there is at least one character in the string.

#### SensorType.isnumeric

```python
isnumeric(self, /)
```

Return True if the string is a numeric string, False otherwise.

A string is numeric if all characters in the string are numeric and
there is at least one character in the string.

#### SensorType.isalpha

```python
isalpha(self, /)
```

Return True if the string is an alphabetic string, False otherwise.

A string is alphabetic if all characters in the string are
alphabetic and there is at least one character in the string.

#### SensorType.isalnum

```python
isalnum(self, /)
```

Return True if the string is an alpha-numeric string, False otherwise.

A string is alpha-numeric if all characters in the string are
alpha-numeric and there is at least one character in the string.

#### SensorType.isidentifier

```python
isidentifier(self, /)
```

Return True if the string is a valid Python identifier, False otherwise.

Call keyword.iskeyword(s) to test whether string s is a reserved
identifier, such as "def" or "class".

#### SensorType.isprintable

```python
isprintable(self, /)
```

Return True if all characters in the string are printable, False otherwise.

A character is printable if repr() may use it in its output.

#### SensorType.zfill

```python
zfill(self, width, /)
```

Pad a numeric string with zeros on the left, to fill a field of the given width.

The string is never truncated.

#### SensorType.format

```python
format(self, /, *args, **kwargs)
```

Return a formatted version of the string, using substitutions from args and kwargs.
The substitutions are identified by braces ('{' and '}').

#### SensorType.format_map

```python
format_map(self, mapping, /)
```

Return a formatted version of the string, using substitutions from mapping.
The substitutions are identified by braces ('{' and '}').

#### SensorType.maketrans

```python
maketrans
```

Return a translation table usable for str.translate().

If there is only one argument, it must be a dictionary mapping
Unicode ordinals (integers) or characters to Unicode ordinals,
strings or None.  Character keys will be then converted to ordinals.
If there are two arguments, they must be strings of equal length,
and in the resulting dictionary, each character in x will be mapped
to the character at the same position in y.  If there is a third
argument, it must be a string, whose characters will be mapped to
None in the result.

### parse_software_name

```python
parse_software_name(name: str) -> depz_sensor_sdk.protocol.identity.Identity
```

Classify a GET_NAME_ACTIVE_SOFTWARE string.

The string must already be stripped of trailing NUL/0xFF
(`strip_device_string`).

### PinAction

```python
class PinAction(*values)
```

VL53_PIN_CTRL actions. None is a true sensor reset (the board has no
power GPIO): after LPN_OFF or SOFT_CYCLE the host must re-run init().

#### PinAction.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### PinAction.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### PinAction.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### PinAction.to_bytes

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

#### PinAction.from_bytes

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

#### PinAction.as_integer_ratio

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

#### PinAction.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

### I2cError

```python
class I2cError(*values)
```

RPT_VL53_INFO.last_i2c_error.

#### I2cError.conjugate

```python
conjugate(self, /)
```

Returns self, the complex conjugate of any int.

#### I2cError.bit_length

```python
bit_length(self, /)
```

Number of bits necessary to represent self in binary.

>>> bin(37)
'0b100101'
>>> (37).bit_length()
6

#### I2cError.bit_count

```python
bit_count(self, /)
```

Number of ones in the binary representation of the absolute value of self.

Also known as the population count.

>>> bin(13)
'0b1101'
>>> (13).bit_count()
3

#### I2cError.to_bytes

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

#### I2cError.from_bytes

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

#### I2cError.as_integer_ratio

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

#### I2cError.is_integer

```python
is_integer(self, /)
```

Returns True. Exists for duck type compatibility with float.is_integer.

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

## Errors

### DepzError

```python
class DepzError
```

Base class for all SDK errors.

#### DepzError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### DepzError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### DepzTimeoutError

```python
class DepzTimeoutError(cmd: int, timeout: float)
```

A request got no matching reply within the timeout.

#### DepzTimeoutError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### DepzTimeoutError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### StatusError

```python
class StatusError(cmd: int, status: int)
```

Device answered a request with a non-OK RPT_STATUS.

#### StatusError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### StatusError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### BusyError

```python
class BusyError(cmd: int)
```

Device answered ERR_BUSY; the operation may be retried later.

#### BusyError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### BusyError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### DeviceLostError

```python
class DeviceLostError
```

The serial link dropped (unplug, reboot) while in use.

#### DeviceLostError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### DeviceLostError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### InvalidReplyError

```python
class InvalidReplyError(cmd: int, cause: BaseException)
```

The reply to a request does not decode (contract 07 §3): shorter than
the fields its contract defines, or a value the decoder refuses. Only that
request fails; the reader goes on and the device stays usable.

#### InvalidReplyError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### InvalidReplyError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### InvalidStateError

```python
class InvalidStateError
```

The call is not valid in the current state of the device or object
(contract 07 §3): `to_host_time_us` before `sync_time`, a sensor call
before `init()` / `configure()` or while streaming, `add()` after
recording started, a closed `DatasetWriter` or `DatasetPlayer`,
`wait()` without the player thread, a write to a read-only register
block, a VL53Lx board name without a product number, a packaged
firmware blob of the wrong size, `next()` on the `events` stream.

#### InvalidStateError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### InvalidStateError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### LinkClosedError

```python
class LinkClosedError
```

Operation attempted on a closed link/device.

#### LinkClosedError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### LinkClosedError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### NoDepzDeviceError

```python
class NoDepzDeviceError
```

Discovery found nothing to open (contract 07 §3).

Raised by `open_device()` / `open_on_link()` when no candidate serial
port has a known DEPZ USB identity, none matches a requested
serial/index, or nothing DEPZ answers the probe on the port path or link
given.

#### NoDepzDeviceError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### NoDepzDeviceError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### BootloaderModeError

```python
class BootloaderModeError
```

Discovery met a board running its bootloader, not an application
(contract 07 §3 `bootloader_mode`): `open_device()` / `open_on_link()`
/ `attach_sensor_class()` on a device that answers as BOOTDEPZ. Flash or
boot it with the contract 06 client (`BootloaderDevice`,
`update_firmware`).

#### BootloaderModeError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### BootloaderModeError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

### ReplayMismatchError

```python
class ReplayMismatchError
```

A strict `ReplayLink` saw the host write bytes the capture does not
hold (contract 08): the SDK under test diverged from the recorded
protocol.

#### ReplayMismatchError.with_traceback

```python
with_traceback(self, tb, /)
```

Set self.__traceback__ to tb and return self.

#### ReplayMismatchError.add_note

```python
add_note(self, note, /)
```

Add a note to the exception

## Top level

### SENSOR_CLASS_NAMES

`tuple` constant.

Built-in immutable sequence.

If no argument is given, the constructor returns an empty tuple.
If iterable is specified the tuple is initialized from iterable's items.

If the argument is a tuple, the return value is the same object.

### DEPZ_USB_VID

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

### DEPZ_PID_MODEL

`mappingproxy` constant.

Read-only proxy of a mapping.

### __version__

`str` constant.

str(bytes_or_buffer[, encoding[, errors]]) -> str

Create a new string object from the given object. If encoding or
errors is specified, then the object must expose a data buffer
that will be decoded using the given encoding and error handler.
Otherwise, returns the result of object.__str__() (if defined)
or repr(object).
encoding defaults to 'utf-8'.
errors defaults to 'strict'.

## Usb_Ids

### is_known_depz_usb

```python
is_known_depz_usb(vid: int | None, pid: int | None) -> bool
```

True when (vid, pid) is a recognized DEPZ (or dev-default) USB id.

### usb_model_hint

```python
usb_model_hint(vid: int | None, pid: int | None) -> str | None
```

Best-guess model name for a (vid, pid), or None.

Informational only — never used to decide how to decode a device; the
firmware-name probe does that.
