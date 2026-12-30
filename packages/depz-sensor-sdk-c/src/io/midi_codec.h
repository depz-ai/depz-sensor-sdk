/*
 * midi_codec.h — the messages of the byte link over MIDI (contract 17 §2), as
 * System Exclusive or as Mixed Data Sets. Internal, not installed.
 */
#ifndef DEPZ_IO_MIDI_CODEC_H
#define DEPZ_IO_MIDI_CODEC_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

enum { DEPZ_MIDI_DATA = 1, DEPZ_MIDI_OPEN, DEPZ_MIDI_CLOSE, DEPZ_MIDI_BUSY, DEPZ_MIDI_ACK };

#define DEPZ_MIDI_CHUNK   512u /* bytes of the stream in one message to the board */
#define DEPZ_MIDI_MESSAGE 640u /* the most one message to the board takes, in either form */
#define DEPZ_MIDI_BODY   4096u /* the most in one message from the board: twice its queue */

/* One message of at most DEPZ_MIDI_CHUNK bytes of data into `out` (DEPZ_MIDI_MESSAGE); its length. The words
 * of a Mixed Data Set (`mds`) are in the machine's byte order, as the kernel's files have them. */
size_t depz_midi_encode(bool mds, uint8_t kind, const uint8_t *data, size_t n, uint8_t *out);

typedef struct {
    bool     mds;
    bool     open;                    /* inside a message */
    uint8_t  body[DEPZ_MIDI_BODY]; /* System Exclusive: what came after F0; a set: its data */
    size_t   len;
    uint8_t  word[4], n_word;         /* a set: the word being filled, */
    uint32_t w[4];                    /* the packet being filled */
    uint8_t  n_w, id, kind;
    size_t   size;
} depz_midi_decoder;

typedef void (*depz_midi_message_fn)(void *user, uint8_t kind, const uint8_t *data, size_t n);

/* The messages in a piece of the stream, of any size. A decoder starts as {0} with `mds` set. */
void depz_midi_feed(depz_midi_decoder *d, const uint8_t *chunk, size_t n, depz_midi_message_fn fn, void *user);

#endif /* DEPZ_IO_MIDI_CODEC_H */
