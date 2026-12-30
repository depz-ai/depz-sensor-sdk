# TMF8829 (dToF) — API reference

The public API for the TMF8829 (dToF) sensor. Transport, discovery,
the common command/report codecs and other cross-sensor symbols
live in the [top-level API reference](../api.md).

The codecs come first (`depz_sensor_sdk.h`: wire commands and
reports, chunk reassembly, frame / pixel decode, clock model,
measurement assembly, config page, the sensor firmware); the live
sensor class (`depz_sensor_io.h`) is built from them and follows.

Auto-generated from the header's doc-comments — edit them in the
header, not this file.

## Contents

- **TMF8829 (dToF)**: [`DEPZ_TMF8829_CMD_READ_REG`](#depz_tmf8829_cmd_read_reg), [`DEPZ_TMF8829_CMD_WRITE_REG`](#depz_tmf8829_cmd_write_reg), [`DEPZ_TMF8829_CMD_START_STREAM`](#depz_tmf8829_cmd_start_stream), [`DEPZ_TMF8829_CMD_STOP_STREAM`](#depz_tmf8829_cmd_stop_stream), [`DEPZ_TMF8829_CMD_GET_INFO`](#depz_tmf8829_cmd_get_info), [`DEPZ_TMF8829_RPT_REG_DATA`](#depz_tmf8829_rpt_reg_data), [`DEPZ_TMF8829_RPT_INFO`](#depz_tmf8829_rpt_info), [`DEPZ_TMF8829_RPT_FRAME`](#depz_tmf8829_rpt_frame), [`DEPZ_TMF8829_RPT_EVENT`](#depz_tmf8829_rpt_event), [`DEPZ_TMF8829_EV_INT`](#depz_tmf8829_ev_int), [`DEPZ_TMF8829_EV_BAD_HEADER`](#depz_tmf8829_ev_bad_header), [`DEPZ_TMF8829_READ_MAX`](#depz_tmf8829_read_max), [`DEPZ_TMF8829_WRITE_MAX`](#depz_tmf8829_write_max), [`DEPZ_TMF8829_CHUNK_MAX`](#depz_tmf8829_chunk_max), [`DEPZ_TMF8829_INT_RESULTS`](#depz_tmf8829_int_results), [`DEPZ_TMF8829_INT_MOTION`](#depz_tmf8829_int_motion), [`DEPZ_TMF8829_INT_PROXIMITY`](#depz_tmf8829_int_proximity), [`DEPZ_TMF8829_INT_HISTOGRAMS`](#depz_tmf8829_int_histograms), [`DEPZ_TMF8829_INT_MASK_ALL`](#depz_tmf8829_int_mask_all), [`DEPZ_TMF8829_SF_REF_FRAME`](#depz_tmf8829_sf_ref_frame), [`DEPZ_TMF8829_REG_DATA_HEADER_SIZE`](#depz_tmf8829_reg_data_header_size), [`DEPZ_TMF8829_FRAME_CHUNK_HEADER_SIZE`](#depz_tmf8829_frame_chunk_header_size), [`DEPZ_TMF8829_EVENT_SIZE`](#depz_tmf8829_event_size), [`DEPZ_TMF8829_INFO_SIZE`](#depz_tmf8829_info_size), [`depz_tmf8829_pack_read_reg`](#depz_tmf8829_pack_read_reg), [`depz_tmf8829_pack_write_reg`](#depz_tmf8829_pack_write_reg), [`depz_tmf8829_pack_start_stream`](#depz_tmf8829_pack_start_stream), [`depz_tmf8829_reg_data`](#depz_tmf8829_reg_data), [`depz_tmf8829_unpack_reg_data`](#depz_tmf8829_unpack_reg_data), [`depz_tmf8829_info`](#depz_tmf8829_info), [`depz_tmf8829_unpack_info`](#depz_tmf8829_unpack_info), [`depz_tmf8829_frame_chunk`](#depz_tmf8829_frame_chunk), [`depz_tmf8829_unpack_frame_chunk`](#depz_tmf8829_unpack_frame_chunk), [`depz_tmf8829_event`](#depz_tmf8829_event), [`depz_tmf8829_unpack_event`](#depz_tmf8829_unpack_event), [`DEPZ_TMF8829_FRAME_MAX`](#depz_tmf8829_frame_max), [`depz_tmf8829_raw_frame`](#depz_tmf8829_raw_frame), [`depz_tmf8829_reassembler`](#depz_tmf8829_reassembler), [`depz_tmf8829_reassembler_reset`](#depz_tmf8829_reassembler_reset), [`depz_tmf8829_reassembler_feed`](#depz_tmf8829_reassembler_feed), [`DEPZ_TMF8829_PRE_HEADER_SIZE`](#depz_tmf8829_pre_header_size), [`DEPZ_TMF8829_HEADER_SIZE`](#depz_tmf8829_header_size), [`DEPZ_TMF8829_FOOTER_SIZE`](#depz_tmf8829_footer_size), [`DEPZ_TMF8829_FRAME_HEAD`](#depz_tmf8829_frame_head), [`DEPZ_TMF8829_FRAME_EOF`](#depz_tmf8829_frame_eof), [`DEPZ_TMF8829_FID_MASK`](#depz_tmf8829_fid_mask), [`DEPZ_TMF8829_FID_RESULTS`](#depz_tmf8829_fid_results), [`DEPZ_TMF8829_FID_HISTOGRAMS`](#depz_tmf8829_fid_histograms), [`DEPZ_TMF8829_FID_REF_SPAD`](#depz_tmf8829_fid_ref_spad), [`DEPZ_TMF8829_LAYOUT_PEAKS`](#depz_tmf8829_layout_peaks), [`DEPZ_TMF8829_LAYOUT_SIGNAL`](#depz_tmf8829_layout_signal), [`DEPZ_TMF8829_LAYOUT_NOISE`](#depz_tmf8829_layout_noise), [`DEPZ_TMF8829_LAYOUT_XTALK`](#depz_tmf8829_layout_xtalk), [`DEPZ_TMF8829_LAYOUT_SUBFRAME`](#depz_tmf8829_layout_subframe), [`DEPZ_TMF8829_FRAME_VALID`](#depz_tmf8829_frame_valid), [`DEPZ_TMF8829_FRAME_ABORTED`](#depz_tmf8829_frame_aborted), [`DEPZ_TMF8829_FRAME_HV_CP_OVERLOAD`](#depz_tmf8829_frame_hv_cp_overload), [`DEPZ_TMF8829_FRAME_VCDRV_OVERLOAD`](#depz_tmf8829_frame_vcdrv_overload), [`DEPZ_TMF8829_FRAME_VCDRV_BURST_EXCEEDED`](#depz_tmf8829_frame_vcdrv_burst_exceeded), [`DEPZ_TMF8829_FOOTER_DIST_IN_MM`](#depz_tmf8829_footer_dist_in_mm), [`DEPZ_TMF8829_FIFO_TX_UNDERRUN`](#depz_tmf8829_fifo_tx_underrun), [`DEPZ_TMF8829_FIFO_RX_OVERRUN`](#depz_tmf8829_fifo_rx_overrun), [`depz_tmf8829_frame_info`](#depz_tmf8829_frame_info), [`depz_tmf8829_parse_frame`](#depz_tmf8829_parse_frame), [`depz_tmf8829_frame_size`](#depz_tmf8829_frame_size), [`depz_tmf8829_fp_grid`](#depz_tmf8829_fp_grid), [`depz_tmf8829_frame_rows`](#depz_tmf8829_frame_rows), [`depz_tmf8829_fp_name`](#depz_tmf8829_fp_name), [`DEPZ_TMF8829_FRAME_PROBLEMS_MAX`](#depz_tmf8829_frame_problems_max), [`depz_tmf8829_frame_problems`](#depz_tmf8829_frame_problems), [`depz_tmf8829_frame_problems_of`](#depz_tmf8829_frame_problems_of), [`DEPZ_TMF8829_MAX_ZONES`](#depz_tmf8829_max_zones), [`DEPZ_TMF8829_MAX_PEAKS`](#depz_tmf8829_max_peaks), [`depz_tmf8829_results`](#depz_tmf8829_results), [`depz_tmf8829_parse_results`](#depz_tmf8829_parse_results), [`depz_tmf8829_merge_halves`](#depz_tmf8829_merge_halves), [`DEPZ_TMF8829_NOMINAL_Q16`](#depz_tmf8829_nominal_q16), [`DEPZ_TMF8829_WIN_MIN_US`](#depz_tmf8829_win_min_us), [`DEPZ_TMF8829_WIN_SLIDE_US`](#depz_tmf8829_win_slide_us), [`DEPZ_TMF8829_EDGE_LATE_US`](#depz_tmf8829_edge_late_us), [`DEPZ_TMF8829_FT_NOMINAL`](#depz_tmf8829_ft_nominal), [`DEPZ_TMF8829_FT_CLOCK_RESET`](#depz_tmf8829_ft_clock_reset), [`DEPZ_TMF8829_FT_EDGE_LATE`](#depz_tmf8829_ft_edge_late), [`DEPZ_TMF8829_FT_STALLED`](#depz_tmf8829_ft_stalled), [`DEPZ_TMF8829_FT_T1_UNSURE`](#depz_tmf8829_ft_t1_unsure), [`depz_tmf8829_clock`](#depz_tmf8829_clock), [`depz_tmf8829_clock_reset`](#depz_tmf8829_clock_reset), [`depz_tmf8829_clock_add`](#depz_tmf8829_clock_add), [`depz_tmf8829_clock_add_checked`](#depz_tmf8829_clock_add_checked), [`depz_tmf8829_clock_to_us`](#depz_tmf8829_clock_to_us), [`depz_tmf8829_clock_ratio`](#depz_tmf8829_clock_ratio), [`depz_tmf8829_frame_time`](#depz_tmf8829_frame_time), [`depz_tmf8829_timer`](#depz_tmf8829_timer), [`depz_tmf8829_timer_reset`](#depz_tmf8829_timer_reset), [`depz_tmf8829_timer_histograms`](#depz_tmf8829_timer_histograms), [`depz_tmf8829_timer_results`](#depz_tmf8829_timer_results), [`depz_tmf8829_timer_results_checked`](#depz_tmf8829_timer_results_checked), [`depz_tmf8829_subints`](#depz_tmf8829_subints), [`DEPZ_TMF8829_PROBLEMS_KEPT`](#depz_tmf8829_problems_kept), [`DEPZ_TMF8829_PROBLEM_LEN`](#depz_tmf8829_problem_len), [`DEPZ_TMF8829_HISTOGRAM_FRAME_SIZE`](#depz_tmf8829_histogram_frame_size), [`DEPZ_TMF8829_REF_FRAME_SIZE`](#depz_tmf8829_ref_frame_size), [`depz_tmf8829_histogram_frame`](#depz_tmf8829_histogram_frame), [`depz_tmf8829_ref_frame`](#depz_tmf8829_ref_frame), [`depz_tmf8829_measurement`](#depz_tmf8829_measurement), [`depz_tmf8829_measurement_free`](#depz_tmf8829_measurement_free), [`depz_tmf8829_builder`](#depz_tmf8829_builder), [`depz_tmf8829_builder_init`](#depz_tmf8829_builder_init), [`depz_tmf8829_builder_reset`](#depz_tmf8829_builder_reset), [`depz_tmf8829_builder_free`](#depz_tmf8829_builder_free), [`depz_tmf8829_builder_add`](#depz_tmf8829_builder_add), [`DEPZ_TMF8829_REG_APP_ID`](#depz_tmf8829_reg_app_id), [`DEPZ_TMF8829_REG_CMD_STAT`](#depz_tmf8829_reg_cmd_stat), [`DEPZ_TMF8829_REG_SERIAL`](#depz_tmf8829_reg_serial), [`DEPZ_TMF8829_REG_CID_RID`](#depz_tmf8829_reg_cid_rid), [`DEPZ_TMF8829_REG_CFG`](#depz_tmf8829_reg_cfg), [`DEPZ_TMF8829_REG_INT_STATUS`](#depz_tmf8829_reg_int_status), [`DEPZ_TMF8829_REG_INT_ENAB`](#depz_tmf8829_reg_int_enab), [`DEPZ_TMF8829_REG_ID`](#depz_tmf8829_reg_id), [`DEPZ_TMF8829_REG_REVID`](#depz_tmf8829_reg_revid), [`DEPZ_TMF8829_REG_RESET`](#depz_tmf8829_reg_reset), [`DEPZ_TMF8829_REG_ENABLE`](#depz_tmf8829_reg_enable), [`DEPZ_TMF8829_REG_FIFOSTATUS`](#depz_tmf8829_reg_fifostatus), [`DEPZ_TMF8829_REG_FIFO`](#depz_tmf8829_reg_fifo), [`DEPZ_TMF8829_DEVICE_ID`](#depz_tmf8829_device_id), [`DEPZ_TMF8829_CFG_SIZE`](#depz_tmf8829_cfg_size), [`DEPZ_TMF8829_CMD_MEASURE`](#depz_tmf8829_cmd_measure), [`DEPZ_TMF8829_CMD_WRITE_PAGE`](#depz_tmf8829_cmd_write_page), [`DEPZ_TMF8829_CMD_LOAD_CONFIG_PAGE`](#depz_tmf8829_cmd_load_config_page), [`DEPZ_TMF8829_CMD_STOP`](#depz_tmf8829_cmd_stop), [`DEPZ_TMF8829_STAT_OK`](#depz_tmf8829_stat_ok), [`DEPZ_TMF8829_STAT_ACCEPTED`](#depz_tmf8829_stat_accepted), [`depz_tmf8829_status_name`](#depz_tmf8829_status_name), [`depz_tmf8829_preset`](#depz_tmf8829_preset), [`DEPZ_TMF8829_PRESET_COUNT`](#depz_tmf8829_preset_count), [`DEPZ_TMF8829_PRESETS`](#depz_tmf8829_presets), [`depz_tmf8829_find_preset`](#depz_tmf8829_find_preset), [`DEPZ_TMF8829_DEFAULT_PERIOD_MS`](#depz_tmf8829_default_period_ms), [`depz_tmf8829_cfg_field`](#depz_tmf8829_cfg_field), [`DEPZ_TMF8829_CFG_FIELD_COUNT`](#depz_tmf8829_cfg_field_count), [`DEPZ_TMF8829_CFG_FIELDS`](#depz_tmf8829_cfg_fields), [`depz_tmf8829_find_cfg_field`](#depz_tmf8829_find_cfg_field), [`depz_tmf8829_cfg_get`](#depz_tmf8829_cfg_get), [`depz_tmf8829_cfg_set`](#depz_tmf8829_cfg_set), [`depz_tmf8829_cfg_get_n`](#depz_tmf8829_cfg_get_n), [`depz_tmf8829_cfg_set_n`](#depz_tmf8829_cfg_set_n), [`DEPZ_TMF8829_FIRMWARE_LOAD_ADDR`](#depz_tmf8829_firmware_load_addr), [`depz_tmf8829_firmware`](#depz_tmf8829_firmware), [`depz_tmf8829_firmware_len`](#depz_tmf8829_firmware_len)
- **TMF8829 sensor class (live layer)**: [`depz_tmf8829_field_value`](#depz_tmf8829_field_value), [`DEPZ_TMF8829_FIELD_VALUE_INIT`](#depz_tmf8829_field_value_init), [`depz_tmf8829_options`](#depz_tmf8829_options), [`DEPZ_TMF8829_OPTIONS_INIT`](#depz_tmf8829_options_init), [`depz_tmf8829_config`](#depz_tmf8829_config), [`depz_tmf8829_stream_stats`](#depz_tmf8829_stream_stats), [`depz_tmf8829_progress_cb`](#depz_tmf8829_progress_cb), [`depz_tmf8829_frame_cb`](#depz_tmf8829_frame_cb), [`depz_tmf8829_open_link`](#depz_tmf8829_open_link), [`depz_is_tmf8829`](#depz_is_tmf8829), [`depz_tmf8829_init`](#depz_tmf8829_init), [`depz_tmf8829_sensor_id`](#depz_tmf8829_sensor_id), [`depz_tmf8829_configure`](#depz_tmf8829_configure), [`depz_tmf8829_get_config`](#depz_tmf8829_get_config), [`depz_tmf8829_config_page`](#depz_tmf8829_config_page), [`depz_tmf8829_read_registers`](#depz_tmf8829_read_registers), [`depz_tmf8829_write_registers`](#depz_tmf8829_write_registers), [`depz_tmf8829_bridge_info`](#depz_tmf8829_bridge_info), [`depz_tmf8829_start`](#depz_tmf8829_start), [`depz_tmf8829_stop`](#depz_tmf8829_stop), [`depz_tmf8829_streaming`](#depz_tmf8829_streaming), [`depz_tmf8829_measurements`](#depz_tmf8829_measurements), [`depz_tmf8829_on_frame`](#depz_tmf8829_on_frame), [`depz_tmf8829_off_frame`](#depz_tmf8829_off_frame), [`depz_tmf8829_get_stream_stats`](#depz_tmf8829_get_stream_stats)

## TMF8829 (dToF)

### DEPZ_TMF8829_CMD_READ_REG

```c
#define DEPZ_TMF8829_CMD_READ_REG     0x32
```

### DEPZ_TMF8829_CMD_WRITE_REG

```c
#define DEPZ_TMF8829_CMD_WRITE_REG    0x33
```

### DEPZ_TMF8829_CMD_START_STREAM

```c
#define DEPZ_TMF8829_CMD_START_STREAM 0x35
```

### DEPZ_TMF8829_CMD_STOP_STREAM

```c
#define DEPZ_TMF8829_CMD_STOP_STREAM  0x36
```

### DEPZ_TMF8829_CMD_GET_INFO

```c
#define DEPZ_TMF8829_CMD_GET_INFO     0x37
```

### DEPZ_TMF8829_RPT_REG_DATA

```c
#define DEPZ_TMF8829_RPT_REG_DATA     0x91
```

### DEPZ_TMF8829_RPT_INFO

```c
#define DEPZ_TMF8829_RPT_INFO         0x92
```

no echoed cmd byte

### DEPZ_TMF8829_RPT_FRAME

```c
#define DEPZ_TMF8829_RPT_FRAME        0x93
```

unsolicited, chunked

### DEPZ_TMF8829_RPT_EVENT

```c
#define DEPZ_TMF8829_RPT_EVENT        0x94
```

unsolicited

### DEPZ_TMF8829_EV_INT

```c
#define DEPZ_TMF8829_EV_INT        0u
```

RPT_TMF_EVENT.code
MOTION/PROXIMITY interrupt, no frame

### DEPZ_TMF8829_EV_BAD_HEADER

```c
#define DEPZ_TMF8829_EV_BAD_HEADER 1u
```

header refused, frame not read: once * expected on STOP mid histogram dump

### DEPZ_TMF8829_READ_MAX

```c
#define DEPZ_TMF8829_READ_MAX  1024u
```

TMF_READ_REG len 1..1024

### DEPZ_TMF8829_WRITE_MAX

```c
#define DEPZ_TMF8829_WRITE_MAX 1023u
```

TMF_WRITE_REG data 1..1023

### DEPZ_TMF8829_CHUNK_MAX

```c
#define DEPZ_TMF8829_CHUNK_MAX 1024u
```

frame bytes per RPT_TMF_FRAME

### DEPZ_TMF8829_INT_RESULTS

```c
#define DEPZ_TMF8829_INT_RESULTS    0x01u
```

INT_STATUS bits the bridge serves (TMF_START_STREAM int_mask).

### DEPZ_TMF8829_INT_MOTION

```c
#define DEPZ_TMF8829_INT_MOTION     0x02u
```

### DEPZ_TMF8829_INT_PROXIMITY

```c
#define DEPZ_TMF8829_INT_PROXIMITY  0x04u
```

### DEPZ_TMF8829_INT_HISTOGRAMS

```c
#define DEPZ_TMF8829_INT_HISTOGRAMS 0x08u
```

### DEPZ_TMF8829_INT_MASK_ALL

```c
#define DEPZ_TMF8829_INT_MASK_ALL   0x0Fu
```

### DEPZ_TMF8829_SF_REF_FRAME

```c
#define DEPZ_TMF8829_SF_REF_FRAME   0x01u
```

TMF_START_STREAM flags: the 60-byte ref-SPAD frame before each results frame.

### DEPZ_TMF8829_REG_DATA_HEADER_SIZE

```c
#define DEPZ_TMF8829_REG_DATA_HEADER_SIZE    9u
```

### DEPZ_TMF8829_FRAME_CHUNK_HEADER_SIZE

```c
#define DEPZ_TMF8829_FRAME_CHUNK_HEADER_SIZE 21u
```

### DEPZ_TMF8829_EVENT_SIZE

```c
#define DEPZ_TMF8829_EVENT_SIZE              12u
```

### DEPZ_TMF8829_INFO_SIZE

```c
#define DEPZ_TMF8829_INFO_SIZE               25u
```

### depz_tmf8829_pack_read_reg

```c
size_t depz_tmf8829_pack_read_reg(int addr, int len, uint8_t out[3]);
```

Encoders: the payload length written, or 0 (nothing written) when an
argument is out of range — addr 0..255, len 1..READ_MAX, data 1..WRITE_MAX
bytes, int_mask a non-zero subset of 0x0F, flags only SF_REF_FRAME.
STOP_STREAM and GET_INFO have an empty payload.

### depz_tmf8829_pack_write_reg

```c
size_t depz_tmf8829_pack_write_reg(int addr, const uint8_t *data, size_t data_len, uint8_t *out);
```

`out` holds 1 + data_len bytes.

### depz_tmf8829_pack_start_stream

```c
size_t depz_tmf8829_pack_start_stream(int int_mask, int flags, uint8_t out[2]);
```

### depz_tmf8829_reg_data

```c
typedef struct {
    uint64_t timestamp_us;
    const uint8_t *data;   /* points into the report payload */
    size_t   data_len;
} depz_tmf8829_reg_data;
```

RPT_TMF_REG_DATA (0x91): echoed 0x32, MCU time at SPI-read completion,
the register bytes. Returns 0, or -1 when shorter than 9 B or the echoed
opcode is not 0x32.

### depz_tmf8829_unpack_reg_data

```c
int depz_tmf8829_unpack_reg_data(const uint8_t *payload, size_t len, depz_tmf8829_reg_data *out);
```

### depz_tmf8829_info

```c
typedef struct {
    uint32_t int_edges;
    uint32_t frames;
    uint32_t frames_aborted;
    uint32_t frame_errors;
    uint32_t spi_timeouts;
    uint8_t  int_level;        /* INT pin now, 0 = asserted */
    bool     streaming;
    uint8_t  int_mask;
    uint8_t  last_int_status;
    uint8_t  last_fifo_status;
} depz_tmf8829_info;
```

RPT_TMF_INFO (0x92, 25 B): bridge state only. int_edges runs from MCU
power-up; the frame counters restart at TMF_START_STREAM. -1 when short.

### depz_tmf8829_unpack_info

```c
int depz_tmf8829_unpack_info(const uint8_t *payload, size_t len, depz_tmf8829_info *out);
```

### depz_tmf8829_frame_chunk

```c
typedef struct {
    uint64_t timestamp_us;
    uint16_t full_size;
    uint16_t offset;
    uint8_t  frame_seq;
    uint64_t edge_us;
    const uint8_t *data;   /* points into the report payload */
    size_t   data_len;
} depz_tmf8829_frame_chunk;
```

RPT_TMF_FRAME (0x93) chunk. timestamp_us + the frame's pre-header SYSTICK
are a clock pair (not the capture time); edge_us is the INT falling edge
credited to the frame, 0 = none. -1 when shorter than 21 B.

### depz_tmf8829_unpack_frame_chunk

```c
int depz_tmf8829_unpack_frame_chunk(const uint8_t *payload, size_t len, depz_tmf8829_frame_chunk *out);
```

### depz_tmf8829_event

```c
typedef struct {
    uint64_t timestamp_us;
    uint8_t  int_status;
    uint8_t  code;         /* DEPZ_TMF8829_EV_* */
    uint8_t  frame_id;
    uint8_t  fifo_status;
} depz_tmf8829_event;
```

RPT_TMF_EVENT (0x94, 12 B). int_status is INT_STATUS as read (unmasked);
frame_id / fifo_status are the refused header's (BAD_HEADER), else 0.

### depz_tmf8829_unpack_event

```c
int depz_tmf8829_unpack_event(const uint8_t *payload, size_t len, depz_tmf8829_event *out);
```

### DEPZ_TMF8829_FRAME_MAX

```c
#define DEPZ_TMF8829_FRAME_MAX 65535u
```

Largest frame a u16 full_size can announce.

### depz_tmf8829_raw_frame

```c
typedef struct {
    uint64_t timestamp_us;
    uint64_t edge_us;
    uint8_t  frame_seq;
    const uint8_t *data;   /* points into the reassembler */
    size_t   len;
} depz_tmf8829_raw_frame;
```

A reassembled frame: the sensor bytes from register 0xFA on.

### depz_tmf8829_reassembler

```c
typedef struct {
    uint64_t completed;
    uint64_t discarded;
    uint64_t seq_gaps;
    /* private */
    bool     has_head, has_next_seq;
    uint8_t  next_seq;
    uint64_t head_timestamp_us, head_edge_us;
    uint16_t head_full_size;
    uint8_t  head_seq;
    size_t   len;
    uint8_t  buf[DEPZ_TMF8829_FRAME_MAX];
} depz_tmf8829_reassembler;
```

Reset on offset 0 (an unfinished frame counts as discarded); append a
chunk only when its frame_seq and full_size equal the frame's and its
offset equals the bytes held, anything else discards the frame in
progress; complete at full_size, discarded past it. Never stitches chunks
of different frame_seq. seq_gaps counts frames the bridge dropped. ~64 KB:
allocate it, don't put it on a small stack.

### depz_tmf8829_reassembler_reset

```c
void depz_tmf8829_reassembler_reset(depz_tmf8829_reassembler *r);
```

Forget everything (every stream start: frame_seq restarts at 0).

### depz_tmf8829_reassembler_feed

```c
int depz_tmf8829_reassembler_feed(depz_tmf8829_reassembler *r, const depz_tmf8829_frame_chunk *chunk, depz_tmf8829_raw_frame *out);
```

Returns 1 and fills *out when `chunk` completes a frame (out->data stays
valid until the next feed / reset), else 0.

### DEPZ_TMF8829_PRE_HEADER_SIZE

```c
#define DEPZ_TMF8829_PRE_HEADER_SIZE 5u
```

### DEPZ_TMF8829_HEADER_SIZE

```c
#define DEPZ_TMF8829_HEADER_SIZE     16u
```

### DEPZ_TMF8829_FOOTER_SIZE

```c
#define DEPZ_TMF8829_FOOTER_SIZE     12u
```

### DEPZ_TMF8829_FRAME_HEAD

```c
#define DEPZ_TMF8829_FRAME_HEAD      21u
```

what the bridge reads @0xFA

### DEPZ_TMF8829_FRAME_EOF

```c
#define DEPZ_TMF8829_FRAME_EOF       0xE0F7u
```

### DEPZ_TMF8829_FID_MASK

```c
#define DEPZ_TMF8829_FID_MASK       0xF0u
```

### DEPZ_TMF8829_FID_RESULTS

```c
#define DEPZ_TMF8829_FID_RESULTS    0x10u
```

### DEPZ_TMF8829_FID_HISTOGRAMS

```c
#define DEPZ_TMF8829_FID_HISTOGRAMS 0x20u
```

### DEPZ_TMF8829_FID_REF_SPAD

```c
#define DEPZ_TMF8829_FID_REF_SPAD   0x30u
```

### DEPZ_TMF8829_LAYOUT_PEAKS

```c
#define DEPZ_TMF8829_LAYOUT_PEAKS    0x07u
```

### DEPZ_TMF8829_LAYOUT_SIGNAL

```c
#define DEPZ_TMF8829_LAYOUT_SIGNAL   0x08u
```

### DEPZ_TMF8829_LAYOUT_NOISE

```c
#define DEPZ_TMF8829_LAYOUT_NOISE    0x10u
```

### DEPZ_TMF8829_LAYOUT_XTALK

```c
#define DEPZ_TMF8829_LAYOUT_XTALK    0x20u
```

### DEPZ_TMF8829_LAYOUT_SUBFRAME

```c
#define DEPZ_TMF8829_LAYOUT_SUBFRAME 0x40u
```

second (odd-row) half-frame

### DEPZ_TMF8829_FRAME_VALID

```c
#define DEPZ_TMF8829_FRAME_VALID                0x01u
```

### DEPZ_TMF8829_FRAME_ABORTED

```c
#define DEPZ_TMF8829_FRAME_ABORTED              0xC0u
```

### DEPZ_TMF8829_FRAME_HV_CP_OVERLOAD

```c
#define DEPZ_TMF8829_FRAME_HV_CP_OVERLOAD       0x08u
```

### DEPZ_TMF8829_FRAME_VCDRV_OVERLOAD

```c
#define DEPZ_TMF8829_FRAME_VCDRV_OVERLOAD       0x10u
```

### DEPZ_TMF8829_FRAME_VCDRV_BURST_EXCEEDED

```c
#define DEPZ_TMF8829_FRAME_VCDRV_BURST_EXCEEDED 0x20u
```

### DEPZ_TMF8829_FOOTER_DIST_IN_MM

```c
#define DEPZ_TMF8829_FOOTER_DIST_IN_MM          0x01u
```

else 0.25 mm units

### DEPZ_TMF8829_FIFO_TX_UNDERRUN

```c
#define DEPZ_TMF8829_FIFO_TX_UNDERRUN           0x10u
```

### DEPZ_TMF8829_FIFO_RX_OVERRUN

```c
#define DEPZ_TMF8829_FIFO_RX_OVERRUN            0x20u
```

### depz_tmf8829_frame_info

```c
typedef struct {
    uint8_t  fifo_status;
    uint32_t systick;          /* sensor SYSTICK, 125 kHz */
    uint8_t  id;
    uint8_t  layout;
    uint16_t payload;
    uint32_t f_number;
    int8_t   temperature[3];
    uint8_t  bdv;
    uint16_t ref_pos[2];
    uint32_t t0_integration;   /* SYSTICK at the first sub-integration */
    uint32_t t1_integration;   /* ... and at the last one */
    uint8_t  frame_status;
    uint8_t  reserved;
    uint16_t eof;
    size_t   size;             /* bytes of the whole frame */
    /* derived */
    uint8_t  kind;             /* id & 0xF0: DEPZ_TMF8829_FID_* */
    uint8_t  fp_mode;          /* id & 0x0F */
    bool     second_half;      /* layout & SUBFRAME */
    bool     distance_in_mm;   /* reserved & FOOTER_DIST_IN_MM */
} depz_tmf8829_frame_info;
```

Pre-header, header and footer of one frame (any kind).

### depz_tmf8829_parse_frame

```c
int depz_tmf8829_parse_frame(const uint8_t *raw, size_t len, depz_tmf8829_frame_info *out);
```

Returns 0, or -1 when the frame is shorter than header + footer (33 B).

### depz_tmf8829_frame_size

```c
size_t depz_tmf8829_frame_size(const uint8_t head[21]);
```

Full frame size (pre-header included) from its first 21 bytes.

### depz_tmf8829_fp_grid

```c
int depz_tmf8829_fp_grid(unsigned fp_mode, unsigned *rows, unsigned *cols);
```

fp_mode -> full focal-plane grid (rows x cols): 8x8, 8x8, 16x16, 32x32,
32x32, 32x48. -1 for an unknown fp_mode.

### depz_tmf8829_frame_rows

```c
int depz_tmf8829_frame_rows(unsigned fp_mode, unsigned *rows, unsigned *cols);
```

What one results frame carries: half the rows for 32x32 / 48x32.

### depz_tmf8829_fp_name

```c
const char *depz_tmf8829_fp_name(unsigned fp_mode);
```

"8x8A", "8x8B", "16x16", "32x32", "32x32s", "48x32"; NULL if unknown.

### DEPZ_TMF8829_FRAME_PROBLEMS_MAX

```c
#define DEPZ_TMF8829_FRAME_PROBLEMS_MAX 8
```

What is wrong with a frame, in the reference wording ("EOF 0x1234",
"status 0x00 not valid", "aborted", "HV_CP_OVERLOAD", "VCDRV_OVERLOAD",
"VCDRV_BURST_EXCEEDED", "txfifo_underrun", "rxfifo_overrun"); count 0 =
fine.

### depz_tmf8829_frame_problems

```c
typedef struct {
    int  count;
    char text[DEPZ_TMF8829_FRAME_PROBLEMS_MAX][32];
} depz_tmf8829_frame_problems;
```

### depz_tmf8829_frame_problems_of

```c
void depz_tmf8829_frame_problems_of(const depz_tmf8829_frame_info *f, depz_tmf8829_frame_problems *out);
```

### DEPZ_TMF8829_MAX_ZONES

```c
#define DEPZ_TMF8829_MAX_ZONES 1536u
```

48 x 32

### DEPZ_TMF8829_MAX_PEAKS

```c
#define DEPZ_TMF8829_MAX_PEAKS 7u
```

peaks a results layout can carry (layout & 0x07); configure() sets 1..4

### depz_tmf8829_results

```c
typedef struct {
    uint8_t  peaks;
    uint16_t rows, cols;
    bool     has_signal, has_noise, has_xtalk;
    uint16_t distance[DEPZ_TMF8829_MAX_PEAKS * DEPZ_TMF8829_MAX_ZONES];
    uint8_t  snr[DEPZ_TMF8829_MAX_PEAKS * DEPZ_TMF8829_MAX_ZONES];
    uint16_t signal[DEPZ_TMF8829_MAX_PEAKS * DEPZ_TMF8829_MAX_ZONES];
    uint16_t noise[DEPZ_TMF8829_MAX_ZONES];
    uint16_t xtalk[DEPZ_TMF8829_MAX_ZONES];
} depz_tmf8829_results;
```

Decoded results of one frame or of a merged measurement, raw sensor
integers (distance in 0.25 mm, or mm with the footer flag; not yet
clock-corrected). Per-peak arrays are [peaks][rows][cols] packed densely:
index p * rows * cols + r * cols + c; noise / xtalk are [rows][cols].
distance and snr are present when peaks > 0. ~60 KB.

### depz_tmf8829_parse_results

```c
int depz_tmf8829_parse_results(const uint8_t *raw, size_t len, const depz_tmf8829_frame_info *info, depz_tmf8829_results *out, char *err, size_t err_cap);
```

Pixel results of one results frame, row-major. `info` may be NULL (the
frame is parsed). Returns 0, or -1 with a reason in `err` (optional): not a
results frame, unknown fp_mode, or data size !=
pixels x pixel size (a corrupt frame).

### depz_tmf8829_merge_halves

```c
int depz_tmf8829_merge_halves(const depz_tmf8829_results *first, const depz_tmf8829_results *second, depz_tmf8829_results *out);
```

32x32 / 48x32: the first half-frame holds the even rows, the second the
odd ones; full[2i] = first[i], full[2i+1] = second[i]. A field is present
when both halves have it. Returns 0, or -1 (out untouched) when the halves
differ in peaks or shape. `out` must not alias an input.

### DEPZ_TMF8829_NOMINAL_Q16

```c
#define DEPZ_TMF8829_NOMINAL_Q16  (8u << 16)
```

8 MCU µs per tick, Q16

### DEPZ_TMF8829_WIN_MIN_US

```c
#define DEPZ_TMF8829_WIN_MIN_US   200000
```

### DEPZ_TMF8829_WIN_SLIDE_US

```c
#define DEPZ_TMF8829_WIN_SLIDE_US 1000000
```

### DEPZ_TMF8829_EDGE_LATE_US

```c
#define DEPZ_TMF8829_EDGE_LATE_US 2000
```

### DEPZ_TMF8829_FT_NOMINAL

```c
#define DEPZ_TMF8829_FT_NOMINAL     0x01u
```

Frame-time flags (FT_*).
ratio not measured yet

### DEPZ_TMF8829_FT_CLOCK_RESET

```c
#define DEPZ_TMF8829_FT_CLOCK_RESET 0x02u
```

model restarted at this frame

### DEPZ_TMF8829_FT_EDGE_LATE

```c
#define DEPZ_TMF8829_FT_EDGE_LATE   0x04u
```

INT edge > 2 ms later than usual

### DEPZ_TMF8829_FT_STALLED

```c
#define DEPZ_TMF8829_FT_STALLED     0x08u
```

sub-integrations not back to back

### DEPZ_TMF8829_FT_T1_UNSURE

```c
#define DEPZ_TMF8829_FT_T1_UNSURE   0x10u
```

histograms + 32x32/48x32

### depz_tmf8829_clock

```c
typedef struct {
    uint32_t ratio_q16;        /* MCU µs per tick, Q16 */
    bool     nominal;          /* ratio_q16 not measured yet */
    /* private */
    bool     valid, has_mid;
    int64_t  last_us, anchor_us, mid_us;
    uint32_t last_tick, anchor_tick, mid_tick;
} depz_tmf8829_clock;
```

Sensor SYSTICK -> MCU µs, fed one clock pair per non-ref frame (MCU time of
the header read, pre-header SYSTICK). Ratio over a sliding 1..2 s window,
first after 200 ms; it is also the distance correction.

### depz_tmf8829_clock_reset

```c
void depz_tmf8829_clock_reset(depz_tmf8829_clock *c);
```

### depz_tmf8829_clock_add

```c
uint8_t depz_tmf8829_clock_add(depz_tmf8829_clock *c, int64_t us, uint32_t tick);
```

Add a pair -> DEPZ_TMF8829_FT_CLOCK_RESET when it does not fit the model
(which then restarts from it), else 0.

### depz_tmf8829_clock_add_checked

```c
int depz_tmf8829_clock_add_checked(depz_tmf8829_clock *c, int64_t us, uint32_t tick, uint8_t *flags);
```

The same, refusing (-1, clock untouched) a negative MCU time — it is a u64
(contract 07 §3); else 0 with the flags in *flags.

### depz_tmf8829_clock_to_us

```c
int64_t depz_tmf8829_clock_to_us(const depz_tmf8829_clock *c, int64_t pair_us, uint32_t pair_tick, uint32_t tick);
```

SYSTICK `tick` -> MCU µs through the pair (pair_us, pair_tick).

### depz_tmf8829_clock_ratio

```c
double depz_tmf8829_clock_ratio(const depz_tmf8829_clock *c);
```

MCU/sensor clock ratio (~1.015): distances are scaled by it.

### depz_tmf8829_frame_time

```c
typedef struct {
    int64_t  timestamp_us;     /* centre of the capture window */
    uint8_t  flags;            /* DEPZ_TMF8829_FT_* */
    uint32_t t1_len_us;        /* sub-integration length used */
    int64_t  t0_us, t1_us;     /* first / last sub-integration start */
    int64_t  edge_us;          /* INT edge credited to the frame, 0 = none */
    int64_t  pair_us;          /* the clock pair's MCU time */
    uint32_t ratio_q16;        /* clock ratio after this frame */
} depz_tmf8829_frame_time;
```

Capture time of one results frame, MCU µs.

### depz_tmf8829_timer

```c
typedef struct {
    /* private */
    bool     has_lag_min, hist_seen;
    int64_t  lag_min;
    uint32_t sub_min;
} depz_tmf8829_timer;
```

N equal sub-integrations per results frame; window [t0, t1 + T1] with T1
the stream's shortest (t1 - t0) / (N - 1); its centre is the frame time.

### depz_tmf8829_timer_reset

```c
void depz_tmf8829_timer_reset(depz_tmf8829_timer *t);
```

### depz_tmf8829_timer_histograms

```c
void depz_tmf8829_timer_histograms(depz_tmf8829_timer *t);
```

A histogram frame was seen in the stream.

### depz_tmf8829_timer_results

```c
void depz_tmf8829_timer_results(depz_tmf8829_timer *t, const depz_tmf8829_clock *c, unsigned fp_mode, uint32_t systick, uint32_t t0_tick, uint32_t t1_tick, int64_t pair_us, int64_t edge_us, uint8_t flags, depz_tmf8829_frame_time *out);
```

`flags` = what clock_add returned for this frame.

### depz_tmf8829_timer_results_checked

```c
int depz_tmf8829_timer_results_checked(depz_tmf8829_timer *t, const depz_tmf8829_clock *c, unsigned fp_mode, uint32_t systick, uint32_t t0_tick, uint32_t t1_tick, int64_t pair_us, int64_t edge_us, uint8_t flags, depz_tmf8829_frame_time *out);
```

The same, refusing (-1, nothing changed) fp_mode > 255 or a negative
pair_us / edge_us (contract 07 §3); else 0.

### depz_tmf8829_subints

```c
unsigned depz_tmf8829_subints(unsigned fp_mode);
```

Sub-integrations per results frame: fp_mode 0..2 -> 2, 3..4 -> 4, 5 -> 6,
any other -> 2.

### DEPZ_TMF8829_PROBLEMS_KEPT

```c
#define DEPZ_TMF8829_PROBLEMS_KEPT 16
```

### DEPZ_TMF8829_PROBLEM_LEN

```c
#define DEPZ_TMF8829_PROBLEM_LEN   128
```

### DEPZ_TMF8829_HISTOGRAM_FRAME_SIZE

```c
#define DEPZ_TMF8829_HISTOGRAM_FRAME_SIZE 25377u
```

The frames a measurement keeps (contract 14 §3): every histogram frame is
25 377 B, 2 per 8x8 / 16x16 measurement, 8 per 32x32, 12 per 48x32, x2
with dual_mode; a ref-SPAD frame is 65 B, one per results frame (two per
32x32 / 48x32 measurement).

### DEPZ_TMF8829_REF_FRAME_SIZE

```c
#define DEPZ_TMF8829_REF_FRAME_SIZE       65u
```

### depz_tmf8829_histogram_frame

```c
typedef struct {
    depz_tmf8829_frame_info info;
    const uint8_t *raw;
} depz_tmf8829_histogram_frame;
```

A raw histogram frame: its parsed pre-header / header / footer and the
whole frame (info.size bytes). The histogram data sits between header and
footer: raw + DEPZ_TMF8829_FRAME_HEAD, info.size - DEPZ_TMF8829_FRAME_HEAD -
DEPZ_TMF8829_FOOTER_SIZE bytes; decoding the bins is left to the caller
(ams histogram layout).

### depz_tmf8829_ref_frame

```c
typedef struct {
    const uint8_t *raw;
    size_t len;
} depz_tmf8829_ref_frame;
```

A ref-SPAD frame as captured: 65 B, zero pre-header.

### depz_tmf8829_measurement

```c
typedef struct {
    int64_t  timestamp_us;     /* MCU µs: floor mean of the half-frame times */
    uint8_t  flags;            /* FT_* of all its results frames, OR-ed */
    uint8_t  fp_mode;
    uint32_t f_number;
    uint16_t rows, cols;       /* full focal plane */
    int8_t   temperature_c;    /* die temperature (last frame, header byte 0) */
    bool     distance_in_mm;   /* raw distance unit is mm (8x8-xr), else 0.25 mm */
    uint32_t ratio_q16;        /* clock ratio used for distance_mm */
    depz_tmf8829_results results;
    /* clock-corrected mm, [peaks][rows][cols] like results.distance; valid
     * when results.peaks > 0 */
    double   distance_mm[DEPZ_TMF8829_MAX_PEAKS * DEPZ_TMF8829_MAX_ZONES];
    size_t   n_frames;         /* 1 or 2 */
    depz_tmf8829_frame_info frames[2];
    depz_tmf8829_frame_time times[2];
    size_t   n_histograms;
    size_t   n_ref_frames;
    const depz_tmf8829_histogram_frame *histograms; /* n_histograms of them */
    const depz_tmf8829_ref_frame *ref_frames;       /* n_ref_frames of them */
    void    *frames_block;     /* the heap copy of a queued measurement's frames (see above) */
    /* what went wrong since the previous measurement: n_problems in all, the
     * first DEPZ_TMF8829_PROBLEMS_KEPT of them as text */
    size_t   n_problems;
    char     problems[DEPZ_TMF8829_PROBLEMS_KEPT][DEPZ_TMF8829_PROBLEM_LEN];
    depz_host_time host_time; /* when, on the host clock; !valid: not known (contract 07 §3) */
} depz_tmf8829_measurement;
```

One measurement: its results frame (8x8, 16x16) or both half-frames
(32x32, 48x32) merged, with the histogram / ref-SPAD frames before it
(contract 14 §6), in stream order. ~150 KB.

Who owns the frames' bytes (histograms[i].raw, ref_frames[i].raw):
  - a measurement depz_tmf8829_builder_add() fills points into the
    builder: valid until that builder's next add() / reset() / free();
  - one handed to a stream callback of the live class (depz_stream_on)
    points into the class's builder: valid during the call;
  - one taken from a subscription (depz_subscription_next /
    depz_stream_next) carries its own heap copy (frames_block != NULL):
    release it with depz_tmf8829_measurement_free() when done — a copy
    the queue lets go (drop-oldest, a closed subscription) is freed by
    the queue.
The pointers are NULL when the count is 0.

### depz_tmf8829_measurement_free

```c
void depz_tmf8829_measurement_free(depz_tmf8829_measurement *m);
```

Release the heap copy of the frames a queued measurement carries
(frames_block); histograms / ref_frames become NULL, the counts stay. A
no-op on a measurement that points into a builder or holds no frames —
safe to call on any measurement, once or more.

### depz_tmf8829_builder

```c
typedef struct {
    depz_tmf8829_clock clock;
    depz_tmf8829_timer timer;
    uint64_t parse_errors;
    /* private */
    size_t   pending_hist, pending_ref, hist, refs;
    size_t   hist_bytes, ref_bytes;    /* arena fill: collected + pending */
    depz_tmf8829_histogram_frame *hist_frames; /* hist_slots of them */
    depz_tmf8829_ref_frame       *ref_frames;  /* ref_slots of them */
    size_t   hist_slots, ref_slots;
    uint8_t *hist_arena, *ref_arena;   /* the frames' bytes, back to back */
    size_t   hist_cap, ref_cap;
    bool     has_half;
    depz_tmf8829_frame_info half_info;
    depz_tmf8829_frame_time half_time;
    depz_tmf8829_results    half;
    depz_tmf8829_results    cur;
    size_t   n_problems;
    char     problems[DEPZ_TMF8829_PROBLEMS_KEPT][DEPZ_TMF8829_PROBLEM_LEN];
} depz_tmf8829_builder;
```

Frames in stream order -> measurements. Histogram frames between two
results frames belong to the second; a ref-SPAD frame comes right before
its results frame. 32x32/48x32: a second half without a first is dropped
with the frames collected for it; two first halves in a row keep the newer
(the frames collected so far stay, as in the Python reference: the
completing measurement carries them all); halves of different fp_mode /
layout are dropped with their frames. Every case is logged in the next
measurement's problems. Reset at every stream start (clock model and T1
are per stream). The histogram / ref-SPAD frames of the measurement under
way are kept here, in heap blocks that grow as needed (no ceiling, as in
Python; a frame malloc cannot fit is dropped and logged); the measurement
add() fills points into them. ~120 KB itself: allocate it; init() before
the first use, free() when done with it.

### depz_tmf8829_builder_init

```c
void depz_tmf8829_builder_init(depz_tmf8829_builder *b);
```

Before the first use: nothing kept, nothing allocated (a reset() is
included).

### depz_tmf8829_builder_reset

```c
void depz_tmf8829_builder_reset(depz_tmf8829_builder *b);
```

Stream start: clock model, timer, counters and the frames kept so far go;
the storage the frames grew stays for the next stream.

### depz_tmf8829_builder_free

```c
void depz_tmf8829_builder_free(depz_tmf8829_builder *b);
```

Release the frames' storage (the builder struct itself is the caller's);
the histograms / ref_frames of every measurement it filled dangle from
here. init() again before another use.

