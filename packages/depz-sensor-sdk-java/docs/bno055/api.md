# BNO055 (IMU) — API reference

The public API for the BNO055 (IMU) sensor. Transport, USB identity, the common
protocol codecs and other cross-sensor symbols shared by every sensor
live in the [top-level API reference](../api.md).

Generated from the Javadoc of the Java sources.

## Contents

- **BNO055 (IMU)**: [`Bno055Device`](#bno055device), [`Bno055Sample`](#bno055sample), [`Bno055`](#bno055), [`Bno055.Bno055Cmd`](#bno055bno055cmd), [`Bno055.Bno055Rpt`](#bno055bno055rpt), [`Bno055.RegData`](#bno055regdata), [`Bno055.StreamData`](#bno055streamdata), [`Bno055.Bno055Info`](#bno055bno055info), [`Bno055Regs`](#bno055regs), [`Bno055Regs.SystemStatus`](#bno055regssystemstatus), [`Bno055Regs.OprMode`](#bno055regsoprmode), [`Bno055Regs.PwrMode`](#bno055regspwrmode), [`Bno055Regs.TempSource`](#bno055regstempsource), [`Bno055Regs.Units`](#bno055regsunits), [`Bno055Regs.CalibStatus`](#bno055regscalibstatus), [`Bno055Regs.CalibrationProfile`](#bno055regscalibrationprofile), [`Bno055Regs.AxisRemap`](#bno055regsaxisremap), [`Bno055Regs.AccelConfig`](#bno055regsaccelconfig), [`Bno055Regs.GyroConfig`](#bno055regsgyroconfig), [`Bno055Regs.MagConfig`](#bno055regsmagconfig), [`Bno055Regs.RawBlock`](#bno055regsrawblock)

## BNO055 (IMU)

### Bno055Device

```java
public final class Bno055Device extends DepzDevice
```

BNO055 absolute-orientation IMU (contract 13). The board is a thin I2C register bridge: mode,
units, axis remap and calibration are register access here; the sensor fuses on chip at 100 Hz.
Typical use: `configure`, then `startStream` and read `samples()`, or poll
`readSample`. Page 1 (sensor configs, interrupts, unique id) is reached through PAGE_ID
and refused while streaming.

#### Bno055Device.bridgeInfo

```java
public Bno055.Bno055Info bridgeInfo()
```

RPT_BNO_INFO: chip ids, sensor firmware revision, bridge counters. Safe while streaming.

#### Bno055Device.isAlive

```java
public boolean isAlive()
```

True when the bridge passed the chip-id handshake and the sensor answers with the BNO055 ids.

#### Bno055Device.resetSensor

```java
public void resetSensor()
```

Hardware reset through nRESET (the bridge answers after the ~0.5 s boot handshake). Stops a
stream; the sensor returns in CONFIG with power-on units and no calibration —
`configure` again, or `restoreConfiguration()`.

#### Bno055Device.readRegisters

```java
public byte[] readRegisters(int addr, int length, int page)
```

Read `length` bytes at `addr` on `page` (128-byte transfers). Page 1 is refused while streaming.

#### Bno055Device.readRegisters

```java
public byte[] readRegisters(int addr, int length)
```

#### Bno055Device.writeRegisters

```java
public void writeRegisters(int addr, byte[] data, int page)
```

Write at `addr` on `page`. Most configuration registers only take writes in CONFIG
mode (the sensor ignores the rest); the typed setters handle that.

#### Bno055Device.writeRegisters

```java
public void writeRegisters(int addr, byte[] data)
```

#### Bno055Device.readRegister

```java
public int readRegister(int addr, int page)
```

#### Bno055Device.readRegister

```java
public int readRegister(int addr)
```

#### Bno055Device.writeRegister

```java
public void writeRegister(int addr, int value, int page)
```

#### Bno055Device.writeRegister

```java
public void writeRegister(int addr, int value)
```

#### Bno055Device.getOperationMode

```java
public OprMode getOperationMode()
```

#### Bno055Device.setOperationMode

```java
public void setOperationMode(OprMode mode)
```

Switch OPR_MODE and wait out the switching time; into a fusion mode also wait (up to 1 s) for
the fusion outputs. The sensor only switches between CONFIG and another mode, so a switch
between two operating modes goes through CONFIG.

#### Bno055Device.getPowerMode

```java
public PwrMode getPowerMode()
```

#### Bno055Device.setPowerMode

```java
public void setPowerMode(PwrMode mode)
```

Normal / low power / suspend, written in CONFIG with the operating mode restored after. A
suspended chip ignores OPR_MODE writes, so the mode is kept here and put back on wake-up (NDOF
when the chip was already asleep at connect, contract 13 §4.6).

#### Bno055Device.getUnits

```java
public Units getUnits()
```

#### Bno055Device.setUnits

```java
public void setUnits(Units units)
```

#### Bno055Device.getAxisRemap

```java
public AxisRemap getAxisRemap()
```

#### Bno055Device.setAxisRemap

```java
public void setAxisRemap(AxisRemap remap)
```

Remap the output axes for the board's mounting (`AxisRemap#placement` gives the datasheet
placements P0..P7; P1 is the default).

#### Bno055Device.getTemperatureSource

```java
public TempSource getTemperatureSource()
```

#### Bno055Device.setTemperatureSource

```java
public void setTemperatureSource(TempSource source)
```

#### Bno055Device.configure

```java
public void configure(OprMode mode, @Nullable Units units, @Nullable AxisRemap axisRemap, @Nullable CalibrationProfile calibration)
```

