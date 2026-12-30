<!-- generated from ../bno086/ — edit those pages -->
# BNO085 (IMU) — API reference

The public API for the BNO085 (IMU) sensor. Transport, discovery,
the common command/report codecs and other cross-sensor symbols
live in the [top-level API reference](../api.md).

The codecs come first (`depz_sensor_sdk.h`: SHTP framing, SH-2
encoders and parsers, input reports, scaling); the live sensor
class (`depz_sensor_io.h`) is built from them and follows. One
class serves the BNO085 and the BNO086.

Auto-generated from the header's doc-comments — edit them in the
header, not this file.

## Contents

- **BNO085 (IMU)**: [`DEPZ_BNO086_CMD_SENSOR_RESET`](#depz_bno086_cmd_sensor_reset), [`DEPZ_BNO086_CMD_SENSOR_WAKE_UP`](#depz_bno086_cmd_sensor_wake_up), [`DEPZ_BNO086_CMD_SEND_SHTP_PACKET`](#depz_bno086_cmd_send_shtp_packet), [`DEPZ_BNO086_RPT_DATA`](#depz_bno086_rpt_data), [`depz_bno086_unpack_data`](#depz_bno086_unpack_data), [`DEPZ_SHTP_HEADER_SIZE`](#depz_shtp_header_size), [`DEPZ_SHTP_LENGTH_MASK`](#depz_shtp_length_mask), [`DEPZ_SHTP_CONTINUATION`](#depz_shtp_continuation), [`DEPZ_SHTP_NUM_CHANNELS`](#depz_shtp_num_channels), [`DEPZ_SHTP_MAX_TX_FRAME`](#depz_shtp_max_tx_frame), [`depz_shtp_channel_id`](#depz_shtp_channel_id), [`DEPZ_SHTP_EXEC_RESET`](#depz_shtp_exec_reset), [`DEPZ_SHTP_EXEC_ON`](#depz_shtp_exec_on), [`DEPZ_SHTP_EXEC_SLEEP`](#depz_shtp_exec_sleep), [`depz_shtp_header`](#depz_shtp_header), [`DEPZ_SHTP_HEADER_INIT`](#depz_shtp_header_init), [`depz_shtp_pack_header_checked`](#depz_shtp_pack_header_checked), [`depz_shtp_pack_header`](#depz_shtp_pack_header), [`depz_shtp_unpack_header`](#depz_shtp_unpack_header), [`depz_shtp_rx_channel`](#depz_shtp_rx_channel), [`depz_shtp_layer`](#depz_shtp_layer), [`depz_shtp_init`](#depz_shtp_init), [`depz_shtp_free`](#depz_shtp_free), [`depz_shtp_reset_tx`](#depz_shtp_reset_tx), [`depz_shtp_next_frame`](#depz_shtp_next_frame), [`depz_shtp_cargo`](#depz_shtp_cargo), [`depz_shtp_feed_ex`](#depz_shtp_feed_ex), [`depz_bno_pack_set_feature`](#depz_bno_pack_set_feature), [`depz_bno_pack_get_feature_request`](#depz_bno_pack_get_feature_request), [`depz_bno_pack_product_id_request`](#depz_bno_pack_product_id_request), [`depz_bno_pack_command_request`](#depz_bno_pack_command_request), [`depz_bno_pack_frs_read_request`](#depz_bno_pack_frs_read_request), [`depz_bno_pack_frs_write_request`](#depz_bno_pack_frs_write_request), [`depz_bno_pack_frs_write_data`](#depz_bno_pack_frs_write_data), [`depz_bno_pack_interactive_calibration`](#depz_bno_pack_interactive_calibration), [`depz_bno_pack_force_flush`](#depz_bno_pack_force_flush), [`DEPZ_BNO_SENSOR_ACCELEROMETER`](#depz_bno_sensor_accelerometer), [`DEPZ_BNO_SENSOR_GYROSCOPE`](#depz_bno_sensor_gyroscope), [`DEPZ_BNO_SENSOR_MAGNETOMETER`](#depz_bno_sensor_magnetometer), [`DEPZ_BNO_SENSOR_LINEAR_ACCELERATION`](#depz_bno_sensor_linear_acceleration), [`DEPZ_BNO_SENSOR_ROTATION_VECTOR`](#depz_bno_sensor_rotation_vector), [`DEPZ_BNO_SENSOR_GRAVITY`](#depz_bno_sensor_gravity), [`DEPZ_BNO_SENSOR_UNCALIBRATED_GYROSCOPE`](#depz_bno_sensor_uncalibrated_gyroscope), [`DEPZ_BNO_SENSOR_GAME_ROTATION_VECTOR`](#depz_bno_sensor_game_rotation_vector), [`DEPZ_BNO_SENSOR_GEOMAGNETIC_ROTATION_VECTOR`](#depz_bno_sensor_geomagnetic_rotation_vector), [`DEPZ_BNO_SENSOR_UNCALIBRATED_MAGNETOMETER`](#depz_bno_sensor_uncalibrated_magnetometer), [`DEPZ_BNO_SENSOR_TAP_DETECTOR`](#depz_bno_sensor_tap_detector), [`DEPZ_BNO_SENSOR_STEP_COUNTER`](#depz_bno_sensor_step_counter), [`DEPZ_BNO_SENSOR_SIGNIFICANT_MOTION`](#depz_bno_sensor_significant_motion), [`DEPZ_BNO_SENSOR_STABILITY_CLASSIFIER`](#depz_bno_sensor_stability_classifier), [`DEPZ_BNO_SENSOR_RAW_ACCELEROMETER`](#depz_bno_sensor_raw_accelerometer), [`DEPZ_BNO_SENSOR_RAW_GYROSCOPE`](#depz_bno_sensor_raw_gyroscope), [`DEPZ_BNO_SENSOR_RAW_MAGNETOMETER`](#depz_bno_sensor_raw_magnetometer), [`DEPZ_BNO_SENSOR_STEP_DETECTOR`](#depz_bno_sensor_step_detector), [`DEPZ_BNO_SENSOR_SHAKE_DETECTOR`](#depz_bno_sensor_shake_detector), [`DEPZ_BNO_SENSOR_FLIP_DETECTOR`](#depz_bno_sensor_flip_detector), [`DEPZ_BNO_SENSOR_PICKUP_DETECTOR`](#depz_bno_sensor_pickup_detector), [`DEPZ_BNO_SENSOR_STABILITY_DETECTOR`](#depz_bno_sensor_stability_detector), [`DEPZ_BNO_SENSOR_PERSONAL_ACTIVITY_CLASSIFIER`](#depz_bno_sensor_personal_activity_classifier), [`DEPZ_BNO_SENSOR_SLEEP_DETECTOR`](#depz_bno_sensor_sleep_detector), [`DEPZ_BNO_SENSOR_TILT_DETECTOR`](#depz_bno_sensor_tilt_detector), [`DEPZ_BNO_SENSOR_POCKET_DETECTOR`](#depz_bno_sensor_pocket_detector), [`DEPZ_BNO_SENSOR_CIRCLE_DETECTOR`](#depz_bno_sensor_circle_detector), [`DEPZ_BNO_SENSOR_HEART_RATE_MONITOR`](#depz_bno_sensor_heart_rate_monitor), [`DEPZ_BNO_SENSOR_ARVR_STABILIZED_RV`](#depz_bno_sensor_arvr_stabilized_rv), [`DEPZ_BNO_SENSOR_ARVR_STABILIZED_GAME_RV`](#depz_bno_sensor_arvr_stabilized_game_rv), [`DEPZ_BNO_SENSOR_GYRO_INTEGRATED_RV`](#depz_bno_sensor_gyro_integrated_rv), [`DEPZ_BNO_SENSOR_MOTION_REQUEST`](#depz_bno_sensor_motion_request), [`DEPZ_SH2_COMMAND_RESPONSE`](#depz_sh2_command_response), [`DEPZ_SH2_COMMAND_REQUEST`](#depz_sh2_command_request), [`DEPZ_SH2_FRS_READ_RESPONSE`](#depz_sh2_frs_read_response), [`DEPZ_SH2_FRS_READ_REQUEST`](#depz_sh2_frs_read_request), [`DEPZ_SH2_FRS_WRITE_RESPONSE`](#depz_sh2_frs_write_response), [`DEPZ_SH2_FRS_WRITE_DATA`](#depz_sh2_frs_write_data), [`DEPZ_SH2_FRS_WRITE_REQUEST`](#depz_sh2_frs_write_request), [`DEPZ_SH2_PRODUCT_ID_RESPONSE`](#depz_sh2_product_id_response), [`DEPZ_SH2_PRODUCT_ID_REQUEST`](#depz_sh2_product_id_request), [`DEPZ_SH2_GET_FEATURE_RESPONSE`](#depz_sh2_get_feature_response), [`DEPZ_SH2_SET_FEATURE_COMMAND`](#depz_sh2_set_feature_command), [`DEPZ_SH2_GET_FEATURE_REQUEST`](#depz_sh2_get_feature_request), [`DEPZ_SH2_FORCE_SENSOR_FLUSH`](#depz_sh2_force_sensor_flush), [`DEPZ_SH2_CMD_ERRORS`](#depz_sh2_cmd_errors), [`DEPZ_SH2_CMD_COUNTER`](#depz_sh2_cmd_counter), [`DEPZ_SH2_CMD_TARE`](#depz_sh2_cmd_tare), [`DEPZ_SH2_CMD_INITIALIZE`](#depz_sh2_cmd_initialize), [`DEPZ_SH2_CMD_SAVE_DCD`](#depz_sh2_cmd_save_dcd), [`DEPZ_SH2_CMD_ME_CALIBRATE`](#depz_sh2_cmd_me_calibrate), [`DEPZ_SH2_CMD_PERIODIC_DCD_CONFIG`](#depz_sh2_cmd_periodic_dcd_config), [`DEPZ_SH2_CMD_GET_OSCILLATOR_TYPE`](#depz_sh2_cmd_get_oscillator_type), [`DEPZ_SH2_CMD_CLEAR_DCD_AND_RESET`](#depz_sh2_cmd_clear_dcd_and_reset), [`DEPZ_SH2_CMD_INTERACTIVE_CALIBRATION`](#depz_sh2_cmd_interactive_calibration), [`DEPZ_BNO_MOTION_INTENT_UNKNOWN`](#depz_bno_motion_intent_unknown), [`DEPZ_BNO_MOTION_INTENT_STATIONARY_NO_VIBRATION`](#depz_bno_motion_intent_stationary_no_vibration), [`DEPZ_BNO_MOTION_INTENT_STATIONARY_WITH_VIBRATION`](#depz_bno_motion_intent_stationary_with_vibration), [`DEPZ_BNO_MOTION_INTENT_IN_MOTION`](#depz_bno_motion_intent_in_motion), [`DEPZ_BNO_MOTION_INTENT_IN_MOTION_ACCELERATING`](#depz_bno_motion_intent_in_motion_accelerating), [`DEPZ_BNO_FEATURE_WAKEUP`](#depz_bno_feature_wakeup), [`DEPZ_BNO_FEATURE_ALWAYS_ON`](#depz_bno_feature_always_on), [`DEPZ_BNO_TARE_X`](#depz_bno_tare_x), [`DEPZ_BNO_TARE_Y`](#depz_bno_tare_y), [`DEPZ_BNO_TARE_Z`](#depz_bno_tare_z), [`DEPZ_BNO_TARE_ALL`](#depz_bno_tare_all), [`DEPZ_BNO_TARE_BASIS_RV`](#depz_bno_tare_basis_rv), [`DEPZ_BNO_TARE_BASIS_GAME_RV`](#depz_bno_tare_basis_game_rv), [`DEPZ_BNO_TARE_BASIS_GEOMAG_RV`](#depz_bno_tare_basis_geomag_rv), [`DEPZ_BNO_TARE_BASIS_GYRO_RV`](#depz_bno_tare_basis_gyro_rv), [`DEPZ_BNO_TARE_BASIS_ARVR_RV`](#depz_bno_tare_basis_arvr_rv), [`DEPZ_BNO_TARE_BASIS_ARVR_GAME_RV`](#depz_bno_tare_basis_arvr_game_rv), [`DEPZ_BNO_OSC_INTERNAL`](#depz_bno_osc_internal), [`DEPZ_BNO_OSC_EXT_CRYSTAL`](#depz_bno_osc_ext_crystal), [`DEPZ_BNO_OSC_EXT_CLOCK`](#depz_bno_osc_ext_clock), [`DEPZ_BNO_ERR_SOURCE_NO_MORE`](#depz_bno_err_source_no_more), [`DEPZ_BNO_FRS_STATIC_CALIBRATION_AGM`](#depz_bno_frs_static_calibration_agm), [`DEPZ_BNO_FRS_NOMINAL_CALIBRATION`](#depz_bno_frs_nominal_calibration), [`DEPZ_BNO_FRS_DYNAMIC_CALIBRATION`](#depz_bno_frs_dynamic_calibration), [`DEPZ_BNO_FRS_ME_POWER_MGMT`](#depz_bno_frs_me_power_mgmt), [`DEPZ_BNO_FRS_SYSTEM_ORIENTATION`](#depz_bno_frs_system_orientation), [`DEPZ_BNO_FRS_ACCEL_ORIENTATION`](#depz_bno_frs_accel_orientation), [`DEPZ_BNO_FRS_GYROSCOPE_ORIENTATION`](#depz_bno_frs_gyroscope_orientation), [`DEPZ_BNO_FRS_MAGNETOMETER_ORIENTATION`](#depz_bno_frs_magnetometer_orientation), [`DEPZ_BNO_FRS_ARVR_STABILIZATION_RV`](#depz_bno_frs_arvr_stabilization_rv), [`DEPZ_BNO_FRS_ARVR_STABILIZATION_GRV`](#depz_bno_frs_arvr_stabilization_grv), [`DEPZ_BNO_FRS_SIG_MOTION_DETECT_CONFIG`](#depz_bno_frs_sig_motion_detect_config), [`DEPZ_BNO_FRS_SHAKE_DETECT_CONFIG`](#depz_bno_frs_shake_detect_config), [`DEPZ_BNO_FRS_STABILITY_DETECTOR_CONFIG`](#depz_bno_frs_stability_detector_config), [`DEPZ_BNO_FRS_ACTIVITY_TRACKER_CONFIG`](#depz_bno_frs_activity_tracker_config), [`DEPZ_BNO_FRS_GYRO_INTEGRATED_RV_CONFIG`](#depz_bno_frs_gyro_integrated_rv_config), [`DEPZ_BNO_FRS_READ_NO_ERROR`](#depz_bno_frs_read_no_error), [`DEPZ_BNO_FRS_READ_UNRECOGNIZED_TYPE`](#depz_bno_frs_read_unrecognized_type), [`DEPZ_BNO_FRS_READ_BUSY`](#depz_bno_frs_read_busy), [`DEPZ_BNO_FRS_READ_COMPLETED`](#depz_bno_frs_read_completed), [`DEPZ_BNO_FRS_READ_OFFSET_OUT_OF_RANGE`](#depz_bno_frs_read_offset_out_of_range), [`DEPZ_BNO_FRS_READ_RECORD_EMPTY`](#depz_bno_frs_read_record_empty), [`DEPZ_BNO_FRS_READ_BLOCK_COMPLETED`](#depz_bno_frs_read_block_completed), [`DEPZ_BNO_FRS_READ_BLOCK_AND_READ_COMPLETED`](#depz_bno_frs_read_block_and_read_completed), [`DEPZ_BNO_FRS_READ_DEVICE_ERROR`](#depz_bno_frs_read_device_error), [`DEPZ_BNO_FRS_WRITE_WORDS_RECEIVED`](#depz_bno_frs_write_words_received), [`DEPZ_BNO_FRS_WRITE_UNRECOGNIZED_TYPE`](#depz_bno_frs_write_unrecognized_type), [`DEPZ_BNO_FRS_WRITE_BUSY`](#depz_bno_frs_write_busy), [`DEPZ_BNO_FRS_WRITE_COMPLETED`](#depz_bno_frs_write_completed), [`DEPZ_BNO_FRS_WRITE_MODE_READY`](#depz_bno_frs_write_mode_ready), [`DEPZ_BNO_FRS_WRITE_FAILED`](#depz_bno_frs_write_failed), [`DEPZ_BNO_FRS_WRITE_NOT_IN_WRITE_MODE`](#depz_bno_frs_write_not_in_write_mode), [`DEPZ_BNO_FRS_WRITE_INVALID_LENGTH`](#depz_bno_frs_write_invalid_length), [`DEPZ_BNO_FRS_WRITE_RECORD_VALID`](#depz_bno_frs_write_record_valid), [`DEPZ_BNO_FRS_WRITE_RECORD_INVALID`](#depz_bno_frs_write_record_invalid), [`depz_bno_feature`](#depz_bno_feature), [`depz_bno_product_id`](#depz_bno_product_id), [`depz_bno_command_response`](#depz_bno_command_response), [`depz_bno_frs_read_response`](#depz_bno_frs_read_response), [`depz_bno_frs_write_response`](#depz_bno_frs_write_response), [`depz_bno_unpack_feature_response`](#depz_bno_unpack_feature_response), [`depz_bno_unpack_product_id`](#depz_bno_unpack_product_id), [`depz_bno_unpack_command_response`](#depz_bno_unpack_command_response), [`depz_bno_unpack_frs_read_response`](#depz_bno_unpack_frs_read_response), [`depz_bno_unpack_frs_write_response`](#depz_bno_unpack_frs_write_response), [`depz_bno_control_report_len`](#depz_bno_control_report_len), [`depz_bno_metadata`](#depz_bno_metadata), [`depz_bno_metadata_from_words`](#depz_bno_metadata_from_words), [`depz_bno_metadata_record`](#depz_bno_metadata_record), [`DEPZ_BNO_BASE_TIMESTAMP_REF`](#depz_bno_base_timestamp_ref), [`DEPZ_BNO_TIMESTAMP_REBASE`](#depz_bno_timestamp_rebase), [`DEPZ_BNO_FLUSH_COMPLETED`](#depz_bno_flush_completed), [`depz_bno_report_type`](#depz_bno_report_type), [`depz_bno_report_type_str`](#depz_bno_report_type_str), [`depz_bno_report`](#depz_bno_report), [`depz_bno_parse_input_cargo`](#depz_bno_parse_input_cargo), [`depz_bno_parse_gyro_rv`](#depz_bno_parse_gyro_rv), [`DEPZ_BNO_RV_ACCURACY_Q`](#depz_bno_rv_accuracy_q), [`DEPZ_BNO_GYRO_RV_ANGVEL_Q`](#depz_bno_gyro_rv_angvel_q), [`depz_bno_q_point`](#depz_bno_q_point), [`depz_bno_report_xyz`](#depz_bno_report_xyz), [`depz_bno_report_bias`](#depz_bno_report_bias), [`depz_bno_report_quaternion`](#depz_bno_report_quaternion), [`depz_bno_report_accuracy_rad`](#depz_bno_report_accuracy_rad), [`depz_bno_report_angular_velocity`](#depz_bno_report_angular_velocity), [`depz_bno_report_scalar`](#depz_bno_report_scalar)
- **BNO085 / BNO086 sensor class (live layer)**: [`DEPZ_BNO086_BUSY_RETRIES`](#depz_bno086_busy_retries), [`DEPZ_BNO086_BUSY_BACKOFF_MS`](#depz_bno086_busy_backoff_ms), [`DEPZ_BNO086_RATE_LOW_FACTOR`](#depz_bno086_rate_low_factor), [`DEPZ_BNO086_RATE_HIGH_FACTOR`](#depz_bno086_rate_high_factor), [`depz_bno086_feature_request`](#depz_bno086_feature_request), [`DEPZ_BNO086_FEATURE_REQUEST_INIT`](#depz_bno086_feature_request_init), [`depz_bno086_calibration`](#depz_bno086_calibration), [`depz_bno086_error_record`](#depz_bno086_error_record), [`depz_bno086_counts`](#depz_bno086_counts), [`depz_bno086_open_link`](#depz_bno086_open_link), [`depz_is_bno086`](#depz_is_bno086), [`depz_bno086_hardware_reset`](#depz_bno086_hardware_reset), [`depz_bno086_wake`](#depz_bno086_wake), [`depz_bno086_sleep`](#depz_bno086_sleep), [`depz_bno086_power_on`](#depz_bno086_power_on), [`depz_bno086_advertisement`](#depz_bno086_advertisement), [`depz_bno086_product_id`](#depz_bno086_product_id), [`depz_bno086_product_ids`](#depz_bno086_product_ids), [`depz_bno086_enable`](#depz_bno086_enable), [`depz_bno086_enable_ex`](#depz_bno086_enable_ex), [`depz_bno086_rate_ok`](#depz_bno086_rate_ok), [`depz_bno086_disable`](#depz_bno086_disable), [`depz_bno086_get_feature`](#depz_bno086_get_feature), [`depz_bno086_reports`](#depz_bno086_reports), [`depz_bno086_shtp_discarded`](#depz_bno086_shtp_discarded), [`depz_bno086_tare_now`](#depz_bno086_tare_now), [`depz_bno086_persist_tare`](#depz_bno086_persist_tare), [`depz_bno086_set_reorientation`](#depz_bno086_set_reorientation), [`depz_bno086_set_calibration`](#depz_bno086_set_calibration), [`depz_bno086_get_calibration`](#depz_bno086_get_calibration), [`depz_bno086_save_dcd`](#depz_bno086_save_dcd), [`depz_bno086_configure_periodic_dcd`](#depz_bno086_configure_periodic_dcd), [`depz_bno086_set_motion_intent`](#depz_bno086_set_motion_intent), [`depz_bno086_enable_motion_request`](#depz_bno086_enable_motion_request), [`depz_bno086_flush`](#depz_bno086_flush), [`depz_bno086_frs_read`](#depz_bno086_frs_read), [`depz_bno086_frs_write`](#depz_bno086_frs_write), [`depz_bno086_get_metadata`](#depz_bno086_get_metadata), [`depz_bno086_get_oscillator_type`](#depz_bno086_get_oscillator_type), [`depz_bno086_clear_dcd_and_reset`](#depz_bno086_clear_dcd_and_reset), [`depz_bno086_get_errors`](#depz_bno086_get_errors), [`depz_bno086_get_counts`](#depz_bno086_get_counts), [`depz_bno086_clear_counts`](#depz_bno086_clear_counts), [`depz_bno086_command`](#depz_bno086_command), [`depz_bno086_send_shtp`](#depz_bno086_send_shtp)

## BNO085 (IMU)

### DEPZ_BNO086_CMD_SENSOR_RESET

```c
#define DEPZ_BNO086_CMD_SENSOR_RESET      0x32
```

Bridge commands and report (contract 05 §1). SEND_SHTP_PACKET is answered
with RPT_STATUS at once (OK, or ERR_BUSY: retry after >= 200 ms); every
inbound SHTP frame arrives as RPT_DATA with cmd 0 (ERRATA E2).

### DEPZ_BNO086_CMD_SENSOR_WAKE_UP

```c
#define DEPZ_BNO086_CMD_SENSOR_WAKE_UP    0x33
```

### DEPZ_BNO086_CMD_SEND_SHTP_PACKET

```c
#define DEPZ_BNO086_CMD_SEND_SHTP_PACKET  0x34
```

### DEPZ_BNO086_RPT_DATA

```c
#define DEPZ_BNO086_RPT_DATA              0x91
```

### depz_bno086_unpack_data

```c
int depz_bno086_unpack_data(const uint8_t *p, size_t len, uint64_t *capture_us, const uint8_t **shtp, size_t *shtp_len);
```

RPT_DATA payload: cmd u8, capture timestamp u64 (MCU µs), SHTP frame.
Returns 0 (the frame points into `p`), -1 when shorter than 9 bytes.

### DEPZ_SHTP_HEADER_SIZE

```c
#define DEPZ_SHTP_HEADER_SIZE   4
```

### DEPZ_SHTP_LENGTH_MASK

```c
#define DEPZ_SHTP_LENGTH_MASK   0x7FFFu
```

### DEPZ_SHTP_CONTINUATION

```c
#define DEPZ_SHTP_CONTINUATION  0x8000u
```

### DEPZ_SHTP_NUM_CHANNELS

```c
#define DEPZ_SHTP_NUM_CHANNELS  6
```

### DEPZ_SHTP_MAX_TX_FRAME

```c
#define DEPZ_SHTP_MAX_TX_FRAME  64
```

one MCU transmit slot (ERRATA E2)

### depz_shtp_channel_id

```c
typedef enum {
    DEPZ_SHTP_CH_COMMAND     = 0,
    DEPZ_SHTP_CH_EXECUTABLE  = 1,
    DEPZ_SHTP_CH_CONTROL     = 2,
    DEPZ_SHTP_CH_INPUT_NORMAL = 3,
    DEPZ_SHTP_CH_INPUT_WAKE  = 4,
    DEPZ_SHTP_CH_GYRO_RV     = 5
} depz_shtp_channel_id;
```

### DEPZ_SHTP_EXEC_RESET

```c
#define DEPZ_SHTP_EXEC_RESET 0x01
```

One-byte host writes on the executable channel (contract 05 §6a); the hub
answers none of them. RESET restarts the hub (the 0x01 reset-complete
follows on the same channel); SLEEP stops every report except those enabled
with DEPZ_BNO_FEATURE_WAKEUP | DEPZ_BNO_FEATURE_ALWAYS_ON, keeping the
configuration; ON ends SLEEP and every report resumes at its rate.

### DEPZ_SHTP_EXEC_ON

```c
#define DEPZ_SHTP_EXEC_ON    0x02
```

### DEPZ_SHTP_EXEC_SLEEP

```c
#define DEPZ_SHTP_EXEC_SLEEP 0x03
```

### depz_shtp_header

```c
typedef struct {
    uint16_t length;      /* cargo length incl. this 4-byte header */
    uint8_t  channel;
    uint8_t  seq;
    bool     continuation;
} depz_shtp_header;
```

### DEPZ_SHTP_HEADER_INIT

```c
#define DEPZ_SHTP_HEADER_INIT { 0, 0, 0, false }
```

### depz_shtp_pack_header_checked

```c
int depz_shtp_pack_header_checked(const depz_shtp_header *hdr, uint8_t out[4]);
```

Pack a header. `length` is a 15-bit field: depz_shtp_pack_header_checked
returns -1 and writes nothing when it is > 0x7FFF (contract 07 §3), else 0.
depz_shtp_pack_header (kept for compatibility) cannot report that and
masks the length to 15 bits — prefer the checked form.

### depz_shtp_pack_header

```c
void depz_shtp_pack_header(const depz_shtp_header *hdr, uint8_t out[4]);
```

### depz_shtp_unpack_header

```c
void depz_shtp_unpack_header(const uint8_t in[4], depz_shtp_header *out);
```

### depz_shtp_rx_channel

```c
typedef struct {
    uint8_t *buf;
    size_t   received;
    size_t   expected;
    size_t   cap;
    uint8_t  seq;
    bool     active;
    uint64_t capture_us;  /* capture of the fragment that started the cargo */
} depz_shtp_rx_channel;
```

Per-channel TX sequence counters + RX cargo reassembly.

### depz_shtp_layer

```c
typedef struct {
    depz_shtp_rx_channel rx[DEPZ_SHTP_NUM_CHANNELS];
    uint8_t  tx_seq[DEPZ_SHTP_NUM_CHANNELS];
    uint64_t discarded;   /* incomplete/orphan cargos and channel >= 6 frames thrown away */
} depz_shtp_layer;
```

### depz_shtp_init

```c
void depz_shtp_init(depz_shtp_layer *l);
```

### depz_shtp_free

```c
void depz_shtp_free(depz_shtp_layer *l);
```

### depz_shtp_reset_tx

```c
void depz_shtp_reset_tx(depz_shtp_layer *l);
```

Restart the TX sequence counters only; partial inbound cargos stay.

### depz_shtp_next_frame

```c
size_t depz_shtp_next_frame(depz_shtp_layer *l, uint8_t channel, const uint8_t *payload, size_t payload_len, uint8_t *out, size_t out_cap);
```

Build one single-fragment TX frame, consuming the channel's TX seq. Returns
frame length, or 0 on error (bad channel / payload exceeds the MCU slot /
capacity).

### depz_shtp_cargo

```c
typedef struct {
    uint8_t  channel;
    uint8_t  seq;         /* first fragment's seq */
    const uint8_t *payload;
    size_t   payload_len;
    uint64_t capture_us;  /* first fragment's capture (contract 05 §3) */
} depz_shtp_cargo;
```

One reassembled cargo (payload excludes all SHTP headers).

### depz_shtp_feed_ex

```c
int depz_shtp_feed_ex(depz_shtp_layer *l, const uint8_t *frame, size_t frame_len, uint64_t capture_us, depz_shtp_cargo *out);
```

Feed one inbound frame with its RPT_DATA capture time (0 when unknown).
Returns 1 when a cargo completes (fills *out, whose payload points into the
channel buffer, valid until the next feed on that channel), 0 otherwise;
-1 on allocation failure. The completed cargo carries the FIRST fragment's
capture in out->capture_us — the base its 0xFB timestamps refer to
(contract 05 §3, §5).

### depz_bno_pack_set_feature

```c
size_t depz_bno_pack_set_feature(uint8_t sensor_id, uint8_t flags, uint16_t sensitivity, uint32_t interval_us, uint32_t batch_us, uint32_t cfg_word, uint8_t out[17]);
```

SET_FEATURE_COMMAND 0xFD, 17 B.

### depz_bno_pack_get_feature_request

```c
size_t depz_bno_pack_get_feature_request(uint8_t sensor_id, uint8_t out[2]);
```

GET_FEATURE_REQUEST 0xFE, 2 B.

### depz_bno_pack_product_id_request

```c
size_t depz_bno_pack_product_id_request(uint8_t out[2]);
```

PRODUCT_ID_REQUEST 0xF9, 2 B.

### depz_bno_pack_command_request

```c
size_t depz_bno_pack_command_request(uint8_t seq, uint8_t command, const uint8_t *params, size_t nparams, uint8_t out[12]);
```

COMMAND_REQUEST 0xF2, 12 B (params zero-padded, up to 9 B). Returns 12, or
0 (nothing written) when nparams > 9.

### depz_bno_pack_frs_read_request

```c
size_t depz_bno_pack_frs_read_request(uint16_t frs_type, uint16_t offset_words, uint16_t block_words, uint8_t out[8]);
```

FRS_READ_REQUEST 0xF4, 8 B.

### depz_bno_pack_frs_write_request

```c
size_t depz_bno_pack_frs_write_request(uint16_t frs_type, uint16_t length_words, uint8_t out[6]);
```

FRS_WRITE_REQUEST 0xF7, 6 B.

### depz_bno_pack_frs_write_data

```c
size_t depz_bno_pack_frs_write_data(uint16_t offset_words, const uint32_t *words, size_t nwords, uint8_t *out, size_t out_cap);
```

FRS_WRITE_DATA 0xF6, always 12 B (contract 05 §6): `nwords` is 1 or 2, and
a single word is followed by a zero word1. Returns 12, or 0 when nwords is
not 1 or 2 or out_cap < 12.

### depz_bno_pack_interactive_calibration

```c
size_t depz_bno_pack_interactive_calibration(uint8_t seq, uint8_t intent, uint8_t out[12]);
```

Interactive Calibration: COMMAND_REQUEST 0xF2 with command 0x0E and P0 =
`intent` (DEPZ_BNO_MOTION_INTENT_*), 12 B. BNO085 only, no response (SH-2
§6.4.12); a BNO085 ignores it.

### depz_bno_pack_force_flush

```c
size_t depz_bno_pack_force_flush(uint8_t sensor_id, uint8_t out[2]);
```

FORCE_SENSOR_FLUSH 0xF0 + sensor id, 2 B (SH-2 §6.5.6): the hub sends the
sensor's batched reports now and answers with the header-less Flush
Completed (DEPZ_BNO_FLUSH_COMPLETED) on the input channel.

### DEPZ_BNO_SENSOR_ACCELEROMETER

```c
#define DEPZ_BNO_SENSOR_ACCELEROMETER            0x01u
```

SH-2 sensor ids (the input report ids) — what Set Feature takes, and the
`sensor_id` of a report. Not the depz_bno_report_type catalog.

### DEPZ_BNO_SENSOR_GYROSCOPE

```c
#define DEPZ_BNO_SENSOR_GYROSCOPE                0x02u
```

### DEPZ_BNO_SENSOR_MAGNETOMETER

```c
#define DEPZ_BNO_SENSOR_MAGNETOMETER             0x03u
```

### DEPZ_BNO_SENSOR_LINEAR_ACCELERATION

```c
#define DEPZ_BNO_SENSOR_LINEAR_ACCELERATION      0x04u
```

### DEPZ_BNO_SENSOR_ROTATION_VECTOR

```c
#define DEPZ_BNO_SENSOR_ROTATION_VECTOR          0x05u
```

### DEPZ_BNO_SENSOR_GRAVITY

```c
#define DEPZ_BNO_SENSOR_GRAVITY                  0x06u
```

### DEPZ_BNO_SENSOR_UNCALIBRATED_GYROSCOPE

```c
#define DEPZ_BNO_SENSOR_UNCALIBRATED_GYROSCOPE   0x07u
```

### DEPZ_BNO_SENSOR_GAME_ROTATION_VECTOR

```c
#define DEPZ_BNO_SENSOR_GAME_ROTATION_VECTOR     0x08u
```

### DEPZ_BNO_SENSOR_GEOMAGNETIC_ROTATION_VECTOR

```c
#define DEPZ_BNO_SENSOR_GEOMAGNETIC_ROTATION_VECTOR 0x09u
```

### DEPZ_BNO_SENSOR_UNCALIBRATED_MAGNETOMETER

```c
#define DEPZ_BNO_SENSOR_UNCALIBRATED_MAGNETOMETER 0x0Fu
```

### DEPZ_BNO_SENSOR_TAP_DETECTOR

```c
#define DEPZ_BNO_SENSOR_TAP_DETECTOR             0x10u
```

### DEPZ_BNO_SENSOR_STEP_COUNTER

```c
#define DEPZ_BNO_SENSOR_STEP_COUNTER             0x11u
```

### DEPZ_BNO_SENSOR_SIGNIFICANT_MOTION

```c
#define DEPZ_BNO_SENSOR_SIGNIFICANT_MOTION       0x12u
```

### DEPZ_BNO_SENSOR_STABILITY_CLASSIFIER

```c
#define DEPZ_BNO_SENSOR_STABILITY_CLASSIFIER     0x13u
```

### DEPZ_BNO_SENSOR_RAW_ACCELEROMETER

```c
#define DEPZ_BNO_SENSOR_RAW_ACCELEROMETER        0x14u
```

### DEPZ_BNO_SENSOR_RAW_GYROSCOPE

```c
#define DEPZ_BNO_SENSOR_RAW_GYROSCOPE            0x15u
```

### DEPZ_BNO_SENSOR_RAW_MAGNETOMETER

```c
#define DEPZ_BNO_SENSOR_RAW_MAGNETOMETER         0x16u
```

### DEPZ_BNO_SENSOR_STEP_DETECTOR

```c
#define DEPZ_BNO_SENSOR_STEP_DETECTOR            0x18u
```

### DEPZ_BNO_SENSOR_SHAKE_DETECTOR

```c
#define DEPZ_BNO_SENSOR_SHAKE_DETECTOR           0x19u
```

### DEPZ_BNO_SENSOR_FLIP_DETECTOR

```c
#define DEPZ_BNO_SENSOR_FLIP_DETECTOR            0x1Au
```

### DEPZ_BNO_SENSOR_PICKUP_DETECTOR

```c
#define DEPZ_BNO_SENSOR_PICKUP_DETECTOR          0x1Bu
```

### DEPZ_BNO_SENSOR_STABILITY_DETECTOR

```c
#define DEPZ_BNO_SENSOR_STABILITY_DETECTOR       0x1Cu
```

### DEPZ_BNO_SENSOR_PERSONAL_ACTIVITY_CLASSIFIER

```c
#define DEPZ_BNO_SENSOR_PERSONAL_ACTIVITY_CLASSIFIER 0x1Eu
```

### DEPZ_BNO_SENSOR_SLEEP_DETECTOR

```c
#define DEPZ_BNO_SENSOR_SLEEP_DETECTOR           0x1Fu
```

### DEPZ_BNO_SENSOR_TILT_DETECTOR

```c
#define DEPZ_BNO_SENSOR_TILT_DETECTOR            0x20u
```

### DEPZ_BNO_SENSOR_POCKET_DETECTOR

```c
#define DEPZ_BNO_SENSOR_POCKET_DETECTOR          0x21u
```

### DEPZ_BNO_SENSOR_CIRCLE_DETECTOR

```c
#define DEPZ_BNO_SENSOR_CIRCLE_DETECTOR          0x22u
```

### DEPZ_BNO_SENSOR_HEART_RATE_MONITOR

```c
#define DEPZ_BNO_SENSOR_HEART_RATE_MONITOR       0x23u
```

### DEPZ_BNO_SENSOR_ARVR_STABILIZED_RV

```c
#define DEPZ_BNO_SENSOR_ARVR_STABILIZED_RV       0x28u
```

### DEPZ_BNO_SENSOR_ARVR_STABILIZED_GAME_RV

```c
#define DEPZ_BNO_SENSOR_ARVR_STABILIZED_GAME_RV  0x29u
```

### DEPZ_BNO_SENSOR_GYRO_INTEGRATED_RV

```c
#define DEPZ_BNO_SENSOR_GYRO_INTEGRATED_RV       0x2Au
```

### DEPZ_BNO_SENSOR_MOTION_REQUEST

```c
#define DEPZ_BNO_SENSOR_MOTION_REQUEST           0x2Bu
```

interactive calibration, BNO085 only

### DEPZ_SH2_COMMAND_RESPONSE

```c
#define DEPZ_SH2_COMMAND_RESPONSE     0xF1
```

Control-channel report ids.

### DEPZ_SH2_COMMAND_REQUEST

```c
#define DEPZ_SH2_COMMAND_REQUEST      0xF2
```

### DEPZ_SH2_FRS_READ_RESPONSE

```c
#define DEPZ_SH2_FRS_READ_RESPONSE    0xF3
```

### DEPZ_SH2_FRS_READ_REQUEST

```c
#define DEPZ_SH2_FRS_READ_REQUEST     0xF4
```

### DEPZ_SH2_FRS_WRITE_RESPONSE

```c
#define DEPZ_SH2_FRS_WRITE_RESPONSE   0xF5
```

### DEPZ_SH2_FRS_WRITE_DATA

```c
#define DEPZ_SH2_FRS_WRITE_DATA       0xF6
```

### DEPZ_SH2_FRS_WRITE_REQUEST

```c
#define DEPZ_SH2_FRS_WRITE_REQUEST    0xF7
```

### DEPZ_SH2_PRODUCT_ID_RESPONSE

```c
#define DEPZ_SH2_PRODUCT_ID_RESPONSE  0xF8
```

### DEPZ_SH2_PRODUCT_ID_REQUEST

```c
#define DEPZ_SH2_PRODUCT_ID_REQUEST   0xF9
```

### DEPZ_SH2_GET_FEATURE_RESPONSE

```c
#define DEPZ_SH2_GET_FEATURE_RESPONSE 0xFC
```

### DEPZ_SH2_SET_FEATURE_COMMAND

```c
#define DEPZ_SH2_SET_FEATURE_COMMAND  0xFD
```

### DEPZ_SH2_GET_FEATURE_REQUEST

```c
#define DEPZ_SH2_GET_FEATURE_REQUEST  0xFE
```

### DEPZ_SH2_FORCE_SENSOR_FLUSH

```c
#define DEPZ_SH2_FORCE_SENSOR_FLUSH   0xF0
```

host -> hub; answered by 0xEF on the input channel

### DEPZ_SH2_CMD_ERRORS

```c
#define DEPZ_SH2_CMD_ERRORS              0x01
```

Command Request `command` values.

### DEPZ_SH2_CMD_COUNTER

```c
#define DEPZ_SH2_CMD_COUNTER             0x02
```

### DEPZ_SH2_CMD_TARE

```c
#define DEPZ_SH2_CMD_TARE                0x03
```

### DEPZ_SH2_CMD_INITIALIZE

```c
#define DEPZ_SH2_CMD_INITIALIZE          0x04
```

### DEPZ_SH2_CMD_SAVE_DCD

```c
#define DEPZ_SH2_CMD_SAVE_DCD            0x06
```

### DEPZ_SH2_CMD_ME_CALIBRATE

```c
#define DEPZ_SH2_CMD_ME_CALIBRATE        0x07
```

### DEPZ_SH2_CMD_PERIODIC_DCD_CONFIG

```c
#define DEPZ_SH2_CMD_PERIODIC_DCD_CONFIG 0x09
```

### DEPZ_SH2_CMD_GET_OSCILLATOR_TYPE

```c
#define DEPZ_SH2_CMD_GET_OSCILLATOR_TYPE 0x0A
```

### DEPZ_SH2_CMD_CLEAR_DCD_AND_RESET

```c
#define DEPZ_SH2_CMD_CLEAR_DCD_AND_RESET 0x0B
```

### DEPZ_SH2_CMD_INTERACTIVE_CALIBRATION

```c
#define DEPZ_SH2_CMD_INTERACTIVE_CALIBRATION 0x0E
```

BNO085 only; no response

### DEPZ_BNO_MOTION_INTENT_UNKNOWN

```c
#define DEPZ_BNO_MOTION_INTENT_UNKNOWN                   0u
```

P0 of the Interactive Calibration command (SH-2 §6.4.12.1): what the host
knows about the device's motion. UNKNOWN is the hub's initial state.

### DEPZ_BNO_MOTION_INTENT_STATIONARY_NO_VIBRATION

```c
#define DEPZ_BNO_MOTION_INTENT_STATIONARY_NO_VIBRATION   1u
```

### DEPZ_BNO_MOTION_INTENT_STATIONARY_WITH_VIBRATION

```c
#define DEPZ_BNO_MOTION_INTENT_STATIONARY_WITH_VIBRATION 2u
```

### DEPZ_BNO_MOTION_INTENT_IN_MOTION

```c
#define DEPZ_BNO_MOTION_INTENT_IN_MOTION                 3u
```

### DEPZ_BNO_MOTION_INTENT_IN_MOTION_ACCELERATING

```c
#define DEPZ_BNO_MOTION_INTENT_IN_MOTION_ACCELERATING    4u
```

### DEPZ_BNO_FEATURE_WAKEUP

```c
#define DEPZ_BNO_FEATURE_WAKEUP    0x04u
```

Set Feature `flags` bits (SH-2 §6.5.4) for depz_bno086_feature_request.flags.
WAKEUP: the sensor reports on SHTP channel 4 (wake input); ALWAYS_ON: it
keeps running while the hub sleeps. Together they kept a report at its full
rate through depz_bno086_sleep() on a DEPZ BNO085 (SH-2 3.12.6, 2026-10-16),
while every other report stopped.

### DEPZ_BNO_FEATURE_ALWAYS_ON

```c
#define DEPZ_BNO_FEATURE_ALWAYS_ON 0x08u
```

### DEPZ_BNO_TARE_X

```c
#define DEPZ_BNO_TARE_X   1u
```

Tare axes (bitmap) and basis (the rotation vector tared against).

### DEPZ_BNO_TARE_Y

```c
#define DEPZ_BNO_TARE_Y   2u
```

### DEPZ_BNO_TARE_Z

```c
#define DEPZ_BNO_TARE_Z   4u
```

### DEPZ_BNO_TARE_ALL

```c
#define DEPZ_BNO_TARE_ALL 7u
```

### DEPZ_BNO_TARE_BASIS_RV

```c
#define DEPZ_BNO_TARE_BASIS_RV            0u
```

### DEPZ_BNO_TARE_BASIS_GAME_RV

```c
#define DEPZ_BNO_TARE_BASIS_GAME_RV       1u
```

### DEPZ_BNO_TARE_BASIS_GEOMAG_RV

```c
#define DEPZ_BNO_TARE_BASIS_GEOMAG_RV     2u
```

### DEPZ_BNO_TARE_BASIS_GYRO_RV

```c
#define DEPZ_BNO_TARE_BASIS_GYRO_RV       3u
```

### DEPZ_BNO_TARE_BASIS_ARVR_RV

```c
#define DEPZ_BNO_TARE_BASIS_ARVR_RV       4u
```

### DEPZ_BNO_TARE_BASIS_ARVR_GAME_RV

```c
#define DEPZ_BNO_TARE_BASIS_ARVR_GAME_RV  5u
```

### DEPZ_BNO_OSC_INTERNAL

```c
#define DEPZ_BNO_OSC_INTERNAL     0u
```

Get Oscillator Type results; error-record source 255 ends the queue.

### DEPZ_BNO_OSC_EXT_CRYSTAL

```c
#define DEPZ_BNO_OSC_EXT_CRYSTAL  1u
```

### DEPZ_BNO_OSC_EXT_CLOCK

```c
#define DEPZ_BNO_OSC_EXT_CLOCK    2u
```

### DEPZ_BNO_ERR_SOURCE_NO_MORE

```c
#define DEPZ_BNO_ERR_SOURCE_NO_MORE 255u
```

### DEPZ_BNO_FRS_STATIC_CALIBRATION_AGM

```c
#define DEPZ_BNO_FRS_STATIC_CALIBRATION_AGM 0x7979u
```

FRS record ids used by the SDK (SH-2 figure 28).

### DEPZ_BNO_FRS_NOMINAL_CALIBRATION

```c
#define DEPZ_BNO_FRS_NOMINAL_CALIBRATION    0x4D4Du
```

### DEPZ_BNO_FRS_DYNAMIC_CALIBRATION

```c
#define DEPZ_BNO_FRS_DYNAMIC_CALIBRATION    0x1F1Fu
```

### DEPZ_BNO_FRS_ME_POWER_MGMT

```c
#define DEPZ_BNO_FRS_ME_POWER_MGMT          0xD3E2u
```

### DEPZ_BNO_FRS_SYSTEM_ORIENTATION

```c
#define DEPZ_BNO_FRS_SYSTEM_ORIENTATION     0x2D3Eu
```

4 x Q30 words

### DEPZ_BNO_FRS_ACCEL_ORIENTATION

```c
#define DEPZ_BNO_FRS_ACCEL_ORIENTATION      0x2D41u
```

### DEPZ_BNO_FRS_GYROSCOPE_ORIENTATION

```c
#define DEPZ_BNO_FRS_GYROSCOPE_ORIENTATION  0x2D46u
```

### DEPZ_BNO_FRS_MAGNETOMETER_ORIENTATION

```c
#define DEPZ_BNO_FRS_MAGNETOMETER_ORIENTATION 0x2D4Cu
```

### DEPZ_BNO_FRS_ARVR_STABILIZATION_RV

```c
#define DEPZ_BNO_FRS_ARVR_STABILIZATION_RV  0x3E2Du
```

### DEPZ_BNO_FRS_ARVR_STABILIZATION_GRV

```c
#define DEPZ_BNO_FRS_ARVR_STABILIZATION_GRV 0x3E2Eu
```

### DEPZ_BNO_FRS_SIG_MOTION_DETECT_CONFIG

```c
#define DEPZ_BNO_FRS_SIG_MOTION_DETECT_CONFIG 0xC274u
```

### DEPZ_BNO_FRS_SHAKE_DETECT_CONFIG

```c
#define DEPZ_BNO_FRS_SHAKE_DETECT_CONFIG    0x7D7Du
```

### DEPZ_BNO_FRS_STABILITY_DETECTOR_CONFIG

```c
#define DEPZ_BNO_FRS_STABILITY_DETECTOR_CONFIG 0xED85u
```

### DEPZ_BNO_FRS_ACTIVITY_TRACKER_CONFIG

```c
#define DEPZ_BNO_FRS_ACTIVITY_TRACKER_CONFIG 0xED88u
```

### DEPZ_BNO_FRS_GYRO_INTEGRATED_RV_CONFIG

```c
#define DEPZ_BNO_FRS_GYRO_INTEGRATED_RV_CONFIG 0xA1A2u
```

reference, sync interval, max error, prediction

### DEPZ_BNO_FRS_READ_NO_ERROR

```c
#define DEPZ_BNO_FRS_READ_NO_ERROR               0u
```

FRS read statuses (low nibble) and write statuses.

### DEPZ_BNO_FRS_READ_UNRECOGNIZED_TYPE

```c
#define DEPZ_BNO_FRS_READ_UNRECOGNIZED_TYPE      1u
```

### DEPZ_BNO_FRS_READ_BUSY

```c
#define DEPZ_BNO_FRS_READ_BUSY                   2u
```

### DEPZ_BNO_FRS_READ_COMPLETED

```c
#define DEPZ_BNO_FRS_READ_COMPLETED              3u
```

### DEPZ_BNO_FRS_READ_OFFSET_OUT_OF_RANGE

```c
#define DEPZ_BNO_FRS_READ_OFFSET_OUT_OF_RANGE    4u
```

### DEPZ_BNO_FRS_READ_RECORD_EMPTY

```c
#define DEPZ_BNO_FRS_READ_RECORD_EMPTY           5u
```

### DEPZ_BNO_FRS_READ_BLOCK_COMPLETED

```c
#define DEPZ_BNO_FRS_READ_BLOCK_COMPLETED        6u
```

### DEPZ_BNO_FRS_READ_BLOCK_AND_READ_COMPLETED

```c
#define DEPZ_BNO_FRS_READ_BLOCK_AND_READ_COMPLETED 7u
```

### DEPZ_BNO_FRS_READ_DEVICE_ERROR

```c
#define DEPZ_BNO_FRS_READ_DEVICE_ERROR           8u
```

### DEPZ_BNO_FRS_WRITE_WORDS_RECEIVED

```c
#define DEPZ_BNO_FRS_WRITE_WORDS_RECEIVED        0u
```

### DEPZ_BNO_FRS_WRITE_UNRECOGNIZED_TYPE

```c
#define DEPZ_BNO_FRS_WRITE_UNRECOGNIZED_TYPE     1u
```

### DEPZ_BNO_FRS_WRITE_BUSY

```c
#define DEPZ_BNO_FRS_WRITE_BUSY                  2u
```

### DEPZ_BNO_FRS_WRITE_COMPLETED

```c
#define DEPZ_BNO_FRS_WRITE_COMPLETED             3u
```

### DEPZ_BNO_FRS_WRITE_MODE_READY

```c
#define DEPZ_BNO_FRS_WRITE_MODE_READY            4u
```

### DEPZ_BNO_FRS_WRITE_FAILED

```c
#define DEPZ_BNO_FRS_WRITE_FAILED                5u
```

### DEPZ_BNO_FRS_WRITE_NOT_IN_WRITE_MODE

```c
#define DEPZ_BNO_FRS_WRITE_NOT_IN_WRITE_MODE     6u
```

### DEPZ_BNO_FRS_WRITE_INVALID_LENGTH

```c
#define DEPZ_BNO_FRS_WRITE_INVALID_LENGTH        7u
```

### DEPZ_BNO_FRS_WRITE_RECORD_VALID

```c
#define DEPZ_BNO_FRS_WRITE_RECORD_VALID          8u
```

### DEPZ_BNO_FRS_WRITE_RECORD_INVALID

```c
#define DEPZ_BNO_FRS_WRITE_RECORD_INVALID        9u
```

### depz_bno_feature

```c
typedef struct {
    uint8_t  sensor_id, flags;
    uint16_t sensitivity;
    uint32_t interval_us;   /* granted report interval; 0 = disabled */
    uint32_t batch_us;
    uint32_t cfg_word;
} depz_bno_feature;
```

Get Feature Response 0xFC (17 B): the rates in effect.

### depz_bno_product_id

```c
typedef struct {
    uint8_t  reset_cause, sw_version_major, sw_version_minor;
    uint32_t sw_part_number;  /* 10004148 = BNO085, 10004563 = BNO086 */
    uint32_t sw_build_number;
    uint16_t sw_version_patch;
} depz_bno_product_id;
```

Product ID Response 0xF8 (16 B), one per software component (a BNO085
sends four: the SH-2 application first, then the bootloader and two support
components).

### depz_bno_command_response

```c
typedef struct {
    uint8_t seq, command, command_seq, response_seq;
    uint8_t r[11];
} depz_bno_command_response;
```

Command Response 0xF1 (16 B). r[0] is the status for most commands.

### depz_bno_frs_read_response

```c
typedef struct {
    uint8_t  status;        /* DEPZ_BNO_FRS_READ_* */
    uint8_t  data_length;   /* valid words in data0 / data1 (0..2) */
    uint16_t offset_words;
    uint32_t data0, data1;
    uint16_t frs_type;
} depz_bno_frs_read_response;
```

FRS Read Response 0xF3 (16 B): up to two words per packet.

### depz_bno_frs_write_response

```c
typedef struct {
    uint8_t  status;        /* DEPZ_BNO_FRS_WRITE_* */
    uint16_t offset_words;
} depz_bno_frs_write_response;
```

FRS Write Response 0xF5 (4 B).

### depz_bno_unpack_feature_response

```c
int depz_bno_unpack_feature_response(const uint8_t *p, size_t len, depz_bno_feature *out);
```

Each returns 0, or -1 when `p` is too short or not that report.

### depz_bno_unpack_product_id

```c
int depz_bno_unpack_product_id(const uint8_t *p, size_t len, depz_bno_product_id *out);
```

### depz_bno_unpack_command_response

```c
int depz_bno_unpack_command_response(const uint8_t *p, size_t len, depz_bno_command_response *out);
```

### depz_bno_unpack_frs_read_response

```c
int depz_bno_unpack_frs_read_response(const uint8_t *p, size_t len, depz_bno_frs_read_response *out);
```

### depz_bno_unpack_frs_write_response

```c
int depz_bno_unpack_frs_write_response(const uint8_t *p, size_t len, depz_bno_frs_write_response *out);
```

### depz_bno_control_report_len

```c
size_t depz_bno_control_report_len(uint8_t rid);
```

Fixed length of a sensor→host control report (contract 05 §6), 0 when the
id is not one: one control cargo may carry several back to back.

### depz_bno_metadata

```c
typedef struct {
    uint8_t  me_version, mh_version, sh_version;
    uint32_t range_raw;        /* same units and Q point as the sensor's reports */
    uint32_t resolution_raw;
    uint16_t revision;         /* word 3 bits 31:16 */
    uint16_t power_ma_q10;     /* word 3 bits 15:0: mA, Q10 */
    uint32_t min_period_us;
    uint32_t max_period_us;    /* revision >= 4 */
    uint16_t fifo_max, fifo_reserved;
    uint16_t batch_buffer_bytes;
    uint16_t q_point_1, q_point_2;
    uint16_t q_point_3;        /* revision >= 3 */
} depz_bno_metadata;
```

Sensor metadata FRS record (0xE301..0xE325), sh2 reference layout:
revision-gated fields read 0 when the record predates them.

### depz_bno_metadata_from_words

```c
void depz_bno_metadata_from_words(const uint32_t *words, size_t n, depz_bno_metadata *out);
```

### depz_bno_metadata_record

```c
uint16_t depz_bno_metadata_record(uint8_t sensor_id);
```

The metadata FRS record of a sensor id, 0 when none is known.

### DEPZ_BNO_BASE_TIMESTAMP_REF

```c
#define DEPZ_BNO_BASE_TIMESTAMP_REF 0xFB
```

### DEPZ_BNO_TIMESTAMP_REBASE

```c
#define DEPZ_BNO_TIMESTAMP_REBASE   0xFA
```

### DEPZ_BNO_FLUSH_COMPLETED

```c
#define DEPZ_BNO_FLUSH_COMPLETED    0xEF
```

+ u8 sensor id, no SH-2 header: the answer to Force Sensor Flush (0xF0)

### depz_bno_report_type

```c
typedef enum {
    DEPZ_BNO_ACCELERATION = 0,
    DEPZ_BNO_GYROSCOPE,
    DEPZ_BNO_MAGNETOMETER,
    DEPZ_BNO_UNCAL_GYROSCOPE,
    DEPZ_BNO_UNCAL_MAGNETOMETER,
    DEPZ_BNO_ROTATION_VECTOR,
    DEPZ_BNO_SCALAR_REPORT,
    DEPZ_BNO_TAP_DETECTOR,
    DEPZ_BNO_STEP_COUNTER,
    DEPZ_BNO_STEP_DETECTOR,
    DEPZ_BNO_SIGNIFICANT_MOTION,
    DEPZ_BNO_STABILITY_CLASSIFIER,
    DEPZ_BNO_SHAKE_DETECTOR,
    DEPZ_BNO_ACTIVITY_CLASSIFIER,
    DEPZ_BNO_RAW_SENSOR,
    DEPZ_BNO_GENERIC_EVENT,
    DEPZ_BNO_GYRO_INTEGRATED_RV,
    DEPZ_BNO_UNKNOWN_REPORT,
    DEPZ_BNO_MOTION_REQUEST,   /* 0x2B: intent, request */
    DEPZ_BNO_FLUSH_COMPLETED_REPORT /* 0xEF: flushed_sensor; no seq/accuracy/delay */
} depz_bno_report_type;
```

### depz_bno_report_type_str

```c
const char *depz_bno_report_type_str(depz_bno_report_type t);
```

Report catalog name (matches the vector "type" strings).

### depz_bno_report

```c
typedef struct {
    depz_bno_report_type type;
    uint8_t  sensor_id;
    int64_t  timestamp_us;    /* capture - base_delta*100 + delay*100 */
    /* channel-3/4 header (absent for GYRO_INTEGRATED_RV / UNKNOWN_REPORT /
     * FLUSH_COMPLETED_REPORT) */
    uint8_t  seq;
    uint8_t  accuracy;
    int32_t  delay_us;
    /* vector / raw-sensor axes */
    int32_t  x_raw, y_raw, z_raw;
    int32_t  bias_x_raw, bias_y_raw, bias_z_raw;
    /* rotation vector */
    int32_t  i_raw, j_raw, k_raw, real_raw;
    int32_t  accuracy_raw;    /* valid only when has_accuracy_raw */
    bool     has_accuracy_raw;
    /* scalar / generic */
    int64_t  value_raw;
    /* detectors */
    int32_t  flags;
    uint32_t latency_us;
    uint32_t steps;
    int32_t  motion;
    int32_t  classification;
    /* activity classifier */
    int32_t  page_number;
    bool     end_of_sequence;
    int32_t  most_likely_state;
    uint8_t  confidences[10];
    /* motion request (0x2B): the motion intent the hub was last told and what
     * it asks of the device (SH-2 §6.5.45.2; 1, 3, 4 = stay still) */
    int32_t  intent;
    int32_t  request;
    /* flush completed (0xEF): the sensor whose batched reports are all sent */
    int32_t  flushed_sensor;
    /* raw sensor */
    uint32_t sensor_timestamp_us;
    int32_t  temperature_raw;
    /* gyro-integrated RV angular velocity */
    int32_t  vx_raw, vy_raw, vz_raw;
    /* unknown report tail */
    const uint8_t *data;
    size_t   data_len;
    depz_host_time host_time; /* when, on the host clock; !valid: not known (contract 07 §3) */
} depz_bno_report;
```

One decoded report. Only the fields relevant to `type` are meaningful. All
*_raw values are the wire integers (no Q-point scaling).

### depz_bno_parse_input_cargo

```c
size_t depz_bno_parse_input_cargo(const uint8_t *payload, size_t len, uint64_t capture_timestamp_us, depz_bno_report *out, size_t cap);
```

Parse a channel-3/4 input cargo into typed reports. `capture_timestamp_us`
is the bridge RPT_DATA capture time. Writes up to `cap` reports into `out`,
returns the count. Handles 0xFB base and 0xFA rebase, and a bare 0xEF
Flush Completed (2 bytes, timestamp = the current base); an unknown report
id stops the parse (last entry is UNKNOWN_REPORT).

### depz_bno_parse_gyro_rv

```c
int depz_bno_parse_gyro_rv(const uint8_t *payload, size_t len, uint64_t capture_timestamp_us, depz_bno_report *out);
```

Parse a channel-5 gyro-integrated RV cargo (dense 7×i16, optionally 0xFB +
i32 + u16 prefixed). Returns 0 on success (fills *out), -1 on short cargo.

### DEPZ_BNO_RV_ACCURACY_Q

```c
#define DEPZ_BNO_RV_ACCURACY_Q     12
```

rotation-vector accuracy, rad

### DEPZ_BNO_GYRO_RV_ANGVEL_Q

```c
#define DEPZ_BNO_GYRO_RV_ANGVEL_Q  10
```

gyro-integrated RV angular velocity, rad/s

### depz_bno_q_point

```c
int depz_bno_q_point(uint8_t sensor_id);
```

Q point of a sensor's primary fields; -1 for event reports.

### depz_bno_report_xyz

```c
void depz_bno_report_xyz(const depz_bno_report *r, double out[3]);
```

x, y, z in m/s², rad/s or µT (raw counts for the raw sensors).

### depz_bno_report_bias

```c
void depz_bno_report_bias(const depz_bno_report *r, double out[3]);
```

Uncalibrated gyroscope / magnetometer bias, same units.

### depz_bno_report_quaternion

```c
void depz_bno_report_quaternion(const depz_bno_report *r, double out[4]);
```

Unit quaternion i, j, k, real (rotation vectors, gyro-integrated RV).

### depz_bno_report_accuracy_rad

```c
bool depz_bno_report_accuracy_rad(const depz_bno_report *r, double *out);
```

Heading accuracy estimate in radians; false for the game variants.

### depz_bno_report_angular_velocity

```c
void depz_bno_report_angular_velocity(const depz_bno_report *r, double out[3]);
```

Gyro-integrated RV angular velocity, rad/s.

### depz_bno_report_scalar

```c
double depz_bno_report_scalar(const depz_bno_report *r);
```

Environment reports 0x0A..0x0E: hPa, lux, %, cm, °C.

## BNO085 / BNO086 sensor class (live layer)

### DEPZ_BNO086_BUSY_RETRIES

```c
#define DEPZ_BNO086_BUSY_RETRIES    5
```

SEND_SHTP_PACKET attempts on ERR_BUSY (both MCU TX slots full), and the
back-off between them (contract 05 §2).

### DEPZ_BNO086_BUSY_BACKOFF_MS

```c
#define DEPZ_BNO086_BUSY_BACKOFF_MS 200
```

### DEPZ_BNO086_RATE_LOW_FACTOR

```c
#define DEPZ_BNO086_RATE_LOW_FACTOR  0.9
```

A granted rate outside [0.9, 2.1] x the requested one is worth a warning
(contract 05 §7): the hub rounds to its 1 kHz / 2^n grid.

### DEPZ_BNO086_RATE_HIGH_FACTOR

```c
#define DEPZ_BNO086_RATE_HIGH_FACTOR 2.1
```

### depz_bno086_feature_request

```c
typedef struct {
    uint32_t interval_us;   /* report interval; 0 is refused (use disable) */
    uint32_t batch_us;
    uint16_t sensitivity;   /* change sensitivity, sensor units */
    uint8_t  flags;         /* SH-2 §6.5.4 */
    uint32_t cfg_word;      /* sensor-specific configuration */
} depz_bno086_feature_request;
```

Everything Set Feature (0xFD) carries; zero-initialise and fill.

### DEPZ_BNO086_FEATURE_REQUEST_INIT

```c
#define DEPZ_BNO086_FEATURE_REQUEST_INIT { 0, 0, 0, 0, 0 }
```

### depz_bno086_calibration

```c
typedef struct { bool accel, gyro, mag, planar; } depz_bno086_calibration;
```

ME calibration enables as the sensor reports them.

### depz_bno086_error_record

```c
typedef struct { uint8_t severity, seq, source, error, module, code; } depz_bno086_error_record;
```

One error-queue entry (command 0x01).

### depz_bno086_counts

```c
typedef struct {
    uint8_t  sensor_id;
    uint32_t offered, accepted, on, attempted;
} depz_bno086_counts;
```

Per-sensor event counts (command 0x02).

### depz_bno086_open_link

```c
int depz_bno086_open_link(depz_link *link, depz_device **out);
```

A BNO085 / BNO086 on a link without an identity probe (tests, replay).

### depz_is_bno086

```c
bool depz_is_bno086(const depz_device *dev);
```

### depz_bno086_hardware_reset

```c
int depz_bno086_hardware_reset(depz_device *dev, int timeout_ms);
```

nRST pulse (bridge 0x32): SHTP sequence counters, partial cargos, the
advertisement and every enabled sensor start from zero. Waits up to 0.5 s
for the executable reset-complete, best effort — older firmware never sends
it (ERRATA E9). < 0 timeout = 2000 ms.

### depz_bno086_wake

```c
int depz_bno086_wake(depz_device *dev);
```

WAKE (PS0) pulse: out of sleep, no state lost. The board's hardware pin
pulse (bridge 0x33), not an SH-2 command — the SH-2 "On" that ends
depz_bno086_sleep() is depz_bno086_power_on().

### depz_bno086_sleep

```c
int depz_bno086_sleep(depz_device *dev);
```

SH-2 "Sleep" (0x03 on SHTP channel 1, contract 05 §6a): every report stops
except those enabled with DEPZ_BNO_FEATURE_WAKEUP | DEPZ_BNO_FEATURE_ALWAYS_ON,
which keep their rate; the configuration is kept. No SH-2 answer: returns
once the bridge took the frame. On a DEPZ BNO085 (SH-2 3.12.6, 2026-10-16)
all reports stopped within one sample; a WAKEUP|ALWAYS_ON report kept
streaming at full rate on channel 4.

### depz_bno086_power_on

```c
int depz_bno086_power_on(depz_device *dev);
```

SH-2 "On" (0x02 on SHTP channel 1): ends depz_bno086_sleep() — every report
that was enabled comes back at its rate without re-enabling. No SH-2 answer.
Not depz_bno086_wake(), which pulses the WAKE pin.

### depz_bno086_advertisement

```c
int depz_bno086_advertisement(depz_device *dev, uint8_t *buf, size_t cap, size_t *len);
```

SHTP channel-0 advertisement bytes seen since open / reset; *len = full
length (copies at most `cap`).

### depz_bno086_product_id

```c
int depz_bno086_product_id(depz_device *dev, depz_bno_product_id *out);
```

The SH-2 application's Product ID — the first of depz_bno086_product_ids().

### depz_bno086_product_ids

```c
int depz_bno086_product_ids(depz_device *dev, depz_bno_product_id *out, size_t cap, size_t *count);
```

Product ID Request → every software component's response, in the sensor's
order (the SH-2 application first; a BNO085 sends four). Collects until no
response came for 150 ms, so the late ones can't answer the next request.
Stores at most `cap`; *count = how many were stored.

### depz_bno086_enable

```c
int depz_bno086_enable(depz_device *dev, uint8_t sensor, double hz, depz_bno_feature *granted);
```

Enable `sensor` at `hz` (Set Feature), then read the granted rate back
(Get Feature) into *granted (optional). A "disabled" answer is re-read, five
times at most: it is stale (left by a preceding disable()) or early (the hub
reports 0 for a read-back or two before it applies the rate). enable_ex:
`granted` NULL skips the read-back.

### depz_bno086_enable_ex

```c
int depz_bno086_enable_ex(depz_device *dev, uint8_t sensor, const depz_bno086_feature_request *req, depz_bno_feature *granted);
```

### depz_bno086_rate_ok

```c
bool depz_bno086_rate_ok(uint32_t requested_interval_us, const depz_bno_feature *granted);
```

Is `granted` within [0.9, 2.1] x the requested interval's rate?

### depz_bno086_disable

```c
int depz_bno086_disable(depz_device *dev, uint8_t sensor);
```

### depz_bno086_get_feature

```c
int depz_bno086_get_feature(depz_device *dev, uint8_t sensor, depz_bno_feature *out);
```

### depz_bno086_reports

```c
depz_stream *depz_bno086_reports(depz_device *dev);
```

Reports (channels 3, 4 and 5, timestamps in MCU µs).
The reports stream: depz_bno_report items (default subscription size
1024; next() names RPT_DATA 0x91; parse_errors counts the RPT_DATA shorter
than their 9-byte header). A `where` on depz_stream_on() is the sensor
filter. NULL + DEPZ_E_WRONG_TYPE on a device of another class.

### depz_bno086_shtp_discarded

```c
uint64_t depz_bno086_shtp_discarded(const depz_device *dev);
```

Incomplete / orphan SHTP cargos and junk-channel (>= 6) frames thrown away
by the reassembler.

### depz_bno086_tare_now

```c
int depz_bno086_tare_now(depz_device *dev, uint8_t axes, uint8_t basis);
```

Tare and calibration (commands 3, 6, 7, 9). Tare and periodic DCD have no
SH-2 answer: they return once the bridge took the frame.

### depz_bno086_persist_tare

```c
int depz_bno086_persist_tare(depz_device *dev);
```

### depz_bno086_set_reorientation

```c
int depz_bno086_set_reorientation(depz_device *dev, double x, double y, double z, double w);
```

Runtime reorientation quaternion, Q14 on the wire; all zeros clears.

### depz_bno086_set_calibration

```c
int depz_bno086_set_calibration(depz_device *dev, bool accel, bool gyro, bool mag, bool planar);
```

### depz_bno086_get_calibration

```c
int depz_bno086_get_calibration(depz_device *dev, depz_bno086_calibration *out);
```

### depz_bno086_save_dcd

```c
int depz_bno086_save_dcd(depz_device *dev);
```

### depz_bno086_configure_periodic_dcd

```c
int depz_bno086_configure_periodic_dcd(depz_device *dev, bool enable);
```

### depz_bno086_set_motion_intent

```c
int depz_bno086_set_motion_intent(depz_device *dev, uint8_t intent);
```

Interactive calibration (BNO086 only; a BNO085 ignores it). Tell the hub
how the device is about to move (command 0x0E, `intent` =
DEPZ_BNO_MOTION_INTENT_*), so it can refine the gyro zero-rate offset while
the device is still. No SH-2 answer: returns once the bridge took the
frame. The hub's own request — hold still, or go on — arrives as a
DEPZ_BNO_MOTION_REQUEST report once DEPZ_BNO_SENSOR_MOTION_REQUEST is
enabled.

### depz_bno086_enable_motion_request

```c
int depz_bno086_enable_motion_request(depz_device *dev, double hz);
```

Enable MotionRequest (0x2B) reports. The hub sends one when its request
changes, not at `hz`, and reads the rate back late, so there is no
read-back of the granted rate.

### depz_bno086_flush

```c
int depz_bno086_flush(depz_device *dev, uint8_t sensor);
```

Batching: Force Sensor Flush (0xF0) — the hub sends `sensor`'s batched
reports now instead of when its batch interval runs out. Returns once the
hub's Flush Completed (0xEF, a DEPZ_BNO_FLUSH_COMPLETED_REPORT) for `sensor`
arrived — every report batched before the call has been emitted by then —
or DEPZ_E_TIMEOUT after the device timeout (at least 1 s).

### depz_bno086_frs_read

```c
int depz_bno086_frs_read(depz_device *dev, uint16_t record, uint32_t *words, size_t cap, size_t *n);
```

FRS records. read: *n = the record's word count (DEPZ_E_ARG after reading
when it exceeds `cap`).

### depz_bno086_frs_write

```c
int depz_bno086_frs_write(depz_device *dev, uint16_t record, const uint32_t *words, size_t n);
```

### depz_bno086_get_metadata

```c
int depz_bno086_get_metadata(depz_device *dev, uint8_t sensor, depz_bno_metadata *out);
```

A sensor's metadata record; DEPZ_E_ARG for a sensor without one.

### depz_bno086_get_oscillator_type

```c
int depz_bno086_get_oscillator_type(depz_device *dev, uint8_t *type);
```

Diagnostics and housekeeping.
/* DEPZ_BNO_OSC_* */

### depz_bno086_clear_dcd_and_reset

```c
int depz_bno086_clear_dcd_and_reset(depz_device *dev, int timeout_ms);
```

Clear the in-RAM dynamic calibration and reset (command 0x0B); waits for the
executable reset-complete (< 0 timeout = 2000 ms).

### depz_bno086_get_errors

```c
int depz_bno086_get_errors(depz_device *dev, uint8_t severity, depz_bno086_error_record *out, size_t cap, size_t *n);
```

The error queue, `severity` or worse (0 = all); *n = entries returned.

### depz_bno086_get_counts

```c
int depz_bno086_get_counts(depz_device *dev, uint8_t sensor, depz_bno086_counts *out);
```

### depz_bno086_clear_counts

```c
int depz_bno086_clear_counts(depz_device *dev, uint8_t sensor);
```

### depz_bno086_command

```c
int depz_bno086_command(depz_device *dev, uint8_t command, const uint8_t *params, size_t n, depz_bno_command_response *resp);
```

Escape hatches: a Command Request (`params` up to 9 bytes; *resp NULL = do
not wait for an answer), and a raw SHTP cargo on `channel`.

### depz_bno086_send_shtp

```c
int depz_bno086_send_shtp(depz_device *dev, uint8_t channel, const uint8_t *payload, size_t len);
```