### depz_tmf8829_builder_add

```c
int depz_tmf8829_builder_add(depz_tmf8829_builder *b, const uint8_t *raw, size_t len, int64_t timestamp_us, int64_t edge_us, depz_tmf8829_measurement *out);
```

One frame with the MCU time of its header read and its INT edge (0 =
none). Returns 1 and fills *out when it completes a measurement, else 0;
-1 (nothing changed) when timestamp_us or edge_us is negative — they are
u64 MCU times (contract 07 §3). out->histograms / ref_frames point into
the builder: valid until its next add() / reset() / free()
(out->frames_block is NULL: nothing to free).

### DEPZ_TMF8829_REG_APP_ID

```c
#define DEPZ_TMF8829_REG_APP_ID     0x00u
```

bootloader 0x80, application 0x01

### DEPZ_TMF8829_REG_CMD_STAT

```c
#define DEPZ_TMF8829_REG_CMD_STAT   0x08u
```

### DEPZ_TMF8829_REG_SERIAL

```c
#define DEPZ_TMF8829_REG_SERIAL     0x1Cu
```

u32

### DEPZ_TMF8829_REG_CID_RID

```c
#define DEPZ_TMF8829_REG_CID_RID    0x20u
```

### DEPZ_TMF8829_REG_CFG