The usual session setup: CONFIG → units → axis remap → calibration profile → `mode`; in a
fusion mode it returns once the fusion outputs are live (~70 ms). Remembered for
`restoreConfiguration()`. `units` null means the power-on units; `axisRemap`
and `calibration` null leave the sensor's.

#### Bno055Device.configure

```java
public void configure(OprMode mode, @Nullable Units units)
```

#### Bno055Device.configure

```java
public void configure(OprMode mode)
```

#### Bno055Device.configure

```java
public void configure()
```

NDOF with the power-on units.

#### Bno055Device.restoreConfiguration

```java
public void restoreConfiguration()
```

Re-apply the last `configure` — after `resetSensor()`, or when
`bridgeInfo().sensorResets()` rose (bus recovery pulses nRESET). A running stream keeps
running.

#### Bno055Device.systemStatus

```java
public SystemStatus systemStatus()
```

ST_RESULT, SYS_CLK_STATUS, SYS_STATUS, SYS_ERR.

#### Bno055Device.selfTest

```java
public SystemStatus selfTest()
```

The built-in self-test (datasheet §3.9.2), in CONFIG, ~400 ms; the operating mode is restored
after. Not while streaming.

#### Bno055Device.calibrationStatus

```java
public CalibStatus calibrationStatus()
```

CALIB_STAT: 0..3 per sensor; in NDOF the sensor calibrates in the background.

#### Bno055Device.readCalibrationProfile

```java
public CalibrationProfile readCalibrationProfile()
```

Offsets and radii (0x55..0x6A), only readable in CONFIG: the driver switches there and back.

#### Bno055Device.writeCalibrationProfile

```java
public void writeCalibrationProfile(CalibrationProfile profile)
```

Restore a stored profile (datasheet §3.11.5). A starting point, not a lock: the background
calibration refines it once fusion resumes.

#### Bno055Device.getSicMatrix

```java
public int[] getSicMatrix()
```

Soft-iron compensation matrix, 9 × i16 row-major, 1.0 = 16384.

#### Bno055Device.setSicMatrix

```java
public void setSicMatrix(int @Nullable [] matrix)
```

`matrix` null writes the identity.

#### Bno055Device.getAccelConfig

```java
public AccelConfig getAccelConfig()
```

#### Bno055Device.setAccelConfig

```java
public void setAccelConfig(AccelConfig config)
```

Accelerometer range / bandwidth / power; fusion modes override it.

#### Bno055Device.getGyroConfig

```java
public GyroConfig getGyroConfig()
```

#### Bno055Device.setGyroConfig

```java
public void setGyroConfig(GyroConfig config)
```

#### Bno055Device.getMagConfig

```java
public MagConfig getMagConfig()
```

#### Bno055Device.setMagConfig

```java
public void setMagConfig(MagConfig config)
```

#### Bno055Device.uniqueId

```java
public byte[] uniqueId()
```

The chip's 16-byte unique id (page 1, 0x50..0x5F).

#### Bno055Device.getInterruptEnable

```java
public int getInterruptEnable()
```

#### Bno055Device.setInterruptEnable

```java
public void setInterruptEnable(int mask)
```

INT_EN: which interrupt engines run.

#### Bno055Device.getInterruptMask

```java
public int getInterruptMask()
```

#### Bno055Device.setInterruptMask

```java
public void setInterruptMask(int mask)
```

INT_MSK: which enabled interrupts drive the INT pin.

#### Bno055Device.setInterruptSetting

```java
public void setInterruptSetting(int register, int value)
```

One motion-interrupt setting register (page 1, 0x11..0x1F), as a raw byte. Not while streaming.

#### Bno055Device.readInterruptStatus

```java
public int readInterruptStatus()
```

INT_STA — which interrupts fired. Clears on read.

#### Bno055Device.clearInterrupt

```java
public void clearInterrupt()
```

SYS_TRIGGER RST_INT: reset the interrupt status bits and the INT pin.

#### Bno055Device.readSample

```java
public Bno055Sample readSample(int @Nullable [] block)
```

Poll one register block `{addr, length}` (null: the full 46 bytes 0x08..0x35) and decode
it. Works alongside a stream.

#### Bno055Device.readSample

```java
public Bno055Sample readSample()
```

#### Bno055Device.readQuaternion

```java
public double[] readQuaternion()
```

(w, x, y, z) — the cheapest orientation read (8 bytes).

#### Bno055Device.startStream

```java
public void startStream(int periodMs, int @Nullable [] block, int trigger)
```

Arm the bridge to read `block` (`{addr, length}`, null: the full block) every
`periodMs` and push it. Fusion runs at 100 Hz, so 10 ms is the useful floor.
`Bno055#TRIGGER_INT` reads on the INT edge, `periodMs` then a missed-edge watchdog
(0 = none). Replaces a running stream.

#### Bno055Device.startStream

```java
public void startStream(int periodMs, int @Nullable [] block)
```

#### Bno055Device.startStream

```java
public void startStream(int periodMs)
```

#### Bno055Device.startStream

```java
public void startStream()
```

The full block every 10 ms.

#### Bno055Device.stopStream

```java
public void stopStream()
```

#### Bno055Device.streaming

```java
public boolean streaming()
```

#### Bno055Device.samples

```java
public SensorStream<Bno055Sample> samples()
```

The stream of decoded samples (contract 07 §3): `samples().on(cb)` subscribes (reader
thread; don't block), `samples().subscribe(capacity)` queues (bounded, drop-oldest,
subscribed when it returns), `samples().next(timeout)` waits for one; `parseErrors()` counts the stream reports that did not decode (a short block).

### Bno055Sample

