/* device.c — the device core (contract 02 / 07): reader thread, request
 * correlation by echoed opcode, events, the common commands, time sync. */
#include "io_internal.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct depz_pending {
    uint8_t       cmd;
    depz_matcher  matcher;
    void         *ctx;
    bool          ok_completes;
    bool          done;
    int           result;   /* DEPZ_OK / DEPZ_E_STATUS / DEPZ_E_BUSY / DEPZ_E_CLOSED / DEPZ_E_LOST */
    uint8_t       status;
    depz_pending *next;
};

/* ── lifecycle ────────────────────────────────────────────────────────── */

static void reader_main(void *arg);
static void fail_all_pending(depz_device *dev, int err);
static void stop_syncs(depz_device *dev);

static void set_closing(depz_device *dev)
{
    depz_mutex_lock(&dev->lock);
    dev->closing = true;
    dev->sync_stop = true;
    depz_cond_broadcast(&dev->cond);
    depz_cond_broadcast(&dev->sync_cond);
    depz_mutex_unlock(&dev->lock);
}

/* The cause of a loss, built once and reported as it is by every call that
 * fails on the lost device, its streams, the DISCONNECTED event and
 * depz_device_lost() (contract 07 §3): the port and the reason, once. The
 * serial layer's error names the port already ("/dev/ttyACM1: device lost"). */
static void loss_cause(const depz_device *dev, const char *link_error, char *out, size_t cap)
{
    size_t n = strlen(dev->port);
    if (!link_error[0]) link_error = "the link closed";
    if (n && strncmp(link_error, dev->port, n) == 0) depz_strlcpy(out, link_error, cap);
    else snprintf(out, cap, "%.128s: device lost: %s", dev->port, link_error);
}

static int fail_ended_locked(depz_device *dev)
{
    if (dev->lost) return depz_fail(DEPZ_E_LOST, "%s", dev->lost_reason);
    if (dev->closing) return depz_fail(DEPZ_E_CLOSED, "%s: device closed", dev->port);
    /* the link dropped a moment before the reader named the loss */
    return depz_fail(DEPZ_E_LOST, "%s: device lost: the link closed", dev->port);
}

int depz_device_fail_ended(depz_device *dev)
{
    int rc;
    depz_mutex_lock(&dev->lock);
    rc = fail_ended_locked(dev);
    depz_mutex_unlock(&dev->lock);
    return rc;
}

int depz_device_require_open(depz_device *dev)
{
    int rc = DEPZ_OK;
    depz_mutex_lock(&dev->lock);
    if (dev->lost || dev->reader_done) rc = fail_ended_locked(dev);
    depz_mutex_unlock(&dev->lock);
    return rc;
}

int depz_device_enter(depz_device *dev)
{
    int rc = DEPZ_OK;
    depz_mutex_lock(&dev->lock);
    /* The message is made under the lock: a refused call is not counted
     * as a user, so close() on the other thread may free `dev` the moment
     * the lock goes. */
    if (dev->closing) rc = fail_ended_locked(dev);
    else dev->users++;
    depz_mutex_unlock(&dev->lock);
    return rc;
}

bool depz_device_enter_const(const depz_device *cdev)
{
    depz_device *dev = (depz_device *)cdev;
    bool ok;
    depz_mutex_lock(&dev->lock);
    ok = !dev->closing;
    if (ok) dev->users++;
    depz_mutex_unlock(&dev->lock);
    return ok;
}

void depz_device_leave(depz_device *dev)
{
    depz_mutex_lock(&dev->lock);
    dev->users--;
    if (dev->closing && !dev->users) depz_cond_broadcast(&dev->cond);
    depz_mutex_unlock(&dev->lock);
}

static bool is_closing(depz_device *dev)
{
    bool c;
    depz_mutex_lock(&dev->lock);
    c = dev->closing;
    depz_mutex_unlock(&dev->lock);
    return c;
}

/* The events stream (contract 07 §2): no next() — no single report to wait for. */
static const depz_stream_desc events_desc = {"events", sizeof(depz_device_event), 256, -1, NULL, NULL};

/* ops->destroy on a sensor state the device never took. */
static void destroy_detached(const depz_sensor_ops *ops, void *sensor)
{
    depz_device tmp;
    if (!ops->destroy) return;
    memset(&tmp, 0, sizeof tmp);
    tmp.sensor = sensor;
    ops->destroy(&tmp);
}

int depz_device_create(depz_link *link, const depz_sensor_ops *ops, void *sensor,
                       depz_device **out)
{
    depz_device *dev;
    if (!link || !out) {
        depz_link_free(link);
        return depz_fail(DEPZ_E_ARG, "device: NULL argument");
    }
    *out = NULL;
    dev = (depz_device *)calloc(1, sizeof *dev);
    if (!dev) goto nomem;
    dev->link = link;
    depz_strlcpy(dev->port, depz_link_name(link), sizeof dev->port);
    dev->timeout_ms = DEPZ_DEFAULT_TIMEOUT_MS;
    dev->tx_crc = DEPZ_CRC_NONE;
    dev->last_rx_seq = -1;
    dev->sensor_type = DEPZ_SENSOR_NONE;
    dev->sync_mode = DEPZ_TIME_SYNC_MANUAL;
    depz_host_clock_init(&dev->clock);
    if (depz_mutex_init(&dev->lock) || depz_mutex_init(&dev->tx_lock) || depz_mutex_init(&dev->life_lock) ||
        depz_mutex_init(&dev->sync_lock) || depz_cond_init(&dev->cond) || depz_cond_init(&dev->sync_cond) ||
        depz_cb_list_init(&dev->close_cbs) || depz_stream_init(&dev->events, dev, &events_desc))
        goto nomem; /* init failures here mean resource exhaustion */
    depz_parser_init(&dev->parser);
    /* The sensor state and its stream exist before the reader can dispatch
     * into them. */
    if (ops && ops->stream.name && depz_stream_init(&dev->stream, dev, &ops->stream)) goto nomem;
    dev->ops = ops;
    dev->sensor = sensor;
    if (ops) dev->sensor_type = ops->type;
    dev->reader_running = true;
    if (depz_thread_start(&dev->reader, reader_main, dev)) {
        dev->reader_running = false;
        depz_device_close(dev);
        return depz_fail(DEPZ_E_NOMEM, "device: cannot start the reader thread");
    }
    *out = dev;
    return DEPZ_OK;

nomem:
    if (dev) {
        depz_stream_free(&dev->stream);
        depz_stream_free(&dev->events);
        dev->link = NULL;
        free(dev);
    }
    if (ops) destroy_detached(ops, sensor);
    depz_link_free(link);
    return depz_fail(DEPZ_E_NOMEM, "device: out of memory");
}

