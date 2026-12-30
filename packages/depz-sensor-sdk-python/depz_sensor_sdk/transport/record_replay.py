"""`.depzrec` capture and replay links (contracts/08_RECORDING_FORMAT.md)."""

from __future__ import annotations

import json
import threading
import time
from pathlib import Path
from typing import IO, Any, Callable

from .._jsonl import dump_line, is_blank, json_object, split_lines
from .._waits import wait_limit
from ..errors import LinkClosedError, ReplayMismatchError
from .link import Link

SCHEMA = "depz.rec/1"


#: The three values of a "sync" line, in the order `HostClock.synced` takes them.
_SYNC_KEYS = ("offset_us", "rtt_us", "host_us")
_SYNC_LIMIT = 2**53


def _sync_int(v: Any) -> bool:
    return isinstance(v, int) and not isinstance(v, bool) and -_SYNC_LIMIT < v < _SYNC_LIMIT


def _event(path: str | Path, lineno: int, line: str) -> tuple[int, str, bytes, dict[str, Any]]:
    """One capture event line (contract 08) as (t_us, dir, data, the whole line)."""
    ev = json_object(path, lineno, line)
    t_us, direction, data = ev.get("t"), ev.get("dir"), ev.get("data")
    if not isinstance(t_us, int) or isinstance(t_us, bool) or t_us < 0:
        raise ValueError(f"{path}:{lineno}: 't' must be a non-negative integer, got {t_us!r}")
    if not isinstance(direction, str):
        raise ValueError(f"{path}:{lineno}: 'dir' must be a string, got {direction!r}")
    if not isinstance(data, str):
        raise ValueError(f"{path}:{lineno}: 'data' must be a hex string, got {data!r}")
    # pairs of hex digits only: bytes.fromhex alone would also skip spaces
    if len(data) % 2 or data.strip("0123456789abcdefABCDEF"):
        raise ValueError(f"{path}:{lineno}: 'data' is not hex: {data!r}")
    return t_us, direction, bytes.fromhex(data), ev


class RecordingLink(Link):
    """Wraps any Link and tees both directions into a `.depzrec` file.

    TX is journaled **before** the physical write: a fast device reply
    (hundreds of µs) can otherwise reach the reader thread and be journaled
    ahead of its own request, which breaks the causal rx-gating that
    ReplayLink relies on (contract 08).

    The automatic time syncs of a device (`time_sync="auto"`) are kept as
    `sync` lines instead of their requests, so the capture plays without them
    and its items have the same `host_time`."""

    def __init__(self, inner: Link, path: str | Path, *, header_extra: dict[str, Any] | None = None):
        self._inner = inner
        self._lock = threading.Lock()
        self._t0 = time.perf_counter_ns() // 1000 * 1000  # the clock of host_now_us
        header: dict[str, Any] = {
            "schema": SCHEMA,
            "created_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
            "host_t0_us": self._t0 // 1000,
        }
        if header_extra:
            header.update(header_extra)
        line = dump_line(header)  # before the file is touched: refused, it stays as it was
        self._file: IO[str] = open(path, "w", encoding="utf-8", newline="\n")
        self._file.write(line + "\n")

    def _stamp(self) -> int:
        return (time.perf_counter_ns() - self._t0) // 1000

    def _emit(self, direction: str, data: bytes, extra: dict[str, int] | None = None) -> None:
        if data or extra:
            with self._lock:
                if self._file.closed:  # close() raced a reader still in read()
                    return
                ev = {"t": self._stamp(), "dir": direction, "data": data.hex(), **(extra or {})}
                self._file.write(json.dumps(ev) + "\n")

    def read(self, timeout: float | None = None) -> bytes:
        data = self._inner.read(timeout)
        self._emit("rx", data)
        return data

    def write(self, data: bytes) -> None:
        self._emit("tx", data)  # journal first — see class docstring
        self._inner.write(data)

    @property
    def _live(self) -> bool:  # type: ignore[override]
        return self._inner._live

    def _write_sync(self, data: bytes) -> None:
        self._inner._write_sync(data)

    def _sync_done(self, offset_us: int, rtt_us: int, host_us: int) -> None:
        self._emit("sync", b"", dict(zip(_SYNC_KEYS, (offset_us, rtt_us, host_us))))

    def close(self) -> None:
        # The inner link first, so the reader stops reading; the journal under
        # the lock, so a chunk it already holds is never written to a closed file.
        try:
            self._inner.close()
        finally:
            with self._lock:
                self._file.close()

    @property
    def closed(self) -> bool:
        return self._inner.closed