```java
public record Bno055Sample(long timestampUs, int addr, byte[] raw, Bno055Regs.Units units, double @Nullable [] accel, double @Nullable [] mag, double @Nullable [] gyro, double @Nullable [] euler, double @Nullable [] quaternion, double @Nullable [] linearAccel, double @Nullable [] gravity, @Nullable Double temperature, Bno055Regs.@Nullable CalibStatus calibration, @Nullable HostTime hostTime)
```

One decoded BNO055 register block (streamed or polled). A channel is null when the block did not
cover it; values are scaled by `units`, the units in effect when the stream started. Euler
is (heading, roll, pitch), the quaternion (w, x, y, z); linear acceleration and gravity are always
m/s². In non-fusion modes the fusion outputs read zero; in CONFIG everything does.

`hostTime` is when it was taken, on the clock `DepzDevice#hostNowUs` reads (contract 07
§3 "Host time"); null: not known.

#### Bno055Sample.decode

```java
public static Bno055Sample decode(long timestampUs, int addr, byte[] data, Bno055Regs.Units units)
```

Decode `data` read at `addr` with `units`.

### Bno055

```java
public final class Bno055
```

BNO055 register-bridge wire codecs, protocol v0.10
(contract 13 §2–§3).

The firmware (`APP_BNO055`) is a thin register bridge: the MCU owns
the I2C bus (sensor at 7-bit 0x28, 400 kHz fixed), the nRESET/INT pins and one
streaming loop. Everything else — operating mode, units, axis remap,
calibration, decoding — is host logic expressed as register access
(`ai.depz.sensor.sensors.bno055.Bno055Regs`). Mirrors
`depz_sensor_sdk/protocol/bno055.py` 1:1.

#### Bno055.XFER_MAX *(field)*

```java
public static final int XFER_MAX = 128
```

Max bytes per READ_REG / WRITE_REG / streamed block; `addr + len ≤ 0x100`.

#### Bno055.INFO_SIZE *(field)*

```java
public static final int INFO_SIZE = 38
```

RPT_BNO_INFO payload size.

#### Bno055.TRIGGER_TIMER *(field)*

```java
public static final int TRIGGER_TIMER = 0
```

BNO_START_STREAM trigger: read every `period_ms` (the only data trigger on SW rev 03.11).

#### Bno055.TRIGGER_INT *(field)*

```java
public static final int TRIGGER_INT = 1
```

BNO_START_STREAM trigger: read on the INT rising edge; `period_ms` is a missed-edge watchdog.

#### Bno055.RESET_TIMEOUT_S *(field)*

```java
public static final double RESET_TIMEOUT_S
```

BNO_RESET answers after the sensor's ~0.5 s boot handshake.

#### Bno055.EXPECTED_CHIP_ID *(field)*

```java
public static final int EXPECTED_CHIP_ID = 0xA0
```

Identity registers 0x00..0x03 of a healthy BNO055.

#### Bno055.EXPECTED_ACC_ID *(field)*

```java
public static final int EXPECTED_ACC_ID = 0xFB
```

#### Bno055.EXPECTED_MAG_ID *(field)*

```java
public static final int EXPECTED_MAG_ID = 0x32
```

#### Bno055.EXPECTED_GYR_ID *(field)*

```java
public static final int EXPECTED_GYR_ID = 0x0F
```

#### Bno055.I2C_ERROR_NAMES *(field)*

```java
public static final List<String> I2C_ERROR_NAMES
```

`last_i2c_error` values in RPT_BNO_INFO, indexed by code.

#### Bno055.TIMER_PERIOD_MIN_MS *(field)*

```java
public static final int TIMER_PERIOD_MIN_MS = 1
```

BNO_START_STREAM TIMER period limits, ms (contract 13 §2).

#### Bno055.TIMER_PERIOD_MAX_MS *(field)*

```java
public static final int TIMER_PERIOD_MAX_MS = 60000
```

#### Bno055.packReadReg

```java
public static byte[] packReadReg(int addr, int len)
```

BNO_READ_REG payload `addr u8, len u8` with the transfer limit of contract 13 §1:
`len` 1..128 and `addr + len <= 0x100`, else IllegalArgumentException.

#### Bno055.packWriteReg

```java
public static byte[] packWriteReg(int addr, byte[] data)
```

BNO_WRITE_REG payload: `addr u8, data[1..128]` with `addr + N <= 0x100`, else IllegalArgumentException.

#### Bno055.packStartStream

```java
public static byte[] packStartStream(int trigger, int addr, int len, int periodMs)
```

BNO_START_STREAM payload `trigger u8, addr u8, len u8, period_ms u16`. With the TIMER
trigger the period is 1..60000 ms (contract 13 §2), else IllegalArgumentException; with INT it
is the missed-edge watchdog and 0 disables it. Replaces any running stream.

### Bno055.Bno055Cmd

```java
public enum Bno055Cmd
```

#### Bno055.Bno055Cmd — constants

`READ_REG`(0x32), `WRITE_REG`(0x33), `RESET`(0x34), `START_STREAM`(0x35), `STOP_STREAM`(0x36), `GET_INFO`(0x37)

#### Bno055.Bno055Cmd.value *(field)*

```java
public final int value
```

### Bno055.Bno055Rpt

```java
public enum Bno055Rpt
```

#### Bno055.Bno055Rpt — constants

`REG_DATA`(0x91), `INFO`(0x92), `STREAM`(0x93)

#### Bno055.Bno055Rpt.value *(field)*

```java
public final int value
```

### Bno055.RegData

```java
public record RegData(int cmd, long timestampUs, byte[] data)
```

RPT_BNO_REG_DATA: `cmd u8` (echoed READ_REG opcode), `timestamp_us u64`, data.