int depz_device_open_link(depz_link *link, depz_device **out)
{
    return depz_device_create(link, NULL, NULL, out);
}

int depz_device_open(const char *port, depz_device **out)
{
    depz_link *link;
    int rc;
    if (!port || !out) return depz_fail(DEPZ_E_ARG, "device: NULL argument");
    rc = depz_port_link_open(port, &link);
    if (rc) return rc;
    return depz_device_create(link, NULL, NULL, out);
}

int depz_device_attach(depz_device *dev, const depz_sensor_ops *ops, void *sensor)
{
    bool lost;
    /* The stream exists before the reader can emit into it. */
    if (ops->stream.name && depz_stream_init(&dev->stream, dev, &ops->stream)) {
        destroy_detached(ops, sensor);
        return depz_fail(DEPZ_E_NOMEM, "%s: out of memory", ops->stream.name);
    }
    depz_mutex_lock(&dev->lock);
    lost = dev->reader_done;
    if (!lost) {
        dev->ops = ops;
        dev->sensor = sensor;
        dev->sensor_type = ops->type;
    }
    depz_mutex_unlock(&dev->lock);
    if (lost) {
        /* The reader has already left (the device was lost): it ends the
         * class stream only when it finds `ops` set, so this one would never
         * end — a wait on it would hang. Refuse as any call does on a closed
         * device (contract 07 §3). */
        depz_stream_free(&dev->stream);
        destroy_detached(ops, sensor);
        return depz_device_fail_ended(dev);
    }
    return DEPZ_OK;
}

/* The shutdown proper; `life_lock` held: a second caller waits for it. */
static void shutdown_locked(depz_device *dev)
{
    const depz_sensor_ops *ops;
    if (dev->shut_down) return;
    depz_mutex_lock(&dev->lock);
    ops = dev->ops;
    depz_mutex_unlock(&dev->lock);
    /* Not on the reader's own thread (C++ closes from a callback): nobody
     * would read the answer. */
    if (ops && ops->before_close && !depz_link_closed(dev->link) &&
        !(dev->reader_running && depz_thread_is_current(dev->reader))) {
        depz_saved_error caller;
        depz_error_save(&caller); /* close reports nothing: the last error stays the caller's */
        ops->before_close(dev);
        depz_error_restore(&caller);
    }
    set_closing(dev);
    depz_link_close(dev->link);
    if (dev->reader_running) {
        /* Never from a callback: the reader cannot join itself. */
        if (!depz_thread_is_current(dev->reader)) {
            depz_thread_join(dev->reader);
            dev->reader_running = false;
        } else {
            /* and what waits for a reply gets none while the callback runs */
            fail_all_pending(dev, DEPZ_E_CLOSED);
        }
    }
    /* The reader has failed every pending request and woken its waiter; a
     * call on another thread may still be on its way out (contract 07 §3:
     * it ends with the closed error). Free nothing until all have left. */
    depz_mutex_lock(&dev->lock);
    while (dev->users) depz_cond_wait_ms(&dev->cond, &dev->lock, -1);
    depz_mutex_unlock(&dev->lock);
    if (dev->sync_running) {
        depz_thread_join(dev->sync_thread);
        dev->sync_running = false;
    }
    {
        /* whoever still holds this pointer lets go of it now */
        depz_cb_entry *cbs;
        size_t i, n = depz_cb_list_snapshot(&dev->close_cbs, &cbs);
        for (i = 0; i < n; i++) ((depz_device_close_fn)cbs[i].fn)(dev, cbs[i].user);
        depz_cb_list_release(&dev->close_cbs, cbs);
    }
    dev->shut_down = true;
}

void depz_device_shutdown(depz_device *dev)
{
    if (!dev) return;
    if (dev->reader_running && depz_thread_is_current(dev->reader)) {
        /* On the reader's own thread (a close from a callback): a shutdown or
         * free on another thread that holds the lock is joining this very
         * thread, so waiting for it would be forever. That one shuts the
         * device down once this callback returns; nothing to do here. */
        if (!depz_mutex_trylock(&dev->life_lock)) return;
        if (dev->life_held) {
            /* A close callback of a shutdown on this thread closing the
             * device again (a recursive lock lets its holder in): done. */
            depz_mutex_unlock(&dev->life_lock);
            return;
        }
    } else {
        depz_mutex_lock(&dev->life_lock);
    }
    dev->life_held = true;
    shutdown_locked(dev);
    dev->life_held = false;
    depz_mutex_unlock(&dev->life_lock);
}

void depz_device_free(depz_device *dev)
{
    if (!dev) return;
    depz_mutex_lock(&dev->life_lock);
    dev->life_held = true;
    shutdown_locked(dev);
    /* Shut down from a callback: the reader was left running, to end by
     * itself once that callback returns. */
    if (dev->reader_running && !depz_thread_is_current(dev->reader)) {
        depz_thread_join(dev->reader);
        dev->reader_running = false;
    }
    dev->life_held = false;
    depz_mutex_unlock(&dev->life_lock);
    if (dev->ops && dev->ops->destroy) dev->ops->destroy(dev);
    depz_stream_free(&dev->stream);
    depz_stream_free(&dev->events);
    depz_cb_list_free(&dev->close_cbs);
    depz_parser_free(&dev->parser);
    depz_link_free(dev->link);
    depz_cond_destroy(&dev->cond);
    depz_cond_destroy(&dev->sync_cond);
    depz_mutex_destroy(&dev->sync_lock);
    depz_mutex_destroy(&dev->tx_lock);
    depz_mutex_destroy(&dev->life_lock);
    depz_mutex_destroy(&dev->lock);
    free(dev);
}

