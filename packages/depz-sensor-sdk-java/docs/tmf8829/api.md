# TMF8829 (dToF) — API reference

The public API for the TMF8829 (dToF) sensor. Transport, USB identity, the common
protocol codecs and other cross-sensor symbols shared by every sensor
live in the [top-level API reference](../api.md).

Codec and decode layer only: the bridge wire codecs (`Tmf8829`, in
`ai.depz.sensor.protocol`) and the frame / config / clock / measurement
classes of `ai.depz.sensor.sensors.tmf8829`. There is no live device
class — init, configure and start/stop run in the Python or TypeScript
SDK.

Generated from the Javadoc of the Java sources.

## Contents

- **TMF8829 (dToF)**: [`Tmf8829AppliedConfig`](#tmf8829appliedconfig), [`Tmf8829Device`](#tmf8829device), [`Tmf8829Device.InitResult`](#tmf8829deviceinitresult), [`Tmf8829Exception`](#tmf8829exception), [`Tmf8829InterruptEvent`](#tmf8829interruptevent), [`Tmf8829`](#tmf8829), [`Tmf8829.Tmf8829Cmd`](#tmf8829tmf8829cmd), [`Tmf8829.Tmf8829Rpt`](#tmf8829tmf8829rpt), [`Tmf8829.EventCode`](#tmf8829eventcode), [`Tmf8829.RegData`](#tmf8829regdata), [`Tmf8829.Tmf8829Info`](#tmf8829tmf8829info), [`Tmf8829.FrameChunk`](#tmf8829framechunk), [`Tmf8829.Tmf8829Event`](#tmf8829tmf8829event), [`Tmf8829.RawFrame`](#tmf8829rawframe), [`Tmf8829.FrameReassembler`](#tmf8829framereassembler), [`CaptureTimer`](#capturetimer), [`CaptureTimer.FrameTime`](#capturetimerframetime), [`Frames`](#frames), [`Frames.FrameError`](#framesframeerror), [`Frames.FrameInfo`](#framesframeinfo), [`Frames.PixelResults`](#framespixelresults), [`Frames.HistogramFrame`](#frameshistogramframe), [`MeasurementBuilder`](#measurementbuilder), [`MeasurementBuilder.Measurement`](#measurementbuildermeasurement), [`SensorClock`](#sensorclock), [`Tmf8829Config`](#tmf8829config), [`Tmf8829Config.CfgField`](#tmf8829configcfgfield), [`Tmf8829Firmware`](#tmf8829firmware)

## TMF8829 (dToF)

### Tmf8829AppliedConfig

```java
public record Tmf8829AppliedConfig(String preset, byte[] page, boolean histograms, boolean refFrame, Map<String, Integer> fields)
```

The config `Tmf8829Device#configure` wrote, as read back from the sensor: the preset name, the
190-byte page 0x22..0xDF, whether histogram frames are dumped and a ref-SPAD frame comes with each
measurement, and every named field of the page.

#### Tmf8829AppliedConfig.grid

```java
public int[] grid()
```

{rows, cols} of a measurement.

### Tmf8829Device

```java
public final class Tmf8829Device extends DepzDevice
```

TMF8829 multizone dToF (8×8 … 48×32 zones, up to 4 peaks per zone, histograms) over the SPI register
bridge (contract 14). The board is a thin bridge: this class runs the sensor. `init` downloads
the 14.4 KB sensor firmware (~0.15 s), `configure` writes the config page, `start`
streams measurements to `measurements()`, `stop` ends it. The
sensor's EN pin is wired high: there is no sleep, and recovery from any state is `init` (it
starts with a soft reset).

#### Tmf8829Device.appVersion

```java
public @Nullable String appVersion()
```

The RAM application version `init` started ("2.200.0"), or null.

#### Tmf8829Device.sensorSerial

```java
public @Nullable Long sensorSerial()
```

The sensor's serial number, read by `init`, or null.

#### Tmf8829Device.config

```java
public @Nullable Tmf8829AppliedConfig config()
```

The last `configure` result (null after `init`).

#### Tmf8829Device.streaming

```java
public boolean streaming()
```

#### Tmf8829Device.readRegisters

```java
public byte[] readRegisters(int addr, int length)
```

Read `length` bytes from `addr` in ≤1024-byte requests; reads that reach the FIFO port
0xFF stay there (the sensor does not auto-increment it).