```c
#define DEPZ_TMF8829_REG_CFG        0x22u
```

config page 0x22..0xDF

### DEPZ_TMF8829_REG_INT_STATUS

```c
#define DEPZ_TMF8829_REG_INT_STATUS 0xE1u
```

### DEPZ_TMF8829_REG_INT_ENAB

```c
#define DEPZ_TMF8829_REG_INT_ENAB   0xE2u
```

### DEPZ_TMF8829_REG_ID

```c
#define DEPZ_TMF8829_REG_ID         0xE3u
```

reads 0x9E

### DEPZ_TMF8829_REG_REVID

```c
#define DEPZ_TMF8829_REG_REVID      0xE4u
```

### DEPZ_TMF8829_REG_RESET

```c
#define DEPZ_TMF8829_REG_RESET      0xF7u
```

### DEPZ_TMF8829_REG_ENABLE

```c
#define DEPZ_TMF8829_REG_ENABLE     0xF8u
```

### DEPZ_TMF8829_REG_FIFOSTATUS

```c
#define DEPZ_TMF8829_REG_FIFOSTATUS 0xFAu
```

### DEPZ_TMF8829_REG_FIFO

```c
#define DEPZ_TMF8829_REG_FIFO       0xFFu
```

the address stays here

### DEPZ_TMF8829_DEVICE_ID