void depz_device_close(depz_device *dev) { depz_device_free(dev); }

/* The timeout is read by every request on any thread: under the lock, as
 * the stats are. */
void depz_device_set_timeout_ms(depz_device *dev, int timeout_ms)
{
    if (!dev) return;
    depz_mutex_lock(&dev->lock);
    dev->timeout_ms = timeout_ms > 0 ? timeout_ms : DEPZ_DEFAULT_TIMEOUT_MS;
    depz_mutex_unlock(&dev->lock);
}

int depz_device_timeout_ms(const depz_device *dev)
{
    int t;
    depz_mutex_lock((depz_mutex *)&dev->lock);
    t = dev->timeout_ms;
    depz_mutex_unlock((depz_mutex *)&dev->lock);
    return t;
}

depz_sensor_type depz_device_sensor_type(const depz_device *dev)
{
    depz_sensor_type t;
    if (!dev) return DEPZ_SENSOR_NONE;
    depz_mutex_lock((depz_mutex *)&dev->lock);
    t = dev->sensor_type;
    depz_mutex_unlock((depz_mutex *)&dev->lock);
    return t;
}

const char *depz_device_port(const depz_device *dev) { return dev ? dev->port : ""; }

const char *depz_device_lost(const depz_device *dev)
{
    const char *reason;
    if (!dev) return NULL;
    depz_mutex_lock((depz_mutex *)&dev->lock);
    reason = dev->lost ? dev->lost_reason : NULL;
    depz_mutex_unlock((depz_mutex *)&dev->lock);
    return reason;
}

bool depz_device_closed(const depz_device *dev)
{
    return !dev || depz_link_closed(dev->link);
}

void depz_device_stats(const depz_device *dev, depz_link_stats *out)
{
    depz_mutex_lock((depz_mutex *)&dev->lock);
    *out = dev->stats;
    depz_mutex_unlock((depz_mutex *)&dev->lock);
}

/* ── events ───────────────────────────────────────────────────────────── */

void depz_device_emit(depz_device *dev, const depz_device_event *ev) { depz_stream_emit(&dev->events, ev); }

int depz_device_on_close(depz_device *dev, depz_device_close_fn fn, void *user, int *token)
{
    if (!dev || !fn) return depz_fail(DEPZ_E_ARG, "on_close: NULL argument");
    return depz_cb_list_add(&dev->close_cbs, (void (*)(void))fn, user, NULL, token);
}

void depz_device_off_close(depz_device *dev, int token)
{
    if (dev) depz_cb_list_remove(&dev->close_cbs, token);
}

depz_stream *depz_device_events(depz_device *dev) { return dev ? &dev->events : NULL; }

static void emit_simple(depz_device *dev, depz_device_event_type t, depz_device_event *ev)
{
    ev->type = t;
    depz_device_emit(dev, ev);
}

/* ── reader ───────────────────────────────────────────────────────────── */

static void fail_all_pending(depz_device *dev, int err)
{
    depz_pending *p;
    depz_mutex_lock(&dev->lock);
    for (p = dev->pending; p; p = p->next) {
        p->done = true;
        p->result = err;
    }
    dev->pending = NULL;
    depz_cond_broadcast(&dev->cond);
    depz_mutex_unlock(&dev->lock);
}

static void dispatch(depz_device *dev, uint8_t cmd, const uint8_t *p, size_t len)
{
    depz_device_event ev;
    const depz_sensor_ops *ops;
    bool auto_sync;

    if (cmd == DEPZ_RPT_STATUS && len >= 2) {
        uint8_t rcmd = p[0], st = p[1];
        if (rcmd != 0x00) { /* 0x00 = unsolicited */
            depz_pending **pp, *pend = NULL;
            depz_mutex_lock(&dev->lock);
            for (pp = &dev->pending; *pp; pp = &(*pp)->next)
                if ((*pp)->cmd == rcmd) { pend = *pp; break; }
            if (pend) {
                bool finish = true;
                if (st == DEPZ_STATUS_ERR_BUSY) pend->result = DEPZ_E_BUSY;
                else if (st != DEPZ_STATUS_OK) pend->result = DEPZ_E_STATUS;
                else if (pend->ok_completes) pend->result = DEPZ_OK;
                else finish = false; /* an OK ack while its data report is due */
                if (finish) {
                    pend->status = st;
                    pend->done = true;
                    *pp = pend->next;
                    depz_cond_broadcast(&dev->cond);
                }
            }
            depz_mutex_unlock(&dev->lock);
            if (pend) return;
        }
        memset(&ev, 0, sizeof ev);
        ev.status = st;
        emit_simple(dev, DEPZ_DEV_EV_UNSOLICITED_STATUS, &ev);
        return;
    }

    /* Pending matchers get the first shot at any other packet. */
    depz_mutex_lock(&dev->lock);
    {
        depz_pending **pp;
        for (pp = &dev->pending; *pp; pp = &(*pp)->next) {
            depz_pending *pend = *pp;
            if (pend->matcher && pend->matcher(cmd, p, len, pend->ctx)) {
                pend->result = DEPZ_OK;
                pend->done = true;
                *pp = pend->next;
                depz_cond_broadcast(&dev->cond);
                depz_mutex_unlock(&dev->lock);
                return;
            }
        }
    }
    ops = dev->ops;
    auto_sync = dev->sync_mode == DEPZ_TIME_SYNC_AUTO;
    depz_mutex_unlock(&dev->lock);
    /* the late answer to a sync that timed out: nobody waits for it */
    if (cmd == DEPZ_RPT_SYNC_TIME && auto_sync) return;

    memset(&ev, 0, sizeof ev);
    /* Contract 07 §3: a report longer than its fields is decoded and the
     * tail ignored (a newer firmware may append fields); a shorter one is
     * not a report of that kind and stays visible as hex text below. */
    if (cmd == DEPZ_RPT_SEQUENCE_ERROR && len >= 2) {
        depz_mutex_lock(&dev->lock);
        dev->stats.device_seq_errors++;
        depz_mutex_unlock(&dev->lock);
        ev.expected_seq = p[0];
        ev.received_seq = p[1];
        ev.by_device = true;
        emit_simple(dev, DEPZ_DEV_EV_SEQUENCE_ERROR, &ev);
        return;
    }
    if (cmd == DEPZ_RPT_TEXT && len) {
        ev.cmd = p[0];
        depz_strip_device_string(p + 1, len - 1, ev.text, sizeof ev.text);
        emit_simple(dev, DEPZ_DEV_EV_TEXT, &ev);
        return;
    }
    if (cmd == DEPZ_RPT_TEMPERATURE && len >= 10) {
        depz_temperature_report t;
        depz_unpack_temperature(p, len, &t);
        ev.timestamp_us = t.timestamp_us;
        ev.celsius = t.raw_decidegrees / 10.0;
        emit_simple(dev, DEPZ_DEV_EV_TEMPERATURE, &ev);
        return;
    }
    if (ops && ops->handle_report && ops->handle_report(dev, cmd, p, len)) return;
    /* Unrouted report: keep it visible so new firmware stays debuggable. */
    {
        size_t i, o = 0;
        ev.cmd = cmd;
        for (i = 0; i < len && o + 3 < sizeof ev.text; i++)
            o += (size_t)snprintf(ev.text + o, sizeof ev.text - o, "%02x", p[i]);
        emit_simple(dev, DEPZ_DEV_EV_TEXT, &ev);
    }
}

