# BNO055 (IMU) — API reference

The public API for the BNO055 (IMU) sensor. Transport, framing,
identity/discovery, firmware-container and dataset symbols shared
across sensors live in the [top-level API reference](../api.md).

Generated from the `///` doc-comments in the source — edit them,
not this file.

## Contents

- **BNO055 (IMU)**: [`Bno055Cmd`](#bno055cmd), [`Bno055Rpt`](#bno055rpt), [`XFER_MAX`](#xfer_max), [`TRIGGER_TIMER`](#trigger_timer), [`TRIGGER_INT`](#trigger_int), [`INFO_SIZE`](#info_size), [`I2C_ADDR`](#i2c_addr), [`EXPECTED_CHIP_ID`](#expected_chip_id), [`EXPECTED_ACC_ID`](#expected_acc_id), [`EXPECTED_MAG_ID`](#expected_mag_id), [`EXPECTED_GYR_ID`](#expected_gyr_id), [`TIMER_PERIOD_MIN_MS`](#timer_period_min_ms), [`TIMER_PERIOD_MAX_MS`](#timer_period_max_ms), [`try_pack_read_reg`](#try_pack_read_reg), [`pack_read_reg`](#pack_read_reg), [`try_pack_write_reg`](#try_pack_write_reg), [`pack_write_reg`](#pack_write_reg), [`pack_reset`](#pack_reset), [`pack_stop_stream`](#pack_stop_stream), [`pack_get_info`](#pack_get_info), [`try_pack_start_stream`](#try_pack_start_stream), [`pack_start_stream`](#pack_start_stream), [`RegData`](#regdata), [`StreamData`](#streamdata), [`Bno055Info`](#bno055info), [`REG_CHIP_ID`](#reg_chip_id), [`REG_PAGE_ID`](#reg_page_id), [`REG_ACC_DATA`](#reg_acc_data), [`REG_MAG_DATA`](#reg_mag_data), [`REG_GYR_DATA`](#reg_gyr_data), [`REG_EUL_DATA`](#reg_eul_data), [`REG_QUA_DATA`](#reg_qua_data), [`REG_LIA_DATA`](#reg_lia_data), [`REG_GRV_DATA`](#reg_grv_data), [`REG_TEMP`](#reg_temp), [`REG_CALIB_STAT`](#reg_calib_stat), [`REG_ST_RESULT`](#reg_st_result), [`REG_INT_STA`](#reg_int_sta), [`REG_SYS_CLK_STATUS`](#reg_sys_clk_status), [`REG_SYS_STATUS`](#reg_sys_status), [`REG_SYS_ERR`](#reg_sys_err), [`REG_UNIT_SEL`](#reg_unit_sel), [`REG_OPR_MODE`](#reg_opr_mode), [`REG_PWR_MODE`](#reg_pwr_mode), [`REG_SYS_TRIGGER`](#reg_sys_trigger), [`REG_TEMP_SOURCE`](#reg_temp_source), [`REG_AXIS_MAP_CONFIG`](#reg_axis_map_config), [`REG_AXIS_MAP_SIGN`](#reg_axis_map_sign), [`REG_SIC_MATRIX`](#reg_sic_matrix), [`REG_CALIB_PROFILE`](#reg_calib_profile), [`CALIB_PROFILE_LEN`](#calib_profile_len), [`REG1_ACC_CONFIG`](#reg1_acc_config), [`REG1_MAG_CONFIG`](#reg1_mag_config), [`REG1_GYR_CONFIG_0`](#reg1_gyr_config_0), [`REG1_GYR_CONFIG_1`](#reg1_gyr_config_1), [`REG1_ACC_SLEEP_CONFIG`](#reg1_acc_sleep_config), [`REG1_GYR_SLEEP_CONFIG`](#reg1_gyr_sleep_config), [`REG1_INT_MSK`](#reg1_int_msk), [`REG1_INT_EN`](#reg1_int_en), [`REG1_ACC_AM_THRES`](#reg1_acc_am_thres), [`REG1_GYR_AM_SET`](#reg1_gyr_am_set), [`REG1_UNIQUE_ID`](#reg1_unique_id), [`UNIQUE_ID_LEN`](#unique_id_len), [`FULL_BLOCK`](#full_block), [`QUAT_BLOCK`](#quat_block), [`SYS_TRIGGER_SELF_TEST`](#sys_trigger_self_test), [`SYS_TRIGGER_RST_SYS`](#sys_trigger_rst_sys), [`SYS_TRIGGER_RST_INT`](#sys_trigger_rst_int), [`SYS_TRIGGER_CLK_SEL`](#sys_trigger_clk_sel), [`INT_ACC_BSX_DRDY`](#int_acc_bsx_drdy), [`INT_MAG_DRDY`](#int_mag_drdy), [`INT_GYR_AM`](#int_gyr_am), [`INT_GYR_HIGH_RATE`](#int_gyr_high_rate), [`INT_GYR_DRDY`](#int_gyr_drdy), [`INT_ACC_HIGH_G`](#int_acc_high_g), [`INT_ACC_AM`](#int_acc_am), [`INT_ACC_NM`](#int_acc_nm), [`ST_ACC`](#st_acc), [`ST_MAG`](#st_mag), [`ST_GYR`](#st_gyr), [`ST_MCU`](#st_mcu), [`EXPECTED_SELF_TEST`](#expected_self_test), [`SYS_STATUS_BOOTING`](#sys_status_booting), [`OprMode`](#oprmode), [`PwrMode`](#pwrmode), [`TempSource`](#tempsource), [`UNIT_ACC_MG`](#unit_acc_mg), [`UNIT_GYR_RPS`](#unit_gyr_rps), [`UNIT_EUL_RAD`](#unit_eul_rad), [`UNIT_TEMP_F`](#unit_temp_f), [`UNIT_ORI_ANDROID`](#unit_ori_android), [`Units`](#units), [`MAG_LSB`](#mag_lsb), [`QUAT_LSB`](#quat_lsb), [`FUSION_ACCEL_LSB`](#fusion_accel_lsb), [`CalibStatus`](#calibstatus), [`CalibrationProfile`](#calibrationprofile), [`pack_sic_matrix`](#pack_sic_matrix), [`unpack_sic_matrix`](#unpack_sic_matrix), [`SIC_IDENTITY`](#sic_identity), [`AXIS_X`](#axis_x), [`AXIS_Y`](#axis_y), [`AXIS_Z`](#axis_z), [`AxisRemap`](#axisremap), [`PLACEMENTS`](#placements), [`ACC_RANGE_G`](#acc_range_g), [`ACC_BANDWIDTH_HZ`](#acc_bandwidth_hz), [`ACC_POWER_NAMES`](#acc_power_names), [`GYR_RANGE_DPS`](#gyr_range_dps), [`GYR_BANDWIDTH_HZ`](#gyr_bandwidth_hz), [`GYR_POWER_NAMES`](#gyr_power_names), [`MAG_RATE_HZ`](#mag_rate_hz), [`MAG_OPR_NAMES`](#mag_opr_names), [`MAG_POWER_NAMES`](#mag_power_names), [`AccelConfig`](#accelconfig), [`GyroConfig`](#gyroconfig), [`MagConfig`](#magconfig), [`RawBlock`](#rawblock), [`decode_block`](#decode_block), [`MODE_SWITCH_FROM_CONFIG`](#mode_switch_from_config), [`MODE_SWITCH_TO_CONFIG`](#mode_switch_to_config), [`SELF_TEST_TIME`](#self_test_time), [`BOOT_SETTLE_TIMEOUT`](#boot_settle_timeout), [`STUCK_SELF_TEST_POLLS`](#stuck_self_test_polls), [`FUSION_START_TIMEOUT`](#fusion_start_timeout), [`Bno055SystemStatus`](#bno055systemstatus), [`Bno055Sample`](#bno055sample), [`Bno055Device`](#bno055device)
- **Shared (re-exported from `vl53l4`)**: [`i2c_error_name`](#i2c_error_name)

## BNO055 (IMU)

### Bno055Cmd

```rust
#[non_exhaustive]
pub enum Bno055Cmd {
    ReadReg = 0x32,
    WriteReg = 0x33,
    /// Pulses nRESET and answers after the chip-ID handshake (~0.5 s; allow
    /// ≥ 1.5 s). Stops any stream.
    Reset = 0x34,
    StartStream = 0x35,
    StopStream = 0x36,
    GetInfo = 0x37,
}
```

BNO055 host→device command opcodes.

### Bno055Rpt

```rust
#[non_exhaustive]
pub enum Bno055Rpt {
    RegData = 0x91,
    Info = 0x92,
    Stream = 0x93,
}
```

BNO055 device→host report opcodes.

### XFER_MAX

```rust
pub const XFER_MAX: usize = 128;
```

Max bytes per READ_REG / WRITE_REG / streamed block; `addr + len` ≤ 0x100.

### TRIGGER_TIMER

```rust
pub const TRIGGER_TIMER: u8 = 0;
```

`BNO_START_STREAM` trigger: read every `period_ms` (1..60000) — the only
data trigger on sensor SW rev 03.11 (no data-ready interrupt there).

### TRIGGER_INT

```rust
pub const TRIGGER_INT: u8 = 1;
```

`BNO_START_STREAM` trigger: read on each INT rising edge; `period_ms` is a
missed-edge watchdog, 0 disables it. For motion interrupts.

### INFO_SIZE

```rust
pub const INFO_SIZE: usize = 38;
```

`RPT_BNO_INFO` payload size.

### I2C_ADDR

```rust
pub const I2C_ADDR: u8 = 0x28;
```

Sensor 7-bit I2C address (SA0 held low).

### EXPECTED_CHIP_ID

```rust
pub const EXPECTED_CHIP_ID: u8 = 0xA0;
```

Identity registers 0x00..0x03 of a healthy BNO055.

### EXPECTED_ACC_ID

```rust
pub const EXPECTED_ACC_ID: u8 = 0xFB;
```

### EXPECTED_MAG_ID

```rust
pub const EXPECTED_MAG_ID: u8 = 0x32;
```

### EXPECTED_GYR_ID

```rust
pub const EXPECTED_GYR_ID: u8 = 0x0F;
```

### TIMER_PERIOD_MIN_MS

```rust
pub const TIMER_PERIOD_MIN_MS: u16 = 1;
```

`BNO_START_STREAM` TIMER period limits, ms (contract 13 §2).

### TIMER_PERIOD_MAX_MS

```rust
pub const TIMER_PERIOD_MAX_MS: u16 = 60000;
```

### try_pack_read_reg

```rust
pub fn try_pack_read_reg(addr: u8, len: u8) -> Result<[u8; 2], CodecError>
```

`BNO_READ_REG` payload: `addr u8, len u8` with the transfer limit of
contract 13 §1 — `len` 1..=[`XFER_MAX`] and `addr + len <= 0x100` —
refused before anything is written (contract 07 §3).

### pack_read_reg

```rust
pub fn pack_read_reg(addr: u8, len: u8) -> [u8; 2]
```

`BNO_READ_REG` payload: `addr u8, len u8`, unchecked — prefer
[`try_pack_read_reg`].

### try_pack_write_reg

```rust
pub fn try_pack_write_reg(addr: u8, data: &[u8]) -> Result<Vec<u8>, CodecError>
```

`BNO_WRITE_REG` payload: `addr u8, data[1..128]` with `addr + N <= 0x100`;
anything else is refused (contract 07 §3), never sent.

### pack_write_reg

```rust
pub fn pack_write_reg(addr: u8, data: &[u8]) -> Vec<u8>
```

`BNO_WRITE_REG` payload: `addr u8, data[1..128]`, unchecked — prefer
[`try_pack_write_reg`].

### pack_reset

```rust
pub fn pack_reset() -> [u8; 0]
```

`BNO_RESET` payload (empty).

### pack_stop_stream

```rust
pub fn pack_stop_stream() -> [u8; 0]
```

`BNO_STOP_STREAM` payload (empty).

### pack_get_info

```rust
pub fn pack_get_info() -> [u8; 0]
```

`BNO_GET_INFO` payload (empty).

### try_pack_start_stream

```rust
pub fn try_pack_start_stream(
    trigger: u8,
    addr: u8,
    len: u8,
    period_ms: u16,
) -> Result<[u8; 5], CodecError>
```

`BNO_START_STREAM` payload with the TIMER rule of contract 13 §2: with
[`TRIGGER_TIMER`] the period is 1..=60000 ms, else refused before anything
is written; with [`TRIGGER_INT`] it is the missed-edge watchdog (0 = none).

### pack_start_stream

```rust
pub fn pack_start_stream(trigger: u8, addr: u8, len: u8, period_ms: u16) -> [u8; 5]
```

`BNO_START_STREAM` payload: `trigger u8, addr u8, len u8, period_ms u16 LE`
— 5 bytes, unchecked — prefer [`try_pack_start_stream`]. Replaces any
running stream.

### RegData

```rust
#[non_exhaustive]
pub struct RegData {
    /// Echoed `BNO_READ_REG` opcode (0x32).
    pub cmd: u8,
    /// MCU uptime at I2C-read completion.
    pub timestamp_us: u64,
    /// Raw register bytes (little-endian sensor contents, passed through).
    pub data: Vec<u8>,
}
```

A decoded `RPT_BNO_REG_DATA` report: the reply to `BNO_READ_REG`.

#### RegData::unpack

```rust
pub fn unpack(payload: &[u8]) -> Result<RegData, CodecError>
```

### StreamData

```rust
#[non_exhaustive]
pub struct StreamData {
    /// MCU uptime at the trigger (timer expiry or INT edge), not the I2C
    /// completion. Dropped samples show as jumps.
    pub timestamp_us: u64,
    pub addr: u8,
    pub len: u8,
    pub data: Vec<u8>,
}
```

A decoded `RPT_BNO_REG_STREAM` report — one streamed register block.
`addr` / `len` echo the stream configuration, so each report is
self-describing ([`crate::bno055::decode_block`] takes them as is).

#### StreamData::unpack

```rust
pub fn unpack(payload: &[u8]) -> Result<StreamData, CodecError>
```

### Bno055Info

```rust
#[non_exhaustive]
pub struct Bno055Info {
    /// 7-bit sensor address in use (0x28).
    pub i2c_addr: u8,
    pub chip_id: u8,
    pub acc_id: u8,
    pub mag_id: u8,
    pub gyr_id: u8,
    /// Sensor firmware, BCD: 0x0311 = 03.11.
    pub sw_rev: u16,
    pub bl_rev: u8,
    /// 1 = chip-ID handshake passed.
    pub initialized: u8,
    /// Current INT pin level.
    pub int_level: u8,
    /// INT rising edges (counted only while an INT stream is armed).
    pub int_edges: u32,
    /// Streamed block read time since the last START_STREAM.
    pub read_min_us: u16,
    pub read_max_us: u16,
    pub read_avg_us: u16,
    /// Packets refused by a full USB TX ring.
    pub tx_dropped: u32,
    /// Failed transfers since the last successful reset handshake.
    pub i2c_errors: u32,
    /// Stream slots dropped because the bus was still busy (since START_STREAM).
    pub slots_skipped: u32,
    pub bus_recoveries: u16,
    /// 0 none, 1 NACK, 2 TIMEOUT, 3 BUS_ERROR
    /// ([`crate::vl53l4::i2c_error_name`]).
    pub last_i2c_error: u8,
    /// nRESET recoveries — the sensor came back in CONFIG each time.
    pub sensor_resets: u8,
    /// Longest main-loop iteration since START_STREAM.
    pub loop_max_us: u16,
}
```

A decoded `RPT_BNO_INFO` report (38 bytes) — sensor identity (registers
0x00..0x06) plus bridge diagnostics. Counters wrap silently: watch
increments. `i2c_errors` is cleared by every successful reset handshake.
A rising `sensor_resets` means the bridge
pulsed nRESET to recover the bus — the sensor is back in CONFIG and the
host must re-apply its configuration.

#### Bno055Info::unpack

```rust
pub fn unpack(payload: &[u8]) -> Result<Bno055Info, CodecError>
```

#### Bno055Info::ids_ok

```rust
pub fn ids_ok(&self) -> bool
```

All four identity registers hold the healthy values.

#### Bno055Info::sw_rev_text

```rust
pub fn sw_rev_text(&self) -> String
```

Sensor firmware revision as Bosch writes it: 0x0311 → `"03.11"`.

### REG_CHIP_ID

```rust
pub const REG_CHIP_ID: u8 = 0x00;
```

### REG_PAGE_ID

```rust
pub const REG_PAGE_ID: u8 = 0x07;
```

Page select — owned by the host (the MCU never touches it); always return
to page 0, and never switch pages under a running stream.

### REG_ACC_DATA

```rust
pub const REG_ACC_DATA: u8 = 0x08;
```

ACC_DATA: x, y, z i16 LE.

### REG_MAG_DATA

```rust
pub const REG_MAG_DATA: u8 = 0x0E;
```

### REG_GYR_DATA

```rust
pub const REG_GYR_DATA: u8 = 0x14;
```

### REG_EUL_DATA

```rust
pub const REG_EUL_DATA: u8 = 0x1A;
```

EUL_DATA: heading, roll, pitch.

### REG_QUA_DATA

```rust
pub const REG_QUA_DATA: u8 = 0x20;
```

QUA_DATA: w, x, y, z.

### REG_LIA_DATA

```rust
pub const REG_LIA_DATA: u8 = 0x28;
```

Linear acceleration (gravity removed).

### REG_GRV_DATA

```rust
pub const REG_GRV_DATA: u8 = 0x2E;
```

Gravity vector.

### REG_TEMP

```rust
pub const REG_TEMP: u8 = 0x34;
```

TEMP: i8.

### REG_CALIB_STAT

```rust
pub const REG_CALIB_STAT: u8 = 0x35;
```

### REG_ST_RESULT

```rust
pub const REG_ST_RESULT: u8 = 0x36;
```

### REG_INT_STA

```rust
pub const REG_INT_STA: u8 = 0x37;
```

Clears on read — never part of a routine block read.

### REG_SYS_CLK_STATUS

```rust
pub const REG_SYS_CLK_STATUS: u8 = 0x38;
```

### REG_SYS_STATUS

```rust
pub const REG_SYS_STATUS: u8 = 0x39;
```

### REG_SYS_ERR

```rust
pub const REG_SYS_ERR: u8 = 0x3A;
```

### REG_UNIT_SEL

```rust
pub const REG_UNIT_SEL: u8 = 0x3B;
```

### REG_OPR_MODE

```rust
pub const REG_OPR_MODE: u8 = 0x3D;
```

OPR_MODE bits 3:0 (reads back 0x10 after reset — mask).

### REG_PWR_MODE

```rust
pub const REG_PWR_MODE: u8 = 0x3E;
```

### REG_SYS_TRIGGER

```rust
pub const REG_SYS_TRIGGER: u8 = 0x3F;
```

`CLK_SEL 7, RST_INT 6, RST_SYS 5, SELF_TEST 0` — preserve bit 7.

### REG_TEMP_SOURCE

```rust
pub const REG_TEMP_SOURCE: u8 = 0x40;
```

### REG_AXIS_MAP_CONFIG

```rust
pub const REG_AXIS_MAP_CONFIG: u8 = 0x41;
```

### REG_AXIS_MAP_SIGN

```rust
pub const REG_AXIS_MAP_SIGN: u8 = 0x42;
```

### REG_SIC_MATRIX

```rust
pub const REG_SIC_MATRIX: u8 = 0x43;
```

Soft-iron matrix, 9 × i16 row-major, 1.0 = 16384.

### REG_CALIB_PROFILE

```rust
pub const REG_CALIB_PROFILE: u8 = 0x55;
```

Calibration profile, [`CALIB_PROFILE_LEN`] bytes (CONFIG mode only).

### CALIB_PROFILE_LEN

```rust
pub const CALIB_PROFILE_LEN: usize = 22;
```

### REG1_ACC_CONFIG

```rust
pub const REG1_ACC_CONFIG: u8 = 0x08;
```

### REG1_MAG_CONFIG

```rust
pub const REG1_MAG_CONFIG: u8 = 0x09;
```

### REG1_GYR_CONFIG_0

```rust
pub const REG1_GYR_CONFIG_0: u8 = 0x0A;
```

### REG1_GYR_CONFIG_1

```rust
pub const REG1_GYR_CONFIG_1: u8 = 0x0B;
```

### REG1_ACC_SLEEP_CONFIG

```rust
pub const REG1_ACC_SLEEP_CONFIG: u8 = 0x0C;
```

### REG1_GYR_SLEEP_CONFIG

```rust
pub const REG1_GYR_SLEEP_CONFIG: u8 = 0x0D;
```

### REG1_INT_MSK

```rust
pub const REG1_INT_MSK: u8 = 0x0F;
```

### REG1_INT_EN

```rust
pub const REG1_INT_EN: u8 = 0x10;
```

### REG1_ACC_AM_THRES

```rust
pub const REG1_ACC_AM_THRES: u8 = 0x11;
```

First of the motion-interrupt settings 0x11..=0x1F (written raw).

### REG1_GYR_AM_SET

```rust
pub const REG1_GYR_AM_SET: u8 = 0x1F;
```

Last of the motion-interrupt settings.

### REG1_UNIQUE_ID

```rust
pub const REG1_UNIQUE_ID: u8 = 0x50;
```

### UNIQUE_ID_LEN

```rust
pub const UNIQUE_ID_LEN: usize = 16;
```

### FULL_BLOCK

```rust
pub const FULL_BLOCK: (u8, u8) = (REG_ACC_DATA, REG_CALIB_STAT - REG_ACC_DATA + 1);
```

The one block that carries every output channel: `(addr, len)` = 0x08
(ACC_DATA_X_LSB) through 0x35 (CALIB_STAT), 46 bytes.

### QUAT_BLOCK

```rust
pub const QUAT_BLOCK: (u8, u8) = (REG_QUA_DATA, 8);
```

Quaternion only — the cheapest orientation read (8 bytes).

### SYS_TRIGGER_SELF_TEST

```rust
pub const SYS_TRIGGER_SELF_TEST: u8 = 0x01;
```

### SYS_TRIGGER_RST_SYS

```rust
pub const SYS_TRIGGER_RST_SYS: u8 = 0x20;
```

### SYS_TRIGGER_RST_INT

```rust
pub const SYS_TRIGGER_RST_INT: u8 = 0x40;
```

### SYS_TRIGGER_CLK_SEL

```rust
pub const SYS_TRIGGER_CLK_SEL: u8 = 0x80;
```

### INT_ACC_BSX_DRDY

```rust
pub const INT_ACC_BSX_DRDY: u8 = 0x01;
```

### INT_MAG_DRDY

```rust
pub const INT_MAG_DRDY: u8 = 0x02;
```

### INT_GYR_AM

```rust
pub const INT_GYR_AM: u8 = 0x04;
```

### INT_GYR_HIGH_RATE

```rust
pub const INT_GYR_HIGH_RATE: u8 = 0x08;
```

### INT_GYR_DRDY

```rust
pub const INT_GYR_DRDY: u8 = 0x10;
```

### INT_ACC_HIGH_G

```rust
pub const INT_ACC_HIGH_G: u8 = 0x20;
```

### INT_ACC_AM

```rust
pub const INT_ACC_AM: u8 = 0x40;
```

### INT_ACC_NM

```rust
pub const INT_ACC_NM: u8 = 0x80;
```

### ST_ACC

```rust
pub const ST_ACC: u8 = 0x01;
```

### ST_MAG

```rust
pub const ST_MAG: u8 = 0x02;
```

### ST_GYR

```rust
pub const ST_GYR: u8 = 0x04;
```

### ST_MCU

```rust
pub const ST_MCU: u8 = 0x08;
```

### EXPECTED_SELF_TEST

```rust
pub const EXPECTED_SELF_TEST: u8 = ST_ACC | ST_MAG | ST_GYR | ST_MCU;
```

### SYS_STATUS_BOOTING

```rust
pub const SYS_STATUS_BOOTING: [u8; 3] = [2, 3, 4];
```

SYS_STATUS values of a sensor still booting after BNO_RESET: poll until it
leaves these before configuring (contract 13 §5, ERRATA E13).

### OprMode

```rust
pub enum OprMode {
    Config = 0x00,
    AccOnly = 0x01,
    MagOnly = 0x02,
    GyroOnly = 0x03,
    AccMag = 0x04,
    AccGyro = 0x05,
    MagGyro = 0x06,
    Amg = 0x07,
    Imu = 0x08,
    Compass = 0x09,
    M4g = 0x0A,
    NdofFmcOff = 0x0B,
    Ndof = 0x0C,
}
```

OPR_MODE (0x3D) bits 3:0.

#### OprMode::from_reg

```rust
pub fn from_reg(value: u8) -> Option<OprMode>
```

From an OPR_MODE register value (bits 7:4 masked off); `None` for the
unused codes 13..15.

#### OprMode::is_fusion

```rust
pub fn is_fusion(&self) -> bool
```

Fusion modes (IMU and up) run Bosch's on-chip sensor fusion.

### PwrMode

```rust
pub enum PwrMode {
    Normal = 0x00,
    LowPower = 0x01,
    Suspend = 0x02,
}
```

PWR_MODE (0x3E) bits 1:0.

### TempSource

```rust
pub enum TempSource {
    Accel = 0x00,
    Gyro = 0x01,
}
```

TEMP_SOURCE (0x40) bits 1:0.

### UNIT_ACC_MG

```rust
pub const UNIT_ACC_MG: u8 = 0x01;
```

### UNIT_GYR_RPS

```rust
pub const UNIT_GYR_RPS: u8 = 0x02;
```

### UNIT_EUL_RAD

```rust
pub const UNIT_EUL_RAD: u8 = 0x04;
```

### UNIT_TEMP_F

```rust
pub const UNIT_TEMP_F: u8 = 0x10;
```

### UNIT_ORI_ANDROID

```rust
pub const UNIT_ORI_ANDROID: u8 = 0x80;
```

### Units

```rust
#[non_exhaustive]
pub struct Units {
    /// ACC_DATA in mg, else m/s² (linear accel / gravity stay m/s²).
    pub accel_mg: bool,
    /// Angular rate in rad/s, else deg/s.
    pub gyro_rps: bool,
    /// Euler angles in radians, else degrees.
    pub euler_rad: bool,
    /// Temperature in °F, else °C.
    pub temp_f: bool,
    /// Android pitch convention, else Windows.
    pub android: bool,
}
```

Output units. `Units::default()` is the SDK default UNIT_SEL = 0x00 (m/s²,
dps, degrees, °C, Windows orientation). The sensor's own power-on value is
0x80 (Android), so hosts write UNIT_SEL explicitly. A stream is scaled by
the units latched when it was armed.

#### Units::pack

```rust
pub fn pack(&self) -> u8
```

→ UNIT_SEL. Undefined bits are never set.

#### Units::unpack

```rust
pub fn unpack(value: u8) -> Units
```

From UNIT_SEL; the bits that do nothing are ignored.

#### Units::accel_lsb

```rust
pub fn accel_lsb(&self) -> f64
```

ACC_DATA LSB per unit: m/s² 100, mg 1.

#### Units::gyro_lsb

```rust
pub fn gyro_lsb(&self) -> f64
```

Angular-rate LSB per unit: dps 16, rps 900.

#### Units::euler_lsb

```rust
pub fn euler_lsb(&self) -> f64
```

Euler LSB per unit: degrees 16, radians 900.

#### Units::temp_lsb

```rust
pub fn temp_lsb(&self) -> f64
```

Temperature LSB per unit: °C 1, °F 0.5 (1 LSB = 2 °F, measured).

### MAG_LSB

```rust
pub const MAG_LSB: f64 = 16.0;
```

MAG_DATA: 16 LSB per µT, not selectable.

### QUAT_LSB

```rust
pub const QUAT_LSB: f64 = 16384.0;
```

Quaternion: 2¹⁴ LSB, unit-less.

### FUSION_ACCEL_LSB

```rust
pub const FUSION_ACCEL_LSB: f64 = 100.0;
```

Linear acceleration and gravity ignore the ACC_Unit bit: always m/s² at
100 LSB (measured on SW 03.11; datasheet Tables 3-33/3-35 claim mg).

### CalibStatus

```rust
#[non_exhaustive]
pub struct CalibStatus {
    pub system: u8,
    pub gyro: u8,
    pub accel: u8,
    pub mag: u8,
}
```

CALIB_STAT (0x35) `sys<7:6> gyr<5:4> acc<3:2> mag<1:0>`: 0 = not
calibrated … 3 = fully calibrated.

#### CalibStatus::unpack

```rust
pub fn unpack(value: u8) -> CalibStatus
```

#### CalibStatus::pack

```rust
pub fn pack(&self) -> u8
```

#### CalibStatus::fully_calibrated

```rust
pub fn fully_calibrated(&self) -> bool
```

3/3/3/3.

### CalibrationProfile

```rust
#[non_exhaustive]
pub struct CalibrationProfile {
    pub accel_offset: [i16; 3],
    pub mag_offset: [i16; 3],
    pub gyro_offset: [i16; 3],
    pub accel_radius: i16,
    pub mag_radius: i16,
}
```

Sensor offsets and radii, registers 0x55..0x6A (22 bytes, 11 × i16 LE), in
the sensor's LSB — independent of UNIT_SEL once written back. Readable and
writable only in CONFIG; write all 22 bytes in one transfer (the sensor
latches each group on its MSB). A written profile is a starting point: the
sensor keeps calibrating in fusion modes.

#### CalibrationProfile::new

```rust
pub fn new(
    accel_offset: [i16; 3],
    mag_offset: [i16; 3],
    gyro_offset: [i16; 3],
    accel_radius: i16,
    mag_radius: i16,
) -> CalibrationProfile
```

A profile from its five groups (the sensor's LSB).

#### CalibrationProfile::pack

```rust
pub fn pack(&self) -> [u8; CALIB_PROFILE_LEN]
```

#### CalibrationProfile::unpack

```rust
pub fn unpack(data: &[u8]) -> Result<CalibrationProfile, CodecError>
```

Exactly [`CALIB_PROFILE_LEN`] bytes, else an error.

### pack_sic_matrix

```rust
pub fn pack_sic_matrix(m: &[i16; 9]) -> [u8; 18]
```

Soft-iron matrix (SIC_MATRIX 0x43), 9 × i16 row-major, 1.0 = 16384.

### unpack_sic_matrix

```rust
pub fn unpack_sic_matrix(data: &[u8]) -> Result<[i16; 9], CodecError>
```

Inverse of [`pack_sic_matrix`]; needs at least 18 bytes.

### SIC_IDENTITY

```rust
pub const SIC_IDENTITY: [i16; 9] = [16384, 0, 0, 0, 16384, 0, 0, 0, 16384];
```

The identity soft-iron matrix.

### AXIS_X

```rust
pub const AXIS_X: u8 = 0;
```

### AXIS_Y

```rust
pub const AXIS_Y: u8 = 1;
```

### AXIS_Z

```rust
pub const AXIS_Z: u8 = 2;
```

### AxisRemap

```rust
#[non_exhaustive]
pub struct AxisRemap {
    pub x: u8,
    pub y: u8,
    pub z: u8,
    pub x_negative: bool,
    pub y_negative: bool,
    pub z_negative: bool,
}
```

Which chip axis feeds each output axis, and its sign. `x = AXIS_Y` means
"output X is the chip's Y axis". The sensor silently keeps its old value
when given a mapping that uses one axis twice, so [`AxisRemap::pack`]
refuses it. `AxisRemap::default()` is placement P1 (identity).

#### AxisRemap::pack

```rust
pub fn pack(&self) -> Result<(u8, u8), CodecError>
```

→ `(AXIS_MAP_CONFIG, AXIS_MAP_SIGN)`: config `z<5:4> y<3:2> x<1:0>`,
sign `x 2, y 1, z 0` (1 = negative). Refuses a non-permutation of
X/Y/Z.

#### AxisRemap::unpack

```rust
pub fn unpack(config: u8, sign: u8) -> AxisRemap
```

#### AxisRemap::placement

```rust
pub fn placement(name: &str) -> Option<AxisRemap>
```

Datasheet §3.4 mounting presets `P0`..`P7` (case-insensitive; P1 is the
default). `None` for an unknown name.

### PLACEMENTS

```rust
pub const PLACEMENTS: [(&str, u8, u8); 8] = [
    ("P0", 0x21, 0x04),
    ("P1", 0x24, 0x00),
    ("P2", 0x24, 0x06),
    ("P3", 0x21, 0x02),
    ("P4", 0x24, 0x03),
    ("P5", 0x21, 0x01),
    ("P6", 0x21, 0x07),
    ("P7", 0x24, 0x05),
];
```

Datasheet §3.4: `(placement, AXIS_MAP_CONFIG, AXIS_MAP_SIGN)`.

### ACC_RANGE_G

```rust
pub const ACC_RANGE_G: [u8; 4] = [2, 4, 8, 16];
```

Accelerometer range per `AccelConfig::range` code, g.

### ACC_BANDWIDTH_HZ

```rust
pub const ACC_BANDWIDTH_HZ: [f64; 8] = [7.81, 15.63, 31.25, 62.5, 125.0, 250.0, 500.0, 1000.0];
```

Accelerometer bandwidth per `AccelConfig::bandwidth` code, Hz.

### ACC_POWER_NAMES

```rust
pub const ACC_POWER_NAMES: [&str; 6] = [
    "normal",
    "suspend",
    "low power 1",
    "standby",
    "low power 2",
    "deep suspend",
];
```

Accelerometer power mode per `AccelConfig::power` code.

### GYR_RANGE_DPS

```rust
pub const GYR_RANGE_DPS: [u16; 5] = [2000, 1000, 500, 250, 125];
```

Gyroscope range per `GyroConfig::range` code, dps.

### GYR_BANDWIDTH_HZ

```rust
pub const GYR_BANDWIDTH_HZ: [u16; 8] = [523, 230, 116, 47, 23, 12, 64, 32];
```

Gyroscope bandwidth per `GyroConfig::bandwidth` code, Hz.

### GYR_POWER_NAMES

```rust
pub const GYR_POWER_NAMES: [&str; 5] = [
    "normal",
    "fast power up",
    "deep suspend",
    "suspend",
    "advanced powersave",
];
```

Gyroscope power mode per `GyroConfig::power` code.

### MAG_RATE_HZ

```rust
pub const MAG_RATE_HZ: [u8; 8] = [2, 6, 8, 10, 15, 20, 25, 30];
```

Magnetometer output rate per `MagConfig::rate` code, Hz.

### MAG_OPR_NAMES

```rust
pub const MAG_OPR_NAMES: [&str; 4] = ["low power", "regular", "enhanced regular", "high accuracy"];
```

Magnetometer operation mode per `MagConfig::mode` code.

### MAG_POWER_NAMES

```rust
pub const MAG_POWER_NAMES: [&str; 4] = ["normal", "sleep", "suspend", "force"];
```

Magnetometer power mode per `MagConfig::power` code.

### AccelConfig

```rust
#[non_exhaustive]
pub struct AccelConfig {
    pub range: u8,
    pub bandwidth: u8,
    pub power: u8,
}
```

ACC_CONFIG (page 1, 0x08) as register codes: `range<1:0>`,
`bandwidth<4:2>`, `power<7:5>`. Default = power-on 0x0D (±4 g, 62.5 Hz,
normal).

#### AccelConfig::new

```rust
pub fn new(range: u8, bandwidth: u8, power: u8) -> AccelConfig
```

A configuration from its three register codes.

#### AccelConfig::pack

```rust
pub fn pack(&self) -> u8
```

#### AccelConfig::unpack

```rust
pub fn unpack(value: u8) -> AccelConfig
```

### GyroConfig

```rust
#[non_exhaustive]
pub struct GyroConfig {
    pub range: u8,
    pub bandwidth: u8,
    pub power: u8,
}
```

GYR_CONFIG_0/1 (page 1, 0x0A/0x0B), two bytes: byte 0 `range<2:0>`
`bandwidth<5:3>`, byte 1 `power<2:0>`. Default = power-on 0x38/0x00
(2000 dps, 32 Hz, normal).

#### GyroConfig::new

```rust
pub fn new(range: u8, bandwidth: u8, power: u8) -> GyroConfig
```

A configuration from its three register codes.

#### GyroConfig::pack

```rust
pub fn pack(&self) -> [u8; 2]
```

#### GyroConfig::unpack

```rust
pub fn unpack(data: &[u8]) -> Result<GyroConfig, CodecError>
```

Needs at least 2 bytes (GYR_CONFIG_0, GYR_CONFIG_1).

### MagConfig

```rust
#[non_exhaustive]
pub struct MagConfig {
    pub rate: u8,
    pub mode: u8,
    pub power: u8,
}
```

MAG_CONFIG (page 1, 0x09): `rate<2:0>`, `mode<4:3>`, `power<6:5>` (bit 7
unused — a repack clears it). Default = power-on 0x0B (10 Hz, regular,
normal).

#### MagConfig::new

```rust
pub fn new(rate: u8, mode: u8, power: u8) -> MagConfig
```

A configuration from its three register codes.

#### MagConfig::pack

```rust
pub fn pack(&self) -> u8
```

#### MagConfig::unpack

```rust
pub fn unpack(value: u8) -> MagConfig
```

### RawBlock

```rust
#[non_exhaustive]
pub struct RawBlock {
    pub accel: Option<[i16; 3]>,
    pub mag: Option<[i16; 3]>,
    pub gyro: Option<[i16; 3]>,
    pub euler: Option<[i16; 3]>,
    pub quaternion: Option<[i16; 4]>,
    pub linear_accel: Option<[i16; 3]>,
    pub gravity: Option<[i16; 3]>,
    /// TEMP, i8.
    pub temperature: Option<i8>,
    /// CALIB_STAT byte ([`CalibStatus::unpack`]).
    pub calib_stat: Option<u8>,
}
```

Raw register values found in one register window. A channel is `None` when
the window `addr..addr+len` does not cover all of its bytes. Euler is
`[heading, roll, pitch]`, quaternion `[w, x, y, z]`.

### decode_block

```rust
pub fn decode_block(addr: u8, data: &[u8]) -> RawBlock
```

Unpack whatever channels the register window starting at `addr` holds
(offsets are `reg − addr`). `data` is the block as read — e.g.
[`crate::bno055::StreamData::data`] with its `addr`.

### MODE_SWITCH_FROM_CONFIG

```rust
pub const MODE_SWITCH_FROM_CONFIG: Duration = Duration::from_millis(10);
```

Settle time after an OPR_MODE write out of CONFIG (datasheet: 7 ms).

### MODE_SWITCH_TO_CONFIG

```rust
pub const MODE_SWITCH_TO_CONFIG: Duration = Duration::from_millis(25);
```

Settle time after an OPR_MODE write into CONFIG (datasheet: 19 ms).

### SELF_TEST_TIME

```rust
pub const SELF_TEST_TIME: Duration = Duration::from_millis(450);
```

The built-in self-test runs ~400 ms (datasheet §3.9.2).

### BOOT_SETTLE_TIMEOUT

```rust
pub const BOOT_SETTLE_TIMEOUT: Duration = Duration::from_secs(1);
```

How long the sensor's own boot may take.

### STUCK_SELF_TEST_POLLS

```rust
pub const STUCK_SELF_TEST_POLLS: u32 = 20;
```

SYS_STATUS 4 polls in a row taken as the leftover of a self-test run in CONFIG, not POST.

### FUSION_START_TIMEOUT

```rust
pub const FUSION_START_TIMEOUT: Duration = Duration::from_secs(1);
```

After CONFIG → a fusion mode the fusion outputs read zero for ~70 ms.

### Bno055SystemStatus

```rust
#[non_exhaustive]
pub struct Bno055SystemStatus {
    pub self_test: u8,
    pub clk_status: u8,
    pub status: u8,
    pub error: u8,
}
```

ST_RESULT (0x36) + SYS_CLK_STATUS / SYS_STATUS / SYS_ERR (0x38..0x3A); INT_STA (0x37) sits in
between and clears on read, so it is not read.

#### Bno055SystemStatus::status_text

```rust
pub fn status_text(&self) -> String
```

#### Bno055SystemStatus::error_text

```rust
pub fn error_text(&self) -> String
```

Meaningful when `status` is 1 (system error).

#### Bno055SystemStatus::self_test_passed

```rust
pub fn self_test_passed(&self) -> bool
```

### Bno055Sample

```rust
#[non_exhaustive]
pub struct Bno055Sample {
    pub timestamp_us: u64,
    pub addr: u8,
    pub raw: Vec<u8>,
    pub units: Units,
    pub accel: Option<[f64; 3]>,
    pub mag: Option<[f64; 3]>,
    pub gyro: Option<[f64; 3]>,
    pub euler: Option<[f64; 3]>,
    pub quaternion: Option<[f64; 4]>,
    pub linear_accel: Option<[f64; 3]>,
    pub gravity: Option<[f64; 3]>,
    pub temperature: Option<f64>,
    pub calibration: Option<CalibStatus>,
    /// When, on the host clock (contract 07 §3 "Host time"); `None`: not known.
    pub host_time: Option<HostTime>,
}
```

One decoded BNO055 register block (streamed or polled). A channel is `None` when the block did not
cover it; values are scaled by `units`, the units in effect when the stream started. Euler is
(heading, roll, pitch), the quaternion (w, x, y, z); linear acceleration and gravity are always
m/s². In non-fusion modes the fusion outputs read zero; in CONFIG everything does.

#### Bno055Sample::decode

```rust
pub fn decode(timestamp_us: u64, addr: u8, data: &[u8], units: Units) -> Bno055Sample
```

Decode `data` read at `addr` with `units`.

### Bno055Device

```rust
pub struct Bno055Device {
    dev: DepzDevice,
    req: Requester,
    streams: Arc<Streams>,
    // One lock serialises multi-step register sequences (page switch + access, CONFIG round trips).
    state: Mutex<State>,
    streaming: AtomicBool,
}
```

BNO055 absolute-orientation IMU (contract 13). The board is a thin I2C register bridge: mode,
units, axis remap and calibration are register access here; the sensor fuses on chip at 100 Hz.
Typical use: [`Bno055Device::configure`], then [`Bno055Device::start_stream`] and read
[`Bno055Device::samples`], or poll [`Bno055Device::read_sample`]. Page 1 (sensor configs,
interrupts, unique id) is reached through PAGE_ID and refused while streaming.

#### Bno055Device::attach

```rust
pub fn attach(dev: DepzDevice) -> Bno055Device
```

Continue the open connection `dev` as a BNO055.

#### Bno055Device::bridge_info

```rust
pub fn bridge_info(&self) -> Result<Bno055Info>
```

RPT_BNO_INFO: chip ids, sensor firmware revision, bridge counters. Safe while streaming.

#### Bno055Device::is_alive

```rust
pub fn is_alive(&self) -> bool
```

True when the bridge passed the chip-id handshake and the sensor answers with the BNO055 ids.

#### Bno055Device::reset_sensor

```rust
pub fn reset_sensor(&self) -> Result<()>
```

Hardware reset through nRESET (the bridge answers after the ~0.5 s boot handshake). Stops a
stream; the sensor returns in CONFIG with power-on units and no calibration — configure again,
or [`Bno055Device::restore_configuration`].

#### Bno055Device::read_registers

```rust
pub fn read_registers(&self, addr: u8, length: usize, page: u8) -> Result<Vec<u8>>
```

Read `length` bytes at `addr` on `page` (0 or 1; 128-byte transfers). Page 1 is refused while
streaming.

#### Bno055Device::write_registers

```rust
pub fn write_registers(&self, addr: u8, data: &[u8], page: u8) -> Result<()>
```

Write at `addr` on `page`. Most configuration registers only take writes in CONFIG mode (the
sensor ignores the rest); the typed setters handle that.

#### Bno055Device::read_register

```rust
pub fn read_register(&self, addr: u8, page: u8) -> Result<u8>
```

#### Bno055Device::write_register

```rust
pub fn write_register(&self, addr: u8, value: u8, page: u8) -> Result<()>
```

#### Bno055Device::get_operation_mode

```rust
pub fn get_operation_mode(&self) -> Result<OprMode>
```

#### Bno055Device::set_operation_mode

```rust
pub fn set_operation_mode(&self, mode: OprMode) -> Result<()>
```

Switch OPR_MODE and wait out the switching time; into a fusion mode also wait (up to 1 s) for
the fusion outputs. The sensor only switches between CONFIG and another mode, so a switch
between two operating modes goes through CONFIG.

#### Bno055Device::get_power_mode

```rust
pub fn get_power_mode(&self) -> Result<PwrMode>
```

#### Bno055Device::set_power_mode

```rust
pub fn set_power_mode(&self, mode: PwrMode) -> Result<()>
```

Normal / low power / suspend, written in CONFIG with the operating mode restored after. A
suspended chip ignores OPR_MODE writes, so the mode is kept here and put back on wake-up (NDOF
when the chip was already asleep at connect, contract 13 §4.6).

#### Bno055Device::get_units

```rust
pub fn get_units(&self) -> Result<Units>
```

#### Bno055Device::set_units

```rust
pub fn set_units(&self, units: Units) -> Result<()>
```

#### Bno055Device::get_axis_remap

```rust
pub fn get_axis_remap(&self) -> Result<AxisRemap>
```

#### Bno055Device::set_axis_remap

```rust
pub fn set_axis_remap(&self, remap: &AxisRemap) -> Result<()>
```

Remap the output axes for the board's mounting (`AxisRemap::placement` gives the datasheet
placements P0..P7; P1 is the default).

#### Bno055Device::get_temperature_source

```rust
pub fn get_temperature_source(&self) -> Result<TempSource>
```

#### Bno055Device::set_temperature_source

```rust
pub fn set_temperature_source(&self, source: TempSource) -> Result<()>
```

#### Bno055Device::configure

```rust
pub fn configure(
    &self,
    mode: OprMode,
    units: Option<Units>,
    axis_remap: Option<AxisRemap>,
    calibration: Option<CalibrationProfile>,
) -> Result<()>
```

The usual session setup: CONFIG → units → axis remap → calibration profile → `mode`; in a
fusion mode it returns once the fusion outputs are live (~70 ms). Remembered for
[`Bno055Device::restore_configuration`]. `units` `None`: the power-on units; `axis_remap` /
`calibration` `None` leave the sensor's.

#### Bno055Device::restore_configuration

```rust
pub fn restore_configuration(&self) -> Result<()>
```

Re-apply the last [`Bno055Device::configure`] — after [`Bno055Device::reset_sensor`], or when
`bridge_info().sensor_resets` rose (bus recovery pulses nRESET). A running stream keeps running.

#### Bno055Device::system_status

```rust
pub fn system_status(&self) -> Result<Bno055SystemStatus>
```

ST_RESULT, SYS_CLK_STATUS, SYS_STATUS, SYS_ERR.

#### Bno055Device::self_test

```rust
pub fn self_test(&self) -> Result<Bno055SystemStatus>
```

The built-in self-test (datasheet §3.9.2), in CONFIG, ~400 ms; the operating mode is restored
after. Not while streaming.

#### Bno055Device::calibration_status

```rust
pub fn calibration_status(&self) -> Result<CalibStatus>
```

CALIB_STAT: 0..3 per sensor; in NDOF the sensor calibrates in the background.

#### Bno055Device::read_calibration_profile

```rust
pub fn read_calibration_profile(&self) -> Result<CalibrationProfile>
```

Offsets and radii (0x55..0x6A), only readable in CONFIG: the driver switches there and back.

#### Bno055Device::write_calibration_profile

```rust
pub fn write_calibration_profile(&self, profile: &CalibrationProfile) -> Result<()>
```

Restore a stored profile (datasheet §3.11.5). A starting point, not a lock: the background
calibration refines it once fusion resumes.

#### Bno055Device::get_sic_matrix

```rust
pub fn get_sic_matrix(&self) -> Result<[i16; 9]>
```

Soft-iron compensation matrix, 9 × i16 row-major, 1.0 = 16384.

#### Bno055Device::set_sic_matrix

```rust
pub fn set_sic_matrix(&self, matrix: Option<[i16; 9]>) -> Result<()>
```

`matrix` `None` writes the identity.

#### Bno055Device::get_accel_config

```rust
pub fn get_accel_config(&self) -> Result<AccelConfig>
```

#### Bno055Device::set_accel_config

```rust
pub fn set_accel_config(&self, config: &AccelConfig) -> Result<()>
```

Accelerometer range / bandwidth / power; fusion modes override it.

#### Bno055Device::get_gyro_config

```rust
pub fn get_gyro_config(&self) -> Result<GyroConfig>
```

#### Bno055Device::set_gyro_config

```rust
pub fn set_gyro_config(&self, config: &GyroConfig) -> Result<()>
```

#### Bno055Device::get_mag_config

```rust
pub fn get_mag_config(&self) -> Result<MagConfig>
```

#### Bno055Device::set_mag_config

```rust
pub fn set_mag_config(&self, config: &MagConfig) -> Result<()>
```

#### Bno055Device::unique_id

```rust
pub fn unique_id(&self) -> Result<Vec<u8>>
```

The chip's 16-byte unique id (page 1, 0x50..0x5F).

#### Bno055Device::get_interrupt_enable

```rust
pub fn get_interrupt_enable(&self) -> Result<u8>
```

#### Bno055Device::set_interrupt_enable

```rust
pub fn set_interrupt_enable(&self, mask: u8) -> Result<()>
```

INT_EN: which interrupt engines run.

#### Bno055Device::get_interrupt_mask

```rust
pub fn get_interrupt_mask(&self) -> Result<u8>
```

#### Bno055Device::set_interrupt_mask

```rust
pub fn set_interrupt_mask(&self, mask: u8) -> Result<()>
```

INT_MSK: which enabled interrupts drive the INT pin.

#### Bno055Device::set_interrupt_setting

```rust
pub fn set_interrupt_setting(&self, register: u8, value: u8) -> Result<()>
```

One motion-interrupt setting register (page 1, 0x11..0x1F), as a raw byte. Not while streaming.

#### Bno055Device::read_interrupt_status

```rust
pub fn read_interrupt_status(&self) -> Result<u8>
```

INT_STA — which interrupts fired. Clears on read.

#### Bno055Device::clear_interrupt

```rust
pub fn clear_interrupt(&self) -> Result<()>
```

SYS_TRIGGER RST_INT: reset the interrupt status bits and the INT pin.

#### Bno055Device::read_sample

```rust
pub fn read_sample(&self, block: Option<(u8, u8)>) -> Result<Bno055Sample>
```

Poll one register block `(addr, length)` (`None`: the full 46 bytes 0x08..0x35) and decode it.
Works alongside a stream.

#### Bno055Device::read_quaternion

```rust
pub fn read_quaternion(&self) -> Result<[f64; 4]>
```

(w, x, y, z) — the cheapest orientation read (8 bytes).

#### Bno055Device::start_stream

```rust
pub fn start_stream(
    &self,
    period_ms: u16,
    block: Option<(u8, u8)>,
    int_trigger: bool,
) -> Result<()>
```

Arm the bridge to read `block` (`None`: the full block) every `period_ms` and push it. Fusion
runs at 100 Hz, so 10 ms is the useful floor. `int_trigger` reads on the INT edge, `period_ms`
then a missed-edge watchdog (0 = none). Replaces a running stream.

#### Bno055Device::stop_stream

```rust
pub fn stop_stream(&self) -> Result<()>
```

#### Bno055Device::streaming

```rust
pub fn streaming(&self) -> bool
```

#### Bno055Device::samples

```rust
pub fn samples(&self) -> &Stream<Bno055Sample>
```

The sample stream (contract 07 §3): `samples().on(cb)` calls back on the reader thread,
`samples().subscribe(capacity)` is a bounded drop-oldest queue subscribed at the call,
`samples().next(timeout)` waits for one; `dropped_counts()` and `parse_errors()` (a short
block) are its counters.

## Shared (re-exported from `vl53l4`)

### i2c_error_name

```rust
pub fn i2c_error_name(code: u8) -> &'static str
```

`last_i2c_error` code in [`Vl53l4Info`] → human-readable name.