```c
#define DEPZ_TMF8829_DEVICE_ID      0x9Eu
```

### DEPZ_TMF8829_CFG_SIZE

```c
#define DEPZ_TMF8829_CFG_SIZE       190u
```

### DEPZ_TMF8829_CMD_MEASURE

```c
#define DEPZ_TMF8829_CMD_MEASURE          0x10u
```

Application commands (CMD_STAT) and statuses.

### DEPZ_TMF8829_CMD_WRITE_PAGE

```c
#define DEPZ_TMF8829_CMD_WRITE_PAGE       0x15u
```

### DEPZ_TMF8829_CMD_LOAD_CONFIG_PAGE

```c
#define DEPZ_TMF8829_CMD_LOAD_CONFIG_PAGE 0x16u
```

### DEPZ_TMF8829_CMD_STOP

```c
#define DEPZ_TMF8829_CMD_STOP             0xFFu
```

### DEPZ_TMF8829_STAT_OK

```c
#define DEPZ_TMF8829_STAT_OK       0x00u
```

### DEPZ_TMF8829_STAT_ACCEPTED

```c
#define DEPZ_TMF8829_STAT_ACCEPTED 0x01u
```

### depz_tmf8829_status_name

```c
const char *depz_tmf8829_status_name(uint8_t status);
```

