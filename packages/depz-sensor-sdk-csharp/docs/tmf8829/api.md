# TMF8829 (dToF) — API reference

The public API for the TMF8829 (dToF) sensor. The shared foundation —
transport framing, common protocol codecs, firmware image parse,
dataset reader and USB identity — lives in the
[top-level API reference](../api.md).

Auto-generated from the source — edit the `///` summaries
in the source, not this file.

## Contents

- **TMF8829 (dToF)**: [`Tmf8829Exception`](#tmf8829exception), [`Tmf8829InterruptEvent`](#tmf8829interruptevent), [`Tmf8829AppliedConfig`](#tmf8829appliedconfig), [`Tmf8829Device`](#tmf8829device), [`Tmf8829Cmd`](#tmf8829cmd), [`Tmf8829Rpt`](#tmf8829rpt), [`Tmf8829EventCode`](#tmf8829eventcode), [`Tmf8829Wire`](#tmf8829wire), [`Tmf8829RegData`](#tmf8829regdata), [`Tmf8829Info`](#tmf8829info), [`Tmf8829FrameChunk`](#tmf8829framechunk), [`Tmf8829Event`](#tmf8829event), [`Tmf8829RawFrame`](#tmf8829rawframe), [`Tmf8829FrameReassembler`](#tmf8829framereassembler), [`Tmf8829FrameException`](#tmf8829frameexception), [`Tmf8829FrameInfo`](#tmf8829frameinfo), [`Tmf8829PixelResults`](#tmf8829pixelresults), [`Tmf8829HistogramFrame`](#tmf8829histogramframe), [`Tmf8829Frames`](#tmf8829frames), [`Tmf8829Measurement`](#tmf8829measurement), [`Tmf8829MeasurementBuilder`](#tmf8829measurementbuilder), [`Tmf8829TimeFlags`](#tmf8829timeflags), [`Tmf8829SensorClock`](#tmf8829sensorclock), [`Tmf8829FrameTime`](#tmf8829frametime), [`Tmf8829CaptureTimer`](#tmf8829capturetimer), [`Tmf8829Config`](#tmf8829config), [`Tmf8829Firmware`](#tmf8829firmware)

## TMF8829 (dToF)

### Tmf8829Exception

```csharp
public sealed class Tmf8829Exception : DepzException
```

The sensor refused or did not answer (bootloader / application status).

#### Tmf8829Exception.Tmf8829Exception *(constructor)*

```csharp
public Tmf8829Exception(string message) : base(message)
```

### Tmf8829InterruptEvent

```csharp
public sealed record Tmf8829InterruptEvent(Tmf8829Event Event) : DeviceEvent
```

RPT_TMF_EVENT that is not an expected stop artefact: a MOTION / PROXIMITY interrupt (code 0) or a refused frame header (code 1 — the sensor is lost, run `Init` again).

### Tmf8829AppliedConfig

```csharp
public sealed record Tmf8829AppliedConfig(string Preset, byte[] Page, bool Histograms, bool RefFrame, IReadOnlyDictionary<string, int> Fields)
```

The config `Configure` wrote, as read back from the sensor.

#### Tmf8829AppliedConfig.Grid

```csharp
public (int Rows, int Cols) Grid
```

(rows, cols) of a measurement.

### Tmf8829Device

```csharp
public sealed class Tmf8829Device : DepzDevice
```

TMF8829 multizone dToF (8×8 … 48×32 zones, up to 4 peaks per zone, histograms) over the SPI register bridge (contract 14). The board is a thin bridge: this class runs the sensor. `Init` downloads the 14.4 KB sensor firmware (~0.15 s), `Configure` writes the config page, `Start` streams measurements to `Measurements`, `Stop` ends it. The sensor's EN pin is wired high: there is no sleep, and recovery from any state is `Init` (it starts with a soft reset).

#### Tmf8829Device.Tmf8829Device *(constructor)*

```csharp
public Tmf8829Device(ILink link, TimeSpan? timeout = null) : base(link, timeout)
```

#### Tmf8829Device.Measurements *(property)*

```csharp
public SensorStream<Tmf8829Measurement> Measurements
```

The measurements (contract 07 §3): `Measurements.On(cb)` (reader thread; don't block), `Measurements.Subscribe()` (16 by default), `Measurements.Next()`; `ParseErrors` counts FRAME chunks and EVENTs shorter than their header (contract 07 §2), reset by `Start` — `FrameParseErrors` adds the builder's.

#### Tmf8829Device.AppVersion *(property)*

```csharp
public string? AppVersion
```

The RAM application version `Init` started ("2.200.0"), or null.

#### Tmf8829Device.SensorSerial *(property)*

```csharp
public uint? SensorSerial
```

The sensor's serial number, read by `Init`, or null.

#### Tmf8829Device.Config *(property)*

```csharp
public Tmf8829AppliedConfig? Config
```

The last `Configure` result (null after `Init`).

#### Tmf8829Device.Streaming *(property)*

```csharp
public bool Streaming
```

#### Tmf8829Device.ReadRegisters

```csharp
public byte[] ReadRegisters(int addr, int length)
```

Read `length` bytes from `addr` in ≤1024-byte requests; reads that reach the FIFO port 0xFF stay there (the sensor does not auto-increment it).

#### Tmf8829Device.ReadRegister

```csharp
public int ReadRegister(int addr)
```

#### Tmf8829Device.WriteRegisters

```csharp
public void WriteRegisters(int addr, byte[] data, Action<int, int>? progress = null)
```

Write `data` from `addr` in ≤1023-byte requests (writes to 0xFF stay at 0xFF); `progress` gets (done, total) after each.

#### Tmf8829Device.WriteRegister

```csharp
public void WriteRegister(int addr, int value)
```

Write one register; a `value` outside 0..255 is an `ArgumentOutOfRangeException`.

#### Tmf8829Device.SensorState

```csharp
public IReadOnlyDictionary<string, int> SensorState()
```

Raw host-interface registers, for diagnostics.

#### Tmf8829Device.GetBridgeInfo

```csharp
public Tmf8829Info GetBridgeInfo()
```

Bridge counters (never touches the sensor, safe mid-stream).

#### Tmf8829Device.Init

```csharp
public (string AppVersion, uint SensorSerial) Init(Action<int, int>? progress = null)
```

Bring the sensor from any state to its running RAM application: soft reset, bootloader, firmware download, start. Returns (application version, sensor serial). Stops a running stream first. `progress` (done, total) tracks the image download.

#### Tmf8829Device.ConfigPage

```csharp
public byte[] ConfigPage()
```

LOAD_CONFIG_PAGE → the 190-byte page 0x22..0xDF now in the sensor.

#### Tmf8829Device.Configure

```csharp
public Tmf8829AppliedConfig Configure(string preset = "8x8", int periodMs = Tmf8829Config.DefaultPeriodMs, int? kiloIterations = null, int nrPeaks = 1, bool signalStrength = false, bool noiseStrength = false, bool xtalk = false, bool histograms = false, bool refFrame = false, IReadOnlyDictionary<string, int>? fields = null)
```

Load `preset` and write the config page. Every field a preset does not reset is written (contract 14 §4), so the result never depends on an earlier config; `fields` sets any other page field by name. Not while streaming.

#### Tmf8829Device.Start

```csharp
public void Start()
```

MEASURE with the bridge stream armed. Configures the default 8x8 preset first when `Configure` was not called since `Init`.

#### Tmf8829Device.Stop

```csharp
public void Stop()
```

Sensor STOP, then the bridge stream (the frames already queued drain). The bad-header event a STOP raises mid histogram dump is expected and swallowed.

#### Tmf8829Device.FramesDropped *(property)*

```csharp
public int FramesDropped
```

Frames the bridge dropped (frame_seq gaps) in this stream.

#### Tmf8829Device.FramesDiscarded *(property)*

```csharp
public int FramesDiscarded
```

Frames lost to reassembly (incomplete, out-of-order chunks) in this stream.

#### Tmf8829Device.FrameParseErrors *(property)*

```csharp
public int FrameParseErrors
```

Reports of this class dropped because they failed to decode: a FRAME chunk or EVENT shorter than its header (`Measurements.ParseErrors`, contract 07 §2), plus the frames the builder could not parse. Reset by `Start`.

#### Tmf8829Device.ClockRatioQ16 *(property)*

```csharp
public uint ClockRatioQ16
```

Current sensor-vs-board clock ratio in Q16 (contract 14 §5; nominal 8 << 16 = 8 µs per SYSTICK), for diagnostics.

### Tmf8829Cmd

```csharp
public enum Tmf8829Cmd
{
    ReadReg = 0x32,
    WriteReg = 0x33,
    StartStream = 0x35,
    StopStream = 0x36,
    GetInfo = 0x37,
}
```

TMF8829 SPI register-bridge command opcodes, protocol v1.00 (contract 14 §2). Same numbering as the VL53 bridges but TMF8829 payloads: an 8-bit register address and self-sized frames. 0x34 is reserved; 0x30/0x31 (AUX sync) answer ERR_CMD_NOT_SUPPORTED.

### Tmf8829Rpt

```csharp
public enum Tmf8829Rpt
{
    RegData = 0x91,
    Info = 0x92,
    Frame = 0x93,
    Event = 0x94,
}
```

TMF8829 report opcodes (contract 14 §2).

### Tmf8829EventCode

```csharp
public static class Tmf8829EventCode
```

`Code` values.

#### Tmf8829EventCode.Int *(constant)*

```csharp
public const byte Int = 0
```

MOTION/PROXIMITY interrupt, no frame; its bits already cleared.

#### Tmf8829EventCode.BadHeader *(constant)*

```csharp
public const byte BadHeader = 1
```

Frame header refused, frame not read (expected once on STOP mid histogram dump).

### Tmf8829Wire

```csharp
public static class Tmf8829Wire
```

Wire limits and command payload codecs of the TMF8829 bridge (`APP_TMF8829`). The MCU is a thin SPI register bridge: the host runs the sensor (firmware download, config page, presets, frame parsing, clock correction). Mirrors `depz_sensor_sdk/protocol/tmf8829.py` 1:1. TMF_STOP_STREAM and TMF_GET_INFO carry an empty payload.

#### Tmf8829Wire.ReadMax *(constant)*

```csharp
public const int ReadMax = 1024
```

TMF_READ_REG `len` 1..1024.

#### Tmf8829Wire.WriteMax *(constant)*

```csharp
public const int WriteMax = 1023
```

TMF_WRITE_REG data 1..1023 bytes (1024 B buffer minus the address).

#### Tmf8829Wire.ChunkMax *(constant)*

```csharp
public const int ChunkMax = 1024
```

Frame bytes per RPT_TMF_FRAME.

#### Tmf8829Wire.IntResults *(constant)*

```csharp
public const byte IntResults = 0x01
```

INT_STATUS bits the bridge serves (TMF_START_STREAM `int_mask`).

#### Tmf8829Wire.IntMotion *(constant)*

```csharp
public const byte IntMotion = 0x02
```

#### Tmf8829Wire.IntProximity *(constant)*

```csharp
public const byte IntProximity = 0x04
```

#### Tmf8829Wire.IntHistograms *(constant)*

```csharp
public const byte IntHistograms = 0x08
```

#### Tmf8829Wire.IntMaskAll *(constant)*

```csharp
public const byte IntMaskAll = 0x0F
```

#### Tmf8829Wire.SfRefFrame *(constant)*

```csharp
public const byte SfRefFrame = 0x01
```

TMF_START_STREAM flags: emit the ref-SPAD frame before each results frame.

#### Tmf8829Wire.RegDataHeaderSize *(constant)*

```csharp
public const int RegDataHeaderSize = 9
```

#### Tmf8829Wire.FrameChunkHeaderSize *(constant)*

```csharp
public const int FrameChunkHeaderSize = 21
```

#### Tmf8829Wire.EventSize *(constant)*

```csharp
public const int EventSize = 12
```

#### Tmf8829Wire.InfoSize *(constant)*

```csharp
public const int InfoSize = 25
```

#### Tmf8829Wire.RegisterTimeout *(field)*

```csharp
public static readonly TimeSpan RegisterTimeout = TimeSpan.FromSeconds(1)
```

Command timeout while streaming: a 25 KB histogram frame in flight delays READ_REG / WRITE_REG replies (SDKs may use it for all commands; 200 ms otherwise).

#### Tmf8829Wire.PackReadReg

```csharp
public static byte[] PackReadReg(int addr, int len)
```

TMF_READ_REG payload: addr u8, len u16 LE (len 1..`ReadMax`; no addr+len limit — the sensor stays at 0xFF, the FIFO).

#### Tmf8829Wire.PackWriteReg

```csharp
public static byte[] PackWriteReg(int addr, ReadOnlySpan<byte> data)
```

TMF_WRITE_REG payload: addr u8, then data[1..`WriteMax`].

#### Tmf8829Wire.PackStartStream

```csharp
public static byte[] PackStartStream(int intMask, int flags = 0)
```

TMF_START_STREAM payload: int_mask u8 (non-zero subset of `IntMaskAll`), flags u8 (only `SfRefFrame`). Implies STOP first and restarts `frame_seq` at 0.

### Tmf8829RegData

```csharp
public sealed record Tmf8829RegData(ulong TimestampUs, byte[] Data)
```

RPT_TMF_REG_DATA: register bytes and the MCU time the SPI read completed.

#### Tmf8829RegData.Unpack

```csharp
public static Tmf8829RegData Unpack(ReadOnlySpan<byte> p)
```

Parse a RPT_TMF_REG_DATA payload: cmd u8 (= 0x32), timestamp u64 LE, then data.

### Tmf8829Info

```csharp
public sealed record Tmf8829Info(uint IntEdges, uint Frames, uint FramesAborted, uint FrameErrors, uint SpiTimeouts, byte IntLevel, bool Streaming, byte IntMask, byte LastIntStatus, byte LastFifoStatus)
```

RPT_TMF_INFO (25 bytes): bridge state only, the sensor is never touched. Carries no echoed command byte. `IntEdges` runs from MCU power-up; the frame counters restart at TMF_START_STREAM. `IntLevel`: PA4 level now, 0 = asserted.

#### Tmf8829Info.Unpack

```csharp
public static Tmf8829Info Unpack(ReadOnlySpan<byte> p)
```

Parse a RPT_TMF_INFO payload (`<IIIIIBBBBB`, 25 bytes LE).

### Tmf8829FrameChunk

```csharp
public sealed record Tmf8829FrameChunk(ulong TimestampUs, ushort FullSize, ushort Offset, byte FrameSeq, ulong EdgeUs, byte[] Data)
```

One RPT_TMF_FRAME chunk. `TimestampUs` + the frame's pre-header SYSTICK are a clock pair (not the capture time); `EdgeUs` is the INT falling edge credited to the frame, 0 = none.

#### Tmf8829FrameChunk.Unpack

```csharp
public static Tmf8829FrameChunk Unpack(ReadOnlySpan<byte> p)
```

Parse: timestamp u64, full_size u16, offset u16, frame_seq u8, edge_us u64, then ≤ 1024 frame bytes.

### Tmf8829Event

```csharp
public sealed record Tmf8829Event(ulong TimestampUs, byte IntStatus, byte Code, byte FrameId, byte FifoStatus)
```

RPT_TMF_EVENT (12 bytes). `IntStatus` is INT_STATUS as read (unmasked); `Code` is a `Tmf8829EventCode`; `FrameId` / `FifoStatus` are the refused header's id byte and pre-header byte (BAD_HEADER), else 0.

#### Tmf8829Event.Unpack

```csharp
public static Tmf8829Event Unpack(ReadOnlySpan<byte> p)
```

### Tmf8829RawFrame

```csharp
public sealed record Tmf8829RawFrame(ulong TimestampUs, ulong EdgeUs, byte FrameSeq, byte[] Data)
```

A reassembled frame: the sensor bytes from register 0xFA on.

### Tmf8829FrameReassembler

```csharp
public sealed class Tmf8829FrameReassembler
```

Rebuilds frames from RPT_TMF_FRAME chunks (contract 14 §2): reset on offset 0; append only a chunk of the same frame_seq (and full_size) at the expected offset; complete at full_size. Never stitches chunks of different frame_seq. `SeqGaps` counts frames the bridge dropped (frame_seq jumps, u8 wrap).

#### Tmf8829FrameReassembler.Completed *(property)*

```csharp
public int Completed
```

Frames returned complete.

#### Tmf8829FrameReassembler.Discarded *(property)*

```csharp
public int Discarded
```

Partial frames thrown away (restarted, out of order, overrun).

#### Tmf8829FrameReassembler.SeqGaps *(property)*

```csharp
public int SeqGaps
```

Frames the bridge dropped, from frame_seq jumps.

#### Tmf8829FrameReassembler.Reset

```csharp
public void Reset()
```

Forget everything — call at every stream start (frame_seq restarts at 0).

#### Tmf8829FrameReassembler.Feed

```csharp
public Tmf8829RawFrame? Feed(Tmf8829FrameChunk chunk)
```

Feed one chunk → the frame it completes, or null.

### Tmf8829FrameException

```csharp
public sealed class Tmf8829FrameException : FormatException
```

A frame whose bytes do not match its own header (contract 14 §3).

#### Tmf8829FrameException.Tmf8829FrameException *(constructor)*

```csharp
public Tmf8829FrameException(string message) : base(message)
```

### Tmf8829FrameInfo

```csharp
public sealed record Tmf8829FrameInfo(byte FifoStatus, uint Systick, byte Id, byte Layout, ushort Payload, uint FNumber, sbyte[] Temperature, byte Bdv, ushort[] RefPos, uint T0Integration, uint T1Integration, byte FrameStatus, byte Reserved, ushort Eof, int Size)
```

Pre-header, header and footer of one frame of any kind (contract 14 §3). A frame is the sensor bytes from register 0xFA on: 5-byte pre-header (FIFOSTATUS, SYSTICK), 16-byte header, data, 12-byte footer. `Systick`, `T0Integration` and `T1Integration` are sensor SYSTICK (125 kHz) values. `Temperature` holds 3 signed bytes, `RefPos` 2 u16.

#### Tmf8829FrameInfo.Kind *(property)*

```csharp
public int Kind
```

`FidResults`, `FidHistograms` or `FidRefSpad`.

#### Tmf8829FrameInfo.FpMode *(property)*

```csharp
public int FpMode
```

Focal-plane mode: 0 8×8A, 1 8×8B, 2 16×16, 3 32×32, 4 32×32s, 5 48×32.

#### Tmf8829FrameInfo.IsSecondHalf *(property)*

```csharp
public bool IsSecondHalf
```

32×32/48×32: the second (odd-row) half-frame.

#### Tmf8829FrameInfo.DistanceInMm *(property)*

```csharp
public bool DistanceInMm
```

Distances in mm (footer.reserved b0, preset 8x8-xr), else 0.25 mm.

#### Tmf8829FrameInfo.Problems

```csharp
public List<string> Problems()
```

What is wrong with the frame, human-readable; empty when fine.

### Tmf8829PixelResults

```csharp
public sealed record Tmf8829PixelResults(int Peaks, int GridRows, int GridCols, ushort[]? Distance, byte[]? Snr, ushort[]? Signal, ushort[]? Noise, ushort[]? Xtalk)
```

Decoded results of one frame or of a merged measurement. Raw sensor integers: distance in 0.25 mm (or mm with the footer flag), not yet clock-corrected. Per-peak arrays (`Distance`, `Snr`, `Signal`) are flat `[peaks][rows][cols]`, index `(p * rows + r) * cols + c`; `Noise` / `Xtalk` are flat `[rows][cols]`. Absent fields are null.

#### Tmf8829PixelResults.Rows *(property)*

```csharp
public int Rows
```

Rows of the arrays (0 when the result format carries none).

#### Tmf8829PixelResults.Cols *(property)*

```csharp
public int Cols
```

Columns of the arrays (0 when the result format carries none).

#### Tmf8829PixelResults.DistanceAt

```csharp
public ushort DistanceAt(int p, int r, int c)
```

Raw distance of peak `p` at (`r`, `c`).

### Tmf8829HistogramFrame

```csharp
public sealed record Tmf8829HistogramFrame(Tmf8829FrameInfo Info, byte[] Raw)
```

A raw histogram frame (25 377 B); decoding the bins is left to the caller (ams histogram layout).

#### Tmf8829HistogramFrame.Data *(property)*

```csharp
public ReadOnlySpan<byte> Data
```

The bytes between header and footer.

### Tmf8829Frames

```csharp
public static class Tmf8829Frames
```

TMF8829 frame layout and pixel decoding (contract 14 §3). Mirrors `depz_sensor_sdk/tmf8829/frames.py`.

#### Tmf8829Frames.PreHeaderSize *(constant)*

```csharp
public const int PreHeaderSize = 5
```

#### Tmf8829Frames.HeaderSize *(constant)*

```csharp
public const int HeaderSize = 16
```

#### Tmf8829Frames.FooterSize *(constant)*

```csharp
public const int FooterSize = 12
```

#### Tmf8829Frames.FrameHead *(constant)*

```csharp
public const int FrameHead = PreHeaderSize + HeaderSize
```

21 B the bridge reads at 0xFA.

#### Tmf8829Frames.FrameEof *(constant)*

```csharp
public const ushort FrameEof = 0xE0F7
```

#### Tmf8829Frames.FidMask *(constant)*

```csharp
public const int FidMask = 0xF0
```

#### Tmf8829Frames.FidResults *(constant)*

```csharp
public const int FidResults = 0x10
```

#### Tmf8829Frames.FidHistograms *(constant)*

```csharp
public const int FidHistograms = 0x20
```

#### Tmf8829Frames.FidRefSpad *(constant)*

```csharp
public const int FidRefSpad = 0x30
```

#### Tmf8829Frames.LayoutPeaks *(constant)*

```csharp
public const int LayoutPeaks = 0x07
```

#### Tmf8829Frames.LayoutSignal *(constant)*

```csharp
public const int LayoutSignal = 0x08
```

#### Tmf8829Frames.LayoutNoise *(constant)*

```csharp
public const int LayoutNoise = 0x10
```

#### Tmf8829Frames.LayoutXtalk *(constant)*

```csharp
public const int LayoutXtalk = 0x20
```

#### Tmf8829Frames.LayoutSubframe *(constant)*

```csharp
public const int LayoutSubframe = 0x40
```

32×32/48×32: set on the second (odd-row) half-frame.

#### Tmf8829Frames.FrameValid *(constant)*

```csharp
public const int FrameValid = 0x01
```

#### Tmf8829Frames.FrameAborted *(constant)*

```csharp
public const int FrameAborted = 0xC0
```

#### Tmf8829Frames.FrameWarnings

```csharp
public static readonly IReadOnlyList<(int Bit, string Name)> FrameWarnings = Array.AsReadOnly(new[] { (0x08, "HV_CP_OVERLOAD"), (0x10, "VCDRV_OVERLOAD"), (0x20, "VCDRV_BURST_EXCEEDED"), })
```

frame_status warning bits, in report order.

#### Tmf8829Frames.FooterDistInMm *(constant)*

```csharp
public const int FooterDistInMm = 0x01
```

footer.reserved b0: distances in mm, else 0.25 mm.

#### Tmf8829Frames.FifoTxUnderrun *(constant)*

```csharp
public const int FifoTxUnderrun = 0x10
```

#### Tmf8829Frames.FifoRxOverrun *(constant)*

```csharp
public const int FifoRxOverrun = 0x20
```

#### Tmf8829Frames.FpGrid

```csharp
public static readonly IReadOnlyDictionary<int, (int Rows, int Cols)> FpGrid = new ReadOnlyDictionary<int, (int Rows, int Cols)>(new Dictionary<int, (int, int)> { [0] = (8, 8), [1] = (8, 8), [2] = (16, 16), [3] = (32, 32), [4] = (32, 32), [5] = (32, 48), })
```

fp_mode → (rows, cols) of the full focal plane.

#### Tmf8829Frames.FpNames *(field)*

```csharp
public static readonly IReadOnlyDictionary<int, string> FpNames = …
```

#### Tmf8829Frames.FrameSize

```csharp
public static int FrameSize(ReadOnlySpan<byte> head)
```

Full frame size (pre-header included) from its first 21 bytes: 5 + 4 + payload.

#### Tmf8829Frames.ParseFrame

```csharp
public static Tmf8829FrameInfo ParseFrame(ReadOnlySpan<byte> raw)
```

Parse pre-header, header and footer.

#### Tmf8829Frames.FrameRows

```csharp
public static (int Rows, int Cols) FrameRows(int fpMode)
```

(rows, cols) one results frame carries: half the rows for 32×32/48×32.

#### Tmf8829Frames.PixelSize

```csharp
public static int PixelSize(int layout)
```

Bytes per results pixel for a layout byte.

#### Tmf8829Frames.ParseResults

```csharp
public static Tmf8829PixelResults ParseResults(ReadOnlySpan<byte> raw, Tmf8829FrameInfo? info = null)
```

Pixel results of one results frame, row-major: `[noise u16]`, `[xtalk u16]`, then peaks × (distance u16, snr u8 [, signal u16]).

#### Tmf8829Frames.MergeHalves

```csharp
public static Tmf8829PixelResults MergeHalves(Tmf8829PixelResults first, Tmf8829PixelResults second)
```

32×32/48×32: the first half-frame holds the even rows, the second the odd ones.

### Tmf8829Measurement

```csharp
public sealed record Tmf8829Measurement(long TimestampUs, int Flags, int FpMode, uint FNumber, Tmf8829PixelResults Results, double[]? DistanceMm, IReadOnlyList<Tmf8829FrameInfo> Frames, IReadOnlyList<Tmf8829FrameTime> Times, IReadOnlyList<Tmf8829HistogramFrame> Histograms, IReadOnlyList<byte[]> RefFrames, IReadOnlyList<string> Problems)
```

One measurement (contract 14 §6): its results frame (8×8, 16×16) or both half-frames (32×32, 48×32) merged, with the histogram / ref-SPAD frames before it. `DistanceMm` is flat `[peaks][rows][cols]`, clock-corrected, in mm (null when the result format has no peaks); `Results` keeps the raw sensor integers. `Problems` lists what went wrong since the previous measurement.

#### Tmf8829Measurement.HostTime *(property)*

```csharp
public HostTime? HostTime
```

When it was taken on the host clock (`HostNowUs`); null while that is not known, and with `Manual`.

#### Tmf8829Measurement.Shape

```csharp
public (int Rows, int Cols) Shape
```

(rows, cols) of the full focal plane.

#### Tmf8829Measurement.Peaks *(property)*

```csharp
public int Peaks
```

#### Tmf8829Measurement.TemperatureC *(property)*

```csharp
public int TemperatureC
```

Sensor die temperature (header byte 0), °C.

#### Tmf8829Measurement.ToMm

```csharp
public static double[]? ToMm(Tmf8829PixelResults results, double ratio, bool inMm)
```

Raw distances → mm, clock-corrected (× ratio; ÷ 4 for 0.25 mm units).

### Tmf8829MeasurementBuilder

```csharp
public sealed class Tmf8829MeasurementBuilder
```

Frames in stream order → measurements (contract 14 §6). Histogram frames between two results frames belong to the second; a ref-SPAD frame comes right before its results frame (each half-frame has its own). 32×32/48×32: the first half (layout 0x40 clear) holds the even rows; a second half without a first is dropped, two first halves in a row keep the newer one (both logged as problems). Call `Reset` at the start of every stream: the clock model and T1 are per stream. Mirrors `depz_sensor_sdk/tmf8829/builder.py`.

#### Tmf8829MeasurementBuilder.Tmf8829MeasurementBuilder *(constructor)*

```csharp
public Tmf8829MeasurementBuilder()
```

#### Tmf8829MeasurementBuilder.Clock *(property)*

```csharp
public Tmf8829SensorClock Clock
```

#### Tmf8829MeasurementBuilder.Timer *(property)*

```csharp
public Tmf8829CaptureTimer Timer
```

#### Tmf8829MeasurementBuilder.ParseErrors *(property)*

```csharp
public int ParseErrors
```

Frames that could not be parsed (also listed as problems).

#### Tmf8829MeasurementBuilder.Reset

```csharp
public void Reset()
```

#### Tmf8829MeasurementBuilder.Add

```csharp
public Tmf8829Measurement? Add(byte[] raw, long timestampUs, long edgeUs = 0)
```

One frame with the MCU time of its header read and its INT edge (0 = none) → the measurement it completes, or null.

### Tmf8829TimeFlags

```csharp
public static class Tmf8829TimeFlags
```

`Flags` bits (contract 14 §5).

#### Tmf8829TimeFlags.Nominal *(constant)*

```csharp
public const int Nominal = 0x01
```

Clock ratio not measured yet (nominal 8 µs/tick used).

#### Tmf8829TimeFlags.ClockReset *(constant)*

```csharp
public const int ClockReset = 0x02
```

Clock model restarted at this frame (SYSTICK jump).

#### Tmf8829TimeFlags.EdgeLate *(constant)*

```csharp
public const int EdgeLate = 0x04
```

INT edge > 2 ms later after t1 than usual in this stream.

#### Tmf8829TimeFlags.Stalled *(constant)*

```csharp
public const int Stalled = 0x08
```

Sub-integrations not back to back (histogram FIFO wait).

#### Tmf8829TimeFlags.T1Unsure *(constant)*

```csharp
public const int T1Unsure = 0x10
```

Histograms + 32×32/48×32: T1 may be too long, centre late.

#### Tmf8829TimeFlags.FlagNames

```csharp
public static List<string> FlagNames(int flags)
```

Names of the bits set in `flags`.

### Tmf8829SensorClock

```csharp
public sealed class Tmf8829SensorClock
```

Sensor SYSTICK (125 kHz) → MCU µs, fed one clock pair per frame (the MCU time of the header read and the pre-header SYSTICK sampled by it). The ratio is taken over a sliding 1..2 s window, first after 200 ms; it is also the distance correction (ams tmf8829ClockCorrection). Integer arithmetic exactly as contract 14 §5 — `tmf8829_frame_time.json` pins it bit for bit: u32 tick differences, signed 32-bit tick deltas, 64-bit µs, floor division, arithmetic shift.

#### Tmf8829SensorClock.NominalQ16 *(constant)*

```csharp
public const uint NominalQ16 = 8u << 16
```

SYSTICK 125 kHz = 8 MCU µs per tick, Q16.

#### Tmf8829SensorClock.WindowMinUs *(constant)*

```csharp
public const long WindowMinUs = 200_000
```

First ratio estimate after this span.

#### Tmf8829SensorClock.WindowSlideUs *(constant)*

```csharp
public const long WindowSlideUs = 1_000_000
```

Then a 1..2 s sliding window.

#### Tmf8829SensorClock.Tmf8829SensorClock *(constructor)*

```csharp
public Tmf8829SensorClock()
```

#### Tmf8829SensorClock.RatioQ16 *(property)*

```csharp
public uint RatioQ16
```

MCU/sensor clock ratio, Q16 × 8 (`NominalQ16` until measured).

#### Tmf8829SensorClock.Nominal *(property)*

```csharp
public bool Nominal
```

True while the ratio is not measured yet.

#### Tmf8829SensorClock.Ratio *(property)*

```csharp
public double Ratio
```

MCU/sensor clock ratio (≈ 1.015): distances are scaled by it.

#### Tmf8829SensorClock.Reset

```csharp
public void Reset()
```

Restart the model — at every stream start.

#### Tmf8829SensorClock.Add

```csharp
public int Add(long us, uint tick)
```

Add a pair → `ClockReset` if it does not fit the model (which then restarts from it), else 0.

#### Tmf8829SensorClock.ToUs

```csharp
public long ToUs(long pairUs, uint pairTick, uint tick)
```

SYSTICK `tick` → MCU µs through the pair (`pairUs`, `pairTick`).

### Tmf8829FrameTime

```csharp
public sealed record Tmf8829FrameTime(long TimestampUs, int Flags, uint T1LenUs, long T0Us, long T1Us, long EdgeUs, long PairUs, uint RatioQ16)
```

Capture time of one results frame, MCU µs.

### Tmf8829CaptureTimer

```csharp
public sealed class Tmf8829CaptureTimer
```

When a results frame was captured. A results frame is N equal sub-integrations back to back; the footer has the SYSTICK of the start of the first (t0) and of the last (t1). The window is [t0, t1 + T1], T1 the stream's shortest (t1 − t0)/(N − 1); its centre is the frame time.

#### Tmf8829CaptureTimer.EdgeLateUs *(constant)*

```csharp
public const long EdgeLateUs = 2000
```

EDGE_LATE threshold over the stream's smallest edge lag.

#### Tmf8829CaptureTimer.FpSubints *(field)*

```csharp
public static readonly IReadOnlyDictionary<int, int> FpSubints = …
```

Sub-integrations per results frame by fp_mode.

#### Tmf8829CaptureTimer.Tmf8829CaptureTimer *(constructor)*

```csharp
public Tmf8829CaptureTimer(Tmf8829SensorClock clock)
```

#### Tmf8829CaptureTimer.Clock *(property)*

```csharp
public Tmf8829SensorClock Clock
```

#### Tmf8829CaptureTimer.Reset

```csharp
public void Reset()
```

Forget the per-stream state (lag, T1, histogram mode).

#### Tmf8829CaptureTimer.Histograms

```csharp
public void Histograms()
```

A histogram frame was seen in the stream.

#### Tmf8829CaptureTimer.Results

```csharp
public Tmf8829FrameTime Results(int fpMode, uint systick, uint t0Tick, uint t1Tick, long pairUs, long edgeUs, int flags)
```

Capture time of a results frame. Call `Add` with the same pair first and pass its flags in `flags`.

#### Tmf8829CaptureTimer.ResultsFrame

```csharp
public Tmf8829FrameTime ResultsFrame(Tmf8829FrameInfo f, long pairUs, long edgeUs, int flags)
```

`Results` with the times taken from a parsed frame.

### Tmf8829Config

```csharp
public static class Tmf8829Config
```

TMF8829 presets and config-page fields (contract 14 §4). Mirrors `depz_sensor_sdk/tmf8829/config.py`. A preset load is not a clean slate: hosts write `period_ms`, `kilo_iterations`, `nr_peaks`, the three strengths, `dump_histograms` and `ref_spad_frame` on every configure.

#### Tmf8829Config.RegCfg *(constant)*

```csharp
public const int RegCfg = 0x22
```

Config page register 0x22..0xDF.

#### Tmf8829Config.CfgSize *(constant)*

```csharp
public const int CfgSize = 0xDF - RegCfg + 1
```

190 B.

#### Tmf8829Config.DefaultPeriodMs *(constant)*

```csharp
public const int DefaultPeriodMs = 33
```

The sensor's own period after init().

#### Tmf8829Config.Presets *(field)*

```csharp
public static readonly IReadOnlyDictionary<string, byte> Presets = …
```

Preset name → load command (each loads its config page).

#### Tmf8829Config.PresetKiloIterations *(field)*

```csharp
public static readonly IReadOnlyDictionary<string, int> PresetKiloIterations = …
```

The preset's own kilo_iterations (a preset rescales a stale value, it does not reset it).

#### Tmf8829Config.CfgFields

```csharp
public static readonly IReadOnlyDictionary<string, (int Reg, int Shift, int Width)> CfgFields = new ReadOnlyDictionary<string, (int Reg, int Shift, int Width)>(new Dictionary<string, (int, int, int)> { ["period_ms"] = (0x22, 0, 16), ["kilo_iterations"] = (0x24, 0, 16), ["fp_mode"] = (0x26, 0, 3), ["nr_peaks"] = (0x2A, 0, 3), ["signal_strength"] = (0x2A, 3, 1), ["noise_strength"] = (0x2A, 4, 1), ["xtalk"] = (0x2A, 5, 1), ["dump_histograms"] = (0x2B, 0, 1), ["ref_spad_frame"] = (0x2C, 0, 1), ["power_modes"] = (0x2E, 0, 8), ["ha_kilo_iterations"] = (0x4A, 0, 16), ["dual_mode"] = (0x4C, 0, 2), ["fov_correction"] = (0x78, 0, 4), ["distance_in_mm"] = (0x8F, 0, 1), })
```

Field → (register, bit shift, width in bits); width 16 = little-endian register pair.

#### Tmf8829Config.CfgGet

```csharp
public static int CfgGet(ReadOnlySpan<byte> page, string name)
```

Read a named field from a config page (page byte 0 = register 0x22).

#### Tmf8829Config.CfgSet

```csharp
public static void CfgSet(Span<byte> page, string name, int value)
```

Write a named field into a config page in place.

#### Tmf8829Config.ConfigFields

```csharp
public static Dictionary<string, int> ConfigFields(ReadOnlySpan<byte> page)
```

Every named field of a config page.

### Tmf8829Firmware

```csharp
public static class Tmf8829Firmware
```

The TMF8829 sensor firmware the host downloads through the sensor bootloader on every init (contract 14 §4): ams `tmf8829_application.hex`, application 2.200.0, one contiguous segment, converted to a flat image at build time. MIT-licensed — the license text ships with the package (`LICENSES-MIT.TXT`, also `License`).

#### Tmf8829Firmware.LoadAddr *(constant)*

```csharp
public const uint LoadAddr = 0x00010000
```

Load address of the image (BL W_FIFO_BOTH `addr`).

#### Tmf8829Firmware.Size *(constant)*

```csharp
public const int Size = 14444
```

Image size in bytes (already a multiple of 4: 3611 words).

#### Tmf8829Firmware.Image

```csharp
public static byte[] Image()
```

A copy of the firmware image (14 444 B).

#### Tmf8829Firmware.ImageSpan *(property)*

```csharp
public static ReadOnlySpan<byte> ImageSpan
```

The image without copying.

#### Tmf8829Firmware.License

```csharp
public static string License()
```

The ams MIT license text of the image.