static void on_parser_event(const depz_event *e, void *user)
{
    depz_device *dev = (depz_device *)user;
    depz_device_event ev;
    memset(&ev, 0, sizeof ev);
    switch (e->type) {
    case DEPZ_EV_PACKET: {
        /* The first packet after open has nothing to be compared with; a gap
         * is surfaced before its packet is dispatched (ERRATA A1). */
        bool gap = false;
        depz_mutex_lock(&dev->lock);
        dev->stats.rx_packets++;
        if (dev->last_rx_seq >= 0) {
            uint8_t expected = (uint8_t)((dev->last_rx_seq + 1) & 0xFF);
            if (e->seq != expected) {
                dev->stats.seq_gaps++;
                ev.expected_seq = expected;
                ev.received_seq = e->seq;
                ev.missed = (uint8_t)((e->seq - expected) & 0xFF);
                gap = true;
            }
        }
        dev->last_rx_seq = e->seq;
        depz_mutex_unlock(&dev->lock);
        if (gap) emit_simple(dev, DEPZ_DEV_EV_SEQ_GAP, &ev);
        dispatch(dev, e->cmd, e->payload, e->payload_len);
        break;
    }
    case DEPZ_EV_CRC_ERROR:
        depz_mutex_lock(&dev->lock);
        dev->stats.crc_errors++;
        depz_mutex_unlock(&dev->lock);
        ev.cmd = e->cmd;
        ev.seq = e->seq;
        emit_simple(dev, DEPZ_DEV_EV_CRC_ERROR, &ev);
        break;
    case DEPZ_EV_TRASH:
        depz_mutex_lock(&dev->lock);
        dev->stats.trash_bytes += e->trash_len;
        depz_mutex_unlock(&dev->lock);
        ev.trash_len = e->trash_len;
        ev.data_len = e->trash_len < sizeof ev.data ? e->trash_len : sizeof ev.data;
        memcpy(ev.data, e->trash, ev.data_len);
        emit_simple(dev, DEPZ_DEV_EV_TRASH, &ev);
        break;
    }
}

/* A replay feeds the clock from its file, in the mode AUTO or not yet: the
 * lines may come up before the probe is through. */
static void replay_clock(depz_device *dev)
{
    depz_host_clock_sync s;
    depz_mutex_lock(&dev->lock);
    while (depz_link_replay_sync(dev->link, &s))
        (void)depz_host_clock_synced(&dev->clock, s.offset_us, s.rtt_us, s.host_us); /* checked by the link */
    dev->arrival_us = depz_link_replay_arrival_us(dev->link);
    depz_mutex_unlock(&dev->lock);
}

static void reader_main(void *arg)
{
    depz_device *dev = (depz_device *)arg;
    uint8_t buf[4096];
    const depz_sensor_ops *ops;
    const char *lost_reason;

    while (!is_closing(dev)) {
        size_t got = 0;
        int rc = depz_link_read(dev->link, buf, sizeof buf, 50, &got);
        if (rc != DEPZ_OK) {
            if (!is_closing(dev)) {
                depz_device_event ev;
                memset(&ev, 0, sizeof ev);
                loss_cause(dev, depz_last_error(), ev.text, sizeof ev.text);
                depz_mutex_lock(&dev->lock);
                depz_strlcpy(dev->lost_reason, ev.text, sizeof dev->lost_reason);
                dev->lost = true;
                depz_mutex_unlock(&dev->lock);
                stop_syncs(dev);
                fail_all_pending(dev, DEPZ_E_LOST);
                depz_link_close(dev->link);
                emit_simple(dev, DEPZ_DEV_EV_DISCONNECTED, &ev);
            }
            break;
        }
        if (!got) continue;
        depz_mutex_lock(&dev->lock);
        dev->stats.rx_bytes += got;
        depz_mutex_unlock(&dev->lock);
        if (dev->link->is_replay) replay_clock(dev);
        depz_parser_feed(&dev->parser, buf, got, on_parser_event, dev);
        depz_mutex_lock(&dev->lock);
        dev->stats.header_errors = dev->parser.header_errors;
        depz_mutex_unlock(&dev->lock);
    }
    fail_all_pending(dev, DEPZ_E_CLOSED);
    /* `ops` and reader_done under one lock: an attach either sees reader_done
     * and refuses, or published `ops` (and made the class stream) first. */
    depz_mutex_lock(&dev->lock);
    ops = dev->ops;
    dev->reader_done = true;
    lost_reason = dev->lost ? dev->lost_reason : NULL;
    depz_mutex_unlock(&dev->lock);
    if (ops) {
        depz_stream_end(&dev->stream, lost_reason);
        if (ops->on_closed) ops->on_closed(dev);
    }
    depz_stream_end(&dev->events, lost_reason);
}

