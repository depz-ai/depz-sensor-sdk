/* host_clock.c — a board's clock on the host's (contract 02 §5.1): integers
 * only, no device, no I/O.
 *
 * Every product and sum fits in int64: offsets and host times are within
 * ±2^53 and device times below 2^62; the kept syncs span RATE_HOLD_US at most
 * and none moved further than elapsed / 100 + LONGEST_RTT_US from the one
 * before (else the clock starts anew), so the offsets of the first and the
 * last differ by less than 2^23, times |since| < 2^26. */
#include "internal.h"

#include <string.h>

#define RATE_HOLD_US   60000000LL /* the rate is applied this far from the last sync, at most */
#define LONGEST_RTT_US 1000000LL  /* a sync that took longer says nothing */
#define DRIFT_PER_US   2000LL     /* 1 000 000 / DRIFT_PPM: the uncertainty grows by 1 µs in this many */
#define STRANGE_US     5000000LL  /* a sample this far before the first sync, or after its arrival, has no time */
#define US_MAX         (1LL << 53)
#define DEVICE_MAX     (1ULL << 62) /* past any uptime: no such time */

static int64_t abs64(int64_t v) { return v < 0 ? -v : v; }
static bool is_us(int64_t v) { return v > -US_MAX && v < US_MAX; }

/* Half the round trip bounds a sync's own error; the drift adds to it. */
static int64_t uncertainty(const depz_host_clock_sync *last, int64_t distance_us)
{
    return (last->rtt_us + 1) / 2 + (distance_us + DRIFT_PER_US - 1) / DRIFT_PER_US;
}

void depz_host_clock_init(depz_host_clock *c) { memset(c, 0, sizeof *c); }

void depz_host_clock_restart(depz_host_clock *c) { c->n_syncs = 0; }

int depz_host_clock_synced(depz_host_clock *c, int64_t offset_us, int64_t rtt_us, int64_t host_us)
{
    size_t drop = 0;
    if (!is_us(offset_us) || !is_us(rtt_us) || !is_us(host_us))
        return depz_fail(DEPZ_E_ARG, "host clock: a sync of offset %lld, round trip %lld, host time %lld is not in µs",
                         (long long)offset_us, (long long)rtt_us, (long long)host_us);
    if (rtt_us < 0) rtt_us = 0; /* a coarse host clock may measure less than nothing */
    if (rtt_us > LONGEST_RTT_US) return DEPZ_OK;
    if (c->n_syncs) {
        const depz_host_clock_sync *last = &c->syncs[c->n_syncs - 1];
        const int64_t elapsed = host_us - last->host_us;
        if (elapsed <= 0 || abs64(offset_us - last->offset_us) > elapsed / 100 + (rtt_us + last->rtt_us) / 2)
            c->n_syncs = 0; /* no clock drifts that far: the board's started again */
        else if ((rtt_us + 1) / 2 > uncertainty(last, elapsed))
            return DEPZ_OK; /* the clock knows better already */
    }
    if (!c->n_syncs) c->started_us = host_us;
    if (c->n_syncs == DEPZ_HOST_CLOCK_SYNCS) drop = 1;
    while (drop < c->n_syncs && host_us - c->syncs[drop].host_us > RATE_HOLD_US) drop++;
    c->n_syncs -= drop;
    memmove(c->syncs, c->syncs + drop, c->n_syncs * sizeof c->syncs[0]);
    c->syncs[c->n_syncs].offset_us = offset_us;
    c->syncs[c->n_syncs].rtt_us = rtt_us;
    c->syncs[c->n_syncs].host_us = host_us;
    c->n_syncs++;
    return DEPZ_OK;
}

bool depz_host_clock_to_host_us(const depz_host_clock *c, uint64_t device_us, int64_t *out)
{
    const depz_host_clock_sync *first, *last;
    int64_t at;
    if (!c->n_syncs || device_us >= DEVICE_MAX) return false;
    first = &c->syncs[0];
    last = &c->syncs[c->n_syncs - 1];
    at = (int64_t)device_us - last->offset_us;
    if (last->host_us > first->host_us) {
        int64_t since = at - last->host_us;
        if (since > RATE_HOLD_US) since = RATE_HOLD_US;
        if (since < -RATE_HOLD_US) since = -RATE_HOLD_US;
        at -= (last->offset_us - first->offset_us) * since / (last->host_us - first->host_us);
    }
    *out = at;
    return true;
}

int depz_host_clock_host_time(depz_host_clock *c, uint64_t device_us, int64_t now_us, uint8_t stream,
                              depz_host_time *out)
{
    int64_t at, us;
    memset(out, 0, sizeof *out);
    if (!is_us(now_us)) return depz_fail(DEPZ_E_ARG, "host clock: %lld is not a time in µs", (long long)now_us);
    if (!depz_host_clock_to_host_us(c, device_us, &at) || at < c->started_us - STRANGE_US ||
        at > now_us + STRANGE_US)
        return DEPZ_OK;
    us = c->given[stream] && c->last_us[stream] > at ? c->last_us[stream] : at;
    if (us > now_us) us = now_us;
    if (!c->given[stream] || us > c->last_us[stream]) c->last_us[stream] = us;
    c->given[stream] = true;
    out->valid = true;
    out->us = us;
    out->uncertainty_us = uncertainty(&c->syncs[c->n_syncs - 1], abs64(at - c->syncs[c->n_syncs - 1].host_us)) +
                          abs64(us - at);
    return DEPZ_OK;
}
