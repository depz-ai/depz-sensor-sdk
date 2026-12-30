/* midi_linux.c — a board over USB MIDI on Linux, through the kernel's own files (contract 17 §6): /dev/snd/umpC*D*
 * (MIDI 2.0, kernel 6.5 or newer) takes Mixed Data Sets, /dev/snd/midiC*D* System Exclusive. For a user who may
 * not open the serial port (outside the group `dialout`) but sits at the computer, whose MIDI devices are theirs. */
#if defined(__linux__)

#if !defined(_DEFAULT_SOURCE)
#  define _DEFAULT_SOURCE /* realpath */
#endif

#include "io_internal.h"
#include "midi_codec.h"

#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <unistd.h>

/* DATA messages the board may have on the way. The kernel keeps 4096 bytes for a reader and drops
 * the rest: a System Exclusive takes at most 96 there, a Mixed Data Set up to 1936. */
#define WINDOW_SYSEX 32u
#define WINDOW_MDS   2u
#define OPEN_TIMEOUT_MS 2000
#define OPEN_AGAIN_MS   500
#define WRITE_TIMEOUT_US 2000000u
#define RAWMIDI_DRAIN    _IOW('W', 0x31, int) /* SNDRV_RAWMIDI_IOCTL_DRAIN */

typedef struct {
    int fd;
    int wake[2]; /* self-pipe: close() wakes a blocked poll() */
    char path[256];
    depz_mutex tx; /* one message at a time: the reader's ACKs, the program's data */
    depz_midi_decoder dec;
    uint8_t data[4096 + DEPZ_MIDI_BODY]; /* the stream's bytes not read yet, of one piece of 4096 and what came before */
    size_t at, len;
    uint8_t window, received, acked; /* DATA messages, modulo 256 */
    bool opened, busy, ended;
} midi_port;

static int gone(const midi_port *p, int err)
{
    return depz_fail(DEPZ_E_LOST, "%s: device lost%s%s", p->path, err ? ": " : "", err ? strerror(err) : "");
}

static int send_message(midi_port *p, uint8_t kind, const uint8_t *data, size_t n)
{
    uint8_t msg[DEPZ_MIDI_MESSAGE];
    size_t len = depz_midi_encode(p->dec.mds, kind, data, n, msg), at = 0;
    uint64_t deadline = depz_now_us() + WRITE_TIMEOUT_US;
    int rc = DEPZ_OK;
    depz_mutex_lock(&p->tx);
    while (at < len && !rc) {
        /* Wait until the kernel has sent what was written. It makes room in its buffer before it copies the data
         * there: a USB transfer that ends in between takes the old bytes instead (contract 17 §6). Fails when the
         * board is gone, which the write tells, and on the tests' sockets. */
        int output = 0;
        ssize_t w;
        (void)ioctl(p->fd, RAWMIDI_DRAIN, &output);
        w = write(p->fd, msg + at, len - at);
        if (w > 0) {
            at += (size_t)w;
        } else if (w < 0 && errno == EAGAIN) {
            struct pollfd fd = {p->fd, POLLOUT, 0};
            int left = depz_ms_until(deadline);
            if (left) poll(&fd, 1, left);
            else rc = depz_fail(DEPZ_E_TIMEOUT, "%s: write timed out", p->path);
        } else if (!(w < 0 && errno == EINTR)) {
            rc = gone(p, w < 0 ? errno : 0);
        }
    }
    depz_mutex_unlock(&p->tx);
    return rc;
}

static int send_ack(midi_port *p)
{
    uint8_t ack[2];
    if ((uint8_t)(p->received - p->acked) * 2u < p->window) return DEPZ_OK;
    ack[0] = p->acked = p->received;
    ack[1] = p->window;
    return send_message(p, DEPZ_MIDI_ACK, ack, sizeof ack);
}