"OK", "ERR_CONFIG_RESULT_SIZE", ...; NULL for an unknown status.

### depz_tmf8829_preset

```c
typedef struct {
    const char *name;          /* "8x8", "8x8-lr", ..., "8x8-xr" */
    uint8_t     cmd;           /* 0x40..0x49 */
    uint16_t    kilo_iterations;
} depz_tmf8829_preset;
```

Presets: the load command (then LOAD_CONFIG_PAGE) and the preset's own
kilo_iterations (a preset rescales a stale value, it does not reset it).

### DEPZ_TMF8829_PRESET_COUNT

```c
#define DEPZ_TMF8829_PRESET_COUNT 10
```

### DEPZ_TMF8829_PRESETS

```c
extern const depz_tmf8829_preset DEPZ_TMF8829_PRESETS[DEPZ_TMF8829_PRESET_COUNT];
```

### depz_tmf8829_find_preset

```c
const depz_tmf8829_preset *depz_tmf8829_find_preset(const char *name);
```

NULL for an unknown name.

### DEPZ_TMF8829_DEFAULT_PERIOD_MS

```c
#define DEPZ_TMF8829_DEFAULT_PERIOD_MS 33
```

the sensor's own after init()

### depz_tmf8829_cfg_field

```c
typedef struct {
    const char *name;
    uint8_t     reg, shift, width;
} depz_tmf8829_cfg_field;
```

