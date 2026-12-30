"""A board over USB MIDI on Linux, through the kernel's own device files (contract 17).

A user outside the group `dialout` may not open the serial port, but whoever
sits at the computer may open MIDI devices. `/dev/snd/umpC*D*` (MIDI 2.0, kernel
6.5 or newer) takes Mixed Data Sets, `/dev/snd/midiC*D*` System Exclusive.
"""

from __future__ import annotations

import glob
import os
import select
import struct
import sys
import threading
import time
from collections.abc import Iterator

from ..errors import DepzError, DeviceLostError, LinkClosedError
from .link import Link

DATA, OPEN, CLOSE, BUSY, ACK = 1, 2, 3, 4, 5
CHUNK = 512  # bytes of the stream in one message to the board
#: DATA messages the board may have on the way. The kernel keeps 4096 bytes for a reader and drops
#: the rest: a System Exclusive takes at most 96 there, a Mixed Data Set up to 1936.
WINDOW_SYSEX, WINDOW_MDS = 32, 2
_DRAIN = 0x40045731  # SNDRV_RAWMIDI_IOCTL_DRAIN, of the output
_OPEN_TIMEOUT = 2.0
_OPEN_AGAIN = 0.5
_WRITE_TIMEOUT = 2.0

_HEAD = b"\x7d\x44\x5a"  # the "development" manufacturer id, "DZ"
_SET_HEAD = (0x0001_0001, 0x007D_0000, 0x445A_0000)
_WORDS = (1, 1, 1, 2, 2, 4, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4)  # of a UMP, by message type


def encode_sysex(kind: int, data: bytes = b"") -> bytes:
    """One message as System Exclusive: every 7 bytes as a byte of their high bits and their low 7 bits."""
    out = bytearray(b"\xf0" + _HEAD)
    out.append(kind)
    for i in range(0, len(data), 7):
        group = data[i : i + 7]
        out.append(sum((b >> 7) << k for k, b in enumerate(group)))
        out += bytes(b & 0x7F for b in group)
    out.append(0xF7)
    return bytes(out)


def encode_mds(kind: int, data: bytes = b"") -> bytes:
    """One message as a Mixed Data Set, its words in the machine's byte order; at most 65519 bytes of data."""
    words = [0x5080_0000 | len(data) + 16, *_SET_HEAD]
    words[3] |= kind
    for i in range(0, len(data), 14):
        words += struct.unpack(">4I", b"\x50\x90" + data[i : i + 14].ljust(14, b"\0"))
    return struct.pack(f"={len(words)}I", *words)


class SysexDecoder:
    """The messages in a MIDI 1.0 byte stream, in pieces of any size."""

    def __init__(self) -> None:
        self._body: bytearray | None = None

    def feed(self, chunk: bytes) -> Iterator[tuple[int, bytes]]:
        for b in chunk:
            if b == 0xF0:
                self._body = bytearray()
            elif b >= 0xF8:
                continue  # real-time messages may stand inside a System Exclusive
            elif b == 0xF7:
                body, self._body = self._body, None
                if body and len(body) > 3 and body.startswith(_HEAD):
                    yield body[3], self._unpack(bytes(body[4:]))
            elif b & 0x80:
                self._body = None
            elif self._body is not None:
                self._body.append(b)

    @staticmethod
    def _unpack(packed: bytes) -> bytes:
        out = bytearray()
        for i in range(0, len(packed), 8):
            high = packed[i]
            out += bytes(b | (high >> k & 1) << 7 for k, b in enumerate(packed[i + 1 : i + 8]))
        return bytes(out)