class ReplayLink(Link):
    """Replays the `rx` side of a `.depzrec` capture **causally**: an rx event
    is served only after the host has written at least as many tx bytes as
    preceded that event in the recording. Without this gating a replay would
    deliver responses before the SDK even sends the requests.

    `strict_tx=True` additionally requires the written bytes to match the
    recorded tx stream byte-for-byte (protocol regression mode); the first
    write that differs raises `ReplayMismatchError`.
    `realtime=True` paces rx events by their recorded timestamps.

    Time syncs in the capture give the items of a device opened on it
    (`open_on_link`) the `host_time` they had, on the recording's host clock.
    """

    _live = False

    def __init__(self, path: str | Path, *, realtime: bool = False, strict_tx: bool = False):
        with open(path, encoding="utf-8", newline="") as f:  # newline="": no CR translation
            text = f.read()
        lines = split_lines(text)
        if not text:
            raise ValueError(f"{path}: empty, not a .depzrec capture (no header line)")
        self.header: dict[str, Any] = json_object(path, 1, lines[0])
        self._rx: list[tuple[int, bytes, int]] = []  # (t_us, data, tx_prefix_bytes)
        host_t0 = self.header.get("host_t0_us")
        self._host_t0_us: int | None = host_t0 if _sync_int(host_t0) else None
        # The syncs to hand to the device before the rx event of that index.
        self._syncs: dict[int, list[tuple[int, int, int]]] = {}
        self._on_sync: Callable[[int, int, int], None] | None = None
        self._arrival_us = 0  # when the chunk served last arrived, on the recording's clock
        tx_stream = bytearray()
        for lineno, line in enumerate(lines[1:], 2):
            if is_blank(line):
                continue
            t_us, direction, data, ev = _event(path, lineno, line)
            if direction == "sync" and self._host_t0_us is not None:
                values = [ev[k] for k in _SYNC_KEYS if _sync_int(ev.get(k))]
                if len(values) == 3:
                    self._syncs.setdefault(len(self._rx), []).append((values[0], values[1], values[2]))
            if direction == "rx":
                self._rx.append((t_us, data, len(tx_stream)))
            else:
                tx_stream.extend(data)
        self._tx_stream = bytes(tx_stream)
        self._rx_idx = 0
        self._tx_written = 0
        self._realtime = realtime
        self._strict_tx = strict_tx
        self._t0 = time.perf_counter_ns()  # fine-grained on Windows too (host_now_us)
        self._cv = threading.Condition()
        self._closed = False

    @property
    def exhausted(self) -> bool:
        return self._rx_idx >= len(self._rx)

    def read(self, timeout: float | None = None) -> bytes:
        deadline = time.monotonic() + (timeout if timeout is not None else 0.05)
        with self._cv:
            while True:
                if self._closed:
                    raise LinkClosedError("replay link closed")
                # Exhausted: wait like a quiet port (until the timeout or
                # close()), else the reader loop spins a core on empty reads.
                if not self.exhausted:
                    t_ev, data, tx_prefix = self._rx[self._rx_idx]
                    if self._tx_written >= tx_prefix:
                        break
                remaining = deadline - time.monotonic()
                if remaining <= 0:
                    return b""
                self._cv.wait(wait_limit(remaining))
        if self._realtime:
            due_ns = self._t0 + t_ev * 1000
            now = time.perf_counter_ns()
            if now < due_ns:
                wait_s = (due_ns - now) / 1e9
                budget = deadline - time.monotonic()
                if wait_s > budget:
                    time.sleep(max(budget, 0))
                    return b""
                time.sleep(wait_s)
        for sync in self._syncs.get(self._rx_idx, ()):
            if self._on_sync is not None:
                self._on_sync(*sync)
        if self._host_t0_us is not None:
            self._arrival_us = self._host_t0_us + t_ev
        with self._cv:
            self._rx_idx += 1
        return data

    def write(self, data: bytes) -> None:
        with self._cv:
            if self._closed:
                raise LinkClosedError("replay link closed")
            if self._strict_tx:
                expected = self._tx_stream[self._tx_written : self._tx_written + len(data)]
                if expected != bytes(data):
                    raise ReplayMismatchError(
                        f"replay strict_tx mismatch at offset {self._tx_written}: "
                        f"expected {expected.hex()}, got {data.hex()}"
                    )
            self._tx_written += len(data)
            self._cv.notify_all()

    def close(self) -> None:
        with self._cv:
            self._closed = True
            self._cv.notify_all()

    @property
    def closed(self) -> bool:
        return self._closed