static void on_message(void *user, uint8_t kind, const uint8_t *data, size_t n)
{
    midi_port *p = (midi_port *)user;
    if (kind == DEPZ_MIDI_OPEN) { /* a repeated OPEN's answer too: the board counts from zero again */
        if (!p->opened) p->len = 0;
        p->opened = true;
        p->received = p->acked = 0;
    } else if (!p->opened) { /* data of a session somebody left open */
        if (kind == DEPZ_MIDI_BUSY) p->busy = true;
    } else if (kind == DEPZ_MIDI_CLOSE) {
        p->ended = true;
    } else if (kind == DEPZ_MIDI_DATA && n <= sizeof p->data - p->len) {
        memcpy(p->data + p->len, data, n);
        p->len += n;
        p->received = (uint8_t)(p->received + 1u);
    }
}

/* Wait for a piece and take its messages apart. */
static int receive(midi_port *p, int timeout_ms)
{
    struct pollfd fds[2];
    uint8_t raw[4096];
    ssize_t n;
    int rc;
    fds[0].fd = p->fd;
    fds[0].events = POLLIN;
    fds[1].fd = p->wake[0];
    fds[1].events = POLLIN;
    do {
        rc = poll(fds, 2, timeout_ms < 0 ? 0 : timeout_ms);
    } while (rc < 0 && errno == EINTR);
    if (rc < 0) return gone(p, errno);
    if (fds[1].revents) return depz_fail(DEPZ_E_CLOSED, "%s: closed", p->path);
    if (!rc) return DEPZ_OK;
    n = read(p->fd, raw, sizeof raw);
    if (n < 0 && (errno == EAGAIN || errno == EINTR) && !(fds[0].revents & (POLLERR | POLLHUP))) return DEPZ_OK;
    if (n <= 0) return gone(p, n < 0 ? errno : 0);
    p->at = p->len = 0;
    depz_midi_feed(&p->dec, raw, (size_t)n, on_message, p);
    return send_ack(p);
}

static int mp_read(void *self, uint8_t *buf, size_t cap, int timeout_ms, size_t *got)
{
    midi_port *p = (midi_port *)self;
    size_t n;
    *got = 0;
    if (p->at == p->len) {
        int rc;
        if (p->ended) return depz_fail(DEPZ_E_LOST, "%s: a program opened the serial port of this board", p->path);
        rc = receive(p, timeout_ms);
        if (rc) return rc;
    }
    n = p->len - p->at;
    if (n > cap) n = cap;
    memcpy(buf, p->data + p->at, n);
    p->at += n;
    *got = n;
    return DEPZ_OK;
}

static int mp_write(void *self, const uint8_t *data, size_t len)
{
    size_t i;
    for (i = 0; i < len; i += DEPZ_MIDI_CHUNK) {
        size_t n = len - i < DEPZ_MIDI_CHUNK ? len - i : DEPZ_MIDI_CHUNK;
        int rc = send_message((midi_port *)self, DEPZ_MIDI_DATA, data + i, n);
        if (rc) return rc;
    }
    return DEPZ_OK;
}

static void mp_close(void *self)
{
    midi_port *p = (midi_port *)self;
    char b = 1;
    ssize_t ignored;
    if (p->opened) send_message(p, DEPZ_MIDI_CLOSE, NULL, 0);
    ignored = write(p->wake[1], &b, 1);
    (void)ignored;
}

static void mp_destroy(void *self)
{
    midi_port *p = (midi_port *)self;
    if (p->fd >= 0) close(p->fd); /* waits until the last message has gone out */
    close(p->wake[0]);
    close(p->wake[1]);
    depz_mutex_destroy(&p->tx);
    free(p);
}

static const depz_link_vtable mp_vt = {mp_read, mp_write, mp_close, mp_destroy};

static int start_session(midi_port *p)
{
    uint64_t now = depz_now_us(), end = now + OPEN_TIMEOUT_MS * 1000u;
    while (now < end) {
        uint64_t again = now + OPEN_AGAIN_MS * 1000u;
        int rc = send_message(p, DEPZ_MIDI_OPEN, &p->window, 1);
        while (!rc && !p->opened && !p->busy && (now = depz_now_us()) < again) rc = receive(p, depz_ms_until(again));
        if (rc || p->opened) return rc;
        if (p->busy)
            return depz_fail(DEPZ_E_IO, "%s: another program has the serial port of this board open", p->path);
    }
    return depz_fail(DEPZ_E_IO, "%s: no answer over MIDI", p->path);
}