#### Bno055.RegData.unpack

```java
public static RegData unpack(byte[] p)
```

### Bno055.StreamData

```java
public record StreamData(long timestampUs, int addr, int len, byte[] data)
```

RPT_BNO_REG_STREAM — one streamed register block. `addr`/`len`
echo the stream configuration so each report is self-describing;
`timestampUs` is the trigger time (timer expiry or INT edge).

#### Bno055.StreamData.unpack

```java
public static StreamData unpack(byte[] p)
```

Rejects a payload shorter than its header or than the `len` data bytes it announces.

### Bno055.Bno055Info

```java
public record Bno055Info(int i2cAddr, int chipId, int accId, int magId, int gyrId, int swRev, int blRev, int initialized, int intLevel, long intEdges, int readMinUs, int readMaxUs, int readAvgUs, long txDropped, long i2cErrors, long slotsSkipped, int busRecoveries, int lastI2cError, int sensorResets, int loopMaxUs)
```

RPT_BNO_INFO (38-byte LE payload `<BBBBBHBBBIHHHIIIHBBH`) — sensor
identity (registers 0x00..0x06) plus bridge diagnostics. Counters wrap
silently; watch increments. `read*Us`, `slotsSkipped` and
`loopMaxUs` reset at START_STREAM, `i2cErrors` at every
successful reset handshake. A rising `sensorResets` means the bridge
pulsed nRESET to recover the bus: the sensor is back in CONFIG and the host
must restore its configuration.
`swRev` is BCD (`0x0311` = 03.11).

#### Bno055.Bno055Info.unpack

```java
public static Bno055Info unpack(byte[] p)
```

#### Bno055.Bno055Info.idsOk

```java
public boolean idsOk()
```

All four identity registers hold the healthy BNO055 values.

#### Bno055.Bno055Info.swRevText

```java
public String swRevText()
```

Sensor firmware revision as Bosch writes it: 0x0311 → "03.11".

### Bno055Regs

```java
public final class Bno055Regs
```

BNO055 register map and the pure codecs every SDK shares
(contract 13 §4, Bosch BST-BNO055-DS000 rev 1.8) — the
"base" every SDK implements. Mirrors `depz_sensor_sdk/bno055/regs.py` 1:1.

Nothing here touches the wire: these functions turn register bytes into
values and back, so they are what the shared golden vectors pin. Scaling
raw integers to physical units is `raw / LSB` with the LSB constants of
`Units` and the fixed `MAG_LSB` / `QUAT_LSB` /
`FUSION_ACCEL_LSB`.

The live driver over the bridge (mode switching, boot / fusion-start polls,
page discipline, self-test) is `ai.depz.sensor.devices.Bno055Device`.

#### Bno055Regs.MODE_SWITCH_FROM_CONFIG_MS *(field)*

```java
public static final int MODE_SWITCH_FROM_CONFIG_MS = 10
```

Settle time after an OPR_MODE write out of CONFIG (datasheet: 7 ms).

#### Bno055Regs.MODE_SWITCH_TO_CONFIG_MS *(field)*

```java
public static final int MODE_SWITCH_TO_CONFIG_MS = 25
```

Settle time after an OPR_MODE write into CONFIG (datasheet: 19 ms).

#### Bno055Regs.SELF_TEST_TIME_MS *(field)*

```java
public static final int SELF_TEST_TIME_MS = 450
```

The built-in self-test runs ~400 ms (datasheet §3.9.2).

#### Bno055Regs.SYS_STATUS_BOOTING *(field)*

```java
public static final java.util.List<Integer> SYS_STATUS_BOOTING
```

SYS_STATUS values of a sensor still booting (initializing, self-test).

#### Bno055Regs.BOOT_SETTLE_TIMEOUT_MS *(field)*

```java
public static final int BOOT_SETTLE_TIMEOUT_MS = 1000
```

#### Bno055Regs.STUCK_SELF_TEST_POLLS *(field)*

```java
public static final int STUCK_SELF_TEST_POLLS = 20
```

SYS_STATUS 4 polls in a row taken as the leftover of a self-test run in CONFIG, not POST.

#### Bno055Regs.FUSION_START_TIMEOUT_MS *(field)*

```java
public static final int FUSION_START_TIMEOUT_MS = 1000
```

After CONFIG → a fusion mode the fusion outputs read zero for ~70 ms.

#### Bno055Regs.SYS_STATUS_NAMES *(field)*

```java
public static final Map<Integer, String> SYS_STATUS_NAMES
```

#### Bno055Regs.SYS_ERR_NAMES *(field)*

```java
public static final Map<Integer, String> SYS_ERR_NAMES
```

#### Bno055Regs.isInterruptSettingReg

```java
public static boolean isInterruptSettingReg(int register)
```

Page-1 motion-interrupt setting registers (thresholds, durations, axis selects).

#### Bno055Regs.REG_CHIP_ID *(field)*

```java
public static final int REG_CHIP_ID = 0x00
```

#### Bno055Regs.REG_PAGE_ID *(field)*

```java
public static final int REG_PAGE_ID = 0x07
```

#### Bno055Regs.REG_ACC_DATA *(field)*

```java
public static final int REG_ACC_DATA = 0x08
```

#### Bno055Regs.REG_MAG_DATA *(field)*

```java
public static final int REG_MAG_DATA = 0x0E
```

#### Bno055Regs.REG_GYR_DATA *(field)*

```java
public static final int REG_GYR_DATA = 0x14
```

#### Bno055Regs.REG_EUL_DATA *(field)*

```java
public static final int REG_EUL_DATA = 0x1A
```

#### Bno055Regs.REG_QUA_DATA *(field)*

