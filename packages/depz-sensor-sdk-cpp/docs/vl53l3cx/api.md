# VL53L3CX (ToF, multi-target) — API reference

The public API for the VL53L3CX (ToF, multi-target) sensor: its codecs and its live class. Transport,
common-protocol, identity and other cross-sensor symbols shared by
every sensor live in the [top-level API reference](../api.md).

The live class (`depz::Vl53lx`) derives from `depz::Device`; the
device core it inherits (common commands, time sync, events),
the links, streams, errors and discovery are in the
[top-level API reference](../api.md#live-hardware-links-device-discovery).

One bridge firmware (`APP_VL53L0_4`) serves the whole VL53L 1D
family, so VL53L0X, VL53L1CX, VL53L1CB, VL53L3CX and VL53L4CX share
`depz/vl53lx.hpp`. The re-exported READ_REG / WRITE_REG / XSHUT /
SET_I2C_SPEED encoders, `RegData`, `StreamData` and the
`Vl53l4Result` behind `DieResult` are the VL53L4CD codecs — see the
[VL53L4CD API reference](../vl53l4cd/api.md).

Generated from the header doc-comments — edit the doc-comments in
the headers, not this file.

## Contents

- **VL53L 1D family (VL53L0X / L1CX / L1CB / L3CX / L4CX)**: [`Vl53lxCmd`](#vl53lxcmd), [`Vl53lxRpt`](#vl53lxrpt), [`SF_INT_ACT_HIGH`](#sf_int_act_high), [`XFER_MAX`](#xfer_max), [`XSHUT_OFF`](#xshut_off), [`XSHUT_ON`](#xshut_on), [`XSHUT_RESET`](#xshut_reset), [`RegData`](#regdata), [`StreamData`](#streamdata), [`CLEAR_STEPS_MAX`](#clear_steps_max), [`INFO_SIZE`](#info_size), [`DIE_BLOCK_ADDR`](#die_block_addr), [`DIE_BLOCK_LEN`](#die_block_len), [`L0X_BLOCK_ADDR`](#l0x_block_addr), [`L0X_BLOCK_LEN`](#l0x_block_len), [`HISTOGRAM_BLOCK_ADDR`](#histogram_block_addr), [`HISTOGRAM_BLOCK_LEN`](#histogram_block_len), [`HISTOGRAM_BINS`](#histogram_bins), [`ClearStep`](#clearstep), [`pack_read_reg`](#pack_read_reg), [`pack_set_i2c_speed`](#pack_set_i2c_speed), [`pack_write_reg`](#pack_write_reg), [`pack_xshut`](#pack_xshut), [`pack_start_stream`](#pack_start_stream), [`pack_set_addr_width`](#pack_set_addr_width), [`Vl53lxInfo`](#vl53lxinfo), [`DriverKind`](#driverkind), [`to_string`](#to_string), [`Product`](#product), [`products`](#products), [`find_product`](#find_product), [`product_from_board_name`](#product_from_board_name), [`SensorClass`](#sensorclass), [`resolve_class`](#resolve_class), [`DieVariant`](#dievariant), [`DieResult`](#dieresult), [`decode_die_block`](#decode_die_block), [`L0xRaw`](#l0xraw), [`decode_l0x_raw`](#decode_l0x_raw), [`HistogramRaw`](#histogramraw), [`decode_histogram_raw`](#decode_histogram_raw)
- **VL53L 1D family live class (depz/device.hpp)**: [`Vl53lxCap`](#vl53lxcap), [`Vl53lxTarget`](#vl53lxtarget), [`Vl53lxBins`](#vl53lxbins), [`Vl53lxMeasurement`](#vl53lxmeasurement), [`Vl53lx`](#vl53lx), [`open_vl53lx`](#open_vl53lx)

## VL53L 1D family (VL53L0X / L1CX / L1CB / L3CX / L4CX)

### Vl53lxCmd

```cpp
enum class Vl53lxCmd : std::uint8_t {
    ReadReg = 0x32,       // addr u16, len u16 -> RPT_VL53_REG_DATA
    WriteReg = 0x33,      // addr u16, data[1..253]
    Xshut = 0x34,         // action u8; RESET has no boot handshake (host polls)
    StartStream = 0x35,   // addr u16, len u16, flags u8, n_clear u8, clear[n]
    StopStream = 0x36,
    GetInfo = 0x37,       // -> RPT_VL53_INFO (23 bytes)
    SetI2cSpeed = 0x38,   // khz u16
    SetAddrWidth = 0x39,  // width u8 (1 or 2); sticky, 2 after a reset
    ClearI2cErrors = 0x3A,  // v2.01 (fw v0.24), no payload; after every sensor init
};
```

Bridge commands (0x32..0x3A; 0x30/0x31 are the common sync pins).

### Vl53lxRpt

```cpp
enum class Vl53lxRpt : std::uint8_t {
    RegData = 0x91,  // RPT_VL53_REG_DATA (decode with RegData)
    Info = 0x92,     // RPT_VL53_INFO (v2.00 layout, Vl53lxInfo)
    Stream = 0x93,   // RPT_VL53_STREAM (decode with StreamData)
};
```

Bridge reports (0x91 / 0x93 are contract 10 unchanged).

### SF_INT_ACT_HIGH

```cpp
using vl53l4::SF_INT_ACT_HIGH;
```

Identical on the wire to contract 10.

### XFER_MAX

```cpp
using vl53l4::XFER_MAX;
```

### XSHUT_OFF

```cpp
using vl53l4::XSHUT_OFF;
```

### XSHUT_ON

```cpp
using vl53l4::XSHUT_ON;
```

### XSHUT_RESET

```cpp
using vl53l4::XSHUT_RESET;
```

### RegData

```cpp
using RegData = vl53l4::RegData;
```

### StreamData

```cpp
using StreamData = vl53l4::StreamData;
```

### CLEAR_STEPS_MAX

```cpp
inline constexpr std::size_t CLEAR_STEPS_MAX = 4;
```

Interrupt-release steps one START_STREAM may carry (VL53_CLEAR_STEPS_WIRE_MAX).

### INFO_SIZE

```cpp
inline constexpr std::size_t INFO_SIZE = 23;
```

RPT_VL53_INFO payload size (v2.00).

### DIE_BLOCK_ADDR

```cpp
inline constexpr std::uint16_t DIE_BLOCK_ADDR = 0x0089;
```

The streamed blocks (contract 12 §3).

### DIE_BLOCK_LEN

```cpp
inline constexpr std::size_t DIE_BLOCK_LEN = 17;
```

### L0X_BLOCK_ADDR

```cpp
inline constexpr std::uint16_t L0X_BLOCK_ADDR = 0x14;
```

VL53L0X, address width 1

### L0X_BLOCK_LEN

```cpp
inline constexpr std::size_t L0X_BLOCK_LEN = 12;
```

### HISTOGRAM_BLOCK_ADDR

```cpp
inline constexpr std::uint16_t HISTOGRAM_BLOCK_ADDR = 0x0088;
```

Bare Driver bins

### HISTOGRAM_BLOCK_LEN

```cpp
inline constexpr std::size_t HISTOGRAM_BLOCK_LEN = 83;
```

### HISTOGRAM_BINS

```cpp
inline constexpr std::size_t HISTOGRAM_BINS = 24;
```

### ClearStep

```cpp
using ClearStep = depz_vl53lx_clear_step;
```

One interrupt-release write the bridge plays after every block read: addr,
value (the C SDK's depz_vl53lx_clear_step).

### pack_read_reg

```cpp
using vl53l4::pack_read_reg;
```

Contract-10 codecs, identical on the wire: VL53_READ_REG, VL53_WRITE_REG,
VL53_XSHUT, VL53_SET_I2C_SPEED. At address width 1 only the low byte of
`addr` goes on the bus and addr+len must stay <= 0x100.

### pack_set_i2c_speed

```cpp
using vl53l4::pack_set_i2c_speed;
```

### pack_write_reg

```cpp
using vl53l4::pack_write_reg;
```

### pack_xshut

```cpp
using vl53l4::pack_xshut;
```

### pack_start_stream

```cpp
std::optional<bytes> pack_start_stream(std::uint16_t addr, std::uint16_t len, const std::vector<ClearStep>& clear, std::uint8_t flags = 0);
```

VL53_START_STREAM payload (6 + 3n bytes): addr u16, len u16, flags u8,
n_clear u8, then n x {addr u16, value u8} — the interrupt-release list the
bridge plays after every block read. nullopt for more than CLEAR_STEPS_MAX
steps (the bridge would answer ERR_PAYLOAD_FORMAT).

### pack_set_addr_width

```cpp
std::optional<bytes> pack_set_addr_width(std::uint8_t width);
```

VL53_SET_ADDR_WIDTH payload: width u8. nullopt unless width is 1 or 2.

### Vl53lxInfo

```cpp
struct Vl53lxInfo : depz_vl53lx_info {
    // (no public data members)
};
```

RPT_VL53_INFO (v2.00, 23 bytes, `<IIIBBBHBBI`) — bridge state only, the
bridge reads no sensor register. Counters are free-running (wrap silently);
slots_skipped, frames_dropped and the fault latch reset at START_STREAM.
Fields: int_edges, slots_skipped, i2c_errors, last_i2c_error (0 none, 1
NACK, 2 TIMEOUT, 3 BUS_ERROR), xshut_level, int_level, i2c_khz, addr_width,
n_clear, frames_dropped — the C SDK's depz_vl53lx_info.

#### Vl53lxInfo.unpack

```cpp
static std::optional<Vl53lxInfo> unpack(byte_span payload);
```

Decode a RPT_VL53_INFO payload; nullopt when shorter than INFO_SIZE.

### DriverKind

```cpp
enum class DriverKind {
    Uld,
    Ulp,
    Histogram,
};
```

The kinds of driver ST ships for this family: `uld` (the die computes the
distance), `ulp` (Ultra Low Power, L3CX only), `histogram` (Bare Driver:
24 photon bins, the host finds up to four targets).

### to_string

```cpp
std::string to_string(DriverKind k);
```

"uld" / "ulp" / "histogram".

```cpp
std::string to_string(SensorClass c);
```

### Product

```cpp
struct Product {
    std::string name;  // "VL53L0X", ...
    std::uint16_t usb_pid = 0;  // production USB PID
    std::uint16_t model_id = 0;  // cross-check only (L1CX/L1CB, L4CD/L4CX share)
    std::uint32_t reach_mm = 0;  // datasheet rating of the module
    std::vector<DriverKind> driver_kinds;  // pairs that exist, UI order
    DriverKind default_driver = DriverKind::Uld;
    std::uint8_t addr_width = 2;  // register-address width, bytes
    std::vector<ClearStep> clear_steps;
    std::uint16_t max_khz = 0;  // bus ceiling after init (init runs at 400)
};
```

One row of the product table. The bridge parameters (addr_width,
clear_steps, max_khz) are those of the product's default driver.

### products

```cpp
const std::vector<Product>& products();
```

The six products, in UI order: VL53L0X, VL53L1CX, VL53L1CB, VL53L3CX,
VL53L4CD, VL53L4CX.

### find_product

```cpp
const Product* find_product(const std::string& name);
```

The table row for an exact product name ("VL53L4CX"); nullptr if unknown.

### product_from_board_name

```cpp
std::optional<std::string> product_from_board_name(const std::string& name);
```

`ToF Sensor VL53L4CD USB v2.1` -> "VL53L4CD": the first `VL53L<digit><part>`
match in the upper-cased name, if it is a family product; else nullopt (an
unstamped board, or a name we do not recognise).

### SensorClass

```cpp
enum class SensorClass {
    Vl53lx,
    Vl53l0x,
    Vl53l1cx,
    Vl53l1cb,
    Vl53l3cx,
    Vl53l4cx,
};
```

The classes a vl53lx board opens as. Vl53lx is the generic class that takes
the product at init; VL53L4CD boards on this firmware use it too (the
dedicated vl53l4cd class belongs to APP_VL53L4).

### resolve_class

```cpp
SensorClass resolve_class(const std::optional<std::string>& usb_model, const std::string& device_name);
```

Resolve the class: the production USB PID model (usb_model_hint(), e.g.
"vl53l4cx", case-insensitive) if it is a family product, else the product
the device name carries, else the generic class.

### DieVariant

```cpp
enum class DieVariant {
    L4,
    L1,
};
```

Which ULD reads the die block: L4 = VL53L4CD ULD (also the L3CX ULP and
L4CX-as-L4CD), signal at byte 5, per-SPAD K = 256; L1 = VL53L1X ULD
(crosstalk-corrected peak signal at 0x0098 = byte 15, K = 25).

### DieResult

```cpp
using DieResult = vl53l4::Vl53l4Result;
```

Same fields as the contract-10 result (range_status via STATUS_RTN, rates
kcps, sigma/distance mm, the sensor's frame counter).

### decode_die_block

```cpp
std::optional<DieResult> decode_die_block(byte_span raw, DieVariant variant = DieVariant::L4);
```

The 17-byte die block at DIE_BLOCK_ADDR as the named ULD reads it. The L4
variant is exactly vl53l4::parse_result_block. nullopt when raw is shorter
than DIE_BLOCK_LEN.

### L0xRaw

```cpp
using L0xRaw = depz_vl53lx_l0x_raw;
```

Raw fields of the VL53L0X 12-byte block at L0X_BLOCK_ADDR (the C SDK's
depz_vl53lx_l0x_raw): distance_raw (mm, quarter-mm if RangeFractionalEnable),
device_range_status (raw byte 0), signal_rate_mcps_1616 and
ambient_rate_mcps_1616 (FixPoint16.16 Mcps, wire 9.7 << 9),
effective_spad_count_88 (8.8). The PAL range status, sigma and dmax need
device data cached by init (full driver).

### decode_l0x_raw

```cpp
std::optional<L0xRaw> decode_l0x_raw(byte_span raw);
```

Decode the VL53L0X block; nullopt when raw is shorter than L0X_BLOCK_LEN.

### HistogramRaw

```cpp
using HistogramRaw = depz_vl53lx_histogram_raw;
```

Status bytes and the 24 photon bins of the 83-byte histogram block (the C
SDK's depz_vl53lx_histogram_raw): interrupt_status, range_status,
report_status, stream_count, dss_actual_effective_spads, reference_phase,
vcsel_start, bins[HISTOGRAM_BINS] (big-endian 24-bit counts). Turning bins
into targets (preset, VCSEL period, A/B frame pairs) is the full driver.

### decode_histogram_raw

```cpp
std::optional<HistogramRaw> decode_histogram_raw(byte_span raw);
```

Decode the histogram block at HISTOGRAM_BLOCK_ADDR: bin 23's low byte is
carried in a separate MSB/LSB pair ((MSB << 2) + LSB, 8-bit) and patched in
before the bins are read. nullopt when raw is shorter than
HISTOGRAM_BLOCK_LEN.

## VL53L 1D family live class (depz/device.hpp)

### Vl53lxCap

```cpp
enum class Vl53lxCap : unsigned {
    Mode = 0x0001, Timing = 0x0002, Offset = 0x0004, Xtalk = 0x0008, CalibOffset = 0x0010,
    CalibXtalk = 0x0020, Thresholds = 0x0040, SignalThresh = 0x0080, SigmaThresh = 0x0100,
    Roi = 0x0200, TempUpdate = 0x0400, RefSpad = 0x0800,
};
```

### Vl53lxTarget

```cpp
struct Vl53lxTarget {
    std::int32_t distance_mm = 0;
    int status = 0;
    std::string status_text;
    double signal_kcps = 0, ambient_kcps = 0, sigma_mm = 0;
    std::int32_t min_range_mm = 0, max_range_mm = 0;
};
```

One return of a histogram frame; min / max_range_mm bound its own pulse.

### Vl53lxBins

```cpp
struct Vl53lxBins {
    std::vector<std::int32_t> bin_data;  // number_of_bins photon counts
    std::uint8_t vcsel_period = 0;  // the register value
    std::uint8_t stream_count = 0;
    std::uint8_t range_status = 0;
    std::uint32_t dss_actual_effective_spads = 0;
    std::int32_t ambient_per_bin = 0;
    std::int32_t zero_distance_phase = 0;
};
```

The histogram frame the targets came from (after the driver read it).

### Vl53lxMeasurement

```cpp
struct Vl53lxMeasurement {
    std::uint64_t timestamp_us = 0;  // MCU µs at the INT edge / the read
    std::int32_t distance_mm = 0;
    int status = 0;
    std::string status_text;
    double signal_kcps = 0, ambient_kcps = 0, sigma_mm = 0, spads = 0;
    std::vector<Vl53lxTarget> targets;
    std::optional<std::int32_t> stream_count;
    std::optional<double> signal_per_spad_kcps, ambient_per_spad_kcps;  // die ULDs
    std::optional<std::int32_t> dmax_mm, device_range_status;  // VL53L0X
    std::optional<std::int32_t> min_range_mm, max_range_mm, peak_bin;  // histogram
    std::optional<Vl53lxBins> bins;
    std::optional<HostTime> host_time = std::nullopt;  // when, on the host clock; nullopt: not known (contract 07 §3)
};
```

One ranging result, the same shape for every product. Histogram driver:
`targets` holds every return (the top level repeats targets[0]) and `bins`
the frame; light drivers leave both empty. Extras a driver lacks are nullopt.

#### Vl53lxMeasurement.plottable

```cpp
bool plottable() const;
```

Status 0, 6 (no wrap check yet) or 11 (merged target): a real distance.

#### Vl53lxMeasurement.primary_distance_mm

```cpp
std::optional<std::int32_t> primary_distance_mm() const;
```

The first plottable target, or the single distance of a light driver.

### Vl53lx

```cpp
class Vl53lx : public Device {
    // (no public data members)
};
```

#### Vl53lx.open

```cpp
static std::unique_ptr<Vl53lx> open(Link link);
```

A 1D-family board on a link without an identity probe (tests, replay).

#### Vl53lx.detected_product

```cpp
std::optional<std::string> detected_product();
```

The product the board's device name carries ("VL53L4CX"), nullopt on
an unstamped board (then name it at init).

#### Vl53lx.sensor_class

```cpp
std::string sensor_class() const;
```

The class the board opened as, fixed at open from the USB PID / device
name ("vl53l0x" ... "vl53l4cx"; "vl53lx" = generic, product at init).
No traffic.

#### Vl53lx.driver_kinds

```cpp
static std::vector<vl53lx::DriverKind> driver_kinds(const std::string& product);
```

The driver kinds a product has (UI order).

#### Vl53lx.init

```cpp
void init(std::optional<vl53lx::DriverKind> driver = std::nullopt, const std::optional<std::string>& product = std::nullopt);
```

Bind (product, driver) and initialise; defaults: the detected product,
its first kind (uld, ulp, histogram).

#### Vl53lx.initialized

```cpp
bool initialized() const;
```

#### Vl53lx.product

```cpp
std::optional<std::string> product() const;
```

#### Vl53lx.driver_kind

```cpp
std::optional<vl53lx::DriverKind> driver_kind() const;
```

#### Vl53lx.caveat

```cpp
std::string caveat() const;
```

"" when none

#### Vl53lx.driver_reach_mm

```cpp
std::uint32_t driver_reach_mm() const;
```

0 = not characterised

#### Vl53lx.supports

```cpp
bool supports(Vl53lxCap cap) const;
```

#### Vl53lx.model_id

```cpp
std::uint16_t model_id();
```

cross-check only

#### Vl53lx.modes

```cpp
std::vector<std::string> modes() const;
```

UI order; mode() = the one in use

#### Vl53lx.budget_range

```cpp
std::pair<int, int> budget_range() const;
```

inclusive, ms

#### Vl53lx.budget_choices

```cpp
std::vector<int> budget_choices();
```

empty: any integer in range

#### Vl53lx.xshut

```cpp
void xshut(std::uint8_t action);
```

XSHUT_OFF / _ON / _RESET: init again

#### Vl53lx.bridge_info

```cpp
vl53lx::Vl53lxInfo bridge_info();
```

safe while streaming

#### Vl53lx.configure

```cpp
void configure(int budget_ms = 50, int inter_ms = 0, const std::optional<std::string>& mode = std::nullopt, std::optional<std::int32_t> offset_mm = std::nullopt, std::optional<std::int32_t> xtalk_kcps = std::nullopt, std::optional<int> signal_kcps = std::nullopt);
```

Re-initialise and apply budget / mode (and a stored calibration).
signal_kcps replaces the blob's signal threshold, last — the re-init
puts it back to the default (depz_vl53lx_configure_ex).

#### Vl53lx.range_timing

```cpp
std::pair<int, int> range_timing();
```

(budget ms, inter-measurement ms)

#### Vl53lx.set_mode

```cpp
std::optional<int> set_mode(const std::string& mode);
```

-> the budget in effect after the change, ms, where the change can move
it (VL53L1: one the new mode does not tabulate goes to the nearest one
it does, contract 12 §5), else nullopt.

#### Vl53lx.mode

```cpp
std::optional<std::string> mode();
```

nullopt on a product without modes

#### Vl53lx.offset_mm

```cpp
std::int32_t offset_mm();
```

#### Vl53lx.set_offset_mm

```cpp
void set_offset_mm(std::int32_t mm);
```

#### Vl53lx.xtalk_kcps

```cpp
std::int32_t xtalk_kcps();
```

#### Vl53lx.set_xtalk_kcps

```cpp
void set_xtalk_kcps(std::int32_t kcps);
```

#### Vl53lx.calibrate_offset

```cpp
std::int32_t calibrate_offset(int target_mm, int nb_samples = 0);
```

Against a flat target; nb_samples 0 = the driver's default. Store the result.

#### Vl53lx.calibrate_xtalk

```cpp
std::int32_t calibrate_xtalk(int target_mm, int nb_samples = 0);
```

#### Vl53lx.detection_thresholds

```cpp
std::array<int, 3> detection_thresholds();
```

low mm, high mm, window

#### Vl53lx.set_detection_thresholds

```cpp
void set_detection_thresholds(int low_mm, int high_mm, int window);
```

The distances are u16 registers, the window a u8 one: a value outside is
refused (ArgumentError) before anything is written, never masked.

#### Vl53lx.signal_threshold_kcps

```cpp
int signal_threshold_kcps();
```

#### Vl53lx.set_signal_threshold_kcps

```cpp
void set_signal_threshold_kcps(int kcps);
```

#### Vl53lx.sigma_threshold_mm

```cpp
int sigma_threshold_mm();
```

#### Vl53lx.set_sigma_threshold_mm

```cpp
void set_sigma_threshold_mm(int mm);
```

#### Vl53lx.roi

```cpp
std::pair<int, int> roi();
```

#### Vl53lx.set_roi

```cpp
void set_roi(int x, int y);
```

#### Vl53lx.roi_center

```cpp
int roi_center();
```

#### Vl53lx.set_roi_center

```cpp
void set_roi_center(int spad);
```

A u8 register: a spad outside 0..255 is refused (ArgumentError) before anything is written, never masked.

#### Vl53lx.start_temperature_update

```cpp
void start_temperature_update();
```

#### Vl53lx.perform_ref_spad_management

```cpp
std::pair<std::uint32_t, bool> perform_ref_spad_management();
```

VL53L0X

#### Vl53lx.start_ranging

```cpp
void start_ranging();
```

#### Vl53lx.stop_ranging

```cpp
void stop_ranging();
```

#### Vl53lx.ranging

```cpp
bool ranging() const;
```

#### Vl53lx.measure_once

```cpp
Vl53lxMeasurement measure_once(std::chrono::milliseconds timeout = std::chrono::milliseconds(1000));
```

#### Vl53lx.measurements

```cpp
Stream<Vl53lxMeasurement>& measurements();
```

The streamed measurements (RPT_STREAM); subscriptions default to 64
items. A report shorter than its header counts in parse_errors() before
init() too.

#### Vl53lx.read_reg

```cpp
bytes read_reg(std::uint16_t addr, std::size_t len);
```

#### Vl53lx.write_reg

```cpp
void write_reg(std::uint16_t addr, byte_span data);
```

### open_vl53lx

```cpp
std::unique_ptr<Vl53lx> open_vl53lx(const OpenOptions& opt = {});
```

open_device, and WrongTypeError unless it is a VL53L 1D-family board.