#### Tmf8829Device.readRegister

```java
public int readRegister(int addr)
```

#### Tmf8829Device.writeRegisters

```java
public void writeRegisters(int addr, byte[] data, @Nullable BiConsumer<Integer, Integer> progress)
```

Write `data` from `addr` in ≤1023-byte requests (writes to 0xFF stay at 0xFF);
`progress` (may be null) gets (done, total) after each.

#### Tmf8829Device.writeRegisters

```java
public void writeRegisters(int addr, byte[] data)
```

#### Tmf8829Device.writeRegister

```java
public void writeRegister(int addr, int value)
```

Write one register; a `value` outside 0..255 is an `IllegalArgumentException`.

#### Tmf8829Device.sensorState

```java
public Map<String, Integer> sensorState()
```

Raw host-interface registers, for diagnostics.

#### Tmf8829Device.getBridgeInfo

```java
public Tmf8829.Tmf8829Info getBridgeInfo()
```

Bridge counters (never touches the sensor, safe mid-stream).

#### Tmf8829Device.init

```java
public InitResult init(@Nullable BiConsumer<Integer, Integer> progress)
```

Bring the sensor from any state to its running RAM application: soft reset, bootloader, firmware
download, start. Stops a running stream first. `progress` (done, total; may be null) tracks
the image download.

#### Tmf8829Device.init

```java
public InitResult init()
```

#### Tmf8829Device.configPage

```java
public byte[] configPage()
```

LOAD_CONFIG_PAGE → the 190-byte page 0x22..0xDF now in the sensor.

#### Tmf8829Device.configure

```java
public Tmf8829AppliedConfig configure(String preset, int periodMs, @Nullable Integer kiloIterations, int nrPeaks, boolean signalStrength, boolean noiseStrength, boolean xtalk, boolean histograms, boolean refFrame, @Nullable Map<String, Integer> fields)
```

Load `preset` and write the config page. Every field a preset does not reset is written
(contract 14 §4), so the result never depends on an earlier config; `fields` (may be null)
sets any other page field by name. `kiloIterations` null: the preset's. Not while streaming.

is too big for the grid) or a written field does not read back

#### Tmf8829Device.configure

```java
public Tmf8829AppliedConfig configure(String preset, int periodMs)
```

#### Tmf8829Device.configure

```java
public Tmf8829AppliedConfig configure(String preset)
```

#### Tmf8829Device.configure

```java
public Tmf8829AppliedConfig configure()
```

The 8x8 preset at the default period.

#### Tmf8829Device.start

```java
public void start()
```

MEASURE with the bridge stream armed. Configures the default 8x8 preset first when
`configure` was not called since `init`.

#### Tmf8829Device.stop

```java
public void stop()
```

Sensor STOP, then the bridge stream (the frames already queued drain). The bad-header event a STOP
raises mid histogram dump is expected and swallowed.

#### Tmf8829Device.measurements

```java
public SensorStream<MeasurementBuilder.Measurement> measurements()
```

The measurement stream (contract 07 §3): `measurements().on(cb)` subscribes (reader
thread; don't block), `measurements().subscribe(capacity)` queues (bounded, drop-oldest,
subscribed when it returns), `measurements().next(timeout)` waits for one; `parseErrors()` counts the FRAME chunks and EVENTs shorter than their header (contract 07 §2),
reset by `start()` — `frameParseErrors()` adds the builder's.

#### Tmf8829Device.framesDropped

```java
public int framesDropped()
```

Frames the bridge dropped (frame_seq gaps) in this stream.

#### Tmf8829Device.framesDiscarded

```java
public int framesDiscarded()
```

Frames lost to reassembly (incomplete, out-of-order chunks) in this stream.

#### Tmf8829Device.frameParseErrors

```java
public int frameParseErrors()
```

Reports of this class dropped because they failed to decode: a FRAME chunk or EVENT shorter
than its header (contract 07 §2), or a frame the builder could not parse. Reset by `start()`.

#### Tmf8829Device.clockRatioQ16

```java
public long clockRatioQ16()
```

Current sensor-vs-board clock ratio in Q16 (contract 14 §5; nominal 8 << 16 = 8 µs per SYSTICK),
for diagnostics.

### Tmf8829Device.InitResult

