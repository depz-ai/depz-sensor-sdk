# VL53L3CX (ToF, multi-target) — API reference

The public API for the VL53L3CX (ToF, multi-target) sensor. Transport, discovery,
the common command/report codecs and other cross-sensor symbols
live in the [top-level API reference](../api.md).

One bridge firmware (`APP_VL53L0_4`) serves the whole VL53L 1D
family, so VL53L0X, VL53L1CX, VL53L1CB, VL53L3CX and VL53L4CX share
this section. READ_REG / WRITE_REG / XSHUT / STOP_STREAM /
SET_I2C_SPEED, the REG_DATA / STREAM reports and the
`depz_vl53l4_result` struct are the VL53L4CD codecs — see the
[VL53L4CD API reference](../vl53l4cd/api.md).
The live sensor class (`depz_sensor_io.h`, `depz_vl53lx_*`) follows
the codecs; one class serves every product of the family.

Auto-generated from the header's doc-comments — edit them in the
header, not this file.

## Contents

- **VL53L 1D family (VL53L0X / L1CX / L1CB / L3CX / L4CX)**: [`DEPZ_VL53LX_CMD_READ_REG`](#depz_vl53lx_cmd_read_reg), [`DEPZ_VL53LX_CMD_WRITE_REG`](#depz_vl53lx_cmd_write_reg), [`DEPZ_VL53LX_CMD_XSHUT`](#depz_vl53lx_cmd_xshut), [`DEPZ_VL53LX_CMD_START_STREAM`](#depz_vl53lx_cmd_start_stream), [`DEPZ_VL53LX_CMD_STOP_STREAM`](#depz_vl53lx_cmd_stop_stream), [`DEPZ_VL53LX_CMD_GET_INFO`](#depz_vl53lx_cmd_get_info), [`DEPZ_VL53LX_CMD_SET_I2C_SPEED`](#depz_vl53lx_cmd_set_i2c_speed), [`DEPZ_VL53LX_CMD_SET_ADDR_WIDTH`](#depz_vl53lx_cmd_set_addr_width), [`DEPZ_VL53LX_CMD_CLEAR_I2C_ERRORS`](#depz_vl53lx_cmd_clear_i2c_errors), [`DEPZ_VL53LX_RPT_REG_DATA`](#depz_vl53lx_rpt_reg_data), [`DEPZ_VL53LX_RPT_INFO`](#depz_vl53lx_rpt_info), [`DEPZ_VL53LX_RPT_STREAM`](#depz_vl53lx_rpt_stream), [`DEPZ_VL53LX_CLEAR_STEPS_MAX`](#depz_vl53lx_clear_steps_max), [`DEPZ_VL53LX_START_STREAM_MAX`](#depz_vl53lx_start_stream_max), [`DEPZ_VL53LX_INFO_SIZE`](#depz_vl53lx_info_size), [`depz_vl53lx_clear_step`](#depz_vl53lx_clear_step), [`DEPZ_VL53LX_CLEAR_STEP_INIT`](#depz_vl53lx_clear_step_init), [`depz_vl53lx_pack_set_addr_width`](#depz_vl53lx_pack_set_addr_width), [`depz_vl53lx_pack_start_stream`](#depz_vl53lx_pack_start_stream), [`depz_vl53lx_info`](#depz_vl53lx_info), [`depz_vl53lx_unpack_info`](#depz_vl53lx_unpack_info), [`depz_vl53lx_product`](#depz_vl53lx_product), [`depz_vl53lx_driver`](#depz_vl53lx_driver), [`depz_vl53lx_product_info`](#depz_vl53lx_product_info), [`depz_vl53lx_product_get`](#depz_vl53lx_product_get), [`depz_vl53lx_driver_str`](#depz_vl53lx_driver_str), [`depz_vl53lx_product_from_str`](#depz_vl53lx_product_from_str), [`depz_vl53lx_product_from_board_name`](#depz_vl53lx_product_from_board_name), [`depz_vl53lx_product_from_board_name_n`](#depz_vl53lx_product_from_board_name_n), [`depz_vl53lx_resolve_product_n`](#depz_vl53lx_resolve_product_n), [`depz_vl53lx_class`](#depz_vl53lx_class), [`depz_vl53lx_resolve_class`](#depz_vl53lx_resolve_class), [`depz_vl53lx_resolve_class_n`](#depz_vl53lx_resolve_class_n), [`depz_vl53lx_class_str`](#depz_vl53lx_class_str), [`DEPZ_VL53LX_DIE_BLOCK_ADDR`](#depz_vl53lx_die_block_addr), [`DEPZ_VL53LX_DIE_BLOCK_LEN`](#depz_vl53lx_die_block_len), [`DEPZ_VL53LX_L0X_BLOCK_ADDR`](#depz_vl53lx_l0x_block_addr), [`DEPZ_VL53LX_L0X_BLOCK_LEN`](#depz_vl53lx_l0x_block_len), [`DEPZ_VL53LX_HISTOGRAM_BLOCK_ADDR`](#depz_vl53lx_histogram_block_addr), [`DEPZ_VL53LX_HISTOGRAM_BLOCK_LEN`](#depz_vl53lx_histogram_block_len), [`DEPZ_VL53LX_HISTOGRAM_BINS`](#depz_vl53lx_histogram_bins), [`depz_vl53lx_die_variant`](#depz_vl53lx_die_variant), [`depz_vl53lx_decode_die_block`](#depz_vl53lx_decode_die_block), [`depz_vl53lx_l0x_raw`](#depz_vl53lx_l0x_raw), [`depz_vl53lx_decode_l0x_raw`](#depz_vl53lx_decode_l0x_raw), [`depz_vl53lx_histogram_raw`](#depz_vl53lx_histogram_raw), [`depz_vl53lx_decode_histogram_raw`](#depz_vl53lx_decode_histogram_raw)
- **VL53L 1D family sensor class (live layer)**: [`DEPZ_VL53LX_CAP_MODE`](#depz_vl53lx_cap_mode), [`DEPZ_VL53LX_CAP_TIMING`](#depz_vl53lx_cap_timing), [`DEPZ_VL53LX_CAP_OFFSET`](#depz_vl53lx_cap_offset), [`DEPZ_VL53LX_CAP_XTALK`](#depz_vl53lx_cap_xtalk), [`DEPZ_VL53LX_CAP_CALIB_OFFSET`](#depz_vl53lx_cap_calib_offset), [`DEPZ_VL53LX_CAP_CALIB_XTALK`](#depz_vl53lx_cap_calib_xtalk), [`DEPZ_VL53LX_CAP_THRESHOLDS`](#depz_vl53lx_cap_thresholds), [`DEPZ_VL53LX_CAP_SIGNAL_THRESH`](#depz_vl53lx_cap_signal_thresh), [`DEPZ_VL53LX_CAP_SIGMA_THRESH`](#depz_vl53lx_cap_sigma_thresh), [`DEPZ_VL53LX_CAP_ROI`](#depz_vl53lx_cap_roi), [`DEPZ_VL53LX_CAP_TEMP_UPDATE`](#depz_vl53lx_cap_temp_update), [`DEPZ_VL53LX_CAP_REFSPAD`](#depz_vl53lx_cap_refspad), [`DEPZ_VL53LX_WINDOW_BELOW`](#depz_vl53lx_window_below), [`DEPZ_VL53LX_WINDOW_ABOVE`](#depz_vl53lx_window_above), [`DEPZ_VL53LX_WINDOW_OUT`](#depz_vl53lx_window_out), [`DEPZ_VL53LX_WINDOW_IN`](#depz_vl53lx_window_in), [`DEPZ_VL53LX_MAX_TARGETS`](#depz_vl53lx_max_targets), [`DEPZ_VL53LX_MAX_MODES`](#depz_vl53lx_max_modes), [`depz_vl53lx_target`](#depz_vl53lx_target), [`depz_vl53lx_bins`](#depz_vl53lx_bins), [`depz_vl53lx_measurement`](#depz_vl53lx_measurement), [`depz_vl53lx_status_plottable`](#depz_vl53lx_status_plottable), [`depz_vl53lx_plottable`](#depz_vl53lx_plottable), [`depz_vl53lx_primary_distance`](#depz_vl53lx_primary_distance), [`depz_vl53lx_open_link`](#depz_vl53lx_open_link), [`depz_is_vl53lx`](#depz_is_vl53lx), [`depz_vl53lx_detected_product`](#depz_vl53lx_detected_product), [`depz_vl53lx_driver_kinds`](#depz_vl53lx_driver_kinds), [`depz_vl53lx_init`](#depz_vl53lx_init), [`depz_vl53lx_initialized`](#depz_vl53lx_initialized), [`depz_vl53lx_product_bound`](#depz_vl53lx_product_bound), [`depz_vl53lx_get_class`](#depz_vl53lx_get_class), [`depz_vl53lx_driver_bound`](#depz_vl53lx_driver_bound), [`depz_vl53lx_caveat`](#depz_vl53lx_caveat), [`depz_vl53lx_driver_reach_mm`](#depz_vl53lx_driver_reach_mm), [`depz_vl53lx_supports`](#depz_vl53lx_supports), [`depz_vl53lx_ranging`](#depz_vl53lx_ranging), [`depz_vl53lx_model_id`](#depz_vl53lx_model_id), [`depz_vl53lx_modes`](#depz_vl53lx_modes), [`depz_vl53lx_budget_range`](#depz_vl53lx_budget_range), [`depz_vl53lx_budget_choices`](#depz_vl53lx_budget_choices), [`depz_vl53lx_xshut`](#depz_vl53lx_xshut), [`depz_vl53lx_bridge_info`](#depz_vl53lx_bridge_info), [`depz_vl53lx_configure`](#depz_vl53lx_configure), [`depz_vl53lx_configure_ex`](#depz_vl53lx_configure_ex), [`depz_vl53lx_get_range_timing`](#depz_vl53lx_get_range_timing), [`depz_vl53lx_set_mode`](#depz_vl53lx_set_mode), [`depz_vl53lx_get_mode`](#depz_vl53lx_get_mode), [`depz_vl53lx_get_offset_mm`](#depz_vl53lx_get_offset_mm), [`depz_vl53lx_set_offset_mm`](#depz_vl53lx_set_offset_mm), [`depz_vl53lx_get_xtalk_kcps`](#depz_vl53lx_get_xtalk_kcps), [`depz_vl53lx_set_xtalk_kcps`](#depz_vl53lx_set_xtalk_kcps), [`depz_vl53lx_calibrate_offset`](#depz_vl53lx_calibrate_offset), [`depz_vl53lx_calibrate_xtalk`](#depz_vl53lx_calibrate_xtalk), [`depz_vl53lx_get_detection_thresholds`](#depz_vl53lx_get_detection_thresholds), [`depz_vl53lx_set_detection_thresholds`](#depz_vl53lx_set_detection_thresholds), [`depz_vl53lx_get_signal_threshold_kcps`](#depz_vl53lx_get_signal_threshold_kcps), [`depz_vl53lx_set_signal_threshold_kcps`](#depz_vl53lx_set_signal_threshold_kcps), [`depz_vl53lx_get_sigma_threshold_mm`](#depz_vl53lx_get_sigma_threshold_mm), [`depz_vl53lx_set_sigma_threshold_mm`](#depz_vl53lx_set_sigma_threshold_mm), [`depz_vl53lx_get_roi`](#depz_vl53lx_get_roi), [`depz_vl53lx_set_roi`](#depz_vl53lx_set_roi), [`depz_vl53lx_get_roi_center`](#depz_vl53lx_get_roi_center), [`depz_vl53lx_set_roi_center`](#depz_vl53lx_set_roi_center), [`depz_vl53lx_start_temperature_update`](#depz_vl53lx_start_temperature_update), [`depz_vl53lx_perform_ref_spad_management`](#depz_vl53lx_perform_ref_spad_management), [`depz_vl53lx_start_ranging`](#depz_vl53lx_start_ranging), [`depz_vl53lx_stop_ranging`](#depz_vl53lx_stop_ranging), [`depz_vl53lx_measure_once`](#depz_vl53lx_measure_once), [`depz_vl53lx_measurements`](#depz_vl53lx_measurements), [`depz_vl53lx_read_reg`](#depz_vl53lx_read_reg), [`depz_vl53lx_write_reg`](#depz_vl53lx_write_reg)

## VL53L 1D family (VL53L0X / L1CX / L1CB / L3CX / L4CX)

### DEPZ_VL53LX_CMD_READ_REG

```c
#define DEPZ_VL53LX_CMD_READ_REG       0x32
```

= DEPZ_VL53L4_CMD_READ_REG

### DEPZ_VL53LX_CMD_WRITE_REG

```c
#define DEPZ_VL53LX_CMD_WRITE_REG      0x33
```

### DEPZ_VL53LX_CMD_XSHUT

```c
#define DEPZ_VL53LX_CMD_XSHUT          0x34
```

RESET: no boot handshake (v2)

### DEPZ_VL53LX_CMD_START_STREAM

```c
#define DEPZ_VL53LX_CMD_START_STREAM   0x35
```

### DEPZ_VL53LX_CMD_STOP_STREAM

```c
#define DEPZ_VL53LX_CMD_STOP_STREAM    0x36
```

### DEPZ_VL53LX_CMD_GET_INFO

```c
#define DEPZ_VL53LX_CMD_GET_INFO       0x37
```

### DEPZ_VL53LX_CMD_SET_I2C_SPEED

```c
#define DEPZ_VL53LX_CMD_SET_I2C_SPEED  0x38
```

### DEPZ_VL53LX_CMD_SET_ADDR_WIDTH

```c
#define DEPZ_VL53LX_CMD_SET_ADDR_WIDTH 0x39
```

new in v2.00

### DEPZ_VL53LX_CMD_CLEAR_I2C_ERRORS

```c
#define DEPZ_VL53LX_CMD_CLEAR_I2C_ERRORS 0x3A
```

v2.01 (fw v0.24), no payload; sent after every sensor init

### DEPZ_VL53LX_RPT_REG_DATA

```c
#define DEPZ_VL53LX_RPT_REG_DATA       0x91
```

### DEPZ_VL53LX_RPT_INFO

```c
#define DEPZ_VL53LX_RPT_INFO           0x92
```

### DEPZ_VL53LX_RPT_STREAM

```c
#define DEPZ_VL53LX_RPT_STREAM         0x93
```

### DEPZ_VL53LX_CLEAR_STEPS_MAX

```c
#define DEPZ_VL53LX_CLEAR_STEPS_MAX 4u
```

interrupt-release steps per stream

### DEPZ_VL53LX_START_STREAM_MAX

```c
#define DEPZ_VL53LX_START_STREAM_MAX (6u + 3u * DEPZ_VL53LX_CLEAR_STEPS_MAX)
```

### DEPZ_VL53LX_INFO_SIZE

```c
#define DEPZ_VL53LX_INFO_SIZE 23u
```

### depz_vl53lx_clear_step

```c
typedef struct {
    uint16_t addr;
    uint8_t  value;
} depz_vl53lx_clear_step;
```

One interrupt-release write the bridge plays after every block read.

### DEPZ_VL53LX_CLEAR_STEP_INIT

```c
#define DEPZ_VL53LX_CLEAR_STEP_INIT { 0, 0 }
```

### depz_vl53lx_pack_set_addr_width

```c
size_t depz_vl53lx_pack_set_addr_width(uint8_t width, uint8_t *out);
```

VL53_SET_ADDR_WIDTH payload (1 B). Returns 0 when width is not 1 or 2.

### depz_vl53lx_pack_start_stream

```c
size_t depz_vl53lx_pack_start_stream(uint16_t addr, uint16_t len, uint8_t flags, const depz_vl53lx_clear_step *clear, size_t n_clear, uint8_t *out);
```

VL53_START_STREAM payload: addr u16, len u16, flags u8, n_clear u8, then
n_clear x {addr u16, value u8} — 6 + 3n bytes (out needs
DEPZ_VL53LX_START_STREAM_MAX). Returns 0 when n_clear > 4. `clear` may be
NULL when n_clear == 0. flags: DEPZ_VL53L4_SF_INT_ACT_HIGH as contract 10.

### depz_vl53lx_info

```c
typedef struct {
    uint32_t int_edges;
    uint32_t slots_skipped;  /* reset at START_STREAM */
    uint32_t i2c_errors;     /* free-running */
    uint8_t  last_i2c_error; /* 0 none, 1 NACK, 2 TIMEOUT, 3 BUS_ERROR */
    uint8_t  xshut_level;
    uint8_t  int_level;
    uint16_t i2c_khz;
    uint8_t  addr_width;     /* 1 or 2 */
    uint8_t  n_clear;        /* clear steps of the armed stream */
    uint32_t frames_dropped; /* reset at START_STREAM */
} depz_vl53lx_info;
```

RPT_VL53_INFO v2.00 (0x92, 23 B `<IIIBBBHBBI`) — bridge state only.

### depz_vl53lx_unpack_info

```c
int depz_vl53lx_unpack_info(const uint8_t *payload, size_t len, depz_vl53lx_info *out);
```

Returns 0 on success, -1 when len < DEPZ_VL53LX_INFO_SIZE.

### depz_vl53lx_product

```c
typedef enum {
    DEPZ_VL53LX_PRODUCT_NONE = -1, /* unknown / unstamped board             */
    DEPZ_VL53LX_PRODUCT_L0X = 0,
    DEPZ_VL53LX_PRODUCT_L1CX,
    DEPZ_VL53LX_PRODUCT_L1CB,
    DEPZ_VL53LX_PRODUCT_L3CX,
    DEPZ_VL53LX_PRODUCT_L4CD,
    DEPZ_VL53LX_PRODUCT_L4CX,
    DEPZ_VL53LX_PRODUCT_COUNT      /* table order = UI order                */
} depz_vl53lx_product;
```

### depz_vl53lx_driver

```c
typedef enum {
    DEPZ_VL53LX_DRIVER_ULD       = 1 << 0, /* ST Ultra Lite Driver           */
    DEPZ_VL53LX_DRIVER_ULP       = 1 << 1, /* Ultra Low Power (L3CX only)    */
    DEPZ_VL53LX_DRIVER_HISTOGRAM = 1 << 2  /* Bare Driver: 24 bins, host     */
} depz_vl53lx_driver;
```

Driver kinds, as a bitmask in depz_vl53lx_product_info.driver_kinds.

### depz_vl53lx_product_info

```c
typedef struct {
    const char *name;           /* "VL53L0X", ...                          */
    uint16_t usb_pid;           /* production PID                          */
    uint16_t model_id;          /* cross-check only (L1CX=L1CB, L4CD=L4CX) */
    uint32_t reach_mm;          /* datasheet rating                        */
    unsigned driver_kinds;      /* OR of depz_vl53lx_driver                */
    depz_vl53lx_driver default_driver;
    /* bridge parameters of the default driver: */
    uint8_t  addr_width;        /* VL53_SET_ADDR_WIDTH                     */
    uint8_t  n_clear;
    depz_vl53lx_clear_step clear[2];
    uint16_t max_khz;           /* bus ceiling after init (inits at 400)   */
} depz_vl53lx_product_info;
```

### depz_vl53lx_product_get

```c
const depz_vl53lx_product_info *depz_vl53lx_product_get(depz_vl53lx_product p);
```

Row of the table, or NULL for NONE / out of range.

### depz_vl53lx_driver_str

```c
const char *depz_vl53lx_driver_str(depz_vl53lx_driver d);
```

"uld" | "ulp" | "histogram" (NULL for anything else).

### depz_vl53lx_product_from_str

```c
depz_vl53lx_product depz_vl53lx_product_from_str(const char *name);
```

Exact product name, case-insensitive ("vl53l4cx" -> L4CX), else NONE.

### depz_vl53lx_product_from_board_name

```c
depz_vl53lx_product depz_vl53lx_product_from_board_name(const char *name);
```

Product named on the board (GET_DEVICE_NAME): the first
`VL53L<digit>[A-Z0-9]*` in the upper-cased name, NONE when there is no
match or the match is not a family product. `name` may be NULL.

### depz_vl53lx_product_from_board_name_n

```c
depz_vl53lx_product depz_vl53lx_product_from_board_name_n(const char *name, size_t len);
```

### depz_vl53lx_resolve_product_n

```c
depz_vl53lx_product depz_vl53lx_resolve_product_n(const char *usb_model, size_t usb_model_len, const char *device_name, size_t device_name_len);
```

The PID model (`usb_model` as from depz_usb_model_hint(), may be NULL) if
it names a family product, else depz_vl53lx_product_from_board_name_n()
over `device_name` (may be NULL).

### depz_vl53lx_class

```c
typedef enum {
    DEPZ_VL53LX_CLASS_GENERIC = 0, /* "vl53lx": takes the product at init   */
    DEPZ_VL53LX_CLASS_L0X,
    DEPZ_VL53LX_CLASS_L1CX,
    DEPZ_VL53LX_CLASS_L1CB,
    DEPZ_VL53LX_CLASS_L3CX,
    DEPZ_VL53LX_CLASS_L4CX
} depz_vl53lx_class;
```

Which class an APP_VL53L0_4 board opens as (contract 12 §1). VL53L4CD has
no class of its own here (its vl53l4cd class belongs to APP_VL53L4): it,
and an unresolved product, open as the generic class.

### depz_vl53lx_resolve_class

```c
depz_vl53lx_class depz_vl53lx_resolve_class(const char *usb_model, const char *device_name);
```

### depz_vl53lx_resolve_class_n

```c
depz_vl53lx_class depz_vl53lx_resolve_class_n(const char *usb_model, size_t usb_model_len, const char *device_name, size_t device_name_len);
```

_n variants: explicit lengths, strings may hold embedded NULs (NULL = none).

### depz_vl53lx_class_str

```c
const char *depz_vl53lx_class_str(depz_vl53lx_class c);
```

/* "vl53lx", "vl53l0x", ... */

### DEPZ_VL53LX_DIE_BLOCK_ADDR

```c
#define DEPZ_VL53LX_DIE_BLOCK_ADDR       0x0089u
```

### DEPZ_VL53LX_DIE_BLOCK_LEN

```c
#define DEPZ_VL53LX_DIE_BLOCK_LEN        17u
```

### DEPZ_VL53LX_L0X_BLOCK_ADDR

```c
#define DEPZ_VL53LX_L0X_BLOCK_ADDR       0x14u
```

### DEPZ_VL53LX_L0X_BLOCK_LEN

```c
#define DEPZ_VL53LX_L0X_BLOCK_LEN        12u
```

### DEPZ_VL53LX_HISTOGRAM_BLOCK_ADDR

```c
#define DEPZ_VL53LX_HISTOGRAM_BLOCK_ADDR 0x0088u
```

### DEPZ_VL53LX_HISTOGRAM_BLOCK_LEN

```c
#define DEPZ_VL53LX_HISTOGRAM_BLOCK_LEN  83u
```

### DEPZ_VL53LX_HISTOGRAM_BINS

```c
#define DEPZ_VL53LX_HISTOGRAM_BINS       24u
```

### depz_vl53lx_die_variant

```c
typedef enum {
    DEPZ_VL53LX_DIE_L4 = 0, /* VL53L4CD ULD, L3CX ULP: (5, 256) — exactly
                             * depz_vl53l4_parse_result_block()           */
    DEPZ_VL53LX_DIE_L1 = 1  /* VL53L1X ULD: (15, 25), crosstalk-corrected
                             * peak signal at 0x0098                      */
} depz_vl53lx_die_variant;
```

Which ULD reads the 17-byte die block: (signal offset, per-SPAD K).

### depz_vl53lx_decode_die_block

```c
int depz_vl53lx_decode_die_block(const uint8_t *raw, size_t len, depz_vl53lx_die_variant variant, depz_vl53l4_result *out);
```

Decode the die block (0x0089..0x0099) as `variant` reads it. Returns 0 on
success, -1 when len < 17 or the variant is unknown.

### depz_vl53lx_l0x_raw

```c
typedef struct {
    uint16_t distance_raw;            /* mm (quarter-mm if RangeFractional) */
    uint8_t  device_range_status;     /* raw byte 0                         */
    uint32_t signal_rate_mcps_1616;   /* FixPoint16.16 Mcps (wire 9.7 << 9) */
    uint32_t ambient_rate_mcps_1616;
    uint16_t effective_spad_count_88; /* 8.8                                */
} depz_vl53lx_l0x_raw;
```

Raw fields of the VL53L0X 12-byte block at 0x14. The PAL range status,
sigma and dmax need the device data cached by init — full driver only.

### depz_vl53lx_decode_l0x_raw

```c
int depz_vl53lx_decode_l0x_raw(const uint8_t *raw, size_t len, depz_vl53lx_l0x_raw *out);
```

Returns 0 on success, -1 when len < 12.

### depz_vl53lx_histogram_raw

```c
typedef struct {
    uint8_t  interrupt_status;
    uint8_t  range_status;
    uint8_t  report_status;
    uint8_t  stream_count;
    uint16_t dss_actual_effective_spads;
    uint16_t reference_phase;
    uint8_t  vcsel_start;
    uint32_t bins[DEPZ_VL53LX_HISTOGRAM_BINS]; /* 24-bit counts */
} depz_vl53lx_histogram_raw;
```

Status bytes and the 24 photon bins of the 83-byte histogram block at
0x0088. Turning bins into targets is the full driver's job.

### depz_vl53lx_decode_histogram_raw

```c
int depz_vl53lx_decode_histogram_raw(const uint8_t *raw, size_t len, depz_vl53lx_histogram_raw *out);
```

Bin 23's low byte is rebuilt from its MSB/LSB pair ((MSB << 2) + LSB,
truncated to 8 bits) before the bins are read; `raw` is not modified.
Returns 0 on success, -1 when len < 83.

## VL53L 1D family sensor class (live layer)

### DEPZ_VL53LX_CAP_MODE

```c
#define DEPZ_VL53LX_CAP_MODE          0x0001u
```

Optional capability groups (depz_vl53lx_supports).
named ranging modes

### DEPZ_VL53LX_CAP_TIMING

```c
#define DEPZ_VL53LX_CAP_TIMING        0x0002u
```

### DEPZ_VL53LX_CAP_OFFSET

```c
#define DEPZ_VL53LX_CAP_OFFSET        0x0004u
```

### DEPZ_VL53LX_CAP_XTALK

```c
#define DEPZ_VL53LX_CAP_XTALK         0x0008u
```

### DEPZ_VL53LX_CAP_CALIB_OFFSET

```c
#define DEPZ_VL53LX_CAP_CALIB_OFFSET  0x0010u
```

### DEPZ_VL53LX_CAP_CALIB_XTALK

```c
#define DEPZ_VL53LX_CAP_CALIB_XTALK   0x0020u
```

### DEPZ_VL53LX_CAP_THRESHOLDS

```c
#define DEPZ_VL53LX_CAP_THRESHOLDS    0x0040u
```

distance-window interrupt

### DEPZ_VL53LX_CAP_SIGNAL_THRESH

```c
#define DEPZ_VL53LX_CAP_SIGNAL_THRESH 0x0080u
```

### DEPZ_VL53LX_CAP_SIGMA_THRESH

```c
#define DEPZ_VL53LX_CAP_SIGMA_THRESH  0x0100u
```

### DEPZ_VL53LX_CAP_ROI

```c
#define DEPZ_VL53LX_CAP_ROI           0x0200u
```

### DEPZ_VL53LX_CAP_TEMP_UPDATE

```c
#define DEPZ_VL53LX_CAP_TEMP_UPDATE   0x0400u
```

### DEPZ_VL53LX_CAP_REFSPAD

```c
#define DEPZ_VL53LX_CAP_REFSPAD       0x0800u
```

VL53L0X reference SPADs

### DEPZ_VL53LX_WINDOW_BELOW

```c
#define DEPZ_VL53LX_WINDOW_BELOW 0u
```

Detection-threshold windows (the die ULDs' SYSTEM__INTERRUPT_CONFIG).

### DEPZ_VL53LX_WINDOW_ABOVE

```c
#define DEPZ_VL53LX_WINDOW_ABOVE 1u
```

### DEPZ_VL53LX_WINDOW_OUT

```c
#define DEPZ_VL53LX_WINDOW_OUT   2u
```

### DEPZ_VL53LX_WINDOW_IN

```c
#define DEPZ_VL53LX_WINDOW_IN    3u
```

### DEPZ_VL53LX_MAX_TARGETS

```c
#define DEPZ_VL53LX_MAX_TARGETS 4
```

### DEPZ_VL53LX_MAX_MODES

```c
#define DEPZ_VL53LX_MAX_MODES   4
```

### depz_vl53lx_target

```c
typedef struct {
    int32_t     distance_mm;
    int         status;
    const char *status_text;  /* static string */
    double      signal_kcps, ambient_kcps, sigma_mm;
    int32_t     min_range_mm, max_range_mm;
} depz_vl53lx_target;
```

One return of a histogram frame. min / max_range_mm are the edges of the
target's own pulse.

### depz_vl53lx_bins

```c
typedef struct {
    uint8_t  interrupt_status, range_status, report_status, stream_count;
    uint32_t dss_actual_effective_spads;
    uint16_t reference_phase;
    uint8_t  vcsel_start;
    int32_t  bin_data[24];
    uint8_t  zone_id, first_bin, number_of_bins, bins_in_data;
    uint8_t  cal_config_vcsel_start, vcsel_width;
    uint16_t fast_osc_frequency;
    uint8_t  vcsel_period;     /* the register value */
    uint8_t  bin_seq[6], bin_rep[6];
    int32_t  min_bin_value, max_bin_value;
    uint8_t  number_of_ambient_bins;
    uint16_t number_of_ambient_samples;
    int32_t  ambient_events_sum, ambient_per_bin;
    uint32_t total_periods_elapsed, peak_duration_us, woi_duration_us;
    int32_t  zero_distance_phase;
    uint8_t  roi_centre_spad, roi_xy_size;
} depz_vl53lx_bins;
```

The histogram frame the targets were found in (VL53LX_histogram_bin_data_t
after the driver read it: the VCSEL period, the bin sequence, the ambient
estimate). bin_data[0 .. number_of_bins) are the photon counts.

### depz_vl53lx_measurement

```c
typedef struct {
    uint64_t    timestamp_us;  /* MCU µs at the INT edge (stream) / the read */
    int32_t     distance_mm;
    int         status;
    const char *status_text;   /* static string */
    double      signal_kcps, ambient_kcps, sigma_mm, spads;
    size_t      n_targets;
    depz_vl53lx_target targets[DEPZ_VL53LX_MAX_TARGETS];
    /* driver extras */
    int32_t     stream_count;          /* die ULDs, histogram               */
    double      signal_per_spad_kcps;  /* die ULDs                          */
    double      ambient_per_spad_kcps;
    int32_t     dmax_mm;               /* VL53L0X                           */
    int32_t     device_range_status;   /* VL53L0X                           */
    int32_t     min_range_mm, max_range_mm, peak_bin; /* histogram, targets[0] */
    bool        has_bins;
    depz_vl53lx_bins bins;
    depz_host_time host_time; /* when, on the host clock; !valid: not known (contract 07 §3) */
} depz_vl53lx_measurement;
```

One ranging result, the same shape for every product. On the histogram
driver `targets` holds every return (the top-level fields repeat
targets[0]) and `bins` the raw frame; the light drivers leave both empty.
The driver extras read -1 (integers) or 0 where the driver has none. Use
depz_vl53lx_plottable() rather than status == 0 on histogram products.

### depz_vl53lx_status_plottable

```c
bool depz_vl53lx_status_plottable(int status);
```

Statuses that mean "this distance is real": 0, 6 (first histogram frame,
no wrap check yet) and 11 (merged target).

### depz_vl53lx_plottable

```c
bool depz_vl53lx_plottable(const depz_vl53lx_measurement *m);
```

### depz_vl53lx_primary_distance

```c
bool depz_vl53lx_primary_distance(const depz_vl53lx_measurement *m, int32_t *distance_mm);
```

The first plottable target (or the single distance of a light driver);
false when the frame has none.

### depz_vl53lx_open_link

```c
int depz_vl53lx_open_link(depz_link *link, depz_device **out);
```

A 1D-family board on a link without an identity probe (tests, replay).

### depz_is_vl53lx

```c
bool depz_is_vl53lx(const depz_device *dev);
```

### depz_vl53lx_detected_product

```c
depz_vl53lx_product depz_vl53lx_detected_product(depz_device *dev);
```

The product the board's device name carries (read once, cached), or
DEPZ_VL53LX_PRODUCT_NONE on an unstamped board — then name it at init().

### depz_vl53lx_driver_kinds

```c
unsigned depz_vl53lx_driver_kinds(depz_vl53lx_product product);
```

The driver kinds a product has (OR of depz_vl53lx_driver).

### depz_vl53lx_init

```c
int depz_vl53lx_init(depz_device *dev, depz_vl53lx_driver driver, depz_vl53lx_product product);
```

Bind (product, driver) and initialise the sensor. `product` NONE = the
detected one; `driver` 0 = the product's first kind (uld, ulp, histogram).
A pair without a driver: DEPZ_E_ARG naming what the product has.

### depz_vl53lx_initialized

```c
bool depz_vl53lx_initialized(const depz_device *dev);
```

### depz_vl53lx_product_bound

```c
depz_vl53lx_product depz_vl53lx_product_bound(const depz_device *dev);
```

### depz_vl53lx_get_class

```c
depz_vl53lx_class depz_vl53lx_get_class(const depz_device *dev);
```

The class the board opened as (fixed at open: PID / device name).

### depz_vl53lx_driver_bound

```c
depz_vl53lx_driver depz_vl53lx_driver_bound(const depz_device *dev);
```

### depz_vl53lx_caveat

```c
const char *depz_vl53lx_caveat(const depz_device *dev);
```

The driver's caveat for the pair ("" when none).

### depz_vl53lx_driver_reach_mm

```c
uint32_t depz_vl53lx_driver_reach_mm(const depz_device *dev);
```

What the configuration in use can reach, mm (0 = not characterised, or a
failed read). Read off the sensor: the valid phase window on the VL53L1 die,
the final-range VCSEL period's figure on the VL53L0X. The histogram driver
answers its preset's window host-side, with no traffic.

### depz_vl53lx_supports

```c
bool depz_vl53lx_supports(const depz_device *dev, unsigned cap);
```

### depz_vl53lx_ranging

```c
bool depz_vl53lx_ranging(const depz_device *dev);
```

### depz_vl53lx_model_id

```c
int depz_vl53lx_model_id(depz_device *dev, uint16_t *model_id);
```

The model-id register (L1CX = L1CB, L4CD = L4CX: a cross-check only).

### depz_vl53lx_modes

```c
size_t depz_vl53lx_modes(const depz_device *dev, const char **names, size_t cap);
```

Named ranging modes of the bound driver in UI order (get_mode() says which
one init left — medium on the histogram driver):
returns how many, fills up to `cap` static names.

### depz_vl53lx_budget_range

```c
int depz_vl53lx_budget_range(const depz_device *dev, int *min_ms, int *max_ms);
```

Budget range (inclusive) and, on products that only take some values, the
choices (ascending; *n = 0 when any integer in the range will do).

### depz_vl53lx_budget_choices

```c
int depz_vl53lx_budget_choices(depz_device *dev, int *choices, size_t cap, size_t *n);
```

### depz_vl53lx_xshut

```c
int depz_vl53lx_xshut(depz_device *dev, uint8_t action);
```

XSHUT pin (DEPZ_VL53L4_XSHUT_*): OFF and RESET stop the stream and forget
init — init() again.

### depz_vl53lx_bridge_info

```c
int depz_vl53lx_bridge_info(depz_device *dev, depz_vl53lx_info *out);
```

Bridge counters and settings; safe while streaming.

### depz_vl53lx_configure

```c
int depz_vl53lx_configure(depz_device *dev, int budget_ms, int inter_ms, const char *mode, const int32_t *offset_mm, const int32_t *xtalk_kcps);
```

Re-initialise and apply a configuration: `mode` NULL = leave the init
default, `offset_mm` / `xtalk_kcps` NULL = leave (a stored calibration
re-applied otherwise). inter_ms 0 = continuous. An unsupported group is
refused before the re-init.

### depz_vl53lx_configure_ex

```c
int depz_vl53lx_configure_ex(depz_device *dev, int budget_ms, int inter_ms, const char *mode, const int32_t *offset_mm, const int32_t *xtalk_kcps, const int *signal_kcps);
```

depz_vl53lx_configure() plus `signal_kcps` (NULL = leave): replaces the
blob's signal threshold, applied last. The re-init puts it back to the
default, so a lowered one goes here, not in a set_signal_threshold_kcps()
before configure: frames past the default threshold come back status 2 with
the distance right (L1 long at ~4 m, a light driver borrowed onto a die
without the lens it was tuned for).

### depz_vl53lx_get_range_timing

```c
int depz_vl53lx_get_range_timing(depz_device *dev, int *budget_ms, int *inter_ms);
```

### depz_vl53lx_set_mode

```c
int depz_vl53lx_set_mode(depz_device *dev, const char *mode, int *budget_ms);
```

`budget_ms` (NULL = don't want it) gets the timing budget in effect after
the change on a driver whose mode change can move it — VL53L1: a budget the
new mode does not tabulate moves to the nearest one it does (15 ms short ->
20 ms long; contract 12 §5) — else 0.

### depz_vl53lx_get_mode

```c
int depz_vl53lx_get_mode(depz_device *dev, const char **mode);
```

The mode in use; NULL (and DEPZ_OK) on a product without modes.

### depz_vl53lx_get_offset_mm

```c
int depz_vl53lx_get_offset_mm(depz_device *dev, int32_t *offset_mm);
```

Capability-gated settings (init() first, not while ranging).

### depz_vl53lx_set_offset_mm

```c
int depz_vl53lx_set_offset_mm(depz_device *dev, int32_t offset_mm);
```

### depz_vl53lx_get_xtalk_kcps

```c
int depz_vl53lx_get_xtalk_kcps(depz_device *dev, int32_t *xtalk_kcps);
```

### depz_vl53lx_set_xtalk_kcps

```c
int depz_vl53lx_set_xtalk_kcps(depz_device *dev, int32_t xtalk_kcps);
```

### depz_vl53lx_calibrate_offset

```c
int depz_vl53lx_calibrate_offset(depz_device *dev, int target_mm, int nb_samples, int32_t *offset_mm);
```

Against a flat target; nb_samples 0 = the driver's default. Returns the
value now programmed — store it: the sensor forgets it on reset.

### depz_vl53lx_calibrate_xtalk

```c
int depz_vl53lx_calibrate_xtalk(depz_device *dev, int target_mm, int nb_samples, int32_t *xtalk_kcps);
```

### depz_vl53lx_get_detection_thresholds

```c
int depz_vl53lx_get_detection_thresholds(depz_device *dev, int *low_mm, int *high_mm, int *window);
```

### depz_vl53lx_set_detection_thresholds

```c
int depz_vl53lx_set_detection_thresholds(depz_device *dev, int low_mm, int high_mm, int window);
```

The distances are u16 registers, the window a u8 one: a value outside is
refused (DEPZ_E_ARG) before anything is written, never masked.

### depz_vl53lx_get_signal_threshold_kcps

```c
int depz_vl53lx_get_signal_threshold_kcps(depz_device *dev, int *kcps);
```

### depz_vl53lx_set_signal_threshold_kcps

```c
int depz_vl53lx_set_signal_threshold_kcps(depz_device *dev, int kcps);
```

### depz_vl53lx_get_sigma_threshold_mm

```c
int depz_vl53lx_get_sigma_threshold_mm(depz_device *dev, int *mm);
```

### depz_vl53lx_set_sigma_threshold_mm

```c
int depz_vl53lx_set_sigma_threshold_mm(depz_device *dev, int mm);
```

### depz_vl53lx_get_roi

```c
int depz_vl53lx_get_roi(depz_device *dev, int *x, int *y);
```

### depz_vl53lx_set_roi

```c
int depz_vl53lx_set_roi(depz_device *dev, int x, int y);
```

### depz_vl53lx_get_roi_center

```c
int depz_vl53lx_get_roi_center(depz_device *dev, int *spad);
```

### depz_vl53lx_set_roi_center

```c
int depz_vl53lx_set_roi_center(depz_device *dev, int spad);
```

A u8 register: a spad outside 0..255 is refused (DEPZ_E_ARG), never masked.

### depz_vl53lx_start_temperature_update

```c
int depz_vl53lx_start_temperature_update(depz_device *dev);
```

### depz_vl53lx_perform_ref_spad_management

```c
int depz_vl53lx_perform_ref_spad_management(depz_device *dev, uint32_t *count, bool *is_aperture);
```

VL53L0X: re-measure the reference SPADs -> (count, is_aperture).

### depz_vl53lx_start_ranging

```c
int depz_vl53lx_start_ranging(depz_device *dev);
```

Ranging.

### depz_vl53lx_stop_ranging

```c
int depz_vl53lx_stop_ranging(depz_device *dev);
```

/* idempotent */

### depz_vl53lx_measure_once

```c
int depz_vl53lx_measure_once(depz_device *dev, int timeout_ms, depz_vl53lx_measurement *out);
```

Poll mode (< 0 timeout = 1000 ms); refused while the stream runs.

### depz_vl53lx_measurements

```c
depz_stream *depz_vl53lx_measurements(depz_device *dev);
```

The measurements stream: depz_vl53lx_measurement items (default
subscription size 64; next() names RPT_STREAM; parse_errors counts the
stream reports shorter than their header — before init() too — and the
ones the bound driver refused). NULL + DEPZ_E_WRONG_TYPE on a device of
another class.

### depz_vl53lx_read_reg

```c
int depz_vl53lx_read_reg(depz_device *dev, uint16_t addr, uint8_t *buf, size_t len);
```

Raw register access (escape hatch), at the bound address width.

### depz_vl53lx_write_reg

```c
int depz_vl53lx_write_reg(depz_device *dev, uint16_t addr, const uint8_t *data, size_t len);
```