Config-page fields: register, bit shift, width (16 = little-endian pair).

### DEPZ_TMF8829_CFG_FIELD_COUNT

```c
#define DEPZ_TMF8829_CFG_FIELD_COUNT 14
```

### DEPZ_TMF8829_CFG_FIELDS

```c
extern const depz_tmf8829_cfg_field DEPZ_TMF8829_CFG_FIELDS[DEPZ_TMF8829_CFG_FIELD_COUNT];
```

### depz_tmf8829_find_cfg_field

```c
const depz_tmf8829_cfg_field *depz_tmf8829_find_cfg_field(const char *name);
```

NULL for an unknown name.

### depz_tmf8829_cfg_get

```c
int depz_tmf8829_cfg_get(const uint8_t page[190], const char *name, uint32_t *value);
```

Read a field of a 190-byte page. 0, or -1 for an unknown name.

### depz_tmf8829_cfg_set

```c
int depz_tmf8829_cfg_set(uint8_t page[190], const char *name, int64_t value);
```

Set a field. 0; -1 unknown name; -2 value outside 0 .. 2^width - 1 (page
untouched).

### depz_tmf8829_cfg_get_n

```c
int depz_tmf8829_cfg_get_n(const uint8_t *page, size_t page_len, const char *name, uint32_t *value);
```