```java
public record InitResult(String appVersion, long sensorSerial)
```

What `init` reports: the RAM application version and the sensor's serial number.

### Tmf8829Exception

```java
public final class Tmf8829Exception extends DepzException
```

The TMF8829 refused or did not answer (bootloader / application status).

### Tmf8829InterruptEvent

```java
public record Tmf8829InterruptEvent(Tmf8829.Tmf8829Event event) implements DeviceEvent
```

RPT_TMF_EVENT that is not an expected stop artefact: a MOTION / PROXIMITY interrupt (code 0) or a
refused frame header (code 1 — the sensor is lost, run `Tmf8829Device#init` again).

### Tmf8829

```java
public final class Tmf8829
```

TMF8829 SPI register-bridge wire codecs, protocol v1.00
(contract 14 §2).

Same command numbering as the VL53 bridges (0x32/0x33/0x35/0x36/0x37) but
TMF8829 payloads: an 8-bit register address and self-sized frames, so the
host never tells the bridge a frame size. The MCU is a thin bridge; the host
runs the sensor (`ai.depz.sensor.sensors.tmf8829`). Mirrors
`depz_sensor_sdk/protocol/tmf8829.py` 1:1.

#### Tmf8829.READ_MAX *(field)*

```java
public static final int READ_MAX = 1024
```

TMF_READ_REG `len` 1..1024.

#### Tmf8829.WRITE_MAX *(field)*

```java
public static final int WRITE_MAX = 1023
```

TMF_WRITE_REG N 1..1023 (1024 B buffer minus the address).

#### Tmf8829.CHUNK_MAX *(field)*

```java
public static final int CHUNK_MAX = 1024
```

Frame bytes per RPT_TMF_FRAME.

#### Tmf8829.INT_RESULTS *(field)*

```java
public static final int INT_RESULTS = 0x01
```

#### Tmf8829.INT_MOTION *(field)*

```java
public static final int INT_MOTION = 0x02
```

#### Tmf8829.INT_PROXIMITY *(field)*

```java
public static final int INT_PROXIMITY = 0x04
```

#### Tmf8829.INT_HISTOGRAMS *(field)*

```java
public static final int INT_HISTOGRAMS = 0x08
```

#### Tmf8829.INT_MASK_ALL *(field)*

```java
public static final int INT_MASK_ALL = 0x0F
```

#### Tmf8829.SF_REF_FRAME *(field)*

```java
public static final int SF_REF_FRAME = 0x01
```

TMF_START_STREAM flags: emit the ref-SPAD frame before each results frame.

#### Tmf8829.REG_DATA_HEADER_SIZE *(field)*

```java
public static final int REG_DATA_HEADER_SIZE = 9
```

#### Tmf8829.FRAME_CHUNK_HEADER_SIZE *(field)*

```java
public static final int FRAME_CHUNK_HEADER_SIZE = 21
```

#### Tmf8829.EVENT_SIZE *(field)*

```java
public static final int EVENT_SIZE = 12
```

#### Tmf8829.INFO_SIZE *(field)*

```java
public static final int INFO_SIZE = 25
```

#### Tmf8829.packReadReg

```java
public static byte[] packReadReg(int addr, int len)
```

TMF_READ_REG payload: `addr u8, len u16 LE`; `len` 1..`READ_MAX`.

#### Tmf8829.packWriteReg

```java
public static byte[] packWriteReg(int addr, byte[] data)
```

TMF_WRITE_REG payload: `addr u8, data[1..1023]`.

#### Tmf8829.packStartStream

```java
public static byte[] packStartStream(int intMask, int flags)
```

TMF_START_STREAM payload: `int_mask u8, flags u8`. `intMask` a
non-zero subset of 0x0F; `flags` only `SF_REF_FRAME`.

### Tmf8829.Tmf8829Cmd

```java
public enum Tmf8829Cmd
```

#### Tmf8829.Tmf8829Cmd — constants

`READ_REG`(0x32), `WRITE_REG`(0x33), `START_STREAM`(0x35), `STOP_STREAM`(0x36), `GET_INFO`(0x37)

#### Tmf8829.Tmf8829Cmd.value *(field)*

```java
public final int value
```

### Tmf8829.Tmf8829Rpt

```java
public enum Tmf8829Rpt
```

