# TMF8829 (dToF) — API reference

The public API for the TMF8829 (dToF) sensor: its codecs and its live class. Transport,
common-protocol, identity and other cross-sensor symbols shared by
every sensor live in the [top-level API reference](../api.md).

The live class (`depz::Tmf8829`) derives from `depz::Device`; the
device core it inherits (common commands, time sync, events),
the links, streams, errors and discovery are in the
[top-level API reference](../api.md#live-hardware-links-device-discovery).

Generated from the header doc-comments — edit the doc-comments in
the headers, not this file.

## Contents

- **TMF8829 codecs, frames, clock (depz/tmf8829.hpp)**: [`Tmf8829Cmd`](#tmf8829cmd), [`Tmf8829Rpt`](#tmf8829rpt), [`EV_INT`](#ev_int), [`EV_BAD_HEADER`](#ev_bad_header), [`READ_MAX`](#read_max), [`WRITE_MAX`](#write_max), [`CHUNK_MAX`](#chunk_max), [`INT_RESULTS`](#int_results), [`INT_MOTION`](#int_motion), [`INT_PROXIMITY`](#int_proximity), [`INT_HISTOGRAMS`](#int_histograms), [`INT_MASK_ALL`](#int_mask_all), [`SF_REF_FRAME`](#sf_ref_frame), [`REG_DATA_HEADER_SIZE`](#reg_data_header_size), [`FRAME_CHUNK_HEADER_SIZE`](#frame_chunk_header_size), [`EVENT_SIZE`](#event_size), [`INFO_SIZE`](#info_size), [`pack_read_reg`](#pack_read_reg), [`pack_write_reg`](#pack_write_reg), [`pack_start_stream`](#pack_start_stream), [`RegData`](#regdata), [`Tmf8829Info`](#tmf8829info), [`FrameChunk`](#framechunk), [`Tmf8829Event`](#tmf8829event), [`RawFrame`](#rawframe), [`FrameReassembler`](#framereassembler), [`PRE_HEADER_SIZE`](#pre_header_size), [`HEADER_SIZE`](#header_size), [`FOOTER_SIZE`](#footer_size), [`FRAME_HEAD`](#frame_head), [`FRAME_EOF`](#frame_eof), [`FID_MASK`](#fid_mask), [`FID_RESULTS`](#fid_results), [`FID_HISTOGRAMS`](#fid_histograms), [`FID_REF_SPAD`](#fid_ref_spad), [`LAYOUT_PEAKS`](#layout_peaks), [`LAYOUT_SIGNAL`](#layout_signal), [`LAYOUT_NOISE`](#layout_noise), [`LAYOUT_XTALK`](#layout_xtalk), [`LAYOUT_SUBFRAME`](#layout_subframe), [`FRAME_VALID`](#frame_valid), [`FRAME_ABORTED`](#frame_aborted), [`FRAME_HV_CP_OVERLOAD`](#frame_hv_cp_overload), [`FRAME_VCDRV_OVERLOAD`](#frame_vcdrv_overload), [`FRAME_VCDRV_BURST_EXCEEDED`](#frame_vcdrv_burst_exceeded), [`FOOTER_DIST_IN_MM`](#footer_dist_in_mm), [`FIFO_TX_UNDERRUN`](#fifo_tx_underrun), [`FIFO_RX_OVERRUN`](#fifo_rx_overrun), [`MAX_PEAKS`](#max_peaks), [`FrameError`](#frameerror), [`fp_grid`](#fp_grid), [`frame_rows`](#frame_rows), [`fp_name`](#fp_name), [`FrameInfo`](#frameinfo), [`frame_size`](#frame_size), [`parse_frame`](#parse_frame), [`PixelResults`](#pixelresults), [`parse_results`](#parse_results), [`merge_halves`](#merge_halves), [`NOMINAL_Q16`](#nominal_q16), [`CLOCK_WINDOW_MIN_US`](#clock_window_min_us), [`CLOCK_WINDOW_SLIDE_US`](#clock_window_slide_us), [`EDGE_LATE_US`](#edge_late_us), [`FT_NOMINAL`](#ft_nominal), [`FT_CLOCK_RESET`](#ft_clock_reset), [`FT_EDGE_LATE`](#ft_edge_late), [`FT_STALLED`](#ft_stalled), [`FT_T1_UNSURE`](#ft_t1_unsure), [`flag_names`](#flag_names), [`subints`](#subints), [`SensorClock`](#sensorclock), [`FrameTime`](#frametime), [`CaptureTimer`](#capturetimer), [`HistogramFrame`](#histogramframe), [`Measurement`](#measurement), [`distance_mm`](#distance_mm), [`MeasurementBuilder`](#measurementbuilder), [`REG_APP_ID`](#reg_app_id), [`REG_CMD_STAT`](#reg_cmd_stat), [`REG_SERIAL`](#reg_serial), [`REG_CID_RID`](#reg_cid_rid), [`REG_CFG`](#reg_cfg), [`REG_INT_STATUS`](#reg_int_status), [`REG_INT_ENAB`](#reg_int_enab), [`REG_ID`](#reg_id), [`REG_REVID`](#reg_revid), [`REG_RESET`](#reg_reset), [`REG_ENABLE`](#reg_enable), [`REG_FIFOSTATUS`](#reg_fifostatus), [`REG_FIFO`](#reg_fifo), [`DEVICE_ID`](#device_id), [`CFG_SIZE`](#cfg_size), [`CMD_MEASURE`](#cmd_measure), [`CMD_WRITE_PAGE`](#cmd_write_page), [`CMD_LOAD_CONFIG_PAGE`](#cmd_load_config_page), [`CMD_STOP`](#cmd_stop), [`STAT_OK`](#stat_ok), [`STAT_ACCEPTED`](#stat_accepted), [`status_name`](#status_name), [`Preset`](#preset), [`PRESETS`](#presets), [`find_preset`](#find_preset), [`DEFAULT_PERIOD_MS`](#default_period_ms), [`CfgField`](#cfgfield), [`CFG_FIELDS`](#cfg_fields), [`find_cfg_field`](#find_cfg_field), [`cfg_get`](#cfg_get), [`cfg_set`](#cfg_set), [`config_fields`](#config_fields), [`FIRMWARE_LOAD_ADDR`](#firmware_load_addr), [`firmware_image`](#firmware_image)
- **TMF8829 live class (depz/device.hpp)**: [`Tmf8829Options`](#tmf8829options), [`Tmf8829Config`](#tmf8829config), [`Tmf8829SensorId`](#tmf8829sensorid), [`Tmf8829StreamStats`](#tmf8829streamstats), [`Tmf8829Measurement`](#tmf8829measurement), [`Tmf8829Progress`](#tmf8829progress), [`Tmf8829`](#tmf8829), [`open_tmf8829`](#open_tmf8829)

## TMF8829 codecs, frames, clock (depz/tmf8829.hpp)

### Tmf8829Cmd

```cpp
enum class Tmf8829Cmd : std::uint8_t {
    ReadReg = 0x32,      // addr u8, len u16 -> RPT_TMF_REG_DATA
    WriteReg = 0x33,     // addr u8, data[1..1023]
    StartStream = 0x35,  // int_mask u8, flags u8
    StopStream = 0x36,   // no payload
    GetInfo = 0x37,      // no payload -> RPT_TMF_INFO
};
```

Bridge commands (0x32..0x37; 0x34 reserved, 0x30/0x31 not supported).

### Tmf8829Rpt

```cpp
enum class Tmf8829Rpt : std::uint8_t {
    RegData = 0x91,  // RPT_TMF_REG_DATA
    Info = 0x92,     // RPT_TMF_INFO (25 B, no echoed cmd byte)
    Frame = 0x93,    // RPT_TMF_FRAME (unsolicited, chunked)
    Event = 0x94,    // RPT_TMF_EVENT (unsolicited)
};
```

### EV_INT

```cpp
inline constexpr std::uint8_t EV_INT = 0;
```

RPT_TMF_EVENT.code.

### EV_BAD_HEADER

```cpp
inline constexpr std::uint8_t EV_BAD_HEADER = 1;
```

header refused, frame not read (once on STOP mid histogram dump)

### READ_MAX

```cpp
inline constexpr std::size_t READ_MAX = 1024;
```

TMF_READ_REG len 1..1024

### WRITE_MAX

```cpp
inline constexpr std::size_t WRITE_MAX = 1023;
```

TMF_WRITE_REG data 1..1023

### CHUNK_MAX

```cpp
inline constexpr std::size_t CHUNK_MAX = 1024;
```

frame bytes per RPT_TMF_FRAME

### INT_RESULTS

```cpp
inline constexpr std::uint8_t INT_RESULTS = 0x01;
```

INT_STATUS bits the bridge serves (TMF_START_STREAM int_mask).

### INT_MOTION

```cpp
inline constexpr std::uint8_t INT_MOTION = 0x02;
```

### INT_PROXIMITY

```cpp
inline constexpr std::uint8_t INT_PROXIMITY = 0x04;
```

### INT_HISTOGRAMS

```cpp
inline constexpr std::uint8_t INT_HISTOGRAMS = 0x08;
```

### INT_MASK_ALL

```cpp
inline constexpr std::uint8_t INT_MASK_ALL = 0x0F;
```

### SF_REF_FRAME

```cpp
inline constexpr std::uint8_t SF_REF_FRAME = 0x01;
```

TMF_START_STREAM flags: emit the ref-SPAD frame before each results frame.

### REG_DATA_HEADER_SIZE

```cpp
inline constexpr std::size_t REG_DATA_HEADER_SIZE = 9;
```

### FRAME_CHUNK_HEADER_SIZE

```cpp
inline constexpr std::size_t FRAME_CHUNK_HEADER_SIZE = 21;
```

### EVENT_SIZE

```cpp
inline constexpr std::size_t EVENT_SIZE = 12;
```

### INFO_SIZE

```cpp
inline constexpr std::size_t INFO_SIZE = 25;
```

### pack_read_reg

```cpp
bytes pack_read_reg(int addr, int len);
```

TMF_READ_REG payload: addr u8 (0..255), len u16 LE (1..READ_MAX).

### pack_write_reg

```cpp
bytes pack_write_reg(int addr, byte_span data);
```

TMF_WRITE_REG payload: addr u8 (0..255) then 1..WRITE_MAX data bytes.

### pack_start_stream

```cpp
bytes pack_start_stream(int int_mask, int flags = 0);
```

TMF_START_STREAM payload: int_mask (a non-zero subset of INT_MASK_ALL),
flags (only SF_REF_FRAME).

### RegData

```cpp
struct RegData {
    std::uint64_t timestamp_us = 0;
    bytes data;
};
```

RPT_TMF_REG_DATA: register bytes and the MCU time the SPI read completed.

#### RegData.unpack

```cpp
static std::optional<RegData> unpack(byte_span payload);
```

Decode a RPT_TMF_REG_DATA payload (9+N bytes); nullopt when too short
or when the echoed cmd is not 0x32.

### Tmf8829Info

```cpp
struct Tmf8829Info : depz_tmf8829_info {
    // (no public data members)
};
```

RPT_TMF_INFO: bridge state only, the sensor is never touched. Carries no
echoed command byte. Fields (the C SDK's depz_tmf8829_info): int_edges (runs
from MCU power-up), frames, frames_aborted, frame_errors, spi_timeouts (the
frame counters restart at TMF_START_STREAM), int_level (INT pin now, 0 =
asserted), streaming, int_mask, last_int_status, last_fifo_status.

#### Tmf8829Info.unpack

```cpp
static std::optional<Tmf8829Info> unpack(byte_span payload);
```

Decode a RPT_TMF_INFO payload; nullopt when shorter than INFO_SIZE.

### FrameChunk

```cpp
struct FrameChunk {
    std::uint64_t timestamp_us = 0;
    std::uint16_t full_size = 0;
    std::uint16_t offset = 0;
    std::uint8_t frame_seq = 0;
    std::uint64_t edge_us = 0;
    bytes data;
};
```

One RPT_TMF_FRAME chunk. `timestamp_us` + the frame's pre-header SYSTICK
are a clock pair (not the capture time); `edge_us` is the INT falling edge
credited to the frame, 0 = none.

#### FrameChunk.unpack

```cpp
static std::optional<FrameChunk> unpack(byte_span payload);
```

Decode a RPT_TMF_FRAME payload (21+N bytes); nullopt when too short.

### Tmf8829Event

```cpp
struct Tmf8829Event : depz_tmf8829_event {
    // (no public data members)
};
```

RPT_TMF_EVENT (the C SDK's depz_tmf8829_event): timestamp_us, int_status
(INT_STATUS as read, unmasked), code (EV_*), frame_id (header id byte,
EV_BAD_HEADER, else 0), fifo_status (pre-header byte, EV_BAD_HEADER, else 0).

#### Tmf8829Event.unpack

```cpp
static std::optional<Tmf8829Event> unpack(byte_span payload);
```

Decode a RPT_TMF_EVENT payload; nullopt when shorter than EVENT_SIZE.

### RawFrame

```cpp
struct RawFrame {
    std::uint64_t timestamp_us = 0;
    std::uint64_t edge_us = 0;
    std::uint8_t frame_seq = 0;
    bytes data;
};
```

A reassembled frame: the sensor bytes from register 0xFA on.

### FrameReassembler

```cpp
class FrameReassembler {
    // (no public data members)
};
```

Rebuilds frames from RPT_TMF_FRAME chunks (depz_tmf8829_reassembler): reset
on offset 0 (an unfinished frame then counts as discarded); append only a
chunk of the same frame_seq and full_size at the expected offset, anything
else discards the frame in progress; complete at full_size, discarded past
it. Never stitches chunks of different frame_seq. `seq_gaps` counts frames
the bridge dropped (frame_seq jumps, u8 wrap). Holds a 64 KB frame buffer
on the heap; move-only.

#### FrameReassembler.FrameReassembler

```cpp
FrameReassembler();
```

#### FrameReassembler.reset

```cpp
void reset();
```

Forget everything — call at every stream start (frame_seq restarts at 0).

#### FrameReassembler.feed

```cpp
std::optional<RawFrame> feed(const FrameChunk& chunk);
```

The frame `chunk` completes, or nullopt.

#### FrameReassembler.completed

```cpp
std::uint64_t completed() const noexcept;
```

frames handed out

#### FrameReassembler.discarded

```cpp
std::uint64_t discarded() const noexcept;
```

frames lost to damaged input

#### FrameReassembler.seq_gaps

```cpp
std::uint64_t seq_gaps() const noexcept;
```

frames the bridge dropped

### PRE_HEADER_SIZE

```cpp
inline constexpr std::size_t PRE_HEADER_SIZE = 5;
```

### HEADER_SIZE

```cpp
inline constexpr std::size_t HEADER_SIZE = 16;
```

### FOOTER_SIZE

```cpp
inline constexpr std::size_t FOOTER_SIZE = 12;
```

### FRAME_HEAD

```cpp
inline constexpr std::size_t FRAME_HEAD = PRE_HEADER_SIZE + HEADER_SIZE;
```

21 B the bridge reads @0xFA

### FRAME_EOF

```cpp
inline constexpr std::uint16_t FRAME_EOF = 0xE0F7;
```

### FID_MASK

```cpp
inline constexpr std::uint8_t FID_MASK = 0xF0;
```

### FID_RESULTS

```cpp
inline constexpr std::uint8_t FID_RESULTS = 0x10;
```

### FID_HISTOGRAMS

```cpp
inline constexpr std::uint8_t FID_HISTOGRAMS = 0x20;
```

### FID_REF_SPAD

```cpp
inline constexpr std::uint8_t FID_REF_SPAD = 0x30;
```

### LAYOUT_PEAKS

```cpp
inline constexpr std::uint8_t LAYOUT_PEAKS = 0x07;
```

### LAYOUT_SIGNAL

```cpp
inline constexpr std::uint8_t LAYOUT_SIGNAL = 0x08;
```

### LAYOUT_NOISE

```cpp
inline constexpr std::uint8_t LAYOUT_NOISE = 0x10;
```

### LAYOUT_XTALK

```cpp
inline constexpr std::uint8_t LAYOUT_XTALK = 0x20;
```

### LAYOUT_SUBFRAME

```cpp
inline constexpr std::uint8_t LAYOUT_SUBFRAME = 0x40;
```

32x32/48x32: the second (odd-row) half-frame

### FRAME_VALID

```cpp
inline constexpr std::uint8_t FRAME_VALID = 0x01;
```

### FRAME_ABORTED

```cpp
inline constexpr std::uint8_t FRAME_ABORTED = 0xC0;
```

### FRAME_HV_CP_OVERLOAD

```cpp
inline constexpr std::uint8_t FRAME_HV_CP_OVERLOAD = 0x08;
```

### FRAME_VCDRV_OVERLOAD

```cpp
inline constexpr std::uint8_t FRAME_VCDRV_OVERLOAD = 0x10;
```

### FRAME_VCDRV_BURST_EXCEEDED

```cpp
inline constexpr std::uint8_t FRAME_VCDRV_BURST_EXCEEDED = 0x20;
```

### FOOTER_DIST_IN_MM

```cpp
inline constexpr std::uint8_t FOOTER_DIST_IN_MM = 0x01;
```

footer.reserved b0: mm, else 0.25 mm

### FIFO_TX_UNDERRUN

```cpp
inline constexpr std::uint8_t FIFO_TX_UNDERRUN = 0x10;
```

### FIFO_RX_OVERRUN

```cpp
inline constexpr std::uint8_t FIFO_RX_OVERRUN = 0x20;
```

### MAX_PEAKS

```cpp
inline constexpr std::size_t MAX_PEAKS = 7;
```

peaks a results layout can carry; configure() sets 1..4

### FrameError

```cpp
class FrameError : public std::invalid_argument {
    // (no public data members)
};
```

A frame whose bytes do not match its own header (or are too short).

### fp_grid

```cpp
std::optional<std::pair<unsigned, unsigned>> fp_grid(unsigned fp_mode);
```

fp_mode -> (rows, cols) of the full focal plane: 8x8, 8x8, 16x16, 32x32,
32x32, 32x48; nullopt for an unknown fp_mode.

### frame_rows

```cpp
std::optional<std::pair<unsigned, unsigned>> frame_rows(unsigned fp_mode);
```

(rows, cols) one results frame carries: half the rows for 32x32/48x32.

### fp_name

```cpp
std::string fp_name(unsigned fp_mode);
```

"8x8A", "8x8B", "16x16", "32x32", "32x32s", "48x32"; "" if unknown.

### FrameInfo

```cpp
struct FrameInfo : depz_tmf8829_frame_info {
    // (no public data members)
};
```

Pre-header, header and footer of one frame (any kind) — the C SDK's
depz_tmf8829_frame_info: fifo_status, systick (sensor SYSTICK, 125 kHz), id,
layout, payload, f_number, temperature[3], bdv, ref_pos[2], t0_integration
(SYSTICK at the first sub-integration), t1_integration (... and at the last
one), frame_status, reserved, eof, size (bytes of the whole frame); derived:
kind (FID_RESULTS, FID_HISTOGRAMS or FID_REF_SPAD), fp_mode, second_half
(LAYOUT_SUBFRAME), distance_in_mm (FOOTER_DIST_IN_MM).

#### FrameInfo.problems

```cpp
std::vector<std::string> problems() const;
```

What is wrong with the frame, in the reference wording ("EOF 0x1234",
"status 0x00 not valid", "aborted", "HV_CP_OVERLOAD", ...,
"txfifo_underrun", "rxfifo_overrun"); empty when fine.

### frame_size

```cpp
std::size_t frame_size(byte_span head);
```

Full frame size (pre-header included) from its first 21 bytes;
std::invalid_argument when `head` is shorter.

### parse_frame

```cpp
FrameInfo parse_frame(byte_span raw);
```

Header and footer of a frame; FrameError when shorter than 33 bytes.

### PixelResults

```cpp
struct PixelResults {
    unsigned peaks = 0;
    unsigned rows = 0, cols = 0;
    std::optional<std::vector<std::uint16_t>> distance;
    std::optional<std::vector<std::uint8_t>> snr;
    std::optional<std::vector<std::uint16_t>> signal;
    std::optional<std::vector<std::uint16_t>> noise;
    std::optional<std::vector<std::uint16_t>> xtalk;
};
```

Decoded results of one frame or of a merged measurement, raw sensor
integers (distance in 0.25 mm, or mm with the footer flag; not yet
clock-corrected). Per-peak arrays are [peaks][rows][cols] flattened
(index p * rows * cols + r * cols + c); noise / xtalk are [rows][cols].
Absent fields are nullopt: distance / snr without peaks, signal without the
layout bit (or peaks).

#### PixelResults.shape

```cpp
std::pair<unsigned, unsigned> shape() const;
```

(rows, cols) of the arrays present; (0, 0) when none is (the Python
reference's `shape`).

### parse_results

```cpp
PixelResults parse_results(byte_span raw, const std::optional<FrameInfo>& info = std::nullopt);
```

Pixel results of one results frame, row-major. `info` = parse_frame(raw)
when already parsed. FrameError: not a results frame, unknown fp_mode, or
data size != pixels x pixel size (a corrupt frame).

### merge_halves

```cpp
PixelResults merge_halves(const PixelResults& first, const PixelResults& second);
```

32x32/48x32: the first half-frame holds the even rows, the second the odd
ones; full[2i] = first[i], full[2i+1] = second[i]. A field is present when
both halves have it. std::invalid_argument when the halves differ in peaks
or shape.

### NOMINAL_Q16

```cpp
inline constexpr std::uint32_t NOMINAL_Q16 = DEPZ_TMF8829_NOMINAL_Q16;
```

SYSTICK 125 kHz = 8 MCU µs per tick, Q16

### CLOCK_WINDOW_MIN_US

```cpp
inline constexpr std::int64_t CLOCK_WINDOW_MIN_US = DEPZ_TMF8829_WIN_MIN_US;
```

first ratio estimate

### CLOCK_WINDOW_SLIDE_US

```cpp
inline constexpr std::int64_t CLOCK_WINDOW_SLIDE_US = DEPZ_TMF8829_WIN_SLIDE_US;
```

then a 1..2 s window

### EDGE_LATE_US

```cpp
inline constexpr std::int64_t EDGE_LATE_US = DEPZ_TMF8829_EDGE_LATE_US;
```

### FT_NOMINAL

```cpp
inline constexpr std::uint8_t FT_NOMINAL = 0x01;
```

Frame-time flags.

### FT_CLOCK_RESET

```cpp
inline constexpr std::uint8_t FT_CLOCK_RESET = 0x02;
```

clock model restarted at this frame

### FT_EDGE_LATE

```cpp
inline constexpr std::uint8_t FT_EDGE_LATE = 0x04;
```

INT edge > 2 ms later after t1 than usual

### FT_STALLED

```cpp
inline constexpr std::uint8_t FT_STALLED = 0x08;
```

sub-integrations not back to back

### FT_T1_UNSURE

```cpp
inline constexpr std::uint8_t FT_T1_UNSURE = 0x10;
```

histograms + 32x32/48x32: centre may be late

### flag_names

```cpp
std::vector<std::string> flag_names(std::uint8_t flags);
```

"nominal", "clock_reset", "edge_late", "stalled", "t1_unsure" for the set bits.

### subints

```cpp
unsigned subints(unsigned fp_mode);
```

Sub-integrations per results frame: fp_mode 0..2 -> 2, 3..4 -> 4, 5 -> 6,
any other -> 2.

### SensorClock

```cpp
class SensorClock {
    // (no public data members)
};
```

Sensor SYSTICK (125 kHz) -> MCU µs, fed one clock pair per non-ref frame
(the MCU time of the header read and the pre-header SYSTICK sampled by
it). The ratio is taken over a sliding 1..2 s window, first after 200 ms;
it is also the distance correction (ams tmf8829ClockCorrection). Integer
math as the contract: u32 tick differences, floor division and floor
shifts also for negative operands. The C SDK's depz_tmf8829_clock;
MeasurementBuilder::clock is a view of its builder's. A copy is its own
snapshot of the state; assigning to a view sets the builder's.

#### SensorClock.SensorClock

```cpp
SensorClock();
```

#### SensorClock.SensorClock

```cpp
SensorClock(const SensorClock& o);
```

#### SensorClock.reset

```cpp
void reset();
```

#### SensorClock.add

```cpp
std::uint8_t add(std::int64_t us, std::uint32_t tick);
```

Add a pair -> FT_CLOCK_RESET when it does not fit the model (which then
restarts from it), else 0. std::out_of_range for a negative `us` (a u64
MCU time, contract 07 §3).

#### SensorClock.to_us

```cpp
std::int64_t to_us(std::int64_t pair_us, std::uint32_t pair_tick, std::uint32_t tick) const;
```

SYSTICK `tick` -> MCU µs through the pair (pair_us, pair_tick).

#### SensorClock.ratio_q16

```cpp
std::uint32_t ratio_q16() const;
```

MCU µs per tick, Q16

#### SensorClock.nominal

```cpp
bool nominal() const;
```

ratio not measured yet

#### SensorClock.ratio

```cpp
double ratio() const;
```

MCU/sensor clock ratio (~1.015): distances are scaled by it.

### FrameTime

```cpp
using FrameTime = depz_tmf8829_frame_time;
```

Capture time of one results frame, MCU µs (the C SDK's
depz_tmf8829_frame_time): timestamp_us (centre of the capture window), flags
(FT_*), t1_len_us (sub-integration length used), t0_us (start of the first
sub-integration), t1_us (start of the last one), edge_us (INT edge credited
to the frame, 0 = none), pair_us (MCU time of the header read, the clock
pair), ratio_q16 (clock ratio after this frame).

### CaptureTimer

```cpp
class CaptureTimer {
    // (no public data members)
};
```

When a results frame was captured. A results frame is N equal
sub-integrations back to back; the footer has the SYSTICK of the start of
the first (t0) and of the last (t1). The window is [t0, t1 + T1], T1 the
stream's shortest (t1 - t0)/(N - 1); its centre is the frame time. Reset at
every stream start, with its clock. The C SDK's depz_tmf8829_timer;
MeasurementBuilder::timer is a view of its builder's. A copy is its own
snapshot of the state; assigning to a view sets the builder's.

#### CaptureTimer.CaptureTimer

```cpp
CaptureTimer();
```

#### CaptureTimer.CaptureTimer

```cpp
CaptureTimer(const CaptureTimer& o);
```

#### CaptureTimer.reset

```cpp
void reset();
```

#### CaptureTimer.histograms

```cpp
void histograms();
```

A histogram frame was seen in the stream.

#### CaptureTimer.results

```cpp
FrameTime results(const SensorClock& clock, unsigned fp_mode, std::uint32_t systick, std::uint32_t t0_tick, std::uint32_t t1_tick, std::int64_t pair_us, std::int64_t edge_us, std::uint8_t flags);
```

`flags` = what clock.add() returned for this frame. std::out_of_range for
fp_mode > 255 or a negative pair_us / edge_us.

#### CaptureTimer.results_frame

```cpp
FrameTime results_frame(const SensorClock& clock, const FrameInfo& f, std::int64_t pair_us, std::int64_t edge_us, std::uint8_t flags);
```

results() with the frame's own fp_mode, systick, t0 and t1.

### HistogramFrame

```cpp
struct HistogramFrame {
    FrameInfo info;
    bytes raw;
};
```

A raw histogram frame (25 377 B); decoding the bins is left to the caller
(ams histogram layout).

#### HistogramFrame.data

```cpp
byte_span data() const;
```

The bytes between header and footer.

### Measurement

```cpp
struct Measurement {
    std::int64_t timestamp_us = 0;  // capture time, MCU µs (floor mean of the half-frame captures)
    std::uint8_t flags = 0;  // FT_* of all its results frames, OR-ed
    std::uint8_t fp_mode = 0;
    std::uint32_t f_number = 0;
    std::uint32_t ratio_q16 = 0;  // clock ratio used for distance_mm
    PixelResults results;
    std::vector<double> distance_mm;
    std::vector<FrameInfo> frames;  // 1 or 2
    std::vector<FrameTime> times;  // one per frame
    std::vector<HistogramFrame> histograms;
    std::vector<bytes> ref_frames;  // 65 B each, zero pre-header
    std::size_t n_histograms = 0;
    std::size_t n_ref_frames = 0;
    std::vector<std::string> problems;
    std::size_t n_problems = 0;
};
```

One measurement: its results frame (8x8, 16x16) or both half-frames
(32x32, 48x32) merged, with the histogram / ref-SPAD frames before it.
`results` keeps the raw sensor integers; `distance_mm` is clock-corrected
mm, [peaks][rows][cols] like results.distance (empty without peaks).
`problems` lists what went wrong since the previous measurement.

#### Measurement.shape

```cpp
std::pair<unsigned, unsigned> shape() const;
```

(rows, cols) of the full focal plane.

#### Measurement.peaks

```cpp
unsigned peaks() const;
```

#### Measurement.distance_in_mm

```cpp
bool distance_in_mm() const;
```

Raw distance unit is mm (8x8-xr), else 0.25 mm.

#### Measurement.temperature_c

```cpp
int temperature_c() const;
```

Sensor die temperature (last frame, header byte 0), °C.

### distance_mm

```cpp
std::vector<double> distance_mm(const PixelResults& results, double ratio, bool in_mm);
```

Raw distances -> mm, clock-corrected (x ratio; / 4 for 0.25 mm units);
empty without peaks. What the builder puts in Measurement::distance_mm.

### MeasurementBuilder

```cpp
class MeasurementBuilder {
    SensorClock clock;
    CaptureTimer timer;
};
```

Frames in stream order -> measurements (the C SDK's depz_tmf8829_builder).
Histogram frames between two results frames belong to the second; a
ref-SPAD frame comes right before its results frame (each half-frame has its
own). 32x32/48x32: a second half without a first is dropped with the frames
collected for it; two first halves in a row keep the newer; halves of
different fp_mode / layout (bit 0x40 aside) are dropped with their frames.
Every case is logged in the next measurement's problems. Call reset() at the
start of every stream: the clock model and T1 are per stream. Holds the C
builder on the heap (~120 KB, plus the frames of the measurement under way,
which grow as needed — no ceiling, as in Python); not copyable.

#### MeasurementBuilder.MeasurementBuilder

```cpp
MeasurementBuilder();
```

#### MeasurementBuilder.reset

```cpp
void reset();
```

#### MeasurementBuilder.add

```cpp
std::optional<Measurement> add(byte_span raw, std::int64_t timestamp_us, std::int64_t edge_us = 0);
```

One frame with the MCU time of its header read and its INT edge (0 =
none) -> the measurement it completes, or nullopt. std::out_of_range for
a negative timestamp_us / edge_us (u64 MCU times, contract 07 §3).

#### MeasurementBuilder.parse_errors

```cpp
std::uint64_t parse_errors() const noexcept;
```

Frames that did not parse (counted, logged in the next measurement's problems).

### REG_APP_ID

```cpp
inline constexpr std::uint8_t REG_APP_ID = 0x00;
```

bootloader 0x80, application 0x01

### REG_CMD_STAT

```cpp
inline constexpr std::uint8_t REG_CMD_STAT = 0x08;
```

### REG_SERIAL

```cpp
inline constexpr std::uint8_t REG_SERIAL = 0x1C;
```

u32

### REG_CID_RID

```cpp
inline constexpr std::uint8_t REG_CID_RID = 0x20;
```

### REG_CFG

```cpp
inline constexpr std::uint8_t REG_CFG = 0x22;
```

config page 0x22..0xDF

### REG_INT_STATUS

```cpp
inline constexpr std::uint8_t REG_INT_STATUS = 0xE1;
```

### REG_INT_ENAB

```cpp
inline constexpr std::uint8_t REG_INT_ENAB = 0xE2;
```

### REG_ID

```cpp
inline constexpr std::uint8_t REG_ID = 0xE3;
```

reads DEVICE_ID

### REG_REVID

```cpp
inline constexpr std::uint8_t REG_REVID = 0xE4;
```

### REG_RESET

```cpp
inline constexpr std::uint8_t REG_RESET = 0xF7;
```

### REG_ENABLE

```cpp
inline constexpr std::uint8_t REG_ENABLE = 0xF8;
```

### REG_FIFOSTATUS

```cpp
inline constexpr std::uint8_t REG_FIFOSTATUS = 0xFA;
```

### REG_FIFO

```cpp
inline constexpr std::uint8_t REG_FIFO = 0xFF;
```

the address stays here

### DEVICE_ID

```cpp
inline constexpr std::uint8_t DEVICE_ID = 0x9E;
```

### CFG_SIZE

```cpp
inline constexpr std::size_t CFG_SIZE = 190;
```

0xDF - 0x22 + 1

### CMD_MEASURE

```cpp
inline constexpr std::uint8_t CMD_MEASURE = 0x10;
```

Application commands (written to CMD_STAT) and statuses.

### CMD_WRITE_PAGE

```cpp
inline constexpr std::uint8_t CMD_WRITE_PAGE = 0x15;
```

### CMD_LOAD_CONFIG_PAGE

```cpp
inline constexpr std::uint8_t CMD_LOAD_CONFIG_PAGE = 0x16;
```

### CMD_STOP

```cpp
inline constexpr std::uint8_t CMD_STOP = 0xFF;
```

### STAT_OK

```cpp
inline constexpr std::uint8_t STAT_OK = 0x00;
```

### STAT_ACCEPTED

```cpp
inline constexpr std::uint8_t STAT_ACCEPTED = 0x01;
```

### status_name

```cpp
std::string status_name(std::uint8_t status);
```

"OK", "ACCEPTED", "ERR_CONFIG", ..., "ERR_OSC_TUNE"; "" for an unknown status.

### Preset

```cpp
using Preset = depz_tmf8829_preset;
```

A preset (the C SDK's depz_tmf8829_preset): name ("8x8", "8x8-lr", ...,
"8x8-xr"), its load command cmd (0x40..0x49, then LOAD_CONFIG_PAGE) and its
own kilo_iterations (a preset rescales a stale value, it does not reset it).

### PRESETS

```cpp
inline constexpr span<const Preset> PRESETS(DEPZ_TMF8829_PRESETS, DEPZ_TMF8829_PRESET_COUNT);
```

8x8 0x40, 8x8-lr 0x41 (long range), 8x8-ha 0x42 (high accuracy), 16x16
0x43, 16x16-ha 0x44, 32x32 0x45, 32x32-ha 0x46, 48x32 0x47, 48x32-ha 0x48,
8x8-xr 0x49 (extended range, distances in mm).

### find_preset

```cpp
std::optional<Preset> find_preset(const std::string& name);
```

The preset called `name`, or nullopt.

### DEFAULT_PERIOD_MS

```cpp
inline constexpr int DEFAULT_PERIOD_MS = 33;
```

the sensor's own value after init()

### CfgField

```cpp
using CfgField = depz_tmf8829_cfg_field;
```

A config-page field (the C SDK's depz_tmf8829_cfg_field): name, reg, bit
shift, width (16 = little-endian pair).

### CFG_FIELDS

```cpp
inline constexpr span<const CfgField> CFG_FIELDS(DEPZ_TMF8829_CFG_FIELDS, DEPZ_TMF8829_CFG_FIELD_COUNT);
```

period_ms, kilo_iterations, fp_mode, nr_peaks, signal_strength,
noise_strength, xtalk, dump_histograms, ref_spad_frame, power_modes,
ha_kilo_iterations, dual_mode, fov_correction, distance_in_mm.

### find_cfg_field

```cpp
std::optional<CfgField> find_cfg_field(const std::string& name);
```

The field called `name`, or nullopt.

### cfg_get

```cpp
std::uint32_t cfg_get(byte_span page, const std::string& name);
```

Read a field of a config page (CFG_SIZE bytes, or a partial read from its
start that holds the field). std::out_of_range for an unknown name,
std::invalid_argument for a page too short to hold the field.

### cfg_set

```cpp
void cfg_set(bytes& page, const std::string& name, std::int64_t value);
```

Set a field in place. std::out_of_range for an unknown name,
std::invalid_argument for a value outside 0 .. 2^width - 1 or a page too
short to hold the field (page untouched either way).

### config_fields

```cpp
std::vector<std::pair<std::string, std::uint32_t>> config_fields(byte_span page);
```

Every named field of a config page, in CFG_FIELDS order (std::invalid_argument
when the page is too short for one of them).

### FIRMWARE_LOAD_ADDR

```cpp
inline constexpr std::uint32_t FIRMWARE_LOAD_ADDR = DEPZ_TMF8829_FIRMWARE_LOAD_ADDR;
```

Where the image goes in the sensor (BL W_FIFO_BOTH address).

### firmware_image

```cpp
byte_span firmware_image();
```

ams tmf8829_application.hex as bytes (application 2.200.0, MIT — the C SDK
embeds it and ships its licence, licenses/tmf8829/LICENSES-MIT.TXT):
14 444 B, a multiple of 4, sha256 973c89b7...338a20f8.

## TMF8829 live class (depz/device.hpp)

### Tmf8829Options

```cpp
struct Tmf8829Options {
    int period_ms = tmf8829::DEFAULT_PERIOD_MS;
    std::optional<int> kilo_iterations;  // nullopt = the preset's own
    int nr_peaks = 1;  // 1..4
    bool signal_strength = false, noise_strength = false, xtalk = false;
    bool histograms = false;  // dump_histograms: + HISTOGRAMS frames
    bool ref_frame = false;  // ref_spad_frame: + the ref-SPAD frame per results frame
    std::vector<std::pair<std::string, std::int64_t>> fields;
};
```

What configure() writes on top of the preset. Every field a preset does not
reset is written each time (contract 14 §4), so the result never depends on
an earlier config.

### Tmf8829Config

```cpp
struct Tmf8829Config {
    std::string preset;
    bytes page;  // 190 B, registers 0x22..0xDF
    bool histograms = false, ref_frame = false;
    std::vector<std::pair<std::string, std::uint32_t>> fields;  // in tmf8829::CFG_FIELDS order
    unsigned rows = 0, cols = 0;  // grid of a measurement
};
```

The config written by configure(), as read back from the sensor.

#### Tmf8829Config.field

```cpp
std::uint32_t field(const std::string& name) const;
```

A field of the page by name; std::out_of_range for an unknown one.

### Tmf8829SensorId

```cpp
struct Tmf8829SensorId {
    std::string app_version;  // "2.200.0"
    std::uint32_t serial;
};
```

What init() read from the sensor.

### Tmf8829StreamStats

```cpp
struct Tmf8829StreamStats {
    std::uint64_t frames_completed;  // frames reassembled
    std::uint64_t frames_dropped;  // frame_seq gaps: frames the bridge dropped
    std::uint64_t frames_discarded;  // lost to reassembly (incomplete, out of order)
    std::uint64_t frame_parse_errors;  // frames that did not parse / decode
    std::uint64_t chunk_errors;  // RPT_TMF_FRAME / EVENT reports too short
    std::uint64_t measurements;
    std::uint64_t events_swallowed;  // the expected BAD_HEADER of stop()
};
```

Counters of the current stream (reset at start()).

### Tmf8829Measurement

```cpp
struct Tmf8829Measurement : tmf8829::Measurement {
    std::optional<HostTime> host_time = std::nullopt;  // when, on the host clock; nullopt: not known (contract 07 §3)
};
```

One streamed measurement. The histogram (25 377 B) and ref-SPAD (65 B)
frames before it ride it: `histograms` (decoded header + whole raw frame)
and `ref_frames`, in stream order, every frame since the previous
measurement as in Python; n_histograms / n_ref_frames are their sizes.
The vectors are the measurement's own copies (no C memory to free).
`problems` keeps the first 16 of n_problems.

### Tmf8829Progress

```cpp
using Tmf8829Progress = std::function<void(std::size_t done, std::size_t total)>;
```

init() progress over the image download: bytes done / total.

### Tmf8829

```cpp
class Tmf8829 : public Device {
    // (no public data members)
};
```

#### Tmf8829.open

```cpp
static std::unique_ptr<Tmf8829> open(Link link);
```

A TMF8829 on a link without an identity probe (tests, replay).

#### Tmf8829.init

```cpp
Tmf8829SensorId init(Tmf8829Progress progress = {});
```

Soft reset -> sensor bootloader -> firmware download -> RAM application.
Stops a running stream first; forgets the config. An exception from
`progress` is not called again and leaves init() once the download has
run to its end (contract 07 §3).

#### Tmf8829.sensor_id

```cpp
Tmf8829SensorId sensor_id();
```

What the last init() read; ArgumentError before one.

#### Tmf8829.configure

```cpp
Tmf8829Config configure(const std::string& preset = "8x8", const Tmf8829Options& options = {});
```

Load `preset` (a tmf8829::PRESETS name) and write the config page with
`options`; every written field must read back. Not while streaming.

#### Tmf8829.config

```cpp
std::optional<Tmf8829Config> config();
```

The last configure() result; nullopt when none since init().

#### Tmf8829.config_page

```cpp
bytes config_page();
```

LOAD_CONFIG_PAGE -> the 190-byte page 0x22..0xDF now in the sensor.

#### Tmf8829.read_registers

```cpp
bytes read_registers(std::uint8_t addr, std::size_t len);
```

Raw registers in <= 1024 / 1023-byte requests. A read that reaches the
FIFO port 0xFF stays there; a write to 0xFF stays at 0xFF. A read of 0
bytes sends nothing and returns empty; a write of 0 bytes sends nothing.

#### Tmf8829.write_registers

```cpp
void write_registers(std::uint8_t addr, byte_span data);
```

#### Tmf8829.bridge_info

```cpp
tmf8829::Tmf8829Info bridge_info();
```

Bridge counters (never touches the sensor, safe mid-stream).

#### Tmf8829.start

```cpp
void start();
```

MEASURE with the bridge stream armed (RESULTS, + HISTOGRAMS / the ref
frame as configured). Configures the default "8x8" first when
configure() was not called since init(). No-op while streaming.

#### Tmf8829.stop

```cpp
void stop();
```

Sensor STOP, then the bridge stream; the bad-header event a STOP raises
mid histogram dump is swallowed.

#### Tmf8829.streaming

```cpp
bool streaming() const;
```

#### Tmf8829.measurements

```cpp
Stream<Tmf8829Measurement>& measurements();
```

The streamed measurements (~150 KB each in the C queue, plus a copy of
their histogram / ref-SPAD frames: subscriptions default to 16 items,
keep maxsize small). Subscribe before start() to see the first one. A
RPT_TMF_EVENT other than the expected stop() artefact is a
DeviceEvent::Type::Tmf8829Interrupt on events().

#### Tmf8829.on_frame

```cpp
Unsubscribe on_frame(std::function<void(const tmf8829::RawFrame&)> cb);
```

Every reassembled frame, before the measurement it may complete —
results, histogram and ref-SPAD alike, as raw bytes (the histogram /
ref-SPAD frames also ride their Tmf8829Measurement). A callback hook,
not a stream: the bytes live during the call.

#### Tmf8829.stream_stats

```cpp
Tmf8829StreamStats stream_stats() const;
```

### open_tmf8829

```cpp
std::unique_ptr<Tmf8829> open_tmf8829(const OpenOptions& opt = {});
```

open_device, and WrongTypeError unless it is a TMF8829.
