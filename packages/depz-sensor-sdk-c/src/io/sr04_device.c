/* sr04_device.c — the SR04 sensor class (contract 03) on the device core. */
#include "io_internal.h"

#include <string.h>

/* The class keeps no state of its own: its measurements stream lives on the
 * device (dev->stream, made from sr04_ops). */

/* false for a source cmd contract 03 §2 does not define (0x36 / 0x37 only,
 * ERRATA B11): not a measurement, it falls through to the hex text event. */
static bool from_data(const depz_sr04_data *d, depz_sr04_measurement *m)
{
    if (d->source_cmd != DEPZ_SR04_MEASURE_ONCE && d->source_cmd != DEPZ_SR04_START_MEASUREMENT_LOOP)
        return false;
    m->timestamp_us = d->timestamp_us;
    m->echo_time_us = d->echo_time_us;
    m->from_loop = d->source_cmd == DEPZ_SR04_START_MEASUREMENT_LOOP;
    return true;
}

static bool sr04_report(depz_device *dev, uint8_t cmd, const uint8_t *p, size_t len)
{
    depz_sr04_data d;
    depz_sr04_measurement m;
    if (cmd != DEPZ_SR04_RPT_DATA) return false;
    if (depz_sr04_unpack_data(p, len, &d) != 0) {
        /* short: the stream's, counted and dropped — contract 07 §2 */
        depz_stream_count_parse_error(&dev->stream);
        return true;
    }
    if (!from_data(&d, &m)) return false;
    depz_device_host_time(dev, (int64_t)m.timestamp_us, 0, &m.host_time);
    depz_stream_emit(&dev->stream, &m);
    return true;
}

static const depz_sensor_ops sr04_ops = {
    DEPZ_SENSOR_SR04, {"sr04 measurements", sizeof(depz_sr04_measurement), 256, DEPZ_SR04_RPT_DATA, NULL, NULL},
    sr04_report, NULL, NULL, NULL};

int depz_sr04_attach(depz_device *dev)
{
    if (dev->ops == &sr04_ops) return DEPZ_OK;
    return depz_device_attach(dev, &sr04_ops, NULL);
}

int depz_sr04_open_link(depz_link *link, depz_device **out)
{
    return depz_device_create(link, &sr04_ops, NULL, out);
}

bool depz_is_sr04(const depz_device *dev)
{
    bool yes;
    if (!dev) return false;
    depz_mutex_lock((depz_mutex *)&dev->lock);
    yes = dev->ops == &sr04_ops;
    depz_mutex_unlock((depz_mutex *)&dev->lock);
    return yes;
}

static int need_sr04(const depz_device *dev)
{
    if (!dev) return depz_fail(DEPZ_E_ARG, "sr04: NULL device");
    if (!depz_is_sr04(dev)) return depz_fail(DEPZ_E_WRONG_TYPE, "%s is not an SR04", dev->port);
    return DEPZ_OK;
}

/* Public entry: the device counts this thread until the call returns, so
 * depz_device_close() on another thread frees nothing under it. */
#define ENTERED(body) DEPZ_ENTERED(dev, need_sr04(dev), body)

/* ── measurements ─────────────────────────────────────────────────────── */

bool depz_sr04_valid(const depz_sr04_measurement *m)
{
    return m && m->echo_time_us != DEPZ_SR04_ECHO_TIMEOUT;
}

bool depz_sr04_measurement_distance_mm(const depz_sr04_measurement *m, double *mm)
{
    return m && depz_sr04_distance_mm(m->echo_time_us, 0.0, false, mm);
}

bool depz_sr04_measurement_distance_mm_at(const depz_sr04_measurement *m, double air_temp_c,
                                          double *mm)
{
    return m && depz_sr04_distance_mm(m->echo_time_us, air_temp_c, true, mm);
}

/* ── configuration ────────────────────────────────────────────────────── */

typedef struct { uint8_t rpt; uint8_t buf[8]; size_t len; } rpt_ctx;

static bool match_rpt(uint8_t cmd, const uint8_t *p, size_t len, void *c)
{
    rpt_ctx *r = (rpt_ctx *)c;
    if (cmd != r->rpt) return false;
    r->len = len < sizeof r->buf ? len : sizeof r->buf;
    memcpy(r->buf, p, r->len);
    return true;
}

static int do_get_sample_period_us(depz_device *dev, uint32_t *out)
{
    rpt_ctx r;
    int rc;
    memset(&r, 0, sizeof r);
    r.rpt = DEPZ_SR04_RPT_SAMPLE_PERIOD;
    rc = depz_device_request(dev, DEPZ_SR04_GET_SAMPLE_PERIOD, NULL, 0, match_rpt, &r, false, -1);
    if (rc) return rc;
    if (depz_sr04_unpack_sample_period(r.buf, r.len, out))
        return depz_fail(DEPZ_E_INVALID_REPLY, "sr04: sample-period report of %zu bytes", r.len);
    return DEPZ_OK;
}

int depz_sr04_get_sample_period_us(depz_device *dev, uint32_t *out)
{
    ENTERED(do_get_sample_period_us(dev, out));
}