class MdsDecoder:
    """The messages in a stream of Universal MIDI Packets, in pieces of any size."""

    def __init__(self) -> None:
        self._left = b""
        self._id = self._kind = self._size = 0
        self._data: bytearray | None = None

    def feed(self, chunk: bytes) -> Iterator[tuple[int, bytes]]:
        raw = self._left + chunk
        n = len(raw) // 4
        words = struct.unpack_from(f"={n}I", raw)
        at = 0
        while at < n:
            size = _WORDS[words[at] >> 28]
            if at + size > n:
                break
            if words[at] >> 28 == 5:
                self._packet(words[at : at + 4])
                if self._data is not None and len(self._data) == self._size:
                    data, self._data = self._data, None
                    yield self._kind, bytes(data)
            at += size
        self._left = raw[4 * at :]

    def _packet(self, w: tuple[int, ...]) -> None:
        status, set_id = w[0] >> 20 & 15, w[0] >> 16 & 15
        if status == 8:
            size = (w[0] & 0xFFFF) - 16  # it counts the header
            ours = size >= 0 and w[1:3] == _SET_HEAD[:2] and w[3] & 0xFFFF_FF00 == _SET_HEAD[2]
            self._data = bytearray() if ours else None
            self._id, self._kind, self._size = set_id, w[3] & 0xFF, size
        elif status == 9 and self._data is not None and set_id == self._id:
            self._data += struct.pack(">4I", *w)[2 : 2 + min(14, self._size - len(self._data))]


class MidiLink(Link):
    """A session with the board behind one of the kernel's MIDI files.

    While a program has the board's serial port open it refuses the session,
    and a program that opens the serial port ends it.
    """

    def __init__(self, path: str):
        self._path = path
        ump = os.path.basename(os.path.realpath(path)).startswith("ump")
        self._encode = encode_mds if ump else encode_sysex
        self._window = WINDOW_MDS if ump else WINDOW_SYSEX
        self._decoder = MdsDecoder() if ump else SysexDecoder()
        self._received = self._acked = 0  # DATA messages, modulo 256
        self._early = b""  # data that came with the answer to OPEN
        self._closed = False
        self._rx_lock = threading.Lock()  # held while the file is read: close() waits for it
        self._tx_lock = threading.Lock()
        try:
            self._fd = os.open(path, os.O_RDWR | os.O_NONBLOCK | os.O_CLOEXEC)
        except OSError as exc:
            raise DeviceLostError(f"cannot open {path}: {exc.strerror}") from exc
        try:
            self._start()
        except BaseException:
            self._closed = True
            os.close(self._fd)
            raise

    def _start(self) -> None:
        end = time.monotonic() + _OPEN_TIMEOUT
        while time.monotonic() < end:
            self._send(OPEN, bytes((self._window,)))
            again = time.monotonic() + _OPEN_AGAIN
            while (left := again - time.monotonic()) > 0:
                messages = list(self._messages(left))
                for i, (kind, _) in enumerate(messages):
                    if kind == BUSY:
                        raise DeviceLostError(f"{self._path}: another program has the serial port of this board open")
                    if kind == OPEN:  # what came before belongs to a session somebody left open
                        self._early = self._take(messages[i + 1 :])
                        return
        raise DeviceLostError(f"{self._path}: no answer over MIDI")

    @property
    def port(self) -> str:
        return self._path

    def _messages(self, timeout: float) -> Iterator[tuple[int, bytes]]:
        poll = select.poll()
        poll.register(self._fd, select.POLLIN)
        try:
            if not poll.poll(max(0.0, timeout) * 1000):
                return iter(())
            chunk = os.read(self._fd, 4096)
        except BlockingIOError:
            return iter(())
        except OSError as exc:
            raise DeviceLostError(f"{self._path}: {exc.strerror}") from exc
        if not chunk:
            raise DeviceLostError(f"{self._path}: the board is gone")
        return self._decoder.feed(chunk)

    def _take(self, messages: list[tuple[int, bytes]]) -> bytes:
        data = bytearray()
        for kind, payload in messages:
            if kind == DATA:
                data += payload
                self._received = self._received + 1 & 0xFF
                if (self._received - self._acked & 0xFF) * 2 >= self._window:
                    self._acked = self._received
                    self._send(ACK, bytes((self._received, self._window)))
            elif kind == OPEN:  # the answer to a repeated OPEN: the board counts from zero again
                self._received = self._acked = 0
            elif kind == CLOSE:
                raise DeviceLostError(f"{self._path}: a program opened the serial port of this board")
        return bytes(data)

    def _send(self, kind: int, data: bytes = b"") -> None:
        message = memoryview(self._encode(kind, data))
        with self._tx_lock:
            if self._closed:
                raise LinkClosedError(f"{self._path} closed")
            poll = select.poll()
            poll.register(self._fd, select.POLLOUT)
            try:
                while message:
                    self._drain()
                    if not poll.poll(_WRITE_TIMEOUT * 1000):
                        raise DeviceLostError(f"{self._path}: the board takes no data")
                    try:
                        message = message[os.write(self._fd, message) :]
                    except BlockingIOError:
                        pass
            except OSError as exc:
                raise DeviceLostError(f"{self._path}: {exc.strerror}") from exc

    def _drain(self) -> None:
        """Wait until the kernel has sent what was written. It makes room in its buffer before it copies the
        data there: a USB transfer that ends in between takes the old bytes instead (contract 17 §6)."""
        import fcntl  # POSIX only

        try:
            fcntl.ioctl(self._fd, _DRAIN, struct.pack("i", 0))
        except OSError:
            pass  # no board any more: the write tells; a socket in the tests

    def read(self, timeout: float | None = None) -> bytes:
        end = None if timeout is None else time.monotonic() + timeout
        while True:
            with self._rx_lock:
                if self._closed:
                    raise LinkClosedError(f"{self._path} closed")
                if self._early:
                    data, self._early = self._early, b""
                    return data
                left = 0.05 if end is None else end - time.monotonic()
                data = self._take(list(self._messages(min(left, 0.05))))
            if data or (end is not None and time.monotonic() >= end):
                return data

    def write(self, data: bytes) -> None:
        for i in range(0, len(data), CHUNK):
            self._send(DATA, data[i : i + CHUNK])

    def close(self) -> None:
        try:
            self._send(CLOSE)
        except DepzError:
            pass
        with self._tx_lock:
            closed, self._closed = self._closed, True
        if closed:
            return
        with self._rx_lock:
            os.close(self._fd)  # waits until the last message has gone out

    @property
    def closed(self) -> bool:
        return self._closed