The same over a page of `page_len` bytes (a partial page read is fine as
long as it holds the field): -3 when it is too short for the field.

### depz_tmf8829_cfg_set_n

```c
int depz_tmf8829_cfg_set_n(uint8_t *page, size_t page_len, const char *name, int64_t value);
```

### DEPZ_TMF8829_FIRMWARE_LOAD_ADDR

```c
#define DEPZ_TMF8829_FIRMWARE_LOAD_ADDR 0x00010000u
```

ams tmf8829_application.hex as bytes (application 2.200.0, MIT — see
licenses/tmf8829/LICENSES-MIT.TXT shipped with this SDK), 14 444 B, a
multiple of 4, downloaded by depz_tmf8829_init().

### depz_tmf8829_firmware

```c
extern const uint8_t depz_tmf8829_firmware[];
```

### depz_tmf8829_firmware_len

```c
extern const size_t depz_tmf8829_firmware_len;
```

## TMF8829 sensor class (live layer)

### depz_tmf8829_field_value

```c
typedef struct {
    const char *name;  /* a DEPZ_TMF8829_CFG_FIELDS name */
    int64_t     value;
} depz_tmf8829_field_value;
```

What configure() writes on top of the preset. Every field a preset does not
reset is written each time (contract 14 §4), so the result never depends on
an earlier config.