/* ── TX / requests ────────────────────────────────────────────────────── */

typedef int (*link_write)(depz_link *l, const uint8_t *data, size_t len);

static int send_by(depz_device *dev, uint8_t cmd, const uint8_t *payload, size_t len, link_write write_frame)
{
    uint8_t stack_buf[512], *frame = stack_buf;
    size_t cap = DEPZ_HEADER_SIZE + len + 4, n = 0;
    int rc;
    if (cap > sizeof stack_buf) {
        frame = (uint8_t *)malloc(cap);
        if (!frame) return depz_fail(DEPZ_E_NOMEM, "send: out of memory");
    }
    depz_mutex_lock(&dev->tx_lock);
    rc = depz_build_packet(cmd, payload, len, dev->tx_seq, dev->tx_crc, frame, cap, &n);
    if (rc) {
        rc = depz_fail(DEPZ_E_ARG, "send: payload of %zu bytes does not fit a packet", len);
    } else {
        rc = write_frame(dev->link, frame, n);
        if (rc == DEPZ_E_CLOSED && !is_closing(dev)) rc = depz_device_fail_ended(dev); /* not closed by this side */
        if (rc == DEPZ_OK) {
            dev->tx_seq = (uint8_t)(dev->tx_seq + 1);
            depz_mutex_lock(&dev->lock);
            dev->stats.tx_packets++;
            dev->stats.tx_bytes += n;
            depz_mutex_unlock(&dev->lock);
        }
    }
    depz_mutex_unlock(&dev->tx_lock);
    if (frame != stack_buf) free(frame);
    return rc;
}

int depz_device_send(depz_device *dev, uint8_t cmd, const uint8_t *payload, size_t len)
{
    if (!dev) return depz_fail(DEPZ_E_ARG, "send: NULL device");
    return send_by(dev, cmd, payload, len, depz_link_write);
}

static void take_pending(depz_device *dev, depz_pending *pend)
{
    depz_pending **pp;
    for (pp = &dev->pending; *pp; pp = &(*pp)->next)
        if (*pp == pend) { *pp = pend->next; return; }
}

static int request_entered(depz_device *dev, uint8_t cmd, const uint8_t *payload, size_t len,
                           depz_matcher matcher, void *ctx, bool ok_completes, int timeout_ms,
                           link_write write_frame)
{
    depz_pending pend, *q;
    uint64_t deadline;
    int rc;

    memset(&pend, 0, sizeof pend);
    pend.cmd = cmd;
    pend.matcher = matcher;
    pend.ctx = ctx;
    pend.ok_completes = ok_completes;
    depz_mutex_lock(&dev->lock);
    if (timeout_ms < 0) timeout_ms = dev->timeout_ms;
    if (dev->reader_done) {
        rc = fail_ended_locked(dev);
        depz_mutex_unlock(&dev->lock);
        return rc;
    }
    for (q = dev->pending; q; q = q->next) {
        if (q->cmd == cmd) {
            depz_mutex_unlock(&dev->lock);
            return depz_fail_status(DEPZ_E_BUSY, cmd, DEPZ_STATUS_ERR_BUSY);
        }
    }
    pend.next = dev->pending;
    dev->pending = &pend;
    depz_mutex_unlock(&dev->lock);

    rc = send_by(dev, cmd, payload, len, write_frame);
    deadline = depz_now_us() + (uint64_t)timeout_ms * 1000u;
    depz_mutex_lock(&dev->lock);
    if (rc != DEPZ_OK) {
        if (!pend.done) take_pending(dev, &pend);
        depz_mutex_unlock(&dev->lock);
        return rc;
    }
    while (!pend.done) {
        int left = depz_ms_until(deadline);
        if (!left) break;
        depz_cond_wait_ms(&dev->cond, &dev->lock, left);
    }
    if (!pend.done) take_pending(dev, &pend);
    depz_mutex_unlock(&dev->lock);

    if (!pend.done)
        return depz_fail(DEPZ_E_TIMEOUT, "no reply to cmd 0x%02X within %d ms", cmd, timeout_ms);
    if (pend.result == DEPZ_E_STATUS || pend.result == DEPZ_E_BUSY)
        return depz_fail_status(pend.result, cmd, pend.status);
    if (pend.result == DEPZ_E_CLOSED || pend.result == DEPZ_E_LOST)
        return depz_device_fail_ended(dev);
    return DEPZ_OK;
}

int depz_device_request(depz_device *dev, uint8_t cmd, const uint8_t *payload, size_t len,
                        depz_matcher matcher, void *ctx, bool ok_completes, int timeout_ms)
{
    int rc;
    if (!dev) return depz_fail(DEPZ_E_ARG, "request: NULL device");
    if (!matcher && !ok_completes)
        return depz_fail(DEPZ_E_ARG, "request: configure a matcher or ok_completes");
    rc = depz_device_enter(dev);
    if (rc) return rc;
    rc = request_entered(dev, cmd, payload, len, matcher, ctx, ok_completes, timeout_ms, depz_link_write);
    depz_device_leave(dev);
    return rc;
}

/* ── common commands ──────────────────────────────────────────────────── */

typedef struct { uint8_t want; char *out; size_t cap; } text_ctx;