int depz_midi_link_on_fd(int fd, bool mds, const char *path, depz_link **out)
{
    midi_port *p = (midi_port *)calloc(1, sizeof *p);
    int rc;
    if (!p) { close(fd); return depz_fail(DEPZ_E_NOMEM, "midi: out of memory"); }
    p->fd = fd;
    p->dec.mds = mds;
    p->window = mds ? WINDOW_MDS : WINDOW_SYSEX;
    depz_strlcpy(p->path, path, sizeof p->path);
    if (pipe(p->wake)) {
        rc = errno;
        close(fd);
        free(p);
        return depz_fail(DEPZ_E_IO, "midi: pipe: %s", strerror(rc));
    }
    fcntl(p->wake[0], F_SETFD, FD_CLOEXEC);
    fcntl(p->wake[1], F_SETFD, FD_CLOEXEC);
    fcntl(p->wake[1], F_SETFL, O_NONBLOCK);
    depz_mutex_init(&p->tx);
    rc = start_session(p);
    if (!rc) rc = depz_link_new(&mp_vt, p, path, out);
    if (rc) mp_destroy(p);
    return rc;
}

static int open_midi(const char *path, depz_link **out)
{
    char real[PATH_MAX];
    const char *file = realpath(path, real) ? real : path;
    int fd = open(path, O_RDWR | O_NONBLOCK | O_CLOEXEC);
    if (fd < 0) return depz_fail(DEPZ_E_IO, "cannot open %s: %s", path, strerror(errno));
    return depz_midi_link_on_fd(fd, strstr(file, "/umpC") != NULL, path, out);
}

/* ── which files are the board's ────────────────────────────────────────── */

static bool is_midi_path(const char *path)
{
    char real[PATH_MAX];
    const char *file = realpath(path, real) ? real : path;
    return strncmp(file, "/dev/snd/umpC", 13) == 0 || strncmp(file, "/dev/snd/midiC", 14) == 0;
}

/* The sysfs directory of the USB device a MIDI file or a serial port belongs to. */
static bool usb_dir(const char *port, char *out)
{
    char real[PATH_MAX], cls[PATH_MAX + 32], test[PATH_MAX + 16], *slash;
    if (!realpath(port, real) || !(slash = strrchr(real, '/'))) return false;
    snprintf(cls, sizeof cls, "/sys/class/%s/%s", is_midi_path(real) ? "sound" : "tty", slash + 1);
    if (!realpath(cls, out)) return false;
    while ((slash = strrchr(out, '/')) != NULL && slash != out) {
        snprintf(test, sizeof test, "%s/idVendor", out);
        if (access(test, F_OK) == 0) return true;
        *slash = '\0';
    }
    return false;
}

bool depz_same_board(const char *midi, const char *port)
{
    char a[PATH_MAX], b[PATH_MAX];
    return is_midi_path(midi) && usb_dir(midi, a) && usb_dir(port, b) && strcmp(a, b) == 0;
}

/* The first MIDI file of `kind` of the board with the serial port `port` that this user may open. */
static bool find_midi(const char *port, const char *kind, char *out, size_t cap)
{
    DIR *d = opendir("/dev/snd");
    struct dirent *e;
    bool found = false;
    if (!d) return false;
    while (!found && (e = readdir(d)) != NULL) {
        char path[272]; /* "/dev/snd/" and a name of at most 255 */
        snprintf(path, sizeof path, "/dev/snd/%s", e->d_name);
        found = strncmp(e->d_name, kind, strlen(kind)) == 0 && access(path, R_OK | W_OK) == 0 &&
                depz_same_board(path, port);
        if (found) depz_strlcpy(out, path, cap);
    }
    closedir(d);
    return found;
}

void depz_usable_port(char *port)
{
    char path[256];
    if (!port || access(port, R_OK | W_OK) == 0 || errno != EACCES) return;
    if (find_midi(port, "umpC", path, sizeof path) || find_midi(port, "midiC", path, sizeof path))
        depz_strlcpy(port, path, sizeof path);
}

int depz_port_link_open(const char *port, depz_link **out)
{
    return is_midi_path(port) ? open_midi(port, out) : depz_serial_link_open(port, out);
}

#endif /* __linux__ */