#### Tmf8829.Tmf8829Rpt — constants

`REG_DATA`(0x91), `INFO`(0x92), `FRAME`(0x93), `EVENT`(0x94)

#### Tmf8829.Tmf8829Rpt.value *(field)*

```java
public final int value
```

### Tmf8829.EventCode

```java
public enum EventCode
```

RPT_TMF_EVENT `code`.

#### Tmf8829.EventCode — constants

`INT`(0), `BAD_HEADER`(1)

#### Tmf8829.EventCode.value *(field)*

```java
public final int value
```

### Tmf8829.RegData

```java
public record RegData(long timestampUs, byte[] data)
```

RPT_TMF_REG_DATA: register bytes and the MCU time the SPI read completed.

#### Tmf8829.RegData.unpack

```java
public static RegData unpack(byte[] p)
```

### Tmf8829.Tmf8829Info

```java
public record Tmf8829Info(long intEdges, long frames, long framesAborted, long frameErrors, long spiTimeouts, int intLevel, boolean streaming, int intMask, int lastIntStatus, int lastFifoStatus)
```

RPT_TMF_INFO (25 B `<IIIIIBBBBB`): bridge state only, the sensor is
never touched. Carries no echoed command byte. `intEdges` runs from
MCU power-up; the frame counters restart at TMF_START_STREAM.
`intLevel` is the PA4 level now, 0 = asserted.

#### Tmf8829.Tmf8829Info.unpack

```java
public static Tmf8829Info unpack(byte[] p)
```

### Tmf8829.FrameChunk

```java
public record FrameChunk(long timestampUs, int fullSize, int offset, int frameSeq, long edgeUs, byte[] data)
```

One RPT_TMF_FRAME chunk (`<QHHBQ` + data). `timestampUs` plus
the frame's pre-header SYSTICK are a clock pair (not the capture time);
`edgeUs` is the INT falling edge credited to the frame, 0 = none.

#### Tmf8829.FrameChunk.unpack

```java
public static FrameChunk unpack(byte[] p)
```

### Tmf8829.Tmf8829Event

```java
public record Tmf8829Event(long timestampUs, int intStatus, int code, int frameId, int fifoStatus)
```

RPT_TMF_EVENT (`<QBBBB`). `intStatus` is INT_STATUS as read
(unmasked); `frameId` / `fifoStatus` are the header id byte and
the pre-header byte for BAD_HEADER, else 0.

#### Tmf8829.Tmf8829Event.unpack

```java
public static Tmf8829Event unpack(byte[] p)
```

### Tmf8829.RawFrame

```java
public record RawFrame(long timestampUs, long edgeUs, int frameSeq, byte[] data)
```

A reassembled frame: the sensor bytes from register 0xFA on.

### Tmf8829.FrameReassembler

```java
public static final class FrameReassembler
```

Rebuilds frames from RPT_TMF_FRAME chunks (contract 14 §2): reset on
offset 0; append only a chunk of the same frame_seq at the expected
offset; complete at full_size. Never stitches chunks of different
frame_seq. `seqGaps` counts frames the bridge dropped (frame_seq jumps).

#### Tmf8829.FrameReassembler.completed *(field)*

```java
public int completed
```

#### Tmf8829.FrameReassembler.discarded *(field)*

```java
public int discarded
```

#### Tmf8829.FrameReassembler.seqGaps *(field)*

```java
public int seqGaps
```

#### Tmf8829.FrameReassembler.reset

```java
public void reset()
```

Forget everything — call at every stream start (frame_seq restarts at 0).

#### Tmf8829.FrameReassembler.feed

```java
public @Nullable RawFrame feed(FrameChunk chunk)
```

One chunk → the frame it completes, or `null`.

### CaptureTimer

```java
public final class CaptureTimer
```

When a results frame was captured (contract 14 §5). A
results frame is N equal sub-integrations back to back; the footer has the
SYSTICK of the start of the first (t0) and of the last (t1). The window is
`[t0, t1 + T1]`, T1 the stream's shortest `(t1 − t0)/(N − 1)`;
its centre is the frame time. Call `reset()` at every stream start.

#### CaptureTimer.clock *(field)*

```java
public final SensorClock clock
```

#### CaptureTimer.reset

```java
public void reset()
```

#### CaptureTimer.histograms