static bool match_text(uint8_t cmd, const uint8_t *p, size_t len, void *c)
{
    text_ctx *t = (text_ctx *)c;
    if (cmd != DEPZ_RPT_TEXT || !len || p[0] != t->want) return false;
    depz_strip_device_string(p + 1, len - 1, t->out, t->cap);
    return true;
}

static int get_text(depz_device *dev, uint8_t cmd, char *out, size_t cap)
{
    text_ctx t;
    if (!out || !cap) return depz_fail(DEPZ_E_ARG, "NULL output buffer");
    t.want = cmd;
    t.out = out;
    t.cap = cap;
    out[0] = '\0';
    return depz_device_request(dev, cmd, NULL, 0, match_text, &t, false, -1);
}

int depz_device_get_device_name(depz_device *dev, char *out, size_t cap)
{
    return get_text(dev, DEPZ_CMD_GET_DEVICE_NAME, out, cap);
}

int depz_device_get_software_name(depz_device *dev, char *out, size_t cap)
{
    return get_text(dev, DEPZ_CMD_GET_NAME_ACTIVE_SOFTWARE, out, cap);
}

int depz_device_get_serial_number(depz_device *dev, char *out, size_t cap)
{
    return get_text(dev, DEPZ_CMD_GET_SERIAL, out, cap);
}

int depz_device_get_board_slug(depz_device *dev, char *out, size_t cap)
{
    return get_text(dev, DEPZ_CMD_GET_BOARD_SLUG, out, cap);
}

int depz_device_identify(depz_device *dev, depz_identity *out)
{
    char name[64];
    int rc;
    if (!out) return depz_fail(DEPZ_E_ARG, "identify: NULL output");
    rc = depz_device_get_software_name(dev, name, sizeof name);
    if (rc) return rc;
    depz_parse_software_name_n(name, depz_device_string_len(name, sizeof name), out);
    return DEPZ_OK;
}

/* A typed report identified by its report id alone, copied raw. */
typedef struct { uint8_t rpt; size_t want_len; uint8_t buf[32]; size_t len; } raw_ctx;

static bool match_raw(uint8_t cmd, const uint8_t *p, size_t len, void *c)
{
    raw_ctx *r = (raw_ctx *)c;
    if (cmd != r->rpt) return false;
    r->len = len < sizeof r->buf ? len : sizeof r->buf;
    memcpy(r->buf, p, r->len);
    return true;
}

static int request_raw(depz_device *dev, uint8_t cmd, const uint8_t *payload, size_t plen,
                       uint8_t rpt, size_t want_len, raw_ctx *r)
{
    int rc;
    memset(r, 0, sizeof *r);
    r->rpt = rpt;
    rc = depz_device_request(dev, cmd, payload, plen, match_raw, r, false, -1);
    /* Contract 07 §3: shorter than its fields is not that report (the
     * request fails, the device stays usable); longer is decoded and the
     * tail ignored — a newer firmware may append fields. */
    if (rc == DEPZ_OK && r->len < want_len)
        return depz_fail(DEPZ_E_INVALID_REPLY, "report 0x%02X: %zu bytes, expected %zu", rpt, r->len,
                         want_len);
    return rc;
}

int depz_device_read_mcu_temperature(depz_device *dev, double *celsius)
{
    raw_ctx r;
    depz_temperature_report t;
    int rc = request_raw(dev, DEPZ_CMD_GET_MCU_TEMPERATURE, NULL, 0, DEPZ_RPT_TEMPERATURE, 10, &r);
    if (rc) return rc;
    depz_unpack_temperature(r.buf, r.len, &t);
    if (celsius) *celsius = t.raw_decidegrees / 10.0;
    return DEPZ_OK;
}

int depz_device_get_payload_crc_type(depz_device *dev, depz_crc_type *out)
{
    raw_ctx r;
    int rc = request_raw(dev, DEPZ_CMD_GET_PAYLOAD_CRC_TYPE, NULL, 0, DEPZ_RPT_PAYLOAD_CRC_TYPE, 1, &r);
    if (rc) return rc;
    if (r.buf[0] > 3)
        return depz_fail(DEPZ_E_INVALID_REPLY, "RPT_PAYLOAD_CRC_TYPE: %u is not a depz_crc_type (0..3)", r.buf[0]);
    if (out) *out = (depz_crc_type)r.buf[0];
    return DEPZ_OK;
}

int depz_device_set_payload_crc_type(depz_device *dev, depz_crc_type t)
{
    uint8_t b;
    if ((int)t < 0 || (int)t > 0xFF || depz_pack_set_payload_crc_type((uint8_t)t, &b) == 0)
        return depz_fail(DEPZ_E_ARG, "set_payload_crc_type: %d is not a depz_crc_type (0..3)", (int)t);
    return depz_device_request(dev, DEPZ_CMD_SET_PAYLOAD_CRC_TYPE, &b, 1, NULL, NULL, true, -1);
}

int depz_device_get_sync_pin(depz_device *dev, uint8_t pin, depz_sync_pin_config *out)
{
    raw_ctx r;
    int rc;
    if (pin < 1 || pin > 5) return depz_fail(DEPZ_E_ARG, "get_sync_pin: pin %u is not a sync pin 1..5", pin);
    rc = request_raw(dev, DEPZ_CMD_GET_SYNC_PIN_CONFIG, &pin, 1, DEPZ_RPT_SYNC_PIN_CONFIG, 3, &r);
    if (rc) return rc;
    if (out) depz_unpack_sync_pin_config(r.buf, r.len, out);
    return DEPZ_OK;
}

int depz_device_set_sync_pin(depz_device *dev, const depz_sync_pin_config *c)
{
    uint8_t b[3];
    if (!c) return depz_fail(DEPZ_E_ARG, "set_sync_pin: NULL config");
    if (!depz_pack_sync_pin_config(c, b))
        return depz_fail(DEPZ_E_ARG, "set_sync_pin: pin %u / mode %u / polarity %u out of range (1..5 / 0..4 / 0..1)",
                         c->pin, c->mode, c->polarity);
    return depz_device_request(dev, DEPZ_CMD_SET_SYNC_PIN_CONFIG, b, 3, NULL, NULL, true, -1);
}

