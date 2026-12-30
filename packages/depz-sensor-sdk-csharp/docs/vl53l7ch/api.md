# VL53L7CH (ToF + CNH) — API reference

The public API for the VL53L7CH (ToF + CNH) sensor. The shared foundation —
transport framing, common protocol codecs, firmware image parse,
dataset reader and USB identity — lives in the
[top-level API reference](../api.md).

One namespace serves the VL53L5CX, VL53L7CX and VL53L7CH boards (one
`APP_VL53L7` firmware), so this page lists the whole
`Depz.Sensor.Vl53l7` surface and is the same on all three. Frames
decode through the VL53L8 decoder with the L5/L7 geometry; the
advanced DCI codecs are documented in the
[VL53L8CX API reference](../vl53l8cx/api.md).

Auto-generated from the source — edit the `///` summaries
in the source, not this file.

## Contents

- **VL53L7CH (ToF + CNH)**: [`Vl53l7Cmd`](#vl53l7cmd), [`Vl53l7Rpt`](#vl53l7rpt), [`Vl53l7PinAction`](#vl53l7pinaction), [`Vl53l7I2cError`](#vl53l7i2cerror), [`Vl53l7Wire`](#vl53l7wire), [`Vl53l7Info`](#vl53l7info), [`Vl53l7Model`](#vl53l7model), [`Vl53l7Discovery`](#vl53l7discovery), [`Vl53l7Frames`](#vl53l7frames), [`Vl53l7cxDevice`](#vl53l7cxdevice), [`Vl53l5cxDevice`](#vl53l5cxdevice), [`Vl53l7chDevice`](#vl53l7chdevice)
- **Shared with VL53L8 (frame decode)**: [`FrameChunk`](#framechunk), [`FrameReassembler`](#framereassembler), [`Vl53l8FrameDecoder`](#vl53l8framedecoder), [`Vl53l8Frame`](#vl53l8frame)
- **CNH histogram decode (from `Depz.Sensor.Vl53l8`)**: [`Vl53l8Cnh`](#vl53l8cnh), [`Vl53l8CnhSetup`](#vl53l8cnhsetup), [`Vl53l8CnhConfig`](#vl53l8cnhconfig), [`Vl53l8CnhResult`](#vl53l8cnhresult), [`Vl53l8CnhAggregate`](#vl53l8cnhaggregate)

## VL53L7CH (ToF + CNH)

### Vl53l7Cmd

```csharp
public enum Vl53l7Cmd
{
    PinCtrl = 0x34,
    GetInfo = 0x37,
    SetI2cSpeed = 0x38,
}
```

Commands the VL53L5CX / VL53L7CX / VL53L7CH I2C bridge adds on top of the VL53L8 register bridge (contract 11 §2). READ_REG 0x32, WRITE_REG 0x33, START_STREAM 0x35 and STOP_STREAM 0x36 are the VL53L8 ones (`Vl53l8Cmd`), with the tighter I2C limits of `Vl53l7Wire`.

### Vl53l7Rpt

```csharp
public enum Vl53l7Rpt
{
    Vl53Info = 0x92,
}
```

Reports the L5/L7 bridge adds. RPT_REG_DATA 0x91 / RPT_VL53_FRAME 0x93 are the VL53L8 ones (`Vl53l8Rpt`).

### Vl53l7PinAction

```csharp
public static class Vl53l7PinAction
```

VL53_PIN_CTRL actions. None is a true sensor reset (the board has no power GPIO): after `LpnOff` or `SoftCycle` the host must re-run init() (firmware download included).

#### Vl53l7PinAction.LpnOff *(constant)*

```csharp
public const byte LpnOff = 0
```

Stop streaming, drive LPn low: sensor I2C interface off (reads NACK).

#### Vl53l7PinAction.LpnOn *(constant)*

```csharp
public const byte LpnOn = 1
```

Drive LPn high: interface on (power-up default).

#### Vl53l7PinAction.I2cRst *(constant)*

```csharp
public const byte I2cRst = 2
```

Pulse I2C_RST.

#### Vl53l7PinAction.SoftCycle *(constant)*

```csharp
public const byte SoftCycle = 3
```

Stop streaming, LPn low 1 ms, high, I2C_RST pulse; clears the I2C error counters.

### Vl53l7I2cError

```csharp
public static class Vl53l7I2cError
```

`LastI2cError` values.

#### Vl53l7I2cError.Ok *(constant)*

```csharp
public const byte Ok = 0
```

#### Vl53l7I2cError.Nack *(constant)*

```csharp
public const byte Nack = 1
```

#### Vl53l7I2cError.Timeout *(constant)*

```csharp
public const byte Timeout = 2
```

#### Vl53l7I2cError.BusError *(constant)*

```csharp
public const byte BusError = 3
```

### Vl53l7Wire

```csharp
public static class Vl53l7Wire
```

VL53L5/L7 I2C-bridge wire limits and command payload codecs (contract 11 §2). All wire fields are little-endian.

#### Vl53l7Wire.ReadMaxLen *(constant)*

```csharp
public const int ReadMaxLen = 1536
```

VL53LMZ_READ_MAX: READ_REG `len` 1..1536 (hosts MUST split larger reads here, not at 2048).

#### Vl53l7Wire.WriteMaxLen *(constant)*

```csharp
public const int WriteMaxLen = 2048
```

VL53LMZ_XFER_MAX: WRITE_REG data length 1..2048.

#### Vl53l7Wire.StreamChunkMax *(constant)*

```csharp
public const int StreamChunkMax = 1536
```

Bytes of frame data per RPT_VL53_FRAME chunk (VL53L8: 1528).

#### Vl53l7Wire.StreamTotalMax *(constant)*

```csharp
public const int StreamTotalMax = 8192
```

Max frame_size accepted by START_STREAM (as VL53L8).

#### Vl53l7Wire.InfoSize *(constant)*

```csharp
public const int InfoSize = 20
```

RPT_VL53_INFO payload size.

#### Vl53l7Wire.I2cKhzSteps *(property)*

```csharp
public static ReadOnlySpan<int> I2cKhzSteps
```

Nominal SCL steps the firmware carries a timing for; others snap to the nearest.

#### Vl53l7Wire.PackReadReg

```csharp
public static byte[] PackReadReg(ushort addr, int len)
```

VL53_READ_REG payload: addr u16 LE, len u16 LE (len 1..`ReadMaxLen`, addr+len ≤ 0x10000).

#### Vl53l7Wire.PackWriteReg

```csharp
public static byte[] PackWriteReg(ushort addr, ReadOnlySpan<byte> data)
```

VL53_WRITE_REG payload: addr u16 LE, then the raw register data (1..`WriteMaxLen` bytes).

#### Vl53l7Wire.PackStartStream

```csharp
public static byte[] PackStartStream(int frameSize)
```

VL53_START_STREAM payload: frame_size u16 LE (1..`StreamTotalMax`).

#### Vl53l7Wire.PackPinCtrl

```csharp
public static byte[] PackPinCtrl(byte action)
```

VL53_PIN_CTRL payload: action u8 (`Vl53l7PinAction`).

#### Vl53l7Wire.PackSetI2cSpeed

```csharp
public static byte[] PackSetI2cSpeed(ushort khz)
```

VL53_SET_I2C_SPEED payload: khz u16 LE (the device snaps to `I2cKhzSteps`).

### Vl53l7Info

```csharp
public sealed record Vl53l7Info(uint IntEdges, uint FramesDropped, uint I2cErrors, byte LastI2cError, byte LpnLevel, byte IntLevel, ushort I2cKhz, ushort FrameSize, bool Streaming)
```

RPT_VL53_INFO (0x92) — bridge state only (the sensor is never probed). All counters run from power-up / DEVICE_RESET; only SOFT_CYCLE clears the I2C ones. The report carries no echoed command byte. Each GET_INFO takes the bus from the stream and can drop the frame in flight — read it before and after a run, never in a polling loop during one.

#### Vl53l7Info.Unpack

```csharp
public static Vl53l7Info Unpack(ReadOnlySpan<byte> payload)
```

Parse a RPT_VL53_INFO payload (`<IIIBBBHHB`, 20 bytes LE).

### Vl53l7Model

```csharp
public enum Vl53l7Model
{
    Vl53l5cx,
    Vl53l7cx,
    Vl53l7ch,
}
```

The three sensors one `APP_VL53L7` firmware serves (contract 11). They stream the VL53L8 results-frame layout with the L5/L7 geometry (footer id at size − 4, per-zone trim — see `CreateDecoder`); only `Vl53l7ch` adds CNH (decoded by `Vl53l8Cnh`).

### Vl53l7Discovery

```csharp
public static class Vl53l7Discovery
```

Class resolution for an `APP_VL53L7` board (contract 11 §1).

#### Vl53l7Discovery.ResolveModel

```csharp
public static Vl53l7Model ResolveModel(string? usbModel, string? deviceName)
```

Pick the sensor class. The firmware name cannot tell the three apart and the silicon never tells CX from CH, so (normative order): the production USB PID model (`UsbModelHint`), else the first `VL53L([57])(CX|CH)` match in GET_DEVICE_NAME, else `Vl53l7cx` (its blob runs on every L5/L7 part).

#### Vl53l7Discovery.HasCnh

```csharp
public static bool HasCnh(Vl53l7Model model)
```

True for the model that carries CNH histograms (VL53L7CH).

### Vl53l7Frames

```csharp
public static class Vl53l7Frames
```

L5/L7 results-frame decoding (contract 11 §3). The frame layout, scaling and CNH block are VL53L8's (`Vl53l8FrameDecoder`); two things differ:

the frame-id footer sits at size − 4 for every L5/L7 class (both ULD 2.0.1 and VL53LMZ 2.0.16); per-target blocks keep 64 entries even in 4×4 — the decoder trims every per-zone array to the frame's resolution, inferred from the zone-scaled ambient block (index 0x54D0).

Chunks are reassembled with the shared `FrameReassembler` (chunk size `StreamChunkMax` does not affect it).

#### Vl53l7Frames.FooterIdOffset *(constant)*

```csharp
public const int FooterIdOffset = 4
```

Frame-id footer offset from the frame end, for every L5/L7 class.

#### Vl53l7Frames.MinRangingFrequencyHz *(constant)*

```csharp
public const int MinRangingFrequencyHz = 1
```

Minimum ranging frequency: L5/L7 range at 1 Hz (VL53L8: 2 Hz).

#### Vl53l7Frames.CreateDecoder

```csharp
public static Vl53l8FrameDecoder CreateDecoder()
```

A decoder for L5/L7 frames (any of the three classes).

### Vl53l7cxDevice

```csharp
public class Vl53l7cxDevice : Vl53l8cxDevice
```

VL53L7CX multizone ToF (8×8 zones, 90° field of view) on the I2C bridge board (contract 11). The board speaks the VL53L8 protocol plus three commands, and the sensor runs the same ST ULD family, so this is a `Vl53l8cxDevice` with the L5/L7 firmware set (ULD 2.0.1), smaller register reads, ranging from 1 Hz, and the board commands `GetBridgeInfo`, `SetI2cSpeedKhz`, `PinCtrl`. L5CX / L7CX have no deep sleep and no threshold auto-stop.

#### Vl53l7cxDevice.Vl53l7cxDevice *(constructor)*

```csharp
public Vl53l7cxDevice(ILink link, TimeSpan? timeout = null) : base(link, timeout)
```

#### Vl53l7cxDevice.ModuleType *(property)*

```csharp
public int? ModuleType
```

The sensor's module type read at `Init`: `ModuleTypeMz` (VL53L5CX) or `ModuleTypeMzevo` (VL53L7CX / CH); null before.

#### Vl53l7cxDevice.XtalkCalibrationFailed *(property)*

```csharp
public bool XtalkCalibrationFailed
```

The last `CalibrateXtalk` found nothing to calibrate ("coverglass too good"): the sensor keeps its default xtalk data.

#### Vl53l7cxDevice.Init

```csharp
public override void Init(Action<string>? progress = null, Action<int, int>? writeProgress = null)
```

Init, refusing non-L5/L7 silicon. A module type other than this class expects (a board labelled L7 carrying an L5, or the reverse) is traced as a warning: ranging still works, the firmware is shared.

#### Vl53l7cxDevice.GetBridgeInfo

```csharp
public Vl53l7Info GetBridgeInfo()
```

Bridge counters and pin levels (the sensor is not touched). Read it before and after a run: during one each call takes the bus from the stream and can cost a frame.

#### Vl53l7cxDevice.SetI2cSpeedKhz

```csharp
public int SetI2cSpeedKhz(int khz)
```

Sensor bus SCL; the board takes the nearest of 100, 200, 400, 500 … 1000 kHz. Returns the value in effect. `BusyException` mid-transfer: stop ranging first.

#### Vl53l7cxDevice.PinCtrl

```csharp
public void PinCtrl(byte action)
```

Drive the sensor's LPn / I2C_RST pins (`Vl53l7PinAction`). LpnOff and SoftCycle drop the sensor's state: `Init` again afterwards.

### Vl53l5cxDevice

```csharp
public class Vl53l5cxDevice : Vl53l7cxDevice
```

VL53L5CX ToF (8×8 zones, 63° field of view): the board, firmware and API of `Vl53l7cxDevice`; the sensor reports module type MZ.

#### Vl53l5cxDevice.Vl53l5cxDevice *(constructor)*

```csharp
public Vl53l5cxDevice(ILink link, TimeSpan? timeout = null) : base(link, timeout)
```

### Vl53l7chDevice

```csharp
public class Vl53l7chDevice : Vl53l7cxDevice
```

VL53L7CH: the VL53L7CX superset with CNH histograms. `Init` downloads the CH firmware (VL53LMZ ULD 2.0.16, the VL53L8CH one); CNH frames up to ~7.6 KB stream in chunks.

#### Vl53l7chDevice.Vl53l7chDevice *(constructor)*

```csharp
public Vl53l7chDevice(ILink link, TimeSpan? timeout = null) : base(link, timeout)
```

#### Vl53l7chDevice.CnhSetup *(property)*

```csharp
public Vl53l8CnhSetup? CnhSetup
```

The CNH setup armed by `ConfigureCnh`, or null.

#### Vl53l7chDevice.ConfigureCnh

```csharp
public void ConfigureCnh(Vl53l8CnhSetup setup)
```

Arm CNH for the next start (as `ConfigureCnh`); disarms the motion indicator.

## Shared with VL53L8 (frame decode)

### FrameChunk

```csharp
public sealed record FrameChunk(ulong TimestampUs, int FullSize, int Offset, byte[] Data)
```

#### FrameChunk.Unpack

```csharp
public static FrameChunk Unpack(ReadOnlySpan<byte> payload)
```

Parse a RPT_VL53_FRAME payload: ts u64 LE, full u16 LE, off u16 LE, then data.

### FrameReassembler

```csharp
public sealed class FrameReassembler
```

Rebuilds full sensor frames from chunked RPT_VL53_FRAME reports.

Rules (contract 04 §4): reset on offset==0; chunks must be contiguous — a gap discards the frame in progress; a frame completes when the accumulated bytes equal `FullSize`. A chunk out of the rule-4 bounds (more than `chunkMax` bytes, `FullSize` over `StreamTotalMax`, or running past `FullSize`) is damaged: dropped and counted as a lost frame like the other damaged input, never thrown. Byte-exact with the reference Python `FrameReassembler`.

#### FrameReassembler.Completed *(property)*

```csharp
public int Completed
```

#### FrameReassembler.Discarded *(property)*

```csharp
public int Discarded
```

#### FrameReassembler.FrameReassembler *(constructor)*

```csharp
public FrameReassembler(int chunkMax = Vl53l8Wire.StreamChunkMax)
```

#### FrameReassembler.Feed

```csharp
public (ulong TimestampUs, byte[] Frame)? Feed(FrameChunk chunk)
```

Feed one chunk; returns (timestampUs, frameBytes) when a frame completes, else null.

### Vl53l8FrameDecoder

```csharp
public sealed class Vl53l8FrameDecoder
```

VL53L8 results-frame decoder (contract 04). Verbatim port of the verifiable parse path of the ST ULD's GetRangingData / parse_frame.

Serves both ToF variants — VL53L8CX and VL53L8CH stream the identical results-frame layout; only the frame-id footer offset differs per variant (see `Vl53l8Variant` / `ForVariant`). The CH-only CNH histogram block is copied out raw (`CnhRaw`) and decoded by `DecodeHistogram`; the register-bridge init/config that produces these frames is `Vl53l8Driver`.

#### Vl53l8FrameDecoder.CorruptedFrameException

```csharp
public sealed class CorruptedFrameException : Exception
```

Raised when a frame's header/footer id words disagree (corrupt frame).

##### Vl53l8FrameDecoder.CorruptedFrameException.CorruptedFrameException *(constructor)*

```csharp
public CorruptedFrameException() : base("VL53L8CX CORRUPTED_FRAME (header/footer id mismatch)")
```

#### Vl53l8FrameDecoder.FooterIdOffsetCx *(constant)*

```csharp
public const int FooterIdOffsetCx = 12
```

Frame-id footer offset for VL53L8CX FW (ULD 2.1.0): 12 bytes from end.

#### Vl53l8FrameDecoder.FooterIdOffsetCh *(constant)*

```csharp
public const int FooterIdOffsetCh = 4
```

Frame-id footer offset for VL53L8CH FW (VL53LMZ 2.0.16): 4 bytes from end.

#### Vl53l8FrameDecoder.Vl53l8FrameDecoder *(constructor)*

```csharp
public Vl53l8FrameDecoder(int footerIdOff = FooterIdOffsetCx, bool trimToZones = false)
```

#### Vl53l8FrameDecoder.ForVariant

```csharp
public static Vl53l8FrameDecoder ForVariant(Vl53l8Variant variant)
```

Decoder tuned for a specific ToF variant (selects the frame-id footer offset). The decode body is shared — CX and CH stream the same frame.

#### Vl53l8FrameDecoder.SwapBuffer

```csharp
public static byte[] SwapBuffer(ReadOnlySpan<byte> data)
```

VL53L8CX_SwapBuffer: byte-reverse every 32-bit word; trailing bytes unchanged.

#### Vl53l8FrameDecoder.ParseFrame

```csharp
public Vl53l8Frame ParseFrame(ulong timestampUs, byte[] raw)
```

Parse one raw results frame (the reassembled bytes read from reg 0x00). Resolution is derived from the number-of-targets block length.

#### Vl53l8FrameDecoder.ParseFrame

```csharp
public Vl53l8Frame ParseFrame(ulong timestampUs, byte[] raw, int resolution)
```

Parse one raw results frame, trimming every per-zone array to `resolution` entries (16 or 64) — the resolution the host configured in `start_ranging`. Needed for VL53L5/L7 frames, whose per-target blocks carry 64 entries even in 4×4 (contract 11 §3).

### Vl53l8Frame

```csharp
public sealed record Vl53l8Frame(ulong TimestampUs, int Resolution, int SiliconTempDegc, int[] DistanceMm, byte[] TargetStatus, byte[] NbTargetDetected, double[] SignalPerSpad, double[] AmbientPerSpad, uint[] NbSpadsEnabled, double[] RangeSigmaMm, double[] Reflectance)
```

One decoded ranging frame. Per-zone arrays are sized to the active resolution (16 for 4×4, 64 for 8×8); zone index runs row-major. Values are in the real units ST's GetRangingData gives (contract 04 §5); ST divides integers, here the scaled values keep their fraction.

#### Vl53l8Frame.HostTime *(property)*

```csharp
public HostTime? HostTime
```

When it was taken on the host clock (`HostNowUs`); null while that is not known, and with `Manual`.

#### Vl53l8Frame.CnhRaw *(property)*

```csharp
public byte[]? CnhRaw
```

Raw CNH data block (output index 0xC048), byte-swapped like every other block — decode with `DecodeHistogram`. Null when the frame carries no CNH block (CX variants, or CNH not configured).

#### Vl53l8Frame.Motion *(property)*

```csharp
public Vl53l8Motion? Motion
```

The motion-indicator output, when the motion indicator is configured; else null.

## CNH histogram decode (from `Depz.Sensor.Vl53l8`)

### Vl53l8Cnh

```csharp
public static class Vl53l8Cnh
```

VL53L8CH-specific CNH (Compact Network Histogram) decode.

CNH is what the VL53L8CH firmware adds on top of the CX base: a per-aggregate distance histogram carried alongside the normal ranging frame. The shared results-frame decode (`Vl53l8FrameDecoder`) and the advanced DCI codecs (`Vl53l8Advanced` / `MotionConfig`) already serve both CX and CH; this is the CH-only histogram parse.

A 1:1 port of the decode path of `vl53lmz_plugin_cnh.c` (`vl53lmz_cnh_get_block_addresses` / `_cnh_get_mem_block_addresses`, VL53LMZ ULD 2.0.16) for the fixed `cnh_cfg` used by the DEPZ firmware (DISABLE_PING_PONG | DISABLE_VARIANCE | AMBIENT | XTALK | ZERO_INVALID | STORE_REF_RESIDUAL). Verified byte-exact against the live-hardware golden vector captured from a VL53L8CH board. The offset arithmetic mirrors the C plugin verbatim; do not "simplify" it.

#### Vl53l8Cnh.Variant *(constant)*

```csharp
public const Vl53l8Variant Variant = Vl53l8Variant.Ch
```

The variant this histogram block belongs to (always CH).

#### Vl53l8Cnh.DecodeHistogram

```csharp
public static Vl53l8CnhResult DecodeHistogram(Vl53l8CnhConfig config, ReadOnlySpan<byte> block)
```

Decode a captured CNH data block (`block`, byte-swapped exactly like the standard ranging blocks) into per-aggregate histograms.

Layout (little-endian words) — a faithful port of `_cnh_get_mem_block_addresses` for the fixed cnh_cfg (ping-pong + variance disabled):

`ref_residual_word = word[2]` (byte offset 8). Per-buffer base = `CNH_PER_HEADER_WORDS (5)` + the ping-pong buffer size (from the header buffer-info word); with ping-pong disabled the device reports one buffer and this resolves to the single buffer. Data starts after the 2-word buffer header, then: FEAT_INT `int32[nb_agg*feat]`, FEAT_FRAC `sbyte[nb_agg*feat]` (4-byte padded), AMBIENT_INT `int32[nb_agg]`, AMBIENT_FRAC `sbyte[nb_agg]`. Aggregate `a`'s slice starts at `a*feat`.

### Vl53l8CnhSetup

```csharp
public sealed class Vl53l8CnhSetup
```

The CNH (compact network histogram) configuration of a VL53L8CH / VL53L7CH: a mirror of VL53LMZ_Motion_Configuration with the plugin helpers that fill it (vl53lmz_plugin_cnh.c, ULD 2.0.16), ported from the reference Python `CnhConfig`. Build it with `InitConfig` and `CreateAggMap`, check `RequiredMemory`, then arm it with the device's `ConfigureCnh`. The flags are fixed to ping-pong and variance off (Example_12_cnh_data.c), which `DecodeHistogram` assumes. Arguments outside their fields throw `ArgumentException`, never wrap.

#### Vl53l8CnhSetup.MiCfgDevIdx *(constant)*

```csharp
public const int MiCfgDevIdx = 0xBFAC
```

#### Vl53l8CnhSetup.CnhMaxDataBytes *(constant)*

```csharp
public const int CnhMaxDataBytes = 1540 * 4
```

#### Vl53l8CnhSetup.PulseWidthBin *(constant)*

```csharp
public const int PulseWidthBin = 10
```

#### Vl53l8CnhSetup.BinWidthMm *(constant)*

```csharp
public const double BinWidthMm = 37.5348
```

#### Vl53l8CnhSetup.RefBinOffset *(property)*

```csharp
public int RefBinOffset
```

#### Vl53l8CnhSetup.SumSpan *(property)*

```csharp
public int SumSpan
```

#### Vl53l8CnhSetup.FeatureLength *(property)*

```csharp
public int FeatureLength
```

#### Vl53l8CnhSetup.NbOfAggregates *(property)*

```csharp
public int NbOfAggregates
```

#### Vl53l8CnhSetup.CnhCfg *(property)*

```csharp
public int CnhCfg
```

#### Vl53l8CnhSetup.CnhFlexShift *(property)*

```csharp
public int CnhFlexShift
```

#### Vl53l8CnhSetup.MapId *(property)*

```csharp
public sbyte[] MapId
```

Device zone → CNH aggregate, −1 for a zone in none (64 entries).

#### Vl53l8CnhSetup.InitConfig

```csharp
public void InitConfig(int startBin, int numBins, int subSample)
```

vl53lmz_cnh_init_config. `startBin`: first device histogram bin; `numBins`: CNH bins; `subSample`: device bins summed per CNH bin.

#### Vl53l8CnhSetup.CreateAggMap

```csharp
public void CreateAggMap(int resolution, int startX, int startY, int mergeX, int mergeY, int cols, int rows)
```

vl53lmz_cnh_create_agg_map: aggregates of `mergeX`×`mergeY` zones, `cols`×`rows` of them from (`startX`, `startY`). `resolution` (16 or 64) must be the sensor's.

#### Vl53l8CnhSetup.RequiredMemory

```csharp
public int RequiredMemory()
```

vl53lmz_cnh_calc_required_memory: the on-device CNH buffer, bytes.

#### Vl53l8CnhSetup.MinMaxDistanceMm

```csharp
public (int MinMm, int MaxMm) MinMaxDistanceMm()
```

(min, max) target distance, mm, the histogram captures whole.

#### Vl53l8CnhSetup.BinCenterMm

```csharp
public double BinCenterMm(int binIdx)
```

Distance, mm, at the centre of CNH bin `binIdx`.

#### Vl53l8CnhSetup.ToDecodeConfig

```csharp
public Vl53l8CnhConfig ToDecodeConfig()
```

What `DecodeHistogram` needs to decode this setup's blocks.

#### Vl53l8CnhSetup.Pack

```csharp
public byte[] Pack()
```

The 156-byte VL53LMZ_Motion_Configuration struct for the device (DCI 0xBFAC).

### Vl53l8CnhConfig

```csharp
public sealed record Vl53l8CnhConfig(int NbOfAggregates, int FeatureLength)
```

The `Vl53l8Cnh` input: the two aggregate/histogram dimensions of the on-device CNH buffer (`VL53LMZ_Motion_Configuration`). These fix the block's internal offsets, so the decode needs them alongside the raw bytes.

### Vl53l8CnhResult

```csharp
public sealed record Vl53l8CnhResult(uint RefResidualWord, IReadOnlyList<Vl53l8CnhAggregate> Aggregates)
```

A decoded CNH data block: the reference-residual word plus one histogram per aggregate (in aggregate-id order).

#### Vl53l8CnhResult.RefResidual *(property)*

```csharp
public double RefResidual
```

The ref residual (11 fractional bits).

### Vl53l8CnhAggregate

```csharp
public sealed record Vl53l8CnhAggregate(int[] HistRaw, sbyte[] HistScaler, int AmbientRaw, sbyte AmbientScaler)
```

One decoded CNH aggregate histogram. The float value of bin `i` is `HistRaw[i] / 2^HistScaler[i]` (a per-bin block-floating-point mantissa + shift); both arrays are `FeatureLength` long. The ambient level of the aggregate is `AmbientRaw / 2^AmbientScaler` (the value ST's Example_12 prints).

#### Vl53l8CnhAggregate.Hist *(property)*

```csharp
public double[] Hist
```

The histogram as floating-point values.

#### Vl53l8CnhAggregate.Ambient *(property)*

```csharp
public double Ambient
```

The ambient level as a floating-point value.
