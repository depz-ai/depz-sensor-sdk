# BNO055 (IMU) — API reference

The public API for the BNO055 (IMU) sensor. Transport, discovery,
the common command/report codecs and other cross-sensor symbols
live in the [top-level API reference](../api.md).

The codecs come first (`depz_sensor_sdk.h`: wire commands and
reports, register codecs, window decode); the live sensor class
(`depz_sensor_io.h`) is built from them and follows.

Auto-generated from the header's doc-comments — edit them in the
header, not this file.

## Contents

- **BNO055 (IMU)**: [`DEPZ_BNO055_CMD_READ_REG`](#depz_bno055_cmd_read_reg), [`DEPZ_BNO055_CMD_WRITE_REG`](#depz_bno055_cmd_write_reg), [`DEPZ_BNO055_CMD_RESET`](#depz_bno055_cmd_reset), [`DEPZ_BNO055_CMD_START_STREAM`](#depz_bno055_cmd_start_stream), [`DEPZ_BNO055_CMD_STOP_STREAM`](#depz_bno055_cmd_stop_stream), [`DEPZ_BNO055_CMD_GET_INFO`](#depz_bno055_cmd_get_info), [`DEPZ_BNO055_RPT_REG_DATA`](#depz_bno055_rpt_reg_data), [`DEPZ_BNO055_RPT_INFO`](#depz_bno055_rpt_info), [`DEPZ_BNO055_RPT_STREAM`](#depz_bno055_rpt_stream), [`DEPZ_BNO055_XFER_MAX`](#depz_bno055_xfer_max), [`DEPZ_BNO055_INFO_SIZE`](#depz_bno055_info_size), [`DEPZ_BNO055_TRIGGER_TIMER`](#depz_bno055_trigger_timer), [`DEPZ_BNO055_TRIGGER_INT`](#depz_bno055_trigger_int), [`depz_bno055_pack_read_reg`](#depz_bno055_pack_read_reg), [`depz_bno055_pack_write_reg`](#depz_bno055_pack_write_reg), [`DEPZ_BNO055_TIMER_PERIOD_MIN_MS`](#depz_bno055_timer_period_min_ms), [`DEPZ_BNO055_TIMER_PERIOD_MAX_MS`](#depz_bno055_timer_period_max_ms), [`depz_bno055_pack_start_stream`](#depz_bno055_pack_start_stream), [`depz_bno055_reg_data`](#depz_bno055_reg_data), [`depz_bno055_unpack_reg_data`](#depz_bno055_unpack_reg_data), [`depz_bno055_info`](#depz_bno055_info), [`depz_bno055_unpack_info`](#depz_bno055_unpack_info), [`depz_bno055_stream`](#depz_bno055_stream), [`depz_bno055_unpack_stream`](#depz_bno055_unpack_stream), [`DEPZ_BNO055_REG_CHIP_ID`](#depz_bno055_reg_chip_id), [`DEPZ_BNO055_REG_PAGE_ID`](#depz_bno055_reg_page_id), [`DEPZ_BNO055_REG_ACC_DATA`](#depz_bno055_reg_acc_data), [`DEPZ_BNO055_REG_MAG_DATA`](#depz_bno055_reg_mag_data), [`DEPZ_BNO055_REG_GYR_DATA`](#depz_bno055_reg_gyr_data), [`DEPZ_BNO055_REG_EUL_DATA`](#depz_bno055_reg_eul_data), [`DEPZ_BNO055_REG_QUA_DATA`](#depz_bno055_reg_qua_data), [`DEPZ_BNO055_REG_LIA_DATA`](#depz_bno055_reg_lia_data), [`DEPZ_BNO055_REG_GRV_DATA`](#depz_bno055_reg_grv_data), [`DEPZ_BNO055_REG_TEMP`](#depz_bno055_reg_temp), [`DEPZ_BNO055_REG_CALIB_STAT`](#depz_bno055_reg_calib_stat), [`DEPZ_BNO055_REG_ST_RESULT`](#depz_bno055_reg_st_result), [`DEPZ_BNO055_REG_INT_STA`](#depz_bno055_reg_int_sta), [`DEPZ_BNO055_REG_SYS_CLK_STATUS`](#depz_bno055_reg_sys_clk_status), [`DEPZ_BNO055_REG_SYS_STATUS`](#depz_bno055_reg_sys_status), [`DEPZ_BNO055_REG_SYS_ERR`](#depz_bno055_reg_sys_err), [`DEPZ_BNO055_REG_UNIT_SEL`](#depz_bno055_reg_unit_sel), [`DEPZ_BNO055_REG_OPR_MODE`](#depz_bno055_reg_opr_mode), [`DEPZ_BNO055_REG_PWR_MODE`](#depz_bno055_reg_pwr_mode), [`DEPZ_BNO055_REG_SYS_TRIGGER`](#depz_bno055_reg_sys_trigger), [`DEPZ_BNO055_REG_TEMP_SOURCE`](#depz_bno055_reg_temp_source), [`DEPZ_BNO055_REG_AXIS_MAP_CONFIG`](#depz_bno055_reg_axis_map_config), [`DEPZ_BNO055_REG_AXIS_MAP_SIGN`](#depz_bno055_reg_axis_map_sign), [`DEPZ_BNO055_REG_SIC_MATRIX`](#depz_bno055_reg_sic_matrix), [`DEPZ_BNO055_REG_CALIB_PROFILE`](#depz_bno055_reg_calib_profile), [`DEPZ_BNO055_REG1_ACC_CONFIG`](#depz_bno055_reg1_acc_config), [`DEPZ_BNO055_REG1_MAG_CONFIG`](#depz_bno055_reg1_mag_config), [`DEPZ_BNO055_REG1_GYR_CONFIG_0`](#depz_bno055_reg1_gyr_config_0), [`DEPZ_BNO055_REG1_GYR_CONFIG_1`](#depz_bno055_reg1_gyr_config_1), [`DEPZ_BNO055_REG1_INT_MSK`](#depz_bno055_reg1_int_msk), [`DEPZ_BNO055_REG1_INT_EN`](#depz_bno055_reg1_int_en), [`DEPZ_BNO055_REG1_UNIQUE_ID`](#depz_bno055_reg1_unique_id), [`DEPZ_BNO055_FULL_BLOCK_ADDR`](#depz_bno055_full_block_addr), [`DEPZ_BNO055_FULL_BLOCK_LEN`](#depz_bno055_full_block_len), [`DEPZ_BNO055_QUAT_BLOCK_ADDR`](#depz_bno055_quat_block_addr), [`DEPZ_BNO055_QUAT_BLOCK_LEN`](#depz_bno055_quat_block_len), [`depz_bno055_opr_mode`](#depz_bno055_opr_mode), [`DEPZ_BNO055_UNIT_ACC_MG`](#depz_bno055_unit_acc_mg), [`DEPZ_BNO055_UNIT_GYR_RPS`](#depz_bno055_unit_gyr_rps), [`DEPZ_BNO055_UNIT_EUL_RAD`](#depz_bno055_unit_eul_rad), [`DEPZ_BNO055_UNIT_TEMP_F`](#depz_bno055_unit_temp_f), [`DEPZ_BNO055_UNIT_ORI_ANDROID`](#depz_bno055_unit_ori_android), [`depz_bno055_units`](#depz_bno055_units), [`DEPZ_BNO055_UNITS_INIT`](#depz_bno055_units_init), [`depz_bno055_unpack_units`](#depz_bno055_unpack_units), [`depz_bno055_pack_units`](#depz_bno055_pack_units), [`depz_bno055_accel_lsb`](#depz_bno055_accel_lsb), [`depz_bno055_gyro_lsb`](#depz_bno055_gyro_lsb), [`depz_bno055_euler_lsb`](#depz_bno055_euler_lsb), [`depz_bno055_temp_lsb`](#depz_bno055_temp_lsb), [`DEPZ_BNO055_MAG_LSB`](#depz_bno055_mag_lsb), [`DEPZ_BNO055_QUAT_LSB`](#depz_bno055_quat_lsb), [`DEPZ_BNO055_FUSION_ACCEL_LSB`](#depz_bno055_fusion_accel_lsb), [`depz_bno055_calib_status`](#depz_bno055_calib_status), [`depz_bno055_unpack_calib_status`](#depz_bno055_unpack_calib_status), [`depz_bno055_pack_calib_status`](#depz_bno055_pack_calib_status), [`depz_bno055_fully_calibrated`](#depz_bno055_fully_calibrated), [`DEPZ_BNO055_CALIB_PROFILE_LEN`](#depz_bno055_calib_profile_len), [`depz_bno055_calib_profile`](#depz_bno055_calib_profile), [`DEPZ_BNO055_CALIB_PROFILE_INIT`](#depz_bno055_calib_profile_init), [`depz_bno055_unpack_calib_profile`](#depz_bno055_unpack_calib_profile), [`depz_bno055_pack_calib_profile`](#depz_bno055_pack_calib_profile), [`DEPZ_BNO055_AXIS_X`](#depz_bno055_axis_x), [`DEPZ_BNO055_AXIS_Y`](#depz_bno055_axis_y), [`DEPZ_BNO055_AXIS_Z`](#depz_bno055_axis_z), [`depz_bno055_axis_remap`](#depz_bno055_axis_remap), [`DEPZ_BNO055_AXIS_REMAP_INIT`](#depz_bno055_axis_remap_init), [`depz_bno055_unpack_axis_remap`](#depz_bno055_unpack_axis_remap), [`depz_bno055_pack_axis_remap`](#depz_bno055_pack_axis_remap), [`DEPZ_BNO055_PLACEMENTS`](#depz_bno055_placements), [`depz_bno055_placement`](#depz_bno055_placement), [`depz_bno055_accel_config`](#depz_bno055_accel_config), [`DEPZ_BNO055_ACCEL_CONFIG_INIT`](#depz_bno055_accel_config_init), [`depz_bno055_unpack_accel_config`](#depz_bno055_unpack_accel_config), [`depz_bno055_pack_accel_config`](#depz_bno055_pack_accel_config), [`depz_bno055_gyro_config`](#depz_bno055_gyro_config), [`DEPZ_BNO055_GYRO_CONFIG_INIT`](#depz_bno055_gyro_config_init), [`depz_bno055_unpack_gyro_config`](#depz_bno055_unpack_gyro_config), [`depz_bno055_unpack_gyro_config_n`](#depz_bno055_unpack_gyro_config_n), [`depz_bno055_pack_gyro_config`](#depz_bno055_pack_gyro_config), [`depz_bno055_mag_config`](#depz_bno055_mag_config), [`DEPZ_BNO055_MAG_CONFIG_INIT`](#depz_bno055_mag_config_init), [`depz_bno055_unpack_mag_config`](#depz_bno055_unpack_mag_config), [`depz_bno055_pack_mag_config`](#depz_bno055_pack_mag_config), [`depz_bno055_block`](#depz_bno055_block), [`depz_bno055_decode_block`](#depz_bno055_decode_block)
- **BNO055 sensor class (live layer)**: [`DEPZ_BNO055_POWER_NORMAL`](#depz_bno055_power_normal), [`DEPZ_BNO055_POWER_LOW`](#depz_bno055_power_low), [`DEPZ_BNO055_POWER_SUSPEND`](#depz_bno055_power_suspend), [`DEPZ_BNO055_TEMP_FROM_ACCEL`](#depz_bno055_temp_from_accel), [`DEPZ_BNO055_TEMP_FROM_GYRO`](#depz_bno055_temp_from_gyro), [`DEPZ_BNO055_HAS_ACCEL`](#depz_bno055_has_accel), [`DEPZ_BNO055_HAS_MAG`](#depz_bno055_has_mag), [`DEPZ_BNO055_HAS_GYRO`](#depz_bno055_has_gyro), [`DEPZ_BNO055_HAS_EULER`](#depz_bno055_has_euler), [`DEPZ_BNO055_HAS_QUATERNION`](#depz_bno055_has_quaternion), [`DEPZ_BNO055_HAS_LINEAR_ACCEL`](#depz_bno055_has_linear_accel), [`DEPZ_BNO055_HAS_GRAVITY`](#depz_bno055_has_gravity), [`DEPZ_BNO055_HAS_TEMPERATURE`](#depz_bno055_has_temperature), [`DEPZ_BNO055_HAS_CALIBRATION`](#depz_bno055_has_calibration), [`depz_bno055_sample`](#depz_bno055_sample), [`depz_bno055_status_regs`](#depz_bno055_status_regs), [`depz_bno055_decode_sample`](#depz_bno055_decode_sample), [`depz_bno055_open_link`](#depz_bno055_open_link), [`depz_is_bno055`](#depz_is_bno055), [`depz_bno055_bridge_info`](#depz_bno055_bridge_info), [`depz_bno055_is_alive`](#depz_bno055_is_alive), [`depz_bno055_reset_sensor`](#depz_bno055_reset_sensor), [`depz_bno055_read_registers`](#depz_bno055_read_registers), [`depz_bno055_write_registers`](#depz_bno055_write_registers), [`depz_bno055_get_operation_mode`](#depz_bno055_get_operation_mode), [`depz_bno055_set_operation_mode`](#depz_bno055_set_operation_mode), [`depz_bno055_get_power_mode`](#depz_bno055_get_power_mode), [`depz_bno055_set_power_mode`](#depz_bno055_set_power_mode), [`depz_bno055_get_units`](#depz_bno055_get_units), [`depz_bno055_set_units`](#depz_bno055_set_units), [`depz_bno055_get_axis_remap`](#depz_bno055_get_axis_remap), [`depz_bno055_set_axis_remap`](#depz_bno055_set_axis_remap), [`depz_bno055_set_axis_placement`](#depz_bno055_set_axis_placement), [`depz_bno055_get_temperature_source`](#depz_bno055_get_temperature_source), [`depz_bno055_set_temperature_source`](#depz_bno055_set_temperature_source), [`depz_bno055_configure`](#depz_bno055_configure), [`depz_bno055_restore_configuration`](#depz_bno055_restore_configuration), [`depz_bno055_system_status`](#depz_bno055_system_status), [`depz_bno055_self_test`](#depz_bno055_self_test), [`depz_bno055_calibration_status`](#depz_bno055_calibration_status), [`depz_bno055_read_calibration_profile`](#depz_bno055_read_calibration_profile), [`depz_bno055_write_calibration_profile`](#depz_bno055_write_calibration_profile), [`depz_bno055_get_sic_matrix`](#depz_bno055_get_sic_matrix), [`depz_bno055_set_sic_matrix`](#depz_bno055_set_sic_matrix), [`depz_bno055_get_accel_config`](#depz_bno055_get_accel_config), [`depz_bno055_set_accel_config`](#depz_bno055_set_accel_config), [`depz_bno055_get_gyro_config`](#depz_bno055_get_gyro_config), [`depz_bno055_set_gyro_config`](#depz_bno055_set_gyro_config), [`depz_bno055_get_mag_config`](#depz_bno055_get_mag_config), [`depz_bno055_set_mag_config`](#depz_bno055_set_mag_config), [`depz_bno055_unique_id`](#depz_bno055_unique_id), [`depz_bno055_get_interrupt_enable`](#depz_bno055_get_interrupt_enable), [`depz_bno055_set_interrupt_enable`](#depz_bno055_set_interrupt_enable), [`depz_bno055_get_interrupt_mask`](#depz_bno055_get_interrupt_mask), [`depz_bno055_set_interrupt_mask`](#depz_bno055_set_interrupt_mask), [`depz_bno055_set_interrupt_setting`](#depz_bno055_set_interrupt_setting), [`depz_bno055_read_interrupt_status`](#depz_bno055_read_interrupt_status), [`depz_bno055_clear_interrupt`](#depz_bno055_clear_interrupt), [`depz_bno055_read_sample`](#depz_bno055_read_sample), [`depz_bno055_read_quaternion`](#depz_bno055_read_quaternion), [`depz_bno055_start_stream`](#depz_bno055_start_stream), [`depz_bno055_stop_stream`](#depz_bno055_stop_stream), [`depz_bno055_streaming`](#depz_bno055_streaming), [`depz_bno055_samples`](#depz_bno055_samples)

## BNO055 (IMU)

### DEPZ_BNO055_CMD_READ_REG

```c
#define DEPZ_BNO055_CMD_READ_REG     0x32
```

### DEPZ_BNO055_CMD_WRITE_REG

```c
#define DEPZ_BNO055_CMD_WRITE_REG    0x33
```

### DEPZ_BNO055_CMD_RESET

```c
#define DEPZ_BNO055_CMD_RESET        0x34
```

deferred reply, allow >= 1.5 s

### DEPZ_BNO055_CMD_START_STREAM

```c
#define DEPZ_BNO055_CMD_START_STREAM 0x35
```

### DEPZ_BNO055_CMD_STOP_STREAM

```c
#define DEPZ_BNO055_CMD_STOP_STREAM  0x36
```

### DEPZ_BNO055_CMD_GET_INFO

```c
#define DEPZ_BNO055_CMD_GET_INFO     0x37
```

### DEPZ_BNO055_RPT_REG_DATA

```c
#define DEPZ_BNO055_RPT_REG_DATA     0x91
```

### DEPZ_BNO055_RPT_INFO

```c
#define DEPZ_BNO055_RPT_INFO         0x92
```

### DEPZ_BNO055_RPT_STREAM

```c
#define DEPZ_BNO055_RPT_STREAM       0x93
```

### DEPZ_BNO055_XFER_MAX

```c
#define DEPZ_BNO055_XFER_MAX 128u
```

Max bytes per READ_REG / WRITE_REG / streamed block; addr + len <= 0x100.

### DEPZ_BNO055_INFO_SIZE

```c
#define DEPZ_BNO055_INFO_SIZE 38u
```

### DEPZ_BNO055_TRIGGER_TIMER

```c
#define DEPZ_BNO055_TRIGGER_TIMER 0u
```

BNO_START_STREAM trigger. Data-ready interrupts do not exist on sensor SW
03.11: TIMER is the only data trigger; INT is for motion interrupts, and
then period_ms is a missed-edge watchdog (0 disables it).

### DEPZ_BNO055_TRIGGER_INT

```c
#define DEPZ_BNO055_TRIGGER_INT   1u
```

### depz_bno055_pack_read_reg

```c
size_t depz_bno055_pack_read_reg(uint8_t addr, uint8_t len, uint8_t *out);
```

Encoders (return payload length written). RESET / STOP_STREAM / GET_INFO
have an empty payload.
BNO_READ_REG payload: addr u8, len u8. Returns 2, or 0 when len is outside
1..DEPZ_BNO055_XFER_MAX or addr + len > 0x100 (contract 13 §1).

### depz_bno055_pack_write_reg

```c
size_t depz_bno055_pack_write_reg(uint8_t addr, const uint8_t *data, size_t data_len, uint8_t *out);
```

BNO_WRITE_REG payload: addr u8 + data. Returns 1 + data_len, or 0 when
data_len is outside 1..DEPZ_BNO055_XFER_MAX or addr + data_len > 0x100.

### DEPZ_BNO055_TIMER_PERIOD_MIN_MS

```c
#define DEPZ_BNO055_TIMER_PERIOD_MIN_MS 1u
```

BNO_START_STREAM TIMER period limits, ms (contract 13 §2).

### DEPZ_BNO055_TIMER_PERIOD_MAX_MS

```c
#define DEPZ_BNO055_TIMER_PERIOD_MAX_MS 60000u
```

### depz_bno055_pack_start_stream

```c
size_t depz_bno055_pack_start_stream(uint8_t trigger, uint8_t addr, uint8_t len, uint16_t period_ms, uint8_t *out);
```

BNO_START_STREAM payload: trigger u8, addr u8, len u8, period_ms u16.
Returns 5, or 0 when trigger is TIMER and period_ms is outside 1..60000
(with INT the period is the missed-edge watchdog, 0 = none).
/* 5 B */

### depz_bno055_reg_data

```c
typedef struct {
    uint8_t  cmd;
    uint64_t timestamp_us; /* MCU uptime at I2C-read completion */
    const uint8_t *data;   /* points into the report payload */
    size_t   data_len;
} depz_bno055_reg_data;
```

RPT_BNO_REG_DATA (0x91): echoed opcode, u64 timestamp, register bytes.

### depz_bno055_unpack_reg_data

```c
int depz_bno055_unpack_reg_data(const uint8_t *payload, size_t len, depz_bno055_reg_data *out);
```

/* needs >= 9 B */

### depz_bno055_info

```c
typedef struct {
    uint8_t  i2c_addr;       /* 0x28 */
    uint8_t  chip_id;        /* healthy 0xA0 */
    uint8_t  acc_id;         /* 0xFB */
    uint8_t  mag_id;         /* 0x32 */
    uint8_t  gyr_id;         /* 0x0F */
    uint16_t sw_rev;         /* BCD: 0x0311 = 03.11 */
    uint8_t  bl_rev;
    uint8_t  initialized;    /* 1 = chip-ID handshake passed */
    uint8_t  int_level;
    uint32_t int_edges;
    uint16_t read_min_us;
    uint16_t read_max_us;
    uint16_t read_avg_us;
    uint32_t tx_dropped;
    uint32_t i2c_errors;
    uint32_t slots_skipped;
    uint16_t bus_recoveries;
    uint8_t  last_i2c_error; /* 0 none, 1 NACK, 2 TIMEOUT, 3 BUS_ERROR */
    uint8_t  sensor_resets;
    uint16_t loop_max_us;
} depz_bno055_info;
```

RPT_BNO_INFO (0x92, 38 B `<BBBBBHBBBIHHHIIIHBBH`): sensor identity
(registers 0x00..0x06) plus bridge diagnostics. Counters wrap; read_*_us,
slots_skipped, loop_max_us reset at START_STREAM, i2c_errors at every
successful reset handshake (not free-running). A
rising sensor_resets means the sensor is back in CONFIG: re-configure.

### depz_bno055_unpack_info

```c
int depz_bno055_unpack_info(const uint8_t *payload, size_t len, depz_bno055_info *out);
```

Returns 0 on success, -1 when len < DEPZ_BNO055_INFO_SIZE.

### depz_bno055_stream

```c
typedef struct {
    uint64_t timestamp_us;
    uint8_t  addr;
    uint8_t  len;
    const uint8_t *data;   /* points into the report payload (len bytes) */
} depz_bno055_stream;
```

RPT_BNO_REG_STREAM (0x93): one streamed register block; addr/len echo the
stream configuration. timestamp_us is the trigger time, not I2C completion.

### depz_bno055_unpack_stream

```c
int depz_bno055_unpack_stream(const uint8_t *payload, size_t len, depz_bno055_stream *out);
```

Returns 0 on success, -1 when len < 10 + the echoed block length.

### DEPZ_BNO055_REG_CHIP_ID

```c
#define DEPZ_BNO055_REG_CHIP_ID          0x00u
```

---- register map essentials (§4.1; page 0 unless REG1) ------------------

### DEPZ_BNO055_REG_PAGE_ID

```c
#define DEPZ_BNO055_REG_PAGE_ID          0x07u
```

host-owned; always back to 0

### DEPZ_BNO055_REG_ACC_DATA

```c
#define DEPZ_BNO055_REG_ACC_DATA         0x08u
```

3 x i16 LE (x, y, z)

### DEPZ_BNO055_REG_MAG_DATA

```c
#define DEPZ_BNO055_REG_MAG_DATA         0x0Eu
```

### DEPZ_BNO055_REG_GYR_DATA

```c
#define DEPZ_BNO055_REG_GYR_DATA         0x14u
```

### DEPZ_BNO055_REG_EUL_DATA

```c
#define DEPZ_BNO055_REG_EUL_DATA         0x1Au
```

heading, roll, pitch

### DEPZ_BNO055_REG_QUA_DATA

```c
#define DEPZ_BNO055_REG_QUA_DATA         0x20u
```

4 x i16: w, x, y, z

### DEPZ_BNO055_REG_LIA_DATA

```c
#define DEPZ_BNO055_REG_LIA_DATA         0x28u
```

linear accel (no gravity)

### DEPZ_BNO055_REG_GRV_DATA

```c
#define DEPZ_BNO055_REG_GRV_DATA         0x2Eu
```

### DEPZ_BNO055_REG_TEMP

```c
#define DEPZ_BNO055_REG_TEMP             0x34u
```

i8

### DEPZ_BNO055_REG_CALIB_STAT

```c
#define DEPZ_BNO055_REG_CALIB_STAT       0x35u
```

### DEPZ_BNO055_REG_ST_RESULT

```c
#define DEPZ_BNO055_REG_ST_RESULT        0x36u
```

### DEPZ_BNO055_REG_INT_STA

```c
#define DEPZ_BNO055_REG_INT_STA          0x37u
```

clears on read

### DEPZ_BNO055_REG_SYS_CLK_STATUS

```c
#define DEPZ_BNO055_REG_SYS_CLK_STATUS   0x38u
```

### DEPZ_BNO055_REG_SYS_STATUS

```c
#define DEPZ_BNO055_REG_SYS_STATUS       0x39u
```

### DEPZ_BNO055_REG_SYS_ERR

```c
#define DEPZ_BNO055_REG_SYS_ERR          0x3Au
```

### DEPZ_BNO055_REG_UNIT_SEL

```c
#define DEPZ_BNO055_REG_UNIT_SEL         0x3Bu
```

### DEPZ_BNO055_REG_OPR_MODE

```c
#define DEPZ_BNO055_REG_OPR_MODE         0x3Du
```

bits 3:0

### DEPZ_BNO055_REG_PWR_MODE

```c
#define DEPZ_BNO055_REG_PWR_MODE         0x3Eu
```

### DEPZ_BNO055_REG_SYS_TRIGGER

```c
#define DEPZ_BNO055_REG_SYS_TRIGGER      0x3Fu
```

### DEPZ_BNO055_REG_TEMP_SOURCE

```c
#define DEPZ_BNO055_REG_TEMP_SOURCE      0x40u
```

### DEPZ_BNO055_REG_AXIS_MAP_CONFIG

```c
#define DEPZ_BNO055_REG_AXIS_MAP_CONFIG  0x41u
```

### DEPZ_BNO055_REG_AXIS_MAP_SIGN

```c
#define DEPZ_BNO055_REG_AXIS_MAP_SIGN    0x42u
```

### DEPZ_BNO055_REG_SIC_MATRIX

```c
#define DEPZ_BNO055_REG_SIC_MATRIX       0x43u
```

9 x i16, 1.0 = 16384

### DEPZ_BNO055_REG_CALIB_PROFILE

```c
#define DEPZ_BNO055_REG_CALIB_PROFILE    0x55u
```

22 B, CONFIG mode only

### DEPZ_BNO055_REG1_ACC_CONFIG

```c
#define DEPZ_BNO055_REG1_ACC_CONFIG      0x08u
```

### DEPZ_BNO055_REG1_MAG_CONFIG

```c
#define DEPZ_BNO055_REG1_MAG_CONFIG      0x09u
```

### DEPZ_BNO055_REG1_GYR_CONFIG_0

```c
#define DEPZ_BNO055_REG1_GYR_CONFIG_0    0x0Au
```

### DEPZ_BNO055_REG1_GYR_CONFIG_1

```c
#define DEPZ_BNO055_REG1_GYR_CONFIG_1    0x0Bu
```

### DEPZ_BNO055_REG1_INT_MSK

```c
#define DEPZ_BNO055_REG1_INT_MSK         0x0Fu
```

### DEPZ_BNO055_REG1_INT_EN

```c
#define DEPZ_BNO055_REG1_INT_EN          0x10u
```

### DEPZ_BNO055_REG1_UNIQUE_ID

```c
#define DEPZ_BNO055_REG1_UNIQUE_ID       0x50u
```

16 B

### DEPZ_BNO055_FULL_BLOCK_ADDR

```c
#define DEPZ_BNO055_FULL_BLOCK_ADDR 0x08u
```

Every output channel in one read (0x08..0x35), and the quaternion alone.

### DEPZ_BNO055_FULL_BLOCK_LEN

```c
#define DEPZ_BNO055_FULL_BLOCK_LEN  46u
```

### DEPZ_BNO055_QUAT_BLOCK_ADDR

```c
#define DEPZ_BNO055_QUAT_BLOCK_ADDR 0x20u
```

### DEPZ_BNO055_QUAT_BLOCK_LEN

```c
#define DEPZ_BNO055_QUAT_BLOCK_LEN  8u
```

### depz_bno055_opr_mode

```c
typedef enum {
    DEPZ_BNO055_MODE_CONFIG = 0x00,
    DEPZ_BNO055_MODE_ACCONLY, DEPZ_BNO055_MODE_MAGONLY, DEPZ_BNO055_MODE_GYROONLY,
    DEPZ_BNO055_MODE_ACCMAG, DEPZ_BNO055_MODE_ACCGYRO, DEPZ_BNO055_MODE_MAGGYRO,
    DEPZ_BNO055_MODE_AMG,
    DEPZ_BNO055_MODE_IMU = 0x08,
    DEPZ_BNO055_MODE_COMPASS, DEPZ_BNO055_MODE_M4G, DEPZ_BNO055_MODE_NDOF_FMC_OFF,
    DEPZ_BNO055_MODE_NDOF = 0x0C
} depz_bno055_opr_mode;
```

OPR_MODE values; >= IMU are fusion modes.

### DEPZ_BNO055_UNIT_ACC_MG

```c
#define DEPZ_BNO055_UNIT_ACC_MG      0x01u
```

---- units (UNIT_SEL 0x3B, §4.2 — as the silicon implements them) --------
ACC_DATA in mg, else m/s^2

### DEPZ_BNO055_UNIT_GYR_RPS

```c
#define DEPZ_BNO055_UNIT_GYR_RPS     0x02u
```

rad/s, else dps

### DEPZ_BNO055_UNIT_EUL_RAD

```c
#define DEPZ_BNO055_UNIT_EUL_RAD     0x04u
```

radians, else degrees

### DEPZ_BNO055_UNIT_TEMP_F

```c
#define DEPZ_BNO055_UNIT_TEMP_F      0x10u
```

deg F (1 LSB = 2 F), else C

### DEPZ_BNO055_UNIT_ORI_ANDROID

```c
#define DEPZ_BNO055_UNIT_ORI_ANDROID 0x80u
```

power-on value is 0x80

### depz_bno055_units

```c
typedef struct {
    bool accel_mg;
    bool gyro_rps;
    bool euler_rad;
    bool temp_f;
    bool android;
} depz_bno055_units;
```

### DEPZ_BNO055_UNITS_INIT

```c
#define DEPZ_BNO055_UNITS_INIT { false, false, false, false, false }
```

The SDK default: m/s^2, dps, degrees, C, Windows orientation.

### depz_bno055_unpack_units

```c
void depz_bno055_unpack_units(uint8_t unit_sel, depz_bno055_units *out);
```

Other UNIT_SEL bits are ignored (they do nothing on the sensor).

### depz_bno055_pack_units

```c
uint8_t depz_bno055_pack_units(const depz_bno055_units *u);
```

### depz_bno055_accel_lsb

```c
double depz_bno055_accel_lsb(const depz_bno055_units *u);
```

LSB per unit: value = raw / lsb. accel 100 (m/s^2) or 1 (mg); gyro 16
(dps) or 900 (rps); euler 16 (deg) or 900 (rad); temp 1 (C) or 0.5 (F).

### depz_bno055_gyro_lsb

```c
double depz_bno055_gyro_lsb(const depz_bno055_units *u);
```

### depz_bno055_euler_lsb

```c
double depz_bno055_euler_lsb(const depz_bno055_units *u);
```

### depz_bno055_temp_lsb

```c
double depz_bno055_temp_lsb(const depz_bno055_units *u);
```

### DEPZ_BNO055_MAG_LSB

```c
#define DEPZ_BNO055_MAG_LSB          16.0
```

uT, fixed

### DEPZ_BNO055_QUAT_LSB

```c
#define DEPZ_BNO055_QUAT_LSB         16384.0
```

2^14, unit-less

### DEPZ_BNO055_FUSION_ACCEL_LSB

```c
#define DEPZ_BNO055_FUSION_ACCEL_LSB 100.0
```

LIA and GRV ignore the ACC_Unit bit: always m/s^2 at 100 LSB (measured).

### depz_bno055_calib_status

```c
typedef struct {
    uint8_t system;
    uint8_t gyro;
    uint8_t accel;
    uint8_t mag;
} depz_bno055_calib_status;
```

CALIB_STAT (0x35): sys<7:6> gyr<5:4> acc<3:2> mag<1:0>, 0..3 each.

### depz_bno055_unpack_calib_status

```c
void depz_bno055_unpack_calib_status(uint8_t value, depz_bno055_calib_status *out);
```

### depz_bno055_pack_calib_status

```c
uint8_t depz_bno055_pack_calib_status(const depz_bno055_calib_status *s);
```

### depz_bno055_fully_calibrated

```c
bool depz_bno055_fully_calibrated(const depz_bno055_calib_status *s);
```

3/3/3/3.

### DEPZ_BNO055_CALIB_PROFILE_LEN

```c
#define DEPZ_BNO055_CALIB_PROFILE_LEN 22u
```

### depz_bno055_calib_profile

```c
typedef struct {
    int16_t accel_offset[3];
    int16_t mag_offset[3];
    int16_t gyro_offset[3];
    int16_t accel_radius;
    int16_t mag_radius;
} depz_bno055_calib_profile;
```

Offsets and radii at 0x55..0x6A, 11 x i16 LE, sensor LSB. Read/write only
in CONFIG, all 22 bytes in one transfer.

### DEPZ_BNO055_CALIB_PROFILE_INIT

```c
#define DEPZ_BNO055_CALIB_PROFILE_INIT { { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }, 0, 0 }
```

### depz_bno055_unpack_calib_profile

```c
int depz_bno055_unpack_calib_profile(const uint8_t *data, size_t len, depz_bno055_calib_profile *out);
```

Returns 0 on success, -1 when len != DEPZ_BNO055_CALIB_PROFILE_LEN.

### depz_bno055_pack_calib_profile

```c
size_t depz_bno055_pack_calib_profile(const depz_bno055_calib_profile *p, uint8_t *out);
```

/* 22 B */

### DEPZ_BNO055_AXIS_X

```c
#define DEPZ_BNO055_AXIS_X 0u
```

---- axis remap (AXIS_MAP_CONFIG 0x41 / AXIS_MAP_SIGN 0x42, §4.4) --------

### DEPZ_BNO055_AXIS_Y

```c
#define DEPZ_BNO055_AXIS_Y 1u
```

### DEPZ_BNO055_AXIS_Z

```c
#define DEPZ_BNO055_AXIS_Z 2u
```

### depz_bno055_axis_remap

```c
typedef struct {
    uint8_t x, y, z;
    bool x_negative, y_negative, z_negative;
} depz_bno055_axis_remap;
```

Which chip axis feeds each output axis (x = AXIS_Y: output X is chip Y).

### DEPZ_BNO055_AXIS_REMAP_INIT

```c
#define DEPZ_BNO055_AXIS_REMAP_INIT \
    { DEPZ_BNO055_AXIS_X, DEPZ_BNO055_AXIS_Y, DEPZ_BNO055_AXIS_Z, false, false, false }
```

Identity: output X is chip X, nothing negated (placement P1).

### depz_bno055_unpack_axis_remap

```c
void depz_bno055_unpack_axis_remap(uint8_t config, uint8_t sign, depz_bno055_axis_remap *out);
```

config = z<5:4> y<3:2> x<1:0>; sign = x 2, y 1, z 0 (1 = negative).

### depz_bno055_pack_axis_remap

```c
int depz_bno055_pack_axis_remap(const depz_bno055_axis_remap *a, uint8_t *config, uint8_t *sign);
```

Returns 0 and writes both bytes, or -1 (nothing written) when x/y/z is not
a permutation of 0/1/2 — the sensor would silently keep the old value.

### DEPZ_BNO055_PLACEMENTS

```c
extern const uint8_t DEPZ_BNO055_PLACEMENTS[8][2];
```

Datasheet §3.4 placements P0..P7 as {AXIS_MAP_CONFIG, AXIS_MAP_SIGN};
P1 (0x24/0x00) is the power-on default.

### depz_bno055_placement

```c
int depz_bno055_placement(const char *name, depz_bno055_axis_remap *out);
```

"P0".."P7" (case-insensitive). Returns 0, or -1 for any other name/NULL.

### depz_bno055_accel_config

```c
typedef struct { uint8_t range, bandwidth, power; } depz_bno055_accel_config;
```

ACC_CONFIG (p1 0x08): range<1:0> (2/4/8/16 g), bandwidth<4:2>
(7.81..1000 Hz), power<7:5>. Power-on 0x0D = 4 g, 62.5 Hz, normal.

### DEPZ_BNO055_ACCEL_CONFIG_INIT

```c
#define DEPZ_BNO055_ACCEL_CONFIG_INIT { 1, 3, 0 }
```

the power-on 0x0D

### depz_bno055_unpack_accel_config

```c
void depz_bno055_unpack_accel_config(uint8_t value, depz_bno055_accel_config *out);
```

### depz_bno055_pack_accel_config

```c
uint8_t depz_bno055_pack_accel_config(const depz_bno055_accel_config *c);
```

### depz_bno055_gyro_config

```c
typedef struct { uint8_t range, bandwidth, power; } depz_bno055_gyro_config;
```

GYR_CONFIG_0/1 (p1 0x0A/0x0B): byte 0 range<2:0> (2000..125 dps),
bandwidth<5:3>; byte 1 power<2:0>. Power-on 0x38/0x00.

### DEPZ_BNO055_GYRO_CONFIG_INIT

```c
#define DEPZ_BNO055_GYRO_CONFIG_INIT { 0, 7, 0 }
```

the power-on 0x38/0x00

### depz_bno055_unpack_gyro_config

```c
void depz_bno055_unpack_gyro_config(const uint8_t bytes[2], depz_bno055_gyro_config *out);
```

### depz_bno055_unpack_gyro_config_n

```c
int depz_bno055_unpack_gyro_config_n(const uint8_t *bytes, size_t len, depz_bno055_gyro_config *out);
```

The same from a buffer of `len` bytes: -1 when shorter than 2 (contract 07
§3), else 0; trailing bytes are ignored.

### depz_bno055_pack_gyro_config

```c
size_t depz_bno055_pack_gyro_config(const depz_bno055_gyro_config *c, uint8_t out[2]);
```

/* 2 B */

### depz_bno055_mag_config

```c
typedef struct { uint8_t rate, mode, power; } depz_bno055_mag_config;
```

MAG_CONFIG (p1 0x09): rate<2:0> (2..30 Hz), mode<4:3>, power<6:5>; bit 7
is not a field (a repack drops it). Power-on 0x0B = 10 Hz, regular, normal.

### DEPZ_BNO055_MAG_CONFIG_INIT

```c
#define DEPZ_BNO055_MAG_CONFIG_INIT { 3, 1, 0 }
```

the power-on 0x0B

### depz_bno055_unpack_mag_config

```c
void depz_bno055_unpack_mag_config(uint8_t value, depz_bno055_mag_config *out);
```

### depz_bno055_pack_mag_config

```c
uint8_t depz_bno055_pack_mag_config(const depz_bno055_mag_config *c);
```

### depz_bno055_block

```c
typedef struct {
    bool    has_accel, has_mag, has_gyro, has_euler, has_quaternion,
            has_linear_accel, has_gravity, has_temperature, has_calib_stat;
    int16_t accel[3];
    int16_t mag[3];
    int16_t gyro[3];
    int16_t euler[3];        /* heading, roll, pitch */
    int16_t quaternion[4];   /* w, x, y, z */
    int16_t linear_accel[3];
    int16_t gravity[3];
    int8_t  temperature;
    uint8_t calib_stat;      /* CALIB_STAT byte */
} depz_bno055_block;
```

Raw register values found in one block read. A channel is present
(has_* true) only when the window addr..addr+len covers all its bytes.

### depz_bno055_decode_block

```c
void depz_bno055_decode_block(uint8_t addr, const uint8_t *data, size_t len, depz_bno055_block *out);
```

Unpack whatever channels the window starting at `addr` holds (data may be
NULL when len == 0). Absent channels are zeroed.

## BNO055 sensor class (live layer)

### DEPZ_BNO055_POWER_NORMAL

```c
#define DEPZ_BNO055_POWER_NORMAL  0u
```

### DEPZ_BNO055_POWER_LOW

```c
#define DEPZ_BNO055_POWER_LOW     1u
```

### DEPZ_BNO055_POWER_SUSPEND

```c
#define DEPZ_BNO055_POWER_SUSPEND 2u
```

### DEPZ_BNO055_TEMP_FROM_ACCEL

```c
#define DEPZ_BNO055_TEMP_FROM_ACCEL 0u
```

### DEPZ_BNO055_TEMP_FROM_GYRO

```c
#define DEPZ_BNO055_TEMP_FROM_GYRO  1u
```

### DEPZ_BNO055_HAS_ACCEL

```c
#define DEPZ_BNO055_HAS_ACCEL        0x001u
```

Which channels a sample carries (the block covered them whole).

### DEPZ_BNO055_HAS_MAG

```c
#define DEPZ_BNO055_HAS_MAG          0x002u
```

### DEPZ_BNO055_HAS_GYRO

```c
#define DEPZ_BNO055_HAS_GYRO         0x004u
```

### DEPZ_BNO055_HAS_EULER

```c
#define DEPZ_BNO055_HAS_EULER        0x008u
```

### DEPZ_BNO055_HAS_QUATERNION

```c
#define DEPZ_BNO055_HAS_QUATERNION   0x010u
```

### DEPZ_BNO055_HAS_LINEAR_ACCEL

```c
#define DEPZ_BNO055_HAS_LINEAR_ACCEL 0x020u
```

### DEPZ_BNO055_HAS_GRAVITY

```c
#define DEPZ_BNO055_HAS_GRAVITY      0x040u
```

### DEPZ_BNO055_HAS_TEMPERATURE

```c
#define DEPZ_BNO055_HAS_TEMPERATURE  0x080u
```

### DEPZ_BNO055_HAS_CALIBRATION

```c
#define DEPZ_BNO055_HAS_CALIBRATION  0x100u
```

### depz_bno055_sample

```c
typedef struct {
    uint64_t timestamp_us;      /* MCU µs: trigger (stream) / read completion */
    uint8_t  addr, len;
    uint8_t  raw[128];
    depz_bno055_units units;
    uint32_t present;           /* DEPZ_BNO055_HAS_* */
    double   accel[3];          /* m/s^2 or mg */
    double   mag[3];            /* µT */
    double   gyro[3];           /* dps or rps */
    double   euler[3];          /* heading, roll, pitch: degrees or radians */
    double   quaternion[4];     /* w, x, y, z, unit */
    double   linear_accel[3];
    double   gravity[3];
    double   temperature;       /* °C or °F */
    depz_bno055_calib_status calibration;
    depz_host_time host_time; /* when, on the host clock; !valid: not known (contract 07 §3) */
} depz_bno055_sample;
```

One decoded register block, scaled by the units in effect when it was read
(streams: the units at start_stream). Fusion outputs read zero outside the
fusion modes; linear_accel / gravity are always m/s^2.

### depz_bno055_status_regs

```c
typedef struct { uint8_t self_test, clk_status, status, error; } depz_bno055_status_regs;
```

ST_RESULT, SYS_CLK_STATUS, SYS_STATUS, SYS_ERR.

### depz_bno055_decode_sample

```c
void depz_bno055_decode_sample(uint64_t timestamp_us, uint8_t addr, const uint8_t *data, size_t len, const depz_bno055_units *units, depz_bno055_sample *out);
```

Decode and scale a register block (pure).

### depz_bno055_open_link

```c
int depz_bno055_open_link(depz_link *link, depz_device **out);
```

A BNO055 on a link without an identity probe (tests, replay).

### depz_is_bno055

```c
bool depz_is_bno055(const depz_device *dev);
```

### depz_bno055_bridge_info

```c
int depz_bno055_bridge_info(depz_device *dev, depz_bno055_info *out);
```

Chip ids, sensor firmware revision, bridge counters; safe while streaming.

### depz_bno055_is_alive

```c
int depz_bno055_is_alive(depz_device *dev, bool *alive);
```

The bridge passed its chip-id handshake and the ids are the BNO055's.

### depz_bno055_reset_sensor

```c
int depz_bno055_reset_sensor(depz_device *dev);
```

nRESET (~0.5 s handshake): stops any stream; CONFIG mode, power-on units,
no calibration — configure() again or restore_configuration().

### depz_bno055_read_registers

```c
int depz_bno055_read_registers(depz_device *dev, uint8_t addr, uint8_t *buf, size_t len, int page);
```

Raw registers on page 0 or 1 (page 1 refused while streaming). Most
configuration registers only take writes in CONFIG mode.

### depz_bno055_write_registers

```c
int depz_bno055_write_registers(depz_device *dev, uint8_t addr, const uint8_t *data, size_t len, int page);
```

### depz_bno055_get_operation_mode

```c
int depz_bno055_get_operation_mode(depz_device *dev, uint8_t *mode);
```

Mode switches go through CONFIG (the sensor ignores mode -> mode) and wait
the datasheet times; into a fusion mode they wait for the fusion to run.

### depz_bno055_set_operation_mode

```c
int depz_bno055_set_operation_mode(depz_device *dev, uint8_t mode);
```

### depz_bno055_get_power_mode

```c
int depz_bno055_get_power_mode(depz_device *dev, uint8_t *mode);
```

### depz_bno055_set_power_mode

```c
int depz_bno055_set_power_mode(depz_device *dev, uint8_t mode);
```

### depz_bno055_get_units

```c
int depz_bno055_get_units(depz_device *dev, depz_bno055_units *out);
```

### depz_bno055_set_units

```c
int depz_bno055_set_units(depz_device *dev, const depz_bno055_units *units);
```

### depz_bno055_get_axis_remap

```c
int depz_bno055_get_axis_remap(depz_device *dev, depz_bno055_axis_remap *out);
```

### depz_bno055_set_axis_remap

```c
int depz_bno055_set_axis_remap(depz_device *dev, const depz_bno055_axis_remap *remap);
```

### depz_bno055_set_axis_placement

```c
int depz_bno055_set_axis_placement(depz_device *dev, const char *placement);
```

A datasheet placement "P0".."P7" (P1 = default).

### depz_bno055_get_temperature_source

```c
int depz_bno055_get_temperature_source(depz_device *dev, uint8_t *source);
```

### depz_bno055_set_temperature_source

```c
int depz_bno055_set_temperature_source(depz_device *dev, uint8_t source);
```

### depz_bno055_configure

```c
int depz_bno055_configure(depz_device *dev, uint8_t mode, const depz_bno055_units *units, const depz_bno055_axis_remap *remap, const depz_bno055_calib_profile *calibration);
```

The usual session setup: CONFIG -> units (NULL = defaults) -> axis remap
(NULL = leave) -> calibration profile (NULL = leave) -> `mode`; in a fusion
mode it returns once the fusion outputs are live. Remembered for
restore_configuration() (after a reset, or when sensor_resets rose).

### depz_bno055_restore_configuration

```c
int depz_bno055_restore_configuration(depz_device *dev);
```

### depz_bno055_system_status

```c
int depz_bno055_system_status(depz_device *dev, depz_bno055_status_regs *out);
```

Status, self-test, calibration.

### depz_bno055_self_test

```c
int depz_bno055_self_test(depz_device *dev, depz_bno055_status_regs *out);
```

~0.45 s in CONFIG mode, the operating mode restored. Not while streaming.

### depz_bno055_calibration_status

```c
int depz_bno055_calibration_status(depz_device *dev, depz_bno055_calib_status *out);
```

### depz_bno055_read_calibration_profile

```c
int depz_bno055_read_calibration_profile(depz_device *dev, depz_bno055_calib_profile *out);
```

Offsets and radii; the sensor exposes them in CONFIG mode only (the driver
goes there and back). A written profile is a starting point: fusion refines
it at once.

### depz_bno055_write_calibration_profile

```c
int depz_bno055_write_calibration_profile(depz_device *dev, const depz_bno055_calib_profile *p);
```

### depz_bno055_get_sic_matrix

```c
int depz_bno055_get_sic_matrix(depz_device *dev, int16_t out[9]);
```

Soft-iron matrix, 9 x i16 row-major, 1.0 = 16384.

### depz_bno055_set_sic_matrix

```c
int depz_bno055_set_sic_matrix(depz_device *dev, const int16_t m[9]);
```

### depz_bno055_get_accel_config

```c
int depz_bno055_get_accel_config(depz_device *dev, depz_bno055_accel_config *out);
```

Page 1: raw sensor configuration (non-fusion modes only; fusion overrides
it), unique id, motion interrupts (the only interrupts on SW rev 03.11).

### depz_bno055_set_accel_config

```c
int depz_bno055_set_accel_config(depz_device *dev, const depz_bno055_accel_config *c);
```

### depz_bno055_get_gyro_config

```c
int depz_bno055_get_gyro_config(depz_device *dev, depz_bno055_gyro_config *out);
```

### depz_bno055_set_gyro_config

```c
int depz_bno055_set_gyro_config(depz_device *dev, const depz_bno055_gyro_config *c);
```

### depz_bno055_get_mag_config

```c
int depz_bno055_get_mag_config(depz_device *dev, depz_bno055_mag_config *out);
```

### depz_bno055_set_mag_config

```c
int depz_bno055_set_mag_config(depz_device *dev, const depz_bno055_mag_config *c);
```

### depz_bno055_unique_id

```c
int depz_bno055_unique_id(depz_device *dev, uint8_t out[16]);
```

### depz_bno055_get_interrupt_enable

```c
int depz_bno055_get_interrupt_enable(depz_device *dev, uint8_t *mask);
```

### depz_bno055_set_interrupt_enable

```c
int depz_bno055_set_interrupt_enable(depz_device *dev, uint8_t mask);
```

### depz_bno055_get_interrupt_mask

```c
int depz_bno055_get_interrupt_mask(depz_device *dev, uint8_t *mask);
```

### depz_bno055_set_interrupt_mask

```c
int depz_bno055_set_interrupt_mask(depz_device *dev, uint8_t mask);
```

### depz_bno055_set_interrupt_setting

```c
int depz_bno055_set_interrupt_setting(depz_device *dev, uint8_t reg, uint8_t value);
```

One page-1 motion-interrupt setting (0x11..0x1F), raw.

### depz_bno055_read_interrupt_status

```c
int depz_bno055_read_interrupt_status(depz_device *dev, uint8_t *status);
```

INT_STA — clears on read.

### depz_bno055_clear_interrupt

```c
int depz_bno055_clear_interrupt(depz_device *dev);
```

SYS_TRIGGER RST_INT: reset the status bits and the INT pin.

### depz_bno055_read_sample

```c
int depz_bno055_read_sample(depz_device *dev, uint8_t addr, uint8_t len, depz_bno055_sample *out);
```

Data.
Poll a block (addr, len = DEPZ_BNO055_FULL_BLOCK_* by default); works
alongside a stream.

### depz_bno055_read_quaternion

```c
int depz_bno055_read_quaternion(depz_device *dev, double q[4]);
```

/* w, x, y, z */

### depz_bno055_start_stream

```c
int depz_bno055_start_stream(depz_device *dev, uint16_t period_ms, uint8_t addr, uint8_t len, uint8_t trigger);
```

Read `len` bytes at `addr` every `period_ms` (TIMER; fusion runs at 100 Hz,
so 10 ms is the useful floor) — or on each INT edge (motion interrupts only
on SW 03.11) with `period_ms` as a watchdog, 0 = none. Replaces a stream.

### depz_bno055_stop_stream

```c
int depz_bno055_stop_stream(depz_device *dev);
```

### depz_bno055_streaming

```c
bool depz_bno055_streaming(const depz_device *dev);
```

### depz_bno055_samples

```c
depz_stream *depz_bno055_samples(depz_device *dev);
```

The samples stream: depz_bno055_sample items (default subscription size
256; next() names RPT_BNO_REG_STREAM). NULL + DEPZ_E_WRONG_TYPE on a
device of another class.