/* A sync in progress ends first and none begins before the reply is in;
 * after an acknowledged one no other is sent (contract 07 §3). */
static int leave_application(depz_device *dev, uint8_t cmd)
{
    int rc;
    depz_mutex_lock(&dev->sync_lock);
    rc = depz_device_request(dev, cmd, NULL, 0, NULL, NULL, true, -1);
    if (rc == DEPZ_OK) {
        stop_syncs(dev);
        depz_mutex_lock(&dev->lock);
        if (dev->sync_mode == DEPZ_TIME_SYNC_AUTO) { /* the board's clock starts again */
            depz_host_clock_restart(&dev->clock);
            dev->synced = false;
        }
        depz_mutex_unlock(&dev->lock);
    }
    depz_mutex_unlock(&dev->sync_lock);
    return rc;
}

int depz_device_reset(depz_device *dev)
{
    int rc;
    if (!dev) return depz_fail(DEPZ_E_ARG, "reset: NULL device");
    rc = depz_device_enter(dev);
    if (rc) return rc;
    rc = leave_application(dev, DEPZ_CMD_DEVICE_RESET);
    depz_device_leave(dev);
    return rc;
}

int depz_device_enter_bootloader(depz_device *dev)
{
    int rc;
    if (!dev) return depz_fail(DEPZ_E_ARG, "enter_bootloader: NULL device");
    rc = depz_device_enter(dev);
    if (rc) return rc;
    rc = leave_application(dev, DEPZ_CMD_BOOTLOADER);
    if (rc == DEPZ_OK) {
        set_closing(dev);
        depz_link_close(dev->link);
    }
    depz_device_leave(dev);
    return rc;
}

void depz_device_sleep_ms(depz_device *dev, int ms)
{
    if (!dev->link->is_replay) depz_sleep_ms(ms);
}

/* ── time sync (contract 02 §5) and host time (contract 07 §3) ─────────── */

int depz_sync_period_ms = 2000;
#define SYNC_SAMPLES_FIRST 5 /* round trips of the first automatic sync */
#define SYNC_SAMPLES       3 /* and of each later one */
#define SYNC_REPLY_MS      1000 /* the clock takes no longer round trip, so an automatic one waits no longer */

uint64_t depz_host_now_us(void) { return depz_now_us(); }

typedef struct {
    uint64_t t1, t4;
    bool     live;
    uint8_t  buf[24];
    size_t   len;
} sync_ctx;

/* The reply that echoes T1, any reply on a replay, whose replies echo the
 * recording's; a short one fails the request. T4 is read here, on the reader. */
static bool match_sync(uint8_t cmd, const uint8_t *p, size_t len, void *c)
{
    sync_ctx *s = (sync_ctx *)c;
    depz_sync_time_report rep;
    if (cmd != DEPZ_RPT_SYNC_TIME) return false;
    s->t4 = depz_now_us();
    if (s->live && depz_unpack_sync_time(p, len, &rep) == 0 && rep.pc_timestamp_us != s->t1)
        return false; /* the late answer to a request that timed out */
    s->len = len < sizeof s->buf ? len : sizeof s->buf;
    memcpy(s->buf, p, s->len);
    return true;
}

static depz_time_sync_mode sync_mode(const depz_device *dev)
{
    depz_time_sync_mode m;
    depz_mutex_lock((depz_mutex *)&dev->lock);
    m = dev->sync_mode;
    depz_mutex_unlock((depz_mutex *)&dev->lock);
    return m;
}

/* One round trip, `sync_lock` held: into `best` if it is the first (`have`
 * false) or a shorter one. */
static int sync_round(depz_device *dev, int timeout_ms, depz_time_sync *best, bool *have)
{
    sync_ctx s;
    uint8_t payload[8];
    depz_sync_time_report rep;
    int64_t offset, rtt;
    int rc = depz_device_enter(dev);
    if (rc) return rc;
    memset(&s, 0, sizeof s);
    s.live = depz_link_live(dev->link);
    s.t1 = depz_now_us();
    depz_pack_sync_time(s.t1, payload);
    rc = request_entered(dev, DEPZ_CMD_SYNC_TIME, payload, sizeof payload, match_sync, &s, false, timeout_ms,
                         sync_mode(dev) == DEPZ_TIME_SYNC_AUTO ? depz_link_write_sync : depz_link_write);
    depz_device_leave(dev);
    if (rc) return rc;
    if (depz_unpack_sync_time(s.buf, s.len, &rep))
        return depz_fail(DEPZ_E_INVALID_REPLY, "report 0x%02X: %zu bytes, expected 24", DEPZ_RPT_SYNC_TIME, s.len);
    if ((rep.mcu_rx_us | rep.mcu_tx_us) >> 62) /* no board runs that long, and int64 would not hold the sums */
        return depz_fail(DEPZ_E_INVALID_REPLY, "report 0x%02X: not a board's time", DEPZ_RPT_SYNC_TIME);
    depz_sync_time_offset_rtt((int64_t)s.t1, (int64_t)rep.mcu_rx_us, (int64_t)rep.mcu_tx_us, (int64_t)s.t4, &offset,
                              &rtt);
    if (!*have || rtt < best->rtt_us) {
        best->offset_us = offset;
        best->rtt_us = rtt;
        best->synced_at_host_us = s.t4;
        *have = true;
    }
    return DEPZ_OK;
}

/* A result, `sync_lock` held. */
static void take_sync(depz_device *dev, const depz_time_sync *s)
{
    bool feeds;
    depz_mutex_lock(&dev->lock);
    dev->sync = *s;
    dev->synced = true;
    feeds = dev->sync_mode == DEPZ_TIME_SYNC_AUTO && depz_link_live(dev->link) &&
            depz_host_clock_synced(&dev->clock, s->offset_us, s->rtt_us, (int64_t)s->synced_at_host_us) == DEPZ_OK;
    depz_mutex_unlock(&dev->lock);
    if (feeds) depz_link_sync_done(dev->link, s->offset_us, s->rtt_us, (int64_t)s->synced_at_host_us);
}