```java
public void histograms()
```

A histogram frame was seen in the stream.

#### CaptureTimer.results

```java
public FrameTime results(int fpMode, long systick, long t0Tick, long t1Tick, long pairUs, long edgeUs, int flags)
```

#### CaptureTimer.resultsFrame

```java
public FrameTime resultsFrame(Frames.FrameInfo f, long pairUs, long edgeUs, int flags)
```

### CaptureTimer.FrameTime

```java
public record FrameTime(long timestampUs, int flags, long t1LenUs, long t0Us, long t1Us, long edgeUs, long pairUs, long ratioQ16)
```

Capture time of one results frame, MCU µs: `timestampUs` the centre
of the capture window, `flags` FT_*, `t1LenUs` the
sub-integration length used, `t0Us`/`t1Us` the starts of the
first/last sub-integration, `edgeUs` the INT edge credited (0 =
none), `pairUs` the MCU time of the header read, `ratioQ16`
the clock ratio after this frame.

### Frames

```java
public final class Frames
```

TMF8829 frame layout and pixel decoding (contract 14 §3).

A frame is the sensor bytes from register 0xFA on: 5-byte pre-header
(FIFOSTATUS, SYSTICK), 16-byte header, data (pixel results or histograms),
12-byte footer. Mirrors `depz_sensor_sdk/tmf8829/frames.py`.

#### Frames.PRE_HEADER_SIZE *(field)*

```java
public static final int PRE_HEADER_SIZE = 5
```

#### Frames.HEADER_SIZE *(field)*

```java
public static final int HEADER_SIZE = 16
```

#### Frames.FOOTER_SIZE *(field)*

```java
public static final int FOOTER_SIZE = 12
```

#### Frames.FRAME_HEAD *(field)*

```java
public static final int FRAME_HEAD
```

21 B the bridge reads @0xFA.

#### Frames.FRAME_EOF *(field)*

```java
public static final int FRAME_EOF = 0xE0F7
```

#### Frames.FID_MASK *(field)*

```java
public static final int FID_MASK = 0xF0
```

#### Frames.FID_RESULTS *(field)*

```java
public static final int FID_RESULTS = 0x10
```

#### Frames.FID_HISTOGRAMS *(field)*

```java
public static final int FID_HISTOGRAMS = 0x20
```

#### Frames.FID_REF_SPAD *(field)*

```java
public static final int FID_REF_SPAD = 0x30
```

#### Frames.LAYOUT_PEAKS *(field)*

```java
public static final int LAYOUT_PEAKS = 0x07
```

#### Frames.LAYOUT_SIGNAL *(field)*

```java
public static final int LAYOUT_SIGNAL = 0x08
```

#### Frames.LAYOUT_NOISE *(field)*

```java
public static final int LAYOUT_NOISE = 0x10
```

#### Frames.LAYOUT_XTALK *(field)*

```java
public static final int LAYOUT_XTALK = 0x20
```

#### Frames.LAYOUT_SUBFRAME *(field)*

```java
public static final int LAYOUT_SUBFRAME = 0x40
```

32x32/48x32: set on the second (odd-row) half-frame.

#### Frames.FRAME_VALID *(field)*

```java
public static final int FRAME_VALID = 0x01
```

#### Frames.FRAME_ABORTED *(field)*

```java
public static final int FRAME_ABORTED = 0xC0
```

#### Frames.FRAME_WARNINGS *(field)*

```java
public static final Map<Integer, String> FRAME_WARNINGS
```

frame_status warning bit → name, in report order (read-only).

#### Frames.FOOTER_DIST_IN_MM *(field)*

```java
public static final int FOOTER_DIST_IN_MM = 0x01
```

footer.reserved b0: distances in mm, else 0.25 mm.

#### Frames.FIFO_TX_UNDERRUN *(field)*

```java
public static final int FIFO_TX_UNDERRUN = 0x10
```

#### Frames.FIFO_RX_OVERRUN *(field)*

```java
public static final int FIFO_RX_OVERRUN = 0x20
```

#### Frames.FP_GRID *(field)*

```java
public static final Map<Integer, List<Integer>> FP_GRID
```

fp_mode → [rows, cols] of the full focal plane (read-only).

#### Frames.FP_NAMES *(field)*

```java
public static final Map<Integer, String> FP_NAMES
```

