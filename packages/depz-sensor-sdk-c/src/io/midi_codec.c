/* midi_codec.c — the messages of the byte link over MIDI (contract 17 §2). */
#include "midi_codec.h"

#include <string.h>

static const uint8_t  HEAD[3] = {0x7D, 0x44, 0x5A}; /* the "development" manufacturer id, "DZ" */
static const uint32_t SET_HEAD[3] = {0x00010001u, 0x007D0000u, 0x445A0000u};

static uint8_t *put_word(uint8_t *out, uint32_t w)
{
    memcpy(out, &w, 4);
    return out + 4;
}

size_t depz_midi_encode(bool mds, uint8_t kind, const uint8_t *data, size_t n, uint8_t *out)
{
    uint8_t *p = out;
    size_t i, k;
    if (mds) {
        p = put_word(p, 0x50800000u | (uint32_t)(n + 16u));
        p = put_word(p, SET_HEAD[0]);
        p = put_word(p, SET_HEAD[1]);
        p = put_word(p, SET_HEAD[2] | kind);
        for (i = 0; i < n; i += 14) {
            uint8_t b[16] = {0x50, 0x90};
            memcpy(b + 2, data + i, n - i < 14 ? n - i : 14);
            for (k = 0; k < 16; k += 4)
                p = put_word(p, (uint32_t)b[k] << 24 | (uint32_t)b[k + 1] << 16 | (uint32_t)b[k + 2] << 8 | b[k + 3]);
        }
        return (size_t)(p - out);
    }
    *p++ = 0xF0;
    memcpy(p, HEAD, sizeof HEAD);
    p += sizeof HEAD;
    *p++ = kind;
    for (i = 0; i < n; i += 7) {
        uint8_t *high = p++;
        *high = 0;
        for (k = 0; k < 7 && i + k < n; k++) {
            *high = (uint8_t)(*high | (data[i + k] >> 7) << k);
            *p++ = data[i + k] & 0x7F;
        }
    }
    *p++ = 0xF7;
    return (size_t)(p - out);
}

static void sysex_byte(depz_midi_decoder *d, uint8_t b, depz_midi_message_fn fn, void *user)
{
    if (b >= 0xF8) return; /* real-time messages may stand inside a System Exclusive */
    if (b == 0xF0) {
        d->open = true;
        d->len = 0;
    } else if (b == 0xF7 && d->open) {
        size_t i, k, n = 0;
        d->open = false;
        if (d->len < 4 || memcmp(d->body, HEAD, sizeof HEAD)) return;
        d->kind = d->body[3];
        for (i = 4; i < d->len; i += 8) { /* unpacked in place: it only shrinks */
            uint8_t high = d->body[i];
            for (k = 1; k < 8 && i + k < d->len; k++)
                d->body[n++] = (uint8_t)(d->body[i + k] | (high >> (k - 1) & 1) << 7);
        }
        fn(user, d->kind, d->body, n);
    } else if ((b & 0x80) || d->len == sizeof d->body) {
        d->open = false;
    } else if (d->open) {
        d->body[d->len++] = b;
    }
}

static void set_packet(depz_midi_decoder *d, depz_midi_message_fn fn, void *user)
{
    const uint32_t *w = d->w;
    unsigned status = w[0] >> 20 & 15;
    uint8_t id = w[0] >> 16 & 15;
    size_t i;
    if (status == 8) {
        size_t size = w[0] & 0xFFFF; /* it counts the header */
        d->open = size >= 16 && size - 16 <= sizeof d->body && w[1] == SET_HEAD[0] && w[2] == SET_HEAD[1] &&
                  (w[3] & 0xFFFFFF00u) == SET_HEAD[2];
        if (!d->open) return;
        d->id = id;
        d->kind = w[3] & 0xFF;
        d->size = size - 16;
        d->len = 0;
    } else if (status == 9 && d->open && id == d->id) {
        for (i = 2; i < 16 && d->len < d->size; i++) d->body[d->len++] = (uint8_t)(w[i / 4] >> (24 - 8 * (i % 4)));
    } else {
        return;
    }
    if (d->len == d->size) {
        d->open = false;
        fn(user, d->kind, d->body, d->len);
    }
}

void depz_midi_feed(depz_midi_decoder *d, const uint8_t *chunk, size_t n, depz_midi_message_fn fn, void *user)
{
    static const uint8_t WORDS[16] = {1, 1, 1, 2, 2, 4, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4}; /* of a packet, by type */
    size_t i;
    for (i = 0; i < n; i++) {
        if (!d->mds) {
            sysex_byte(d, chunk[i], fn, user);
            continue;
        }
        d->word[d->n_word++] = chunk[i];
        if (d->n_word < 4) continue;
        d->n_word = 0;
        memcpy(&d->w[d->n_w++], d->word, 4);
        if (d->n_w < WORDS[d->w[0] >> 28]) continue;
        d->n_w = 0;
        if (d->w[0] >> 28 == 5) set_packet(d, fn, user);
    }
}