static void stop_syncs(depz_device *dev)
{
    depz_mutex_lock(&dev->lock);
    dev->sync_stop = true;
    depz_cond_broadcast(&dev->sync_cond);
    depz_mutex_unlock(&dev->lock);
}

static bool syncs_stopped(depz_device *dev)
{
    bool stop;
    depz_mutex_lock(&dev->lock);
    stop = dev->sync_stop;
    depz_mutex_unlock(&dev->lock);
    return stop;
}

/* One automatic sync; a failed one only costs accuracy. False when no other
 * shall follow. */
static bool auto_sync(depz_device *dev, int samples)
{
    depz_time_sync best = {0};
    bool have = false, go_on = true;
    int i;
    depz_mutex_lock(&dev->sync_lock);
    for (i = 0; i < samples; i++) {
        int rc, timeout_ms;
        if (syncs_stopped(dev)) {
            have = go_on = false;
            break;
        }
        timeout_ms = depz_device_timeout_ms(dev);
        rc = sync_round(dev, timeout_ms < SYNC_REPLY_MS ? timeout_ms : SYNC_REPLY_MS, &best, &have);
        if (rc) {
            const int st = depz_last_status();
            go_on = rc != DEPZ_E_STATUS || (st != DEPZ_STATUS_ERR_INVALID_CMD && st != DEPZ_STATUS_ERR_CMD_NOT_SUPPORTED);
            break;
        }
    }
    if (have) take_sync(dev, &best);
    depz_mutex_unlock(&dev->sync_lock);
    return go_on;
}

static void sync_main(void *arg)
{
    depz_device *dev = (depz_device *)arg;
    do {
        const uint64_t due = depz_now_us() + (uint64_t)depz_sync_period_ms * 1000u;
        bool stop;
        int left;
        depz_mutex_lock(&dev->lock);
        while (!dev->sync_stop && (left = depz_ms_until(due)) != 0)
            depz_cond_wait_ms(&dev->sync_cond, &dev->lock, left);
        stop = dev->sync_stop;
        depz_mutex_unlock(&dev->lock);
        if (stop) return;
    } while (auto_sync(dev, SYNC_SAMPLES));
}

int depz_device_start_time_sync(depz_device *dev, depz_time_sync_mode mode)
{
    depz_saved_error caller;
    bool go_on;
    depz_mutex_lock(&dev->lock);
    dev->sync_mode = mode;
    depz_mutex_unlock(&dev->lock);
    if (mode == DEPZ_TIME_SYNC_MANUAL || !depz_link_live(dev->link)) return DEPZ_OK;
    depz_error_save(&caller); /* a missed sync is not reported */
    go_on = auto_sync(dev, SYNC_SAMPLES_FIRST);
    depz_error_restore(&caller);
    if (!go_on) return DEPZ_OK;
    if (depz_thread_start(&dev->sync_thread, sync_main, dev))
        return depz_fail(DEPZ_E_NOMEM, "device: cannot start the time sync thread");
    dev->sync_running = true;
    return DEPZ_OK;
}

int depz_device_sync_time(depz_device *dev, int samples, depz_time_sync *out)
{
    depz_time_sync best = {0};
    bool have = false;
    int i, rc;
    if (!dev) return depz_fail(DEPZ_E_ARG, "sync_time: NULL device");
    rc = depz_device_enter(dev);
    if (rc) return rc;
    if (samples < 1) samples = 1;
    depz_mutex_lock(&dev->sync_lock);
    for (i = 0; i < samples && rc == DEPZ_OK; i++) rc = sync_round(dev, -1, &best, &have);
    if (rc == DEPZ_OK) take_sync(dev, &best);
    depz_mutex_unlock(&dev->sync_lock);
    depz_device_leave(dev);
    if (rc == DEPZ_OK && out) *out = best;
    return rc;
}

bool depz_device_time_sync(const depz_device *dev, depz_time_sync *out)
{
    bool have;
    depz_mutex_lock((depz_mutex *)&dev->lock);
    have = dev->synced;
    if (have && out) *out = dev->sync;
    depz_mutex_unlock((depz_mutex *)&dev->lock);
    return have;
}

depz_time_sync_mode depz_device_time_sync_mode(const depz_device *dev)
{
    return dev ? sync_mode(dev) : DEPZ_TIME_SYNC_MANUAL;
}

int depz_device_to_host_time_us(const depz_device *dev, uint64_t device_us, int64_t *out)
{
    depz_time_sync s;
    bool have;
    depz_mutex_lock((depz_mutex *)&dev->lock);
    have = dev->sync_mode == DEPZ_TIME_SYNC_AUTO && depz_host_clock_to_host_us(&dev->clock, device_us, out);
    depz_mutex_unlock((depz_mutex *)&dev->lock);
    if (have) return DEPZ_OK;
    if (!depz_device_time_sync(dev, &s))
        return depz_fail(DEPZ_E_ARG, "call depz_device_sync_time() first");
    *out = (int64_t)device_us - s.offset_us;
    return DEPZ_OK;
}

void depz_device_host_time_locked(depz_device *dev, int64_t device_us, uint8_t stream, depz_host_time *out)
{
    memset(out, 0, sizeof *out);
    if (dev->sync_mode == DEPZ_TIME_SYNC_MANUAL || device_us < 0) return;
    (void)depz_host_clock_host_time(&dev->clock, (uint64_t)device_us,
                                    dev->link->is_replay ? dev->arrival_us : (int64_t)depz_now_us(), stream, out);
}

void depz_device_host_time(depz_device *dev, int64_t device_us, uint8_t stream, depz_host_time *out)
{
    depz_mutex_lock(&dev->lock);
    depz_device_host_time_locked(dev, device_us, stream, out);
    depz_mutex_unlock(&dev->lock);
}
