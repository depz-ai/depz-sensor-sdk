# BNO055 (IMU) — API reference

The public API for the BNO055 (IMU) sensor: its codecs and its live class. Transport,
common-protocol, identity and other cross-sensor symbols shared by
every sensor live in the [top-level API reference](../api.md).

The live class (`depz::Bno055`) derives from `depz::Device`; the
device core it inherits (common commands, time sync, events),
the links, streams, errors and discovery are in the
[top-level API reference](../api.md#live-hardware-links-device-discovery).

Generated from the header doc-comments — edit the doc-comments in
the headers, not this file.

## Contents

- **BNO055 codecs (depz/bno055.hpp)**: [`Bno055Cmd`](#bno055cmd), [`Bno055Rpt`](#bno055rpt), [`XFER_MAX`](#xfer_max), [`INFO_SIZE`](#info_size), [`TRIGGER_TIMER`](#trigger_timer), [`TRIGGER_INT`](#trigger_int), [`pack_read_reg`](#pack_read_reg), [`pack_write_reg`](#pack_write_reg), [`TIMER_PERIOD_MIN_MS`](#timer_period_min_ms), [`TIMER_PERIOD_MAX_MS`](#timer_period_max_ms), [`pack_start_stream`](#pack_start_stream), [`RegData`](#regdata), [`Bno055Info`](#bno055info), [`StreamData`](#streamdata), [`REG_CHIP_ID`](#reg_chip_id), [`REG_PAGE_ID`](#reg_page_id), [`REG_ACC_DATA`](#reg_acc_data), [`REG_MAG_DATA`](#reg_mag_data), [`REG_GYR_DATA`](#reg_gyr_data), [`REG_EUL_DATA`](#reg_eul_data), [`REG_QUA_DATA`](#reg_qua_data), [`REG_LIA_DATA`](#reg_lia_data), [`REG_GRV_DATA`](#reg_grv_data), [`REG_TEMP`](#reg_temp), [`REG_CALIB_STAT`](#reg_calib_stat), [`REG_ST_RESULT`](#reg_st_result), [`REG_INT_STA`](#reg_int_sta), [`REG_SYS_CLK_STATUS`](#reg_sys_clk_status), [`REG_SYS_STATUS`](#reg_sys_status), [`REG_SYS_ERR`](#reg_sys_err), [`REG_UNIT_SEL`](#reg_unit_sel), [`REG_OPR_MODE`](#reg_opr_mode), [`REG_PWR_MODE`](#reg_pwr_mode), [`REG_SYS_TRIGGER`](#reg_sys_trigger), [`REG_TEMP_SOURCE`](#reg_temp_source), [`REG_AXIS_MAP_CONFIG`](#reg_axis_map_config), [`REG_AXIS_MAP_SIGN`](#reg_axis_map_sign), [`REG_SIC_MATRIX`](#reg_sic_matrix), [`REG_CALIB_PROFILE`](#reg_calib_profile), [`REG1_ACC_CONFIG`](#reg1_acc_config), [`REG1_MAG_CONFIG`](#reg1_mag_config), [`REG1_GYR_CONFIG_0`](#reg1_gyr_config_0), [`REG1_GYR_CONFIG_1`](#reg1_gyr_config_1), [`REG1_INT_MSK`](#reg1_int_msk), [`REG1_INT_EN`](#reg1_int_en), [`REG1_UNIQUE_ID`](#reg1_unique_id), [`FULL_BLOCK_ADDR`](#full_block_addr), [`FULL_BLOCK_LEN`](#full_block_len), [`QUAT_BLOCK_ADDR`](#quat_block_addr), [`QUAT_BLOCK_LEN`](#quat_block_len), [`OprMode`](#oprmode), [`UNIT_ACC_MG`](#unit_acc_mg), [`UNIT_GYR_RPS`](#unit_gyr_rps), [`UNIT_EUL_RAD`](#unit_eul_rad), [`UNIT_TEMP_F`](#unit_temp_f), [`UNIT_ORI_ANDROID`](#unit_ori_android), [`Units`](#units), [`MAG_LSB`](#mag_lsb), [`QUAT_LSB`](#quat_lsb), [`FUSION_ACCEL_LSB`](#fusion_accel_lsb), [`CalibStatus`](#calibstatus), [`CALIB_PROFILE_LEN`](#calib_profile_len), [`CalibrationProfile`](#calibrationprofile), [`AXIS_X`](#axis_x), [`AXIS_Y`](#axis_y), [`AXIS_Z`](#axis_z), [`AxisRemap`](#axisremap), [`PLACEMENTS`](#placements), [`placement`](#placement), [`AccelConfig`](#accelconfig), [`GyroConfig`](#gyroconfig), [`MagConfig`](#magconfig), [`Vec3`](#vec3), [`Quat`](#quat), [`RawBlock`](#rawblock), [`decode_block`](#decode_block)
- **BNO055 live class (depz/device.hpp)**: [`Bno055Sample`](#bno055sample), [`Bno055Status`](#bno055status), [`Bno055`](#bno055), [`open_bno055`](#open_bno055)

## BNO055 codecs (depz/bno055.hpp)

### Bno055Cmd

```cpp
enum class Bno055Cmd : std::uint8_t {
    ReadReg = 0x32,      // addr u8, len u8 -> RPT_BNO_REG_DATA
    WriteReg = 0x33,     // addr u8, data[1..128]
    Reset = 0x34,        // no payload; answered after the chip-ID handshake (~0.5 s)
    StartStream = 0x35,  // trigger u8, addr u8, len u8, period_ms u16
    StopStream = 0x36,   // no payload
    GetInfo = 0x37,      // no payload -> RPT_BNO_INFO
};
```

Bridge commands (0x32..0x37; 0x30/0x31 are the common sync pins).

### Bno055Rpt

```cpp
enum class Bno055Rpt : std::uint8_t {
    RegData = 0x91,  // RPT_BNO_REG_DATA
    Info = 0x92,     // RPT_BNO_INFO (38 bytes)
    Stream = 0x93,   // RPT_BNO_REG_STREAM
};
```

### XFER_MAX

```cpp
inline constexpr std::size_t XFER_MAX = 128;
```

Max bytes per READ_REG / WRITE_REG / streamed block; addr + len <= 0x100.

### INFO_SIZE

```cpp
inline constexpr std::size_t INFO_SIZE = 38;
```

RPT_BNO_INFO payload size.

### TRIGGER_TIMER

```cpp
inline constexpr std::uint8_t TRIGGER_TIMER = 0;
```

BNO_START_STREAM trigger. Data-ready interrupts do not exist on sensor SW
03.11: TIMER is the only data trigger. INT reads on each INT rising edge
(motion interrupts); period_ms is then a missed-edge watchdog, 0 = off.

### TRIGGER_INT

```cpp
inline constexpr std::uint8_t TRIGGER_INT = 1;
```

### pack_read_reg

```cpp
bytes pack_read_reg(std::uint8_t addr, std::uint8_t len);
```

BNO_READ_REG payload: addr u8, len u8; std::invalid_argument unless len is
1..XFER_MAX and addr + len <= 0x100 (contract 13 §1).

### pack_write_reg

```cpp
bytes pack_write_reg(std::uint8_t addr, byte_span data);
```

BNO_WRITE_REG payload: addr u8 then the raw register data; std::invalid_argument
unless it is 1..XFER_MAX bytes and addr + N <= 0x100.

### TIMER_PERIOD_MIN_MS

```cpp
inline constexpr std::uint16_t TIMER_PERIOD_MIN_MS = 1;
```

BNO_START_STREAM TIMER period limits, ms (contract 13 §2).

### TIMER_PERIOD_MAX_MS

```cpp
inline constexpr std::uint16_t TIMER_PERIOD_MAX_MS = 60000;
```

### pack_start_stream

```cpp
bytes pack_start_stream(std::uint8_t trigger, std::uint8_t addr, std::uint8_t len, std::uint16_t period_ms);
```

BNO_START_STREAM payload: trigger u8, addr u8, len u8, period_ms u16 LE;
std::invalid_argument when trigger is TIMER and period_ms is outside 1..60000
(with INT the period is the missed-edge watchdog, 0 = none).

### RegData

```cpp
struct RegData {
    std::uint8_t cmd = 0;
    std::uint64_t timestamp_us = 0;
    bytes data;
};
```

RPT_BNO_REG_DATA — one register read. `cmd` echoes 0x32; `timestamp_us` is
MCU uptime at I2C-read completion.

#### RegData.unpack

```cpp
static std::optional<RegData> unpack(byte_span payload);
```

Decode a RPT_BNO_REG_DATA payload (9+N bytes); nullopt when too short.

### Bno055Info

```cpp
struct Bno055Info : depz_bno055_info {
    // (no public data members)
};
```

RPT_BNO_INFO (38 bytes, `<BBBBBHBBBIHHHIIIHBBH`) — sensor identity
(registers 0x00..0x06) plus bridge diagnostics. Counters wrap; read_*_us,
slots_skipped and loop_max_us reset at START_STREAM, i2c_errors at every
successful reset handshake (not free-running). A
rising sensor_resets means the bridge pulsed nRESET: the sensor is back in
CONFIG and the host must re-apply its configuration.
Fields (the C SDK's depz_bno055_info): i2c_addr (0x28), chip_id (healthy
0xA0), acc_id (0xFB), mag_id (0x32), gyr_id (0x0F), sw_rev (BCD: 0x0311 =
03.11), bl_rev, initialized (1 = chip-ID handshake passed), int_level,
int_edges, read_min_us, read_max_us, read_avg_us, tx_dropped, i2c_errors,
slots_skipped, bus_recoveries, last_i2c_error (0 none, 1 NACK, 2 TIMEOUT, 3
BUS_ERROR), sensor_resets, loop_max_us.

#### Bno055Info.unpack

```cpp
static std::optional<Bno055Info> unpack(byte_span payload);
```

Decode a RPT_BNO_INFO payload; nullopt when shorter than INFO_SIZE.

### StreamData

```cpp
struct StreamData {
    std::uint64_t timestamp_us = 0;
    std::uint8_t addr = 0;
    std::uint8_t len = 0;
    bytes data;  // payload[10..10+len]
};
```

RPT_BNO_REG_STREAM — one streamed register block. `addr`/`len` echo the
stream configuration; `timestamp_us` is the trigger time (timer expiry or
INT edge), not the I2C completion.

#### StreamData.unpack

```cpp
static std::optional<StreamData> unpack(byte_span payload);
```

Decode a RPT_BNO_REG_STREAM payload (10+len bytes); nullopt when shorter
than the 10-byte header plus its `len` data bytes (trailing bytes ignored).

### REG_CHIP_ID

```cpp
inline constexpr std::uint8_t REG_CHIP_ID = 0x00;
```

### REG_PAGE_ID

```cpp
inline constexpr std::uint8_t REG_PAGE_ID = 0x07;
```

host-owned; always back to 0

### REG_ACC_DATA

```cpp
inline constexpr std::uint8_t REG_ACC_DATA = 0x08;
```

3 x i16 LE (x, y, z)

### REG_MAG_DATA

```cpp
inline constexpr std::uint8_t REG_MAG_DATA = 0x0E;
```

### REG_GYR_DATA

```cpp
inline constexpr std::uint8_t REG_GYR_DATA = 0x14;
```

### REG_EUL_DATA

```cpp
inline constexpr std::uint8_t REG_EUL_DATA = 0x1A;
```

heading, roll, pitch

### REG_QUA_DATA

```cpp
inline constexpr std::uint8_t REG_QUA_DATA = 0x20;
```

4 x i16: w, x, y, z

### REG_LIA_DATA

```cpp
inline constexpr std::uint8_t REG_LIA_DATA = 0x28;
```

linear accel (gravity removed)

### REG_GRV_DATA

```cpp
inline constexpr std::uint8_t REG_GRV_DATA = 0x2E;
```

gravity vector

### REG_TEMP

```cpp
inline constexpr std::uint8_t REG_TEMP = 0x34;
```

i8

### REG_CALIB_STAT

```cpp
inline constexpr std::uint8_t REG_CALIB_STAT = 0x35;
```

### REG_ST_RESULT

```cpp
inline constexpr std::uint8_t REG_ST_RESULT = 0x36;
```

### REG_INT_STA

```cpp
inline constexpr std::uint8_t REG_INT_STA = 0x37;
```

clears on read

### REG_SYS_CLK_STATUS

```cpp
inline constexpr std::uint8_t REG_SYS_CLK_STATUS = 0x38;
```

### REG_SYS_STATUS

```cpp
inline constexpr std::uint8_t REG_SYS_STATUS = 0x39;
```

### REG_SYS_ERR

```cpp
inline constexpr std::uint8_t REG_SYS_ERR = 0x3A;
```

### REG_UNIT_SEL

```cpp
inline constexpr std::uint8_t REG_UNIT_SEL = 0x3B;
```

### REG_OPR_MODE

```cpp
inline constexpr std::uint8_t REG_OPR_MODE = 0x3D;
```

bits 3:0

### REG_PWR_MODE

```cpp
inline constexpr std::uint8_t REG_PWR_MODE = 0x3E;
```

### REG_SYS_TRIGGER

```cpp
inline constexpr std::uint8_t REG_SYS_TRIGGER = 0x3F;
```

### REG_TEMP_SOURCE

```cpp
inline constexpr std::uint8_t REG_TEMP_SOURCE = 0x40;
```

### REG_AXIS_MAP_CONFIG

```cpp
inline constexpr std::uint8_t REG_AXIS_MAP_CONFIG = 0x41;
```

### REG_AXIS_MAP_SIGN

```cpp
inline constexpr std::uint8_t REG_AXIS_MAP_SIGN = 0x42;
```

### REG_SIC_MATRIX

```cpp
inline constexpr std::uint8_t REG_SIC_MATRIX = 0x43;
```

9 x i16, 1.0 = 16384

### REG_CALIB_PROFILE

```cpp
inline constexpr std::uint8_t REG_CALIB_PROFILE = 0x55;
```

22 bytes, CONFIG mode only

### REG1_ACC_CONFIG

```cpp
inline constexpr std::uint8_t REG1_ACC_CONFIG = 0x08;
```

### REG1_MAG_CONFIG

```cpp
inline constexpr std::uint8_t REG1_MAG_CONFIG = 0x09;
```

### REG1_GYR_CONFIG_0

```cpp
inline constexpr std::uint8_t REG1_GYR_CONFIG_0 = 0x0A;
```

### REG1_GYR_CONFIG_1

```cpp
inline constexpr std::uint8_t REG1_GYR_CONFIG_1 = 0x0B;
```

### REG1_INT_MSK

```cpp
inline constexpr std::uint8_t REG1_INT_MSK = 0x0F;
```

### REG1_INT_EN

```cpp
inline constexpr std::uint8_t REG1_INT_EN = 0x10;
```

### REG1_UNIQUE_ID

```cpp
inline constexpr std::uint8_t REG1_UNIQUE_ID = 0x50;
```

16 bytes

### FULL_BLOCK_ADDR

```cpp
inline constexpr std::uint8_t FULL_BLOCK_ADDR = REG_ACC_DATA;
```

Every output channel in one read (ACC_DATA_X_LSB .. CALIB_STAT), and the
quaternion alone (the cheapest orientation read).

### FULL_BLOCK_LEN

```cpp
inline constexpr std::uint8_t FULL_BLOCK_LEN = 46;
```

### QUAT_BLOCK_ADDR

```cpp
inline constexpr std::uint8_t QUAT_BLOCK_ADDR = REG_QUA_DATA;
```

### QUAT_BLOCK_LEN

```cpp
inline constexpr std::uint8_t QUAT_BLOCK_LEN = 8;
```

### OprMode

```cpp
enum class OprMode : std::uint8_t {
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
};
```

OPR_MODE (0x3D) bits 3:0; IMU and above are fusion modes.

### UNIT_ACC_MG

```cpp
inline constexpr std::uint8_t UNIT_ACC_MG = 0x01;
```

ACC_DATA in mg, else m/s^2

### UNIT_GYR_RPS

```cpp
inline constexpr std::uint8_t UNIT_GYR_RPS = 0x02;
```

rad/s, else dps

### UNIT_EUL_RAD

```cpp
inline constexpr std::uint8_t UNIT_EUL_RAD = 0x04;
```

radians, else degrees

### UNIT_TEMP_F

```cpp
inline constexpr std::uint8_t UNIT_TEMP_F = 0x10;
```

deg F (1 LSB = 2 F), else C

### UNIT_ORI_ANDROID

```cpp
inline constexpr std::uint8_t UNIT_ORI_ANDROID = 0x80;
```

the power-on value is 0x80

### Units

```cpp
struct Units : depz_bno055_units {
    // (no public data members)
};
```

Output units (the C SDK's depz_bno055_units: accel_mg — ACC_DATA only,
linear accel / gravity stay m/s^2 —, gyro_rps, euler_rad, temp_f, android).
The default is UNIT_SEL = 0x00 (m/s^2, dps, degrees, deg C, Windows
orientation); a fresh sensor powers up in Android orientation, so hosts
write UNIT_SEL explicitly.

#### Units.Units

```cpp
Units();
```

#### Units.Units

```cpp
{} Units(bool accel_mg_, bool gyro_rps_, bool euler_rad_, bool temp_f_, bool android_);
```

#### Units.Units

```cpp
{} Units(const depz_bno055_units& c);
```

#### Units.pack

```cpp
std::uint8_t pack() const;
```

#### Units.unpack

```cpp
static Units unpack(std::uint8_t unit_sel);
```

Undefined UNIT_SEL bits are ignored (they do nothing on the sensor).

#### Units.accel_lsb

```cpp
double accel_lsb() const;
```

LSB per unit: value = raw / lsb.

#### Units.gyro_lsb

```cpp
double gyro_lsb() const;
```

#### Units.euler_lsb

```cpp
double euler_lsb() const;
```

#### Units.temp_lsb

```cpp
double temp_lsb() const;
```

deg F: 1 LSB = 2 F

### MAG_LSB

```cpp
inline constexpr double MAG_LSB = DEPZ_BNO055_MAG_LSB;
```

uT, not selectable

### QUAT_LSB

```cpp
inline constexpr double QUAT_LSB = DEPZ_BNO055_QUAT_LSB;
```

2^14, unit-less

### FUSION_ACCEL_LSB

```cpp
inline constexpr double FUSION_ACCEL_LSB = DEPZ_BNO055_FUSION_ACCEL_LSB;
```

Linear acceleration and gravity ignore the ACC_Unit bit: always m/s^2 at
100 LSB (measured on SW 03.11; the datasheet's Tables 3-33/3-35 say mg).

### CalibStatus

```cpp
struct CalibStatus : depz_bno055_calib_status {
    // (no public data members)
};
```

CALIB_STAT (0x35): sys<7:6> gyr<5:4> acc<3:2> mag<1:0>, 0 = not
calibrated .. 3 = fully calibrated (the C SDK's depz_bno055_calib_status:
system, gyro, accel, mag).

#### CalibStatus.CalibStatus

```cpp
CalibStatus();
```

#### CalibStatus.CalibStatus

```cpp
{} CalibStatus(const depz_bno055_calib_status& c);
```

#### CalibStatus.pack

```cpp
std::uint8_t pack() const;
```

#### CalibStatus.unpack

```cpp
static CalibStatus unpack(std::uint8_t value);
```

#### CalibStatus.fully_calibrated

```cpp
bool fully_calibrated() const;
```

3/3/3/3.

### CALIB_PROFILE_LEN

```cpp
inline constexpr std::size_t CALIB_PROFILE_LEN = DEPZ_BNO055_CALIB_PROFILE_LEN;
```

### CalibrationProfile

```cpp
struct CalibrationProfile : depz_bno055_calib_profile {
    // (no public data members)
};
```

Offsets and radii at 0x55..0x6A (11 x i16 LE, sensor LSB; the C SDK's
depz_bno055_calib_profile: accel_offset[3], mag_offset[3], gyro_offset[3],
accel_radius, mag_radius). Readable and writable only in CONFIG; write all
22 bytes in one transfer (the sensor latches each group on its MSB). A
written profile is a starting point: the sensor keeps calibrating once back
in a fusion mode.

#### CalibrationProfile.CalibrationProfile

```cpp
CalibrationProfile();
```

#### CalibrationProfile.CalibrationProfile

```cpp
{} CalibrationProfile(const depz_bno055_calib_profile& c);
```

#### CalibrationProfile.pack

```cpp
bytes pack() const;
```

22 bytes

#### CalibrationProfile.unpack

```cpp
static std::optional<CalibrationProfile> unpack(byte_span data);
```

nullopt unless data is exactly CALIB_PROFILE_LEN bytes.

### AXIS_X

```cpp
inline constexpr std::uint8_t AXIS_X = 0;
```

### AXIS_Y

```cpp
inline constexpr std::uint8_t AXIS_Y = 1;
```

### AXIS_Z

```cpp
inline constexpr std::uint8_t AXIS_Z = 2;
```

### AxisRemap

```cpp
struct AxisRemap : depz_bno055_axis_remap {
    // (no public data members)
};
```

Which chip axis feeds each output axis, and its sign: `x = AXIS_Y` means
"output X is the chip's Y axis" (the C SDK's depz_bno055_axis_remap: x, y,
z, x_negative, y_negative, z_negative). The default is the identity.

#### AxisRemap.AxisRemap

```cpp
AxisRemap();
```

#### AxisRemap.AxisRemap

```cpp
{} AxisRemap(const depz_bno055_axis_remap& c);
```

#### AxisRemap.pack

```cpp
std::optional<std::pair<std::uint8_t, std::uint8_t>> pack() const;
```

(AXIS_MAP_CONFIG = z<5:4> y<3:2> x<1:0>, AXIS_MAP_SIGN = x 2, y 1, z 0).
nullopt when x/y/z is not a permutation of 0/1/2: the sensor would
silently keep its old mapping.

#### AxisRemap.unpack

```cpp
static AxisRemap unpack(std::uint8_t config, std::uint8_t sign);
```

### PLACEMENTS

```cpp
inline constexpr span<const std::uint8_t[2]> PLACEMENTS(DEPZ_BNO055_PLACEMENTS, std::size(DEPZ_BNO055_PLACEMENTS));
```

Datasheet §3.4 mounting placements P0..P7 as {AXIS_MAP_CONFIG,
AXIS_MAP_SIGN}; P1 (0x24/0x00) is the power-on default.

### placement

```cpp
std::optional<AxisRemap> placement(const std::string& name);
```

"P0".."P7" (case-insensitive); nullopt for any other name.

### AccelConfig

```cpp
struct AccelConfig : depz_bno055_accel_config {
    // (no public data members)
};
```

ACC_CONFIG (page 1, 0x08): range<1:0> (2/4/8/16 g), bandwidth<4:2>
(7.81..1000 Hz), power<7:5> — the C SDK's depz_bno055_accel_config.
Power-on 0x0D = 4 g, 62.5 Hz, normal (the default here).

#### AccelConfig.AccelConfig

```cpp
AccelConfig();
```

#### AccelConfig.AccelConfig

```cpp
{} AccelConfig(const depz_bno055_accel_config& c);
```

#### AccelConfig.pack

```cpp
std::uint8_t pack() const;
```

#### AccelConfig.unpack

```cpp
static AccelConfig unpack(std::uint8_t value);
```

### GyroConfig

```cpp
struct GyroConfig : depz_bno055_gyro_config {
    // (no public data members)
};
```

GYR_CONFIG_0/1 (page 1, 0x0A/0x0B): byte 0 range<2:0> (2000..125 dps),
bandwidth<5:3>; byte 1 power<2:0> — the C SDK's depz_bno055_gyro_config.
Power-on 0x38/0x00 = 2000 dps, 32 Hz (the default here).

#### GyroConfig.GyroConfig

```cpp
GyroConfig();
```

#### GyroConfig.GyroConfig

```cpp
{} GyroConfig(const depz_bno055_gyro_config& c);
```

#### GyroConfig.pack

```cpp
bytes pack() const;
```

2 bytes

#### GyroConfig.unpack

```cpp
static std::optional<GyroConfig> unpack(byte_span data);
```

nullopt when data is shorter than 2 bytes.

### MagConfig

```cpp
struct MagConfig : depz_bno055_mag_config {
    // (no public data members)
};
```

MAG_CONFIG (page 1, 0x09): rate<2:0> (2..30 Hz), mode<4:3>, power<6:5>;
bit 7 is not a field, so a repack drops it — the C SDK's
depz_bno055_mag_config. Power-on 0x0B = 10 Hz, regular (the default here).

#### MagConfig.MagConfig

```cpp
MagConfig();
```

#### MagConfig.MagConfig

```cpp
{} MagConfig(const depz_bno055_mag_config& c);
```

#### MagConfig.pack

```cpp
std::uint8_t pack() const;
```

#### MagConfig.unpack

```cpp
static MagConfig unpack(std::uint8_t value);
```

### Vec3

```cpp
using Vec3 = std::array<std::int16_t, 3>;
```

### Quat

```cpp
using Quat = std::array<std::int16_t, 4>;
```

### RawBlock

```cpp
struct RawBlock {
    std::optional<Vec3> accel;
    std::optional<Vec3> mag;
    std::optional<Vec3> gyro;
    std::optional<Vec3> euler;  // heading, roll, pitch
    std::optional<Quat> quaternion;  // w, x, y, z
    std::optional<Vec3> linear_accel;
    std::optional<Vec3> gravity;
    std::optional<std::int8_t> temperature;
    std::optional<std::uint8_t> calib_stat;  // CALIB_STAT byte
};
```

Raw register values found in one block read. A channel is nullopt when the
window addr..addr+len does not cover all of its bytes.

### decode_block

```cpp
RawBlock decode_block(std::uint8_t addr, byte_span data);
```

Unpack whatever channels the register window starting at `addr` holds.

## BNO055 live class (depz/device.hpp)

### Bno055Sample

```cpp
struct Bno055Sample {
    std::uint64_t timestamp_us;  // MCU µs: trigger (stream) / read completion
    std::uint8_t addr;
    bytes raw;
    bno055::Units units;
    std::optional<std::array<double, 3>> accel, mag, gyro, euler, linear_accel, gravity;
    std::optional<std::array<double, 4>> quaternion;  // w, x, y, z
    std::optional<double> temperature;
    std::optional<bno055::CalibStatus> calibration;
    std::optional<HostTime> host_time = std::nullopt;  // when, on the host clock; nullopt: not known (contract 07 §3)
};
```

One decoded register block scaled by the units in effect; a channel is
nullopt when the block did not cover it.

### Bno055Status

```cpp
struct Bno055Status {
    std::uint8_t self_test, clk_status, status, error;
};
```

ST_RESULT, SYS_CLK_STATUS, SYS_STATUS, SYS_ERR.

### Bno055

```cpp
class Bno055 : public Device {
    // (no public data members)
};
```

#### Bno055.open

```cpp
static std::unique_ptr<Bno055> open(Link link);
```

A BNO055 on a link without an identity probe (tests, replay).

#### Bno055.bridge_info

```cpp
bno055::Bno055Info bridge_info();
```

safe while streaming

#### Bno055.is_alive

```cpp
bool is_alive();
```

#### Bno055.reset_sensor

```cpp
void reset_sensor();
```

nRESET: stops any stream; CONFIG mode, power-on units — configure again.

#### Bno055.read_registers

```cpp
bytes read_registers(std::uint8_t addr, std::size_t len, int page = 0);
```

#### Bno055.write_registers

```cpp
void write_registers(std::uint8_t addr, byte_span data, int page = 0);
```

#### Bno055.operation_mode

```cpp
bno055::OprMode operation_mode();
```

#### Bno055.set_operation_mode

```cpp
void set_operation_mode(bno055::OprMode mode);
```

Through CONFIG; into a fusion mode it waits for the fusion to run.

#### Bno055.power_mode

```cpp
std::uint8_t power_mode();
```

0 normal, 1 low power, 2 suspend

#### Bno055.set_power_mode

```cpp
void set_power_mode(std::uint8_t mode);
```

#### Bno055.units

```cpp
bno055::Units units();
```

#### Bno055.set_units

```cpp
void set_units(const bno055::Units& units);
```

#### Bno055.axis_remap

```cpp
bno055::AxisRemap axis_remap();
```

#### Bno055.set_axis_remap

```cpp
void set_axis_remap(const bno055::AxisRemap& remap);
```

#### Bno055.set_axis_placement

```cpp
void set_axis_placement(const std::string& placement);
```

"P0".."P7"

#### Bno055.temperature_source

```cpp
std::uint8_t temperature_source();
```

0 accel, 1 gyro

#### Bno055.set_temperature_source

```cpp
void set_temperature_source(std::uint8_t source);
```

#### Bno055.configure

```cpp
void configure(bno055::OprMode mode = bno055::OprMode::Ndof, const bno055::Units& units = {}, const std::optional<bno055::AxisRemap>& remap = std::nullopt, const std::optional<bno055::CalibrationProfile>& calibration = std::nullopt);
```

CONFIG -> units -> [remap] -> [calibration] -> mode; remembered.

#### Bno055.restore_configuration

```cpp
void restore_configuration();
```

#### Bno055.system_status

```cpp
Bno055Status system_status();
```

#### Bno055.self_test

```cpp
Bno055Status self_test();
```

~0.45 s, not while streaming

#### Bno055.calibration_status

```cpp
bno055::CalibStatus calibration_status();
```

#### Bno055.calibration_profile

```cpp
bno055::CalibrationProfile calibration_profile();
```

via CONFIG

#### Bno055.write_calibration_profile

```cpp
void write_calibration_profile(const bno055::CalibrationProfile& p);
```

#### Bno055.sic_matrix

```cpp
std::array<std::int16_t, 9> sic_matrix();
```

#### Bno055.set_sic_matrix

```cpp
void set_sic_matrix(const std::array<std::int16_t, 9>& m);
```

#### Bno055.accel_config

```cpp
bno055::AccelConfig accel_config();
```

#### Bno055.set_accel_config

```cpp
void set_accel_config(const bno055::AccelConfig& c);
```

#### Bno055.gyro_config

```cpp
bno055::GyroConfig gyro_config();
```

#### Bno055.set_gyro_config

```cpp
void set_gyro_config(const bno055::GyroConfig& c);
```

#### Bno055.mag_config

```cpp
bno055::MagConfig mag_config();
```

#### Bno055.set_mag_config

```cpp
void set_mag_config(const bno055::MagConfig& c);
```

#### Bno055.unique_id

```cpp
bytes unique_id();
```

16 bytes

#### Bno055.interrupt_enable

```cpp
std::uint8_t interrupt_enable();
```

#### Bno055.set_interrupt_enable

```cpp
void set_interrupt_enable(std::uint8_t mask);
```

#### Bno055.interrupt_mask

```cpp
std::uint8_t interrupt_mask();
```

#### Bno055.set_interrupt_mask

```cpp
void set_interrupt_mask(std::uint8_t mask);
```

#### Bno055.set_interrupt_setting

```cpp
void set_interrupt_setting(std::uint8_t reg, std::uint8_t value);
```

0x11..0x1F

#### Bno055.read_interrupt_status

```cpp
std::uint8_t read_interrupt_status();
```

clears on read

#### Bno055.clear_interrupt

```cpp
void clear_interrupt();
```

#### Bno055.read_sample

```cpp
Bno055Sample read_sample(std::uint8_t addr = bno055::FULL_BLOCK_ADDR, std::uint8_t len = bno055::FULL_BLOCK_LEN);
```

#### Bno055.read_quaternion

```cpp
std::array<double, 4> read_quaternion();
```

#### Bno055.start_stream

```cpp
void start_stream(std::uint16_t period_ms = 10, std::uint8_t addr = bno055::FULL_BLOCK_ADDR, std::uint8_t len = bno055::FULL_BLOCK_LEN, std::uint8_t trigger = bno055::TRIGGER_TIMER);
```

#### Bno055.stop_stream

```cpp
void stop_stream();
```

#### Bno055.streaming

```cpp
bool streaming() const;
```

#### Bno055.samples

```cpp
Stream<Bno055Sample>& samples();
```

The streamed samples (RPT_STREAM); subscriptions default to 256 items.

### open_bno055

```cpp
std::unique_ptr<Bno055> open_bno055(const OpenOptions& opt = {});
```

open_device, and WrongTypeError unless it is a BNO055.