static int do_set_sample_period_us(depz_device *dev, uint32_t period_us)
{
    uint8_t b[4];
    depz_sr04_pack_sample_period(period_us, b);
    return depz_device_request(dev, DEPZ_SR04_SET_SAMPLE_PERIOD, b, 4, NULL, NULL, true, -1);
}

int depz_sr04_set_sample_period_us(depz_device *dev, uint32_t period_us)
{
    ENTERED(do_set_sample_period_us(dev, period_us));
}

static int do_get_echo_decay_us(depz_device *dev, uint16_t *out)
{
    rpt_ctx r;
    int rc;
    memset(&r, 0, sizeof r);
    r.rpt = DEPZ_SR04_RPT_ECHO_DECAY;
    rc = depz_device_request(dev, DEPZ_SR04_GET_ECHO_DECAY, NULL, 0, match_rpt, &r, false, -1);
    if (rc) return rc;
    if (depz_sr04_unpack_echo_decay(r.buf, r.len, out))
        return depz_fail(DEPZ_E_INVALID_REPLY, "sr04: echo-decay report of %zu bytes", r.len);
    return DEPZ_OK;
}

int depz_sr04_get_echo_decay_us(depz_device *dev, uint16_t *out) { ENTERED(do_get_echo_decay_us(dev, out)); }

static int do_set_echo_decay_us(depz_device *dev, uint32_t decay_us, uint16_t *effective)
{
    uint8_t b[2];
    uint16_t eff;
    int rc;
    /* Inside the u16 field but outside 4000..65000 is legal — the device
     * clamps, which is why the value is re-read. Beyond the field is a bug. */
    if (decay_us > 0xFFFFu)
        return depz_fail(DEPZ_E_ARG,
                         "echo decay must be 0..65535 us (u16 wire field; the device then clamps "
                         "to 4000..65000, contract 03 §3): got %lu",
                         (unsigned long)decay_us);
    depz_sr04_pack_echo_decay((uint16_t)decay_us, b);
    rc = depz_device_request(dev, DEPZ_SR04_SET_ECHO_DECAY, b, 2, NULL, NULL, true, -1);
    if (rc) return rc;
    rc = depz_sr04_get_echo_decay_us(dev, &eff);
    if (rc == DEPZ_OK && effective) *effective = eff;
    return rc;
}

int depz_sr04_set_echo_decay_us(depz_device *dev, uint32_t decay_us, uint16_t *effective)
{
    ENTERED(do_set_echo_decay_us(dev, decay_us, effective));
}

/* ── measuring ────────────────────────────────────────────────────────── */

typedef struct { depz_device *dev; depz_sr04_measurement m; bool ok; size_t len; } once_ctx;

/* The reply is the RPT_DATA sourced by this command, claimed by its first
 * byte: a short one fails the request (DEPZ_E_INVALID_REPLY, contract 07 §3)
 * instead of being left to nobody until the timeout. Its host time is taken
 * here, as it arrives. */
static bool match_once(uint8_t cmd, const uint8_t *p, size_t len, void *c)
{
    once_ctx *r = (once_ctx *)c;
    depz_sr04_data d;
    if (cmd != DEPZ_SR04_RPT_DATA || !len || p[0] != DEPZ_SR04_MEASURE_ONCE) return false;
    r->len = len;
    r->ok = depz_sr04_unpack_data(p, len, &d) == 0;
    if (r->ok) {
        from_data(&d, &r->m); /* source 0x36: always a measurement */
        depz_device_host_time_locked(r->dev, (int64_t)r->m.timestamp_us, 0, &r->m.host_time);
    }
    return true;
}

static int do_measure_once(depz_device *dev, int timeout_ms, depz_sr04_measurement *out)
{
    once_ctx c;
    int rc;
    memset(&c, 0, sizeof c);
    c.dev = dev;
    /* The reply is the measurement itself, at echo end (or the ~65.5 ms
     * no-echo timeout): the 200 ms default is too tight. */
    rc = depz_device_request(dev, DEPZ_SR04_MEASURE_ONCE, NULL, 0, match_once, &c, false,
                             timeout_ms < 0 ? 1000 : timeout_ms);
    if (rc) return rc;
    if (!c.ok)
        return depz_fail(DEPZ_E_INVALID_REPLY, "sr04: measure-once report of %zu bytes, expected 11", c.len);
    if (out) *out = c.m;
    return DEPZ_OK;
}

int depz_sr04_measure_once(depz_device *dev, int timeout_ms, depz_sr04_measurement *out)
{
    ENTERED(do_measure_once(dev, timeout_ms, out));
}

static int do_start(depz_device *dev)
{
    return depz_device_request(dev, DEPZ_SR04_START_MEASUREMENT_LOOP, NULL, 0, NULL, NULL, true, -1);
}

int depz_sr04_start(depz_device *dev) { ENTERED(do_start(dev)); }

static int do_stop(depz_device *dev)
{
    return depz_device_request(dev, DEPZ_SR04_STOP_MEASUREMENT_LOOP, NULL, 0, NULL, NULL, true, -1);
}

int depz_sr04_stop(depz_device *dev) { ENTERED(do_stop(dev)); }

depz_stream *depz_sr04_measurements(depz_device *dev) { return need_sr04(dev) ? NULL : &dev->stream; }