```java
public static final int REG_QUA_DATA = 0x20
```

#### Bno055Regs.REG_LIA_DATA *(field)*

```java
public static final int REG_LIA_DATA = 0x28
```

#### Bno055Regs.REG_GRV_DATA *(field)*

```java
public static final int REG_GRV_DATA = 0x2E
```

#### Bno055Regs.REG_TEMP *(field)*

```java
public static final int REG_TEMP = 0x34
```

#### Bno055Regs.REG_CALIB_STAT *(field)*

```java
public static final int REG_CALIB_STAT = 0x35
```

#### Bno055Regs.REG_ST_RESULT *(field)*

```java
public static final int REG_ST_RESULT = 0x36
```

#### Bno055Regs.REG_INT_STA *(field)*

```java
public static final int REG_INT_STA = 0x37
```

Clear-on-read — never part of a routine block read.

#### Bno055Regs.REG_SYS_CLK_STATUS *(field)*

```java
public static final int REG_SYS_CLK_STATUS = 0x38
```

#### Bno055Regs.REG_SYS_STATUS *(field)*

```java
public static final int REG_SYS_STATUS = 0x39
```

#### Bno055Regs.REG_SYS_ERR *(field)*

```java
public static final int REG_SYS_ERR = 0x3A
```

#### Bno055Regs.REG_UNIT_SEL *(field)*

```java
public static final int REG_UNIT_SEL = 0x3B
```

#### Bno055Regs.REG_OPR_MODE *(field)*

```java
public static final int REG_OPR_MODE = 0x3D
```

#### Bno055Regs.REG_PWR_MODE *(field)*

```java
public static final int REG_PWR_MODE = 0x3E
```

#### Bno055Regs.REG_SYS_TRIGGER *(field)*

```java
public static final int REG_SYS_TRIGGER = 0x3F
```

#### Bno055Regs.REG_TEMP_SOURCE *(field)*

```java
public static final int REG_TEMP_SOURCE = 0x40
```

#### Bno055Regs.REG_AXIS_MAP_CONFIG *(field)*

```java
public static final int REG_AXIS_MAP_CONFIG = 0x41
```

#### Bno055Regs.REG_AXIS_MAP_SIGN *(field)*

```java
public static final int REG_AXIS_MAP_SIGN = 0x42
```

#### Bno055Regs.REG_SIC_MATRIX *(field)*

```java
public static final int REG_SIC_MATRIX = 0x43
```

9 × i16, row-major, 1.0 = 16384.

#### Bno055Regs.REG_CALIB_PROFILE *(field)*

```java
public static final int REG_CALIB_PROFILE = 0x55
```