fp_mode → name of the focal-plane mode (read-only).

#### Frames.knownFpMode

```java
public static boolean knownFpMode(int fpMode)
```

True when `fpMode` is one of the six known focal-plane modes.

#### Frames.frameSize

```java
public static int frameSize(byte[] head)
```

Full frame size (pre-header included) from its first 21 bytes.

#### Frames.parseFrame

```java
public static FrameInfo parseFrame(byte[] raw)
```

#### Frames.pixelSize

```java
public static int pixelSize(int layout)
```

Size in bytes of one results pixel for this layout.

#### Frames.frameRows

```java
public static int[] frameRows(int fpMode)
```

{rows, cols} one results frame carries: half the rows for 32x32/48x32.

#### Frames.parseResults

```java
public static PixelResults parseResults(byte[] raw)
```

#### Frames.parseResults

```java
public static PixelResults parseResults(byte[] raw, FrameInfo f)
```

Pixel results of one results frame, row-major.

#### Frames.mergeHalves

```java
public static PixelResults mergeHalves(PixelResults first, PixelResults second)
```

32x32/48x32: the first half-frame holds the even rows, the second the odd ones.

### Frames.FrameError

```java
public static final class FrameError extends IllegalArgumentException
```

A frame whose bytes do not match its own header.

### Frames.FrameInfo

```java
public record FrameInfo(int fifoStatus, long systick, int id, int layout, int payload, long fNumber, int[] temperature, int bdv, int[] refPos, long t0Integration, long t1Integration, int frameStatus, int reserved, int eof, int size)
```

Pre-header, header and footer of one frame (any kind). `temperature`
is three signed bytes, `refPos` two u16; u32 fields are `long`.

#### Frames.FrameInfo.kind

```java
public int kind()
```

FID_RESULTS, FID_HISTOGRAMS or FID_REF_SPAD.

#### Frames.FrameInfo.fpMode

```java
public int fpMode()
```

#### Frames.FrameInfo.isSecondHalf

```java
public boolean isSecondHalf()
```

#### Frames.FrameInfo.distanceInMm

```java
public boolean distanceInMm()
```

#### Frames.FrameInfo.problems

```java
public List<String> problems()
```

What is wrong with the frame, human-readable; empty when fine.

### Frames.PixelResults

```java
public record PixelResults(int peaks, int rows, int cols, int @Nullable [] distance, int @Nullable [] snr, int @Nullable [] signal, int @Nullable [] noise, int @Nullable [] xtalk)
```

Decoded results of one frame or of a merged measurement, flat row-major
arrays. `distance`, `snr`, `signal` are
`[peaks][rows][cols]` (index `(p * rows + r) * cols + c`);
`noise`, `xtalk` `[rows][cols]`. Raw sensor integers:
distance in 0.25 mm (or mm with the footer flag), not yet clock-corrected.
Absent fields are `null`.

#### Frames.PixelResults.shape

```java
public int[] shape()
```

{rows, cols} of the arrays present; {0, 0} when the format carries none (as Python).

### Frames.HistogramFrame

```java
public record HistogramFrame(FrameInfo info, byte[] raw)
```

A raw histogram frame (25 377 B); decoding the bins is left to the caller
(ams histogram layout).

#### Frames.HistogramFrame.data

```java
public byte[] data()
```

### MeasurementBuilder

```java
public final class MeasurementBuilder
```

Frames in stream order → measurements (contract 14 §6).

Histogram frames between two results frames belong to the second; a
ref-SPAD frame comes right before its results frame (each half-frame has its
own). 32x32/48x32: the first half (layout 0x40 clear) holds the even rows; a
second half without a first is dropped, two first halves in a row keep the
newer one (both logged as problems). Call `reset()` at the start of
every stream: the clock model and T1 are per stream. Mirrors
`depz_sensor_sdk/tmf8829/builder.py`.

#### MeasurementBuilder.distanceMm

```java
public static double @Nullable [] distanceMm(PixelResults results, double ratio, boolean inMm)
```

Raw distances → mm, clock-corrected (×ratio; ÷4 for 0.25 mm units).

#### MeasurementBuilder.clock *(field)*

```java
public final SensorClock clock
```

#### MeasurementBuilder.timer *(field)*

```java
public final CaptureTimer timer
```