### DEPZ_TMF8829_FIELD_VALUE_INIT

```c
#define DEPZ_TMF8829_FIELD_VALUE_INIT { NULL, 0 }
```

### depz_tmf8829_options

```c
typedef struct {
    int  period_ms;          /* DEPZ_TMF8829_DEFAULT_PERIOD_MS */
    int  kilo_iterations;    /* < 0 = the preset's own */
    int  nr_peaks;           /* 1..4 */
    bool signal_strength, noise_strength, xtalk;
    bool histograms;         /* dump_histograms: + HISTOGRAMS frames */
    bool ref_frame;          /* ref_spad_frame: + the ref-SPAD frame per results frame */
    /* any other page field by name (also overrides the ones above) */
    const depz_tmf8829_field_value *fields;
    size_t n_fields;
} depz_tmf8829_options;
```

### DEPZ_TMF8829_OPTIONS_INIT

```c
#define DEPZ_TMF8829_OPTIONS_INIT \
    { DEPZ_TMF8829_DEFAULT_PERIOD_MS, -1, 1, false, false, false, false, false, NULL, 0 }
```

### depz_tmf8829_config

```c
typedef struct {
    char     preset[16];
    uint8_t  page[DEPZ_TMF8829_CFG_SIZE];   /* 0x22..0xDF */
    bool     histograms, ref_frame;
    uint32_t fields[DEPZ_TMF8829_CFG_FIELD_COUNT]; /* in DEPZ_TMF8829_CFG_FIELDS order */
    unsigned rows, cols;                    /* grid of a measurement */
} depz_tmf8829_config;
```

The config written by configure(), as read back from the sensor.

### depz_tmf8829_stream_stats

```c
typedef struct {
    uint64_t frames_completed;    /* frames reassembled */
    uint64_t frames_dropped;      /* frame_seq gaps: frames the bridge dropped */
    uint64_t frames_discarded;    /* lost to reassembly (incomplete, out of order) */
    uint64_t frame_parse_errors;  /* frames that did not parse / decode */
    uint64_t chunk_errors;        /* RPT_TMF_FRAME / EVENT reports too short */
    uint64_t measurements;
    uint64_t events_swallowed;    /* the expected BAD_HEADER of stop() */
} depz_tmf8829_stream_stats;
```

Counters of the current stream (reset at start()).

### depz_tmf8829_progress_cb

```c
typedef void (*depz_tmf8829_progress_cb)(size_t done, size_t total, void *user);
```

init() progress over the image download: bytes done / total.

### depz_tmf8829_frame_cb

```c
typedef void (*depz_tmf8829_frame_cb)(const depz_tmf8829_raw_frame *f, void *user);
```

Every reassembled frame, before the measurement it may complete — results,
histogram (25 377 B) and ref-SPAD (65 B) frames alike, as raw bytes.
`f->data` is valid during the call. (The histogram / ref-SPAD frames also
ride the measurement they belong to: depz_tmf8829_measurement.)

### depz_tmf8829_open_link

```c
int depz_tmf8829_open_link(depz_link *link, depz_device **out);
```

A TMF8829 on a link without an identity probe (tests, replay).

### depz_is_tmf8829

```c
bool depz_is_tmf8829(const depz_device *dev);
```

### depz_tmf8829_init

```c
int depz_tmf8829_init(depz_device *dev, depz_tmf8829_progress_cb progress, void *user, char *app_version, size_t cap, uint32_t *serial);
```

Soft reset -> sensor bootloader -> firmware download -> RAM application.
Stops a running stream first; forgets the config. `progress` may be NULL;
`app_version` ("2.200.0", cap >= 12) and `serial` may be NULL.

### depz_tmf8829_sensor_id

```c
int depz_tmf8829_sensor_id(depz_device *dev, char *app_version, size_t cap, uint32_t *serial);
```

What the last init() read; DEPZ_E_ARG before one.

### depz_tmf8829_configure

```c
int depz_tmf8829_configure(depz_device *dev, const char *preset, const depz_tmf8829_options *opt, depz_tmf8829_config *out);
```

Load `preset` (a DEPZ_TMF8829_PRESETS name) and write the config page with
`opt` (NULL = DEPZ_TMF8829_OPTIONS_INIT); every written field must read
back. `out` may be NULL. Not while streaming.

### depz_tmf8829_get_config

```c
int depz_tmf8829_get_config(depz_device *dev, depz_tmf8829_config *out);
```

The last configure() result; DEPZ_E_ARG when none since init().

### depz_tmf8829_config_page

```c
int depz_tmf8829_config_page(depz_device *dev, uint8_t page[DEPZ_TMF8829_CFG_SIZE]);
```

LOAD_CONFIG_PAGE -> the 190-byte page 0x22..0xDF now in the sensor.

### depz_tmf8829_read_registers

```c
int depz_tmf8829_read_registers(depz_device *dev, uint8_t addr, uint8_t *buf, size_t len);
```

Raw registers in <= 1024 / 1023-byte requests. A read that reaches the FIFO
port 0xFF stays there (the next piece reads at min(addr + len, 0xFF)); a
write to 0xFF stays at 0xFF. A read or a write of 0 bytes sends nothing
and succeeds (buf / data may then be NULL).

### depz_tmf8829_write_registers

```c
int depz_tmf8829_write_registers(depz_device *dev, uint8_t addr, const uint8_t *data, size_t len);
```

### depz_tmf8829_bridge_info

```c
int depz_tmf8829_bridge_info(depz_device *dev, depz_tmf8829_info *out);
```

Bridge counters (never touches the sensor, safe mid-stream).

### depz_tmf8829_start

```c
int depz_tmf8829_start(depz_device *dev);
```

MEASURE with the bridge stream armed (RESULTS, + HISTOGRAMS / the ref frame
as configured). Configures the default "8x8" first when configure() was not
called since init(). No-op while streaming.

### depz_tmf8829_stop

```c
int depz_tmf8829_stop(depz_device *dev);
```

Sensor STOP, then the bridge stream (frames already queued drain); the
bad-header event a STOP raises mid histogram dump is swallowed.

### depz_tmf8829_streaming

```c
bool depz_tmf8829_streaming(const depz_device *dev);
```

### depz_tmf8829_measurements

```c
depz_stream *depz_tmf8829_measurements(depz_device *dev);
```

The measurements stream: depz_tmf8829_measurement items (~150 KB each;
default subscription size 16; next() names RPT_TMF_FRAME; parse_errors
counts the RPT_TMF_FRAME / EVENT reports shorter than their header —
`chunk_errors` below — and restarts at start()). Subscribe before start()
to see the first one. The histogram / ref-SPAD frames a measurement
carries: a callback (depz_stream_on) sees them in the class's builder,
valid during the call; a queued copy (depz_stream_subscribe +
depz_subscription_next, depz_stream_next) owns a heap copy of them —
depz_tmf8829_measurement_free() when done with it (a copy the queue drops
or holds at close is freed by the queue). NULL + DEPZ_E_WRONG_TYPE on a
device of another class. An RPT_TMF_EVENT other than the expected stop()
artefact is a DEPZ_DEV_EV_TMF8829_INTERRUPT on depz_device_events().

### depz_tmf8829_on_frame

```c
int depz_tmf8829_on_frame(depz_device *dev, depz_tmf8829_frame_cb cb, void *user, int *token);
```

The raw frames, callback only (their bytes live during the call): not a
stream. *token identifies the subscription for _off.

### depz_tmf8829_off_frame

```c
void depz_tmf8829_off_frame(depz_device *dev, int token);
```

### depz_tmf8829_get_stream_stats

```c
void depz_tmf8829_get_stream_stats(const depz_device *dev, depz_tmf8829_stream_stats *out);
```