def is_midi_path(path: str) -> bool:
    return sys.platform == "linux" and os.path.realpath(path).startswith(("/dev/snd/umpC", "/dev/snd/midiC"))


def usb_dir(path: str) -> str | None:
    """The sysfs directory of the USB device a MIDI file or a serial port belongs to."""
    name = os.path.basename(os.path.realpath(path))
    where = os.path.realpath(f"/sys/class/{'sound' if is_midi_path(path) else 'tty'}/{name}")
    while len(where) > 1:
        if os.path.exists(f"{where}/idVendor"):
            return where
        where = os.path.dirname(where)
    return None


def usable_port(port: str) -> str:
    """`port`, or — when it is a serial port this user may not open — the MIDI file of the same
    board (MIDI 2.0 before 1.0), if there is one this user may open. For the ports discovery finds;
    a port the program names is opened as it is."""
    if sys.platform != "linux" or not os.path.exists(port) or os.access(port, os.R_OK | os.W_OK):
        return port
    return midi_file(port) or port


def midi_file(port: str) -> str | None:
    """A MIDI file of the board behind the serial port `port` that this user may open, MIDI 2.0 before 1.0."""
    usb = usb_dir(port)
    for kind in ("ump", "midi"):
        for found in sorted(glob.glob(f"{usb}/*/sound/card*/{kind}C*D*")) if usb else ():
            path = f"/dev/snd/{os.path.basename(found)}"
            if os.access(path, os.R_OK | os.W_OK):
                return path
    return None