#### MeasurementBuilder.parseErrors *(field)*

```java
public int parseErrors
```

Frames that failed to parse since the last `reset()`.

#### MeasurementBuilder.reset

```java
public void reset()
```

#### MeasurementBuilder.add

```java
public @Nullable Measurement add(byte[] raw, long timestampUs, long edgeUs)
```

One frame with the MCU time of its header read and its INT edge (0 =
none) → the measurement it completes, or `null`.

### MeasurementBuilder.Measurement

```java
public record Measurement(long timestampUs, int flags, int fpMode, long fNumber, PixelResults results, double @Nullable [] distanceMm, List<FrameInfo> frames, List<FrameTime> times, List<HistogramFrame> histograms, List<byte[]> refFrames, List<String> problems, @Nullable HostTime hostTime)
```

One measurement: its results frame (8x8, 16x16) or both half-frames
(32x32, 48x32) merged, with the histogram / ref-SPAD frames before it.
`timestampUs` is the capture time, MCU µs (floor mean of the
half-frame captures); `flags` the OR of their FT_*.
`distanceMm` is `[peaks][rows][cols]` flat, clock-corrected,
in mm (`null` when the format has no peaks); `results` keeps
the raw sensor integers. `refFrames` are 65 B each (zero
pre-header). `problems` lists what went wrong since the previous
measurement. `hostTime` is when it was captured, on the clock `DepzDevice.hostNowUs()` reads (contract 07 §3 "Host time"); null: not known.

#### MeasurementBuilder.Measurement.withHostTime

```java
public Measurement withHostTime(@Nullable HostTime time)
```

This one with `hostTime` replaced.

#### MeasurementBuilder.Measurement.shape

```java
public int[] shape()
```

{rows, cols} of the full focal plane.

#### MeasurementBuilder.Measurement.peaks

```java
public int peaks()
```

#### MeasurementBuilder.Measurement.temperatureC

```java
public int temperatureC()
```

Sensor die temperature (header byte 0), °C.

### SensorClock

```java
public final class SensorClock
```

Sensor SYSTICK (125 kHz) → MCU µs (contract 14 §5), fed
one clock pair per frame (the MCU time of the header read and the
pre-header SYSTICK sampled by it). The ratio is taken over a sliding 1..2 s
window, first after 200 ms; it is also the distance correction (ams
`tmf8829ClockCorrection`).

Integer arithmetic exactly as the contract; the golden vectors shared by all DEPZ SDKs
pin it bit for bit. µs values are 64-bit `long`; SYSTICK values are u32
held in `long` (0..2^32−1). Mirrors `depz_sensor_sdk/tmf8829/clock.py`.

#### SensorClock.NOMINAL_Q16 *(field)*

```java
public static final long NOMINAL_Q16
```

SYSTICK 125 kHz = 8 MCU µs per tick, Q16.

#### SensorClock.CLOCK_WINDOW_MIN_US *(field)*

```java
public static final long CLOCK_WINDOW_MIN_US = 200_000L
```

First ratio estimate.

#### SensorClock.CLOCK_WINDOW_SLIDE_US *(field)*

```java
public static final long CLOCK_WINDOW_SLIDE_US = 1_000_000L
```

Then a 1..2 s window.

#### SensorClock.EDGE_LATE_US *(field)*

```java
public static final long EDGE_LATE_US = 2000L
```

#### SensorClock.FT_NOMINAL *(field)*

```java
public static final int FT_NOMINAL = 0x01
```

Clock ratio not measured yet (nominal 8 µs/tick used).

#### SensorClock.FT_CLOCK_RESET *(field)*

```java
public static final int FT_CLOCK_RESET = 0x02
```

Clock model restarted at this frame (SYSTICK jump).

#### SensorClock.FT_EDGE_LATE *(field)*

```java
public static final int FT_EDGE_LATE = 0x04
```

INT edge > 2 ms later after t1 than usual in this stream.

#### SensorClock.FT_STALLED *(field)*

```java
public static final int FT_STALLED = 0x08
```

Sub-integrations not back to back (histogram FIFO wait).

#### SensorClock.FT_T1_UNSURE *(field)*

```java
public static final int FT_T1_UNSURE = 0x10
```

Histograms + 32x32/48x32: T1 may be too long, centre late.

#### SensorClock.FP_SUBINTS *(field)*