acc/mag/gyr offsets + acc/mag radius, {@value #CALIB_PROFILE_LEN} bytes.

#### Bno055Regs.CALIB_PROFILE_LEN *(field)*

```java
public static final int CALIB_PROFILE_LEN = 22
```

#### Bno055Regs.REG1_ACC_CONFIG *(field)*

```java
public static final int REG1_ACC_CONFIG = 0x08
```

#### Bno055Regs.REG1_MAG_CONFIG *(field)*

```java
public static final int REG1_MAG_CONFIG = 0x09
```

#### Bno055Regs.REG1_GYR_CONFIG_0 *(field)*

```java
public static final int REG1_GYR_CONFIG_0 = 0x0A
```

#### Bno055Regs.REG1_GYR_CONFIG_1 *(field)*

```java
public static final int REG1_GYR_CONFIG_1 = 0x0B
```

#### Bno055Regs.REG1_ACC_SLEEP_CONFIG *(field)*

```java
public static final int REG1_ACC_SLEEP_CONFIG = 0x0C
```

#### Bno055Regs.REG1_GYR_SLEEP_CONFIG *(field)*

```java
public static final int REG1_GYR_SLEEP_CONFIG = 0x0D
```

#### Bno055Regs.REG1_INT_MSK *(field)*

```java
public static final int REG1_INT_MSK = 0x0F
```

#### Bno055Regs.REG1_INT_EN *(field)*

```java
public static final int REG1_INT_EN = 0x10
```

#### Bno055Regs.REG1_ACC_AM_THRES *(field)*

```java
public static final int REG1_ACC_AM_THRES = 0x11
```

Page-1 0x11..0x1F are the motion-interrupt settings, written raw.

#### Bno055Regs.REG1_GYR_AM_SET *(field)*

```java
public static final int REG1_GYR_AM_SET = 0x1F
```

#### Bno055Regs.REG1_UNIQUE_ID *(field)*

```java
public static final int REG1_UNIQUE_ID = 0x50
```

#### Bno055Regs.UNIQUE_ID_LEN *(field)*

```java
public static final int UNIQUE_ID_LEN = 16
```

#### Bno055Regs.FULL_BLOCK_ADDR *(field)*

```java
public static final int FULL_BLOCK_ADDR
```

The block that carries every output channel: 0x08 (ACC_DATA_X_LSB) … 0x35 (CALIB_STAT).

#### Bno055Regs.FULL_BLOCK_LEN *(field)*

```java
public static final int FULL_BLOCK_LEN
```

#### Bno055Regs.QUAT_BLOCK_ADDR *(field)*

```java
public static final int QUAT_BLOCK_ADDR
```

Quaternion only — the cheapest orientation read (8 bytes, ~1.2 ms of bus).

#### Bno055Regs.QUAT_BLOCK_LEN *(field)*

```java
public static final int QUAT_BLOCK_LEN = 8
```

#### Bno055Regs.SYS_TRIGGER_SELF_TEST *(field)*

```java
public static final int SYS_TRIGGER_SELF_TEST = 0x01
```

#### Bno055Regs.SYS_TRIGGER_RST_SYS *(field)*

```java
public static final int SYS_TRIGGER_RST_SYS = 0x20
```

#### Bno055Regs.SYS_TRIGGER_RST_INT *(field)*

```java
public static final int SYS_TRIGGER_RST_INT = 0x40
```

#### Bno055Regs.SYS_TRIGGER_CLK_SEL *(field)*

```java
public static final int SYS_TRIGGER_CLK_SEL = 0x80
```

#### Bno055Regs.INT_ACC_BSX_DRDY *(field)*

```java
public static final int INT_ACC_BSX_DRDY = 0x01
```

#### Bno055Regs.INT_MAG_DRDY *(field)*

```java
public static final int INT_MAG_DRDY = 0x02
```

#### Bno055Regs.INT_GYR_AM *(field)*

```java
public static final int INT_GYR_AM = 0x04
```

#### Bno055Regs.INT_GYR_HIGH_RATE *(field)*

```java
public static final int INT_GYR_HIGH_RATE = 0x08
```

#### Bno055Regs.INT_GYR_DRDY *(field)*

```java
public static final int INT_GYR_DRDY = 0x10
```

#### Bno055Regs.INT_ACC_HIGH_G *(field)*

```java
public static final int INT_ACC_HIGH_G = 0x20
```

#### Bno055Regs.INT_ACC_AM *(field)*

```java
public static final int INT_ACC_AM = 0x40
```

#### Bno055Regs.INT_ACC_NM *(field)*

```java
public static final int INT_ACC_NM = 0x80
```

#### Bno055Regs.ST_ACC *(field)*

```java
public static final int ST_ACC = 0x01
```

#### Bno055Regs.ST_MAG *(field)*

```java
public static final int ST_MAG = 0x02
```

#### Bno055Regs.ST_GYR *(field)*

```java
public static final int ST_GYR = 0x04
```

#### Bno055Regs.ST_MCU *(field)*

```java
public static final int ST_MCU = 0x08
```

#### Bno055Regs.EXPECTED_SELF_TEST *(field)*

```java
public static final int EXPECTED_SELF_TEST
```

#### Bno055Regs.UNIT_ACC_MG *(field)*

```java
public static final int UNIT_ACC_MG = 0x01
```

#### Bno055Regs.UNIT_GYR_RPS *(field)*

```java
public static final int UNIT_GYR_RPS = 0x02
```

#### Bno055Regs.UNIT_EUL_RAD *(field)*

```java
public static final int UNIT_EUL_RAD = 0x04
```

#### Bno055Regs.UNIT_TEMP_F *(field)*

```java
public static final int UNIT_TEMP_F = 0x10
```

#### Bno055Regs.UNIT_ORI_ANDROID *(field)*

```java
public static final int UNIT_ORI_ANDROID = 0x80
```

#### Bno055Regs.MAG_LSB *(field)*

```java
public static final double MAG_LSB
```

µT, not selectable.

#### Bno055Regs.QUAT_LSB *(field)*

```java
public static final double QUAT_LSB
```

2^14, unit-less.

#### Bno055Regs.FUSION_ACCEL_LSB *(field)*

```java
public static final double FUSION_ACCEL_LSB
```

Linear acceleration and gravity ignore the ACC_Unit bit: always m/s² at
100 LSB — measured on SW rev 03.11 (datasheet Tables 3-33/3-35 claim mg).

#### Bno055Regs.SIC_IDENTITY *(field)*

```java
public static final List<Integer> SIC_IDENTITY
```

Soft-iron matrix identity, 1.0 = 16384.

#### Bno055Regs.packSicMatrix

```java
public static byte[] packSicMatrix(int[] m)
```

Soft-iron matrix, 9 × i16 row-major, 1.0 = 16384 (datasheet §3.11.4).

#### Bno055Regs.unpackSicMatrix

```java
public static int[] unpackSicMatrix(byte[] data)
```

#### Bno055Regs.AXIS_X *(field)*

```java
public static final int AXIS_X = 0
```

#### Bno055Regs.AXIS_Y *(field)*

```java
public static final int AXIS_Y = 1
```

#### Bno055Regs.AXIS_Z *(field)*

```java
public static final int AXIS_Z = 2
```

#### Bno055Regs.PLACEMENTS *(field)*

```java
public static final Map<String, List<Integer>> PLACEMENTS
```

Datasheet §3.4: placement → `{AXIS_MAP_CONFIG, AXIS_MAP_SIGN}`, P0..P7 in order.

#### Bno055Regs.ACC_RANGE_G *(field)*

```java
public static final List<Integer> ACC_RANGE_G
```

#### Bno055Regs.ACC_BANDWIDTH_HZ *(field)*

```java
public static final List<Double> ACC_BANDWIDTH_HZ
```

#### Bno055Regs.ACC_POWER_NAMES *(field)*

```java
public static final List<String> ACC_POWER_NAMES
```

#### Bno055Regs.GYR_RANGE_DPS *(field)*

```java
public static final List<Integer> GYR_RANGE_DPS
```

#### Bno055Regs.GYR_BANDWIDTH_HZ *(field)*

```java
public static final List<Integer> GYR_BANDWIDTH_HZ
```

#### Bno055Regs.GYR_POWER_NAMES *(field)*

```java
public static final List<String> GYR_POWER_NAMES
```

#### Bno055Regs.MAG_RATE_HZ *(field)*

```java
public static final List<Integer> MAG_RATE_HZ
```

#### Bno055Regs.MAG_OPR_NAMES *(field)*

```java
public static final List<String> MAG_OPR_NAMES
```

#### Bno055Regs.MAG_POWER_NAMES *(field)*

```java
public static final List<String> MAG_POWER_NAMES
```

#### Bno055Regs.decodeBlock

```java
public static RawBlock decodeBlock(int addr, byte[] data)
```

Unpack whatever channels the register window starting at `addr`
holds. `addr` is a register address (0..255); anything else is
rejected with `IllegalArgumentException`.

### Bno055Regs.SystemStatus

```java
public record SystemStatus(int selfTest, int clkStatus, int status, int error)
```

ST_RESULT (0x36) + SYS_CLK_STATUS / SYS_STATUS / SYS_ERR (0x38..0x3A); INT_STA (0x37) sits
in between and clears on read, so it is not read.

#### Bno055Regs.SystemStatus.statusText

```java
public String statusText()
```

#### Bno055Regs.SystemStatus.errorText

```java
public String errorText()
```

Meaningful when `status()` is 1 (system error).

#### Bno055Regs.SystemStatus.selfTestPassed

```java
public boolean selfTestPassed()
```

### Bno055Regs.OprMode

```java
public enum OprMode
```

OPR_MODE (0x3D) bits 3:0 (the register reads back 0x10 after reset — mask).

#### Bno055Regs.OprMode — constants

`CONFIG`(0x00), `ACCONLY`(0x01), `MAGONLY`(0x02), `GYROONLY`(0x03), `ACCMAG`(0x04), `ACCGYRO`(0x05), `MAGGYRO`(0x06), `AMG`(0x07), `IMU`(0x08), `COMPASS`(0x09), `M4G`(0x0A), `NDOF_FMC_OFF`(0x0B), `NDOF`(0x0C)

#### Bno055Regs.OprMode.value *(field)*

```java
public final int value
```

#### Bno055Regs.OprMode.isFusion

```java
public boolean isFusion()
```

### Bno055Regs.PwrMode

```java
public enum PwrMode
```

PWR_MODE (0x3E) bits 1:0.

#### Bno055Regs.PwrMode — constants

`NORMAL`(0x00), `LOW_POWER`(0x01), `SUSPEND`(0x02)

#### Bno055Regs.PwrMode.value *(field)*

```java
public final int value
```

### Bno055Regs.TempSource

```java
public enum TempSource
```

TEMP_SOURCE (0x40) bits 1:0.

#### Bno055Regs.TempSource — constants

`ACCEL`(0x00), `GYRO`(0x01)

#### Bno055Regs.TempSource.value *(field)*

```java
public final int value
```

### Bno055Regs.Units

```java
public record Units(boolean accelMg, boolean gyroRps, boolean eulerRad, boolean tempF, boolean android)
```

Output units. The SDK default (`DEFAULT`, UNIT_SEL = 0x00) is m/s²,
dps, degrees, °C, Windows orientation. The sensor's own power-on value is
0x80 (Android), so a fresh sensor must be told. Unknown bits are dropped.

#### Bno055Regs.Units.DEFAULT *(field)*

```java
public static final Units DEFAULT
```

#### Bno055Regs.Units.of

```java
public static Units of(boolean accelMg, boolean gyroRps, boolean eulerRad, boolean tempF, boolean android)
```

Build one: the path that survives a component appended after 1.0 (contract 07 §5).

#### Bno055Regs.Units.pack

```java
public int pack()
```

#### Bno055Regs.Units.unpack

```java
public static Units unpack(int value)
```

`value`: the UNIT_SEL register byte (outside 0..255 → IllegalArgumentException).

#### Bno055Regs.Units.accelLsb

```java
public double accelLsb()
```

ACC_DATA LSB: 1 per mg, else 100 per m/s² (LIA/GRV use `FUSION_ACCEL_LSB`).

#### Bno055Regs.Units.gyroLsb

```java
public double gyroLsb()
```

Angular-rate LSB: 900 per rad/s, else 16 per dps.

#### Bno055Regs.Units.eulerLsb

```java
public double eulerLsb()
```

Euler LSB: 900 per radian, else 16 per degree.

#### Bno055Regs.Units.tempLsb

```java
public double tempLsb()
```

Temperature LSB: 1 LSB = 2 °F (0.5 LSB/°F), else 1 LSB = 1 °C.

### Bno055Regs.CalibStatus

```java
public record CalibStatus(int system, int gyro, int accel, int mag)
```

CALIB_STAT (0x35) `sys<7:6> gyr<5:4> acc<3:2> mag<1:0>`: 0 = not calibrated … 3 = fully.

#### Bno055Regs.CalibStatus.unpack

```java
public static CalibStatus unpack(int value)
```

`value`: the CALIB_STAT register byte (outside 0..255 → IllegalArgumentException).

#### Bno055Regs.CalibStatus.pack

```java
public int pack()
```

#### Bno055Regs.CalibStatus.fullyCalibrated

```java
public boolean fullyCalibrated()
```

### Bno055Regs.CalibrationProfile

```java
public record CalibrationProfile(int[] accelOffset, int[] magOffset, int[] gyroOffset, int accelRadius, int magRadius)
```

Sensor offsets and radii, registers 0x55..0x6A (22 bytes, 11 × i16 LE:
acc_offset xyz, mag_offset xyz, gyr_offset xyz, acc_radius, mag_radius).
Readable and writable only in CONFIG; write all 22 bytes in one transfer
(the sensor latches each group on its MSB). Offsets are in sensor LSB and do
not depend on UNIT_SEL.

#### Bno055Regs.CalibrationProfile.of

```java
public static CalibrationProfile of(int[] accelOffset, int[] magOffset, int[] gyroOffset, int accelRadius, int magRadius)
```

Build one: the path that survives a component appended after 1.0 (contract 07 §5).

#### Bno055Regs.CalibrationProfile.pack

```java
public byte[] pack()
```

#### Bno055Regs.CalibrationProfile.unpack

```java
public static CalibrationProfile unpack(byte[] data)
```

Throws `IllegalArgumentException` unless `data` is exactly 22 bytes.

### Bno055Regs.AxisRemap

```java
public record AxisRemap(int x, int y, int z, boolean xNegative, boolean yNegative, boolean zNegative)
```

Which chip axis feeds each output axis, and its sign. `x = AXIS_Y`
means "output X is the chip's Y axis". `AXIS_MAP_CONFIG = z<5:4>
y<3:2> x<1:0>`, `AXIS_MAP_SIGN = x 2, y 1, z 0` (1 = negative).

#### Bno055Regs.AxisRemap.DEFAULT *(field)*

```java
public static final AxisRemap DEFAULT
```

P1, the power-on mapping.

#### Bno055Regs.AxisRemap.of

```java
public static AxisRemap of(int x, int y, int z, boolean xNegative, boolean yNegative, boolean zNegative)
```

Build one: the path that survives a component appended after 1.0 (contract 07 §5).

#### Bno055Regs.AxisRemap.pack

```java
public int[] pack()
```

→ `{AXIS_MAP_CONFIG, AXIS_MAP_SIGN}`. The sensor keeps its old
mapping when given one that uses an axis twice, so this refuses it up
front with `IllegalArgumentException`.

#### Bno055Regs.AxisRemap.unpack

```java
public static AxisRemap unpack(int config, int sign)
```

The two register bytes (each outside 0..255 → IllegalArgumentException).

#### Bno055Regs.AxisRemap.placement

```java
public static AxisRemap placement(String name)
```

Datasheet §3.4 mounting presets P0..P7 (case-insensitive; P1 is the
default); throws `IllegalArgumentException` for another name.

### Bno055Regs.AccelConfig

```java
public record AccelConfig(int range, int bandwidth, int power)
```

ACC_CONFIG (page 1, 0x08) as register codes `range<1:0>
bandwidth<4:2> power<7:5>`: `range` indexes `ACC_RANGE_G`,
`bandwidth` `ACC_BANDWIDTH_HZ`, `power`
`ACC_POWER_NAMES`. Power-on value 0x0D = ±4 g, 62.5 Hz, normal.

#### Bno055Regs.AccelConfig.DEFAULT *(field)*

```java
public static final AccelConfig DEFAULT
```

#### Bno055Regs.AccelConfig.of

```java
public static AccelConfig of(int range, int bandwidth, int power)
```

Build one: the path that survives a component appended after 1.0 (contract 07 §5).

#### Bno055Regs.AccelConfig.pack

```java
public int pack()
```

#### Bno055Regs.AccelConfig.unpack

```java
public static AccelConfig unpack(int value)
```

`value`: the ACC_CONFIG register byte (outside 0..255 → IllegalArgumentException).

### Bno055Regs.GyroConfig

```java
public record GyroConfig(int range, int bandwidth, int power)
```

GYR_CONFIG_0/1 (page 1, 0x0A/0x0B), 2 bytes: `byte0 = range<2:0>
bandwidth<5:3>`, `byte1 = power<2:0>`. Indexes `GYR_RANGE_DPS`,
`GYR_BANDWIDTH_HZ`, `GYR_POWER_NAMES`. Power-on 0x38/0x00 =
2000 dps, 32 Hz, normal.

#### Bno055Regs.GyroConfig.DEFAULT *(field)*

```java
public static final GyroConfig DEFAULT
```

#### Bno055Regs.GyroConfig.of

```java
public static GyroConfig of(int range, int bandwidth, int power)
```

Build one: the path that survives a component appended after 1.0 (contract 07 §5).

#### Bno055Regs.GyroConfig.pack

```java
public byte[] pack()
```

#### Bno055Regs.GyroConfig.unpack

```java
public static GyroConfig unpack(byte[] data)
```

### Bno055Regs.MagConfig

```java
public record MagConfig(int rate, int mode, int power)
```

MAG_CONFIG (page 1, 0x09) `rate<2:0> mode<4:3> power<6:5>`: indexes
`MAG_RATE_HZ`, `MAG_OPR_NAMES`, `MAG_POWER_NAMES`.
Bit 7 is not a field: `pack(unpack(v)) == v & 0x7F`. Power-on 0x0B =
10 Hz, regular, normal.

#### Bno055Regs.MagConfig.DEFAULT *(field)*

```java
public static final MagConfig DEFAULT
```

#### Bno055Regs.MagConfig.of

```java
public static MagConfig of(int rate, int mode, int power)
```

Build one: the path that survives a component appended after 1.0 (contract 07 §5).

#### Bno055Regs.MagConfig.pack

```java
public int pack()
```

#### Bno055Regs.MagConfig.unpack

```java
public static MagConfig unpack(int value)
```

`value`: the MAG_CONFIG register byte (outside 0..255 → IllegalArgumentException).

### Bno055Regs.RawBlock

```java
public record RawBlock(int @Nullable [] accel, int @Nullable [] mag, int @Nullable [] gyro, int @Nullable [] euler, int @Nullable [] quaternion, int @Nullable [] linearAccel, int @Nullable [] gravity, @Nullable Integer temperature, @Nullable Integer calibStat)
```

Raw register values found in one block read. A channel is `null` when
the window `addr..addr+len` does not cover all of its bytes. Euler is
(heading, roll, pitch), quaternion (w, x, y, z); vectors are (x, y, z).