```java
public static final Map<Integer, Integer> FP_SUBINTS
```

fp_mode → sub-integrations (read-only).

#### SensorClock.flagNames

```java
public static List<String> flagNames(int flags)
```

Names of the FT_* bits set in `flags`.

#### SensorClock.ratioQ16 *(field)*

```java
public long ratioQ16
```

Current ratio, Q16 (u32); `NOMINAL_Q16` until measured.

#### SensorClock.nominal *(field)*

```java
public boolean nominal
```

True while the ratio is still the nominal one.

#### SensorClock.reset

```java
public void reset()
```

#### SensorClock.ratio

```java
public double ratio()
```

MCU/sensor clock ratio (≈ 1.015): distances are scaled by it.

#### SensorClock.add

```java
public int add(long us, long tick)
```

Add a pair → `FT_CLOCK_RESET` if it does not fit the model (which
then restarts from it), else 0. `us` is a u64 in Java's
two's-complement convention; `tick` a u32 SYSTICK (outside
0..2^32-1 → IllegalArgumentException, contract 07 §3).

#### SensorClock.toUs

```java
public long toUs(long pairUs, long pairTick, long tick)
```

SYSTICK `tick` → MCU µs through the pair (`pairUs`, `pairTick`).

### Tmf8829Config

```java
public final class Tmf8829Config
```

TMF8829 presets and config-page fields (contract 14 §4).
Mirrors `depz_sensor_sdk/tmf8829/config.py`.

#### Tmf8829Config.REG_CFG *(field)*

```java
public static final int REG_CFG = 0x22
```

Config page 0x22..0xDF.

#### Tmf8829Config.CFG_SIZE *(field)*

```java
public static final int CFG_SIZE
```

190 B.

#### Tmf8829Config.DEFAULT_PERIOD_MS *(field)*

```java
public static final int DEFAULT_PERIOD_MS = 33
```

The sensor's own period after `init()`.

#### Tmf8829Config.PRESETS *(field)*

```java
public static final Map<String, Integer> PRESETS
```

Preset name → load command (each loads its config page).

#### Tmf8829Config.PRESET_KILO_ITERATIONS *(field)*

```java
public static final Map<String, Integer> PRESET_KILO_ITERATIONS
```

The preset's own kilo_iterations (a preset rescales a stale value, it does not reset it).

#### Tmf8829Config.CFG_FIELDS *(field)*

```java
public static final Map<String, CfgField> CFG_FIELDS
```

Field name → location, in contract order.

#### Tmf8829Config.cfgGet

```java
public static int cfgGet(byte[] page, String name)
```

Read a named field from a config page (190 B starting at 0x22).

#### Tmf8829Config.cfgSet

```java
public static void cfgSet(byte[] page, String name, int value)
```

Write a named field into a config page in place; out-of-range values are refused.

#### Tmf8829Config.configFields

```java
public static Map<String, Integer> configFields(byte[] page)
```

Every named field of a config page.

### Tmf8829Config.CfgField

```java
public record CfgField(int reg, int shift, int width)
```

A config-page field: register, bit shift, width in bits (16 = little-endian register pair).

### Tmf8829Firmware

```java
public final class Tmf8829Firmware
```

The embedded TMF8829 sensor firmware (contract 14 §4):
ams `tmf8829_application.hex`, application 2.200.0, MIT (see
`LICENSES-MIT.TXT` next to the image on the classpath). One contiguous
segment, 14 444 B (already a multiple of 4: 3611 words), downloaded by the
host through the sensor bootloader to `LOAD_ADDR`.

#### Tmf8829Firmware.LOAD_ADDR *(field)*

```java
public static final long LOAD_ADDR = 0x00010000L
```

Load address of the image in sensor RAM.

#### Tmf8829Firmware.RESOURCE *(field)*

```java
public static final String RESOURCE
```

Classpath resource of the image.

#### Tmf8829Firmware.LICENSE_RESOURCE *(field)*

```java
public static final String LICENSE_RESOURCE
```

Classpath resource of the image's MIT license.

#### Tmf8829Firmware.image

```java
public static synchronized byte[] image()
```

The sensor firmware image (14 444 B); a fresh copy on every call.

#### Tmf8829Firmware.license

```java
public static String license()
```

The MIT license text that ships with the image.
