"""A board's clock on the host's (contract 02 §5.1): pure, no device, no I/O.

A board has no crystal: its clock runs up to some hundred ppm off the host's,
and not evenly. `HostClock` takes the time syncs of `sync_time` and gives each
sample its time on the host clock, with how far that may be off.
"""

from __future__ import annotations

from collections import deque
from dataclasses import dataclass

from ._wire import check_uint

#: Seconds from one automatic time sync to the next, the round trips of the
#: first one and of each later one (contract 02 §5.1).
SYNC_PERIOD_S = 2.0
SYNC_SAMPLES_FIRST = 5
SYNC_SAMPLES = 3

RATE_SYNCS = 7  #: the rate is taken over this many syncs
RATE_HOLD_US = 60_000_000  #: and applied this far from the last sync, at most
LONGEST_RTT_US = 1_000_000  #: a sync that took longer says nothing
DRIFT_PPM = 500  #: how fast the uncertainty grows with the distance from the last sync
STRANGE_US = 5_000_000  #: a sample this far before the first sync, or after its arrival, has no time

_US_MAX = 2**53
_DEVICE_MAX = 2**62  # past any uptime: no such time (and int64 arithmetic elsewhere)


@dataclass(frozen=True, kw_only=True)
class HostTime:
    """When a sample was taken, on the host clock `host_now_us()` reads."""

    us: int
    uncertainty_us: int  # the sample was taken within ± this of `us`


@dataclass(frozen=True)
class _Sync:
    offset_us: int
    rtt_us: int
    host_us: int


def _check_us(name: str, v: int) -> None:
    if not -_US_MAX < v < _US_MAX:
        raise ValueError(f"{name}: {v} is not a time in µs")


def _div(a: int, b: int) -> int:
    """a / b toward zero (b > 0), as every SDK divides."""
    return a // b if a >= 0 else -(-a // b)


class HostClock:
    """The time syncs of one board as a clock: the offset of the last one,
    carried on at the rate the last `RATE_SYNCS` offsets moved at."""

    def __init__(self) -> None:
        self._syncs: deque[_Sync] = deque()
        self._started_us = 0  # host time of the first sync of this clock
        self._last_us: dict[int, int] = {}  # per stream: the last time given

    def synced(self, offset_us: int, rtt_us: int, host_us: int) -> None:
        """Take a time sync: at `host_us` the board's clock was `offset_us`
        ahead, measured over a round trip of `rtt_us`.

        One that knows less than the clock does already (a round trip slowed
        by a busy link) is left out; one whose offset moved further than any
        clock drifts (over 1 %) starts the clock anew."""
        _check_us("offset_us", offset_us)
        _check_us("rtt_us", rtt_us)
        _check_us("host_us", host_us)
        rtt_us = max(rtt_us, 0)  # a coarse host clock may measure less than nothing
        if rtt_us > LONGEST_RTT_US:
            return
        if self._syncs:
            last = self._syncs[-1]
            elapsed = host_us - last.host_us
            moved = abs(offset_us - last.offset_us)
            if elapsed <= 0 or moved > elapsed // 100 + (rtt_us + last.rtt_us) // 2:
                self._syncs.clear()
            elif (rtt_us + 1) // 2 > self._uncertainty(last, elapsed):
                return
        if not self._syncs:
            self._started_us = host_us
        self._syncs.append(_Sync(offset_us, rtt_us, host_us))
        while len(self._syncs) > RATE_SYNCS or host_us - self._syncs[0].host_us > RATE_HOLD_US:
            self._syncs.popleft()

    def restart(self) -> None:
        """Forget every sync: the board's clock starts again."""
        self._syncs.clear()

    def to_host_us(self, device_us: int) -> int | None:
        """The host time of the board's `device_us`; None before the first sync,
        and for a value no board's clock reaches (2^62 µs)."""
        check_uint("device_us", device_us, 64)
        if not self._syncs or device_us >= _DEVICE_MAX:
            return None
        first, last = self._syncs[0], self._syncs[-1]
        at = device_us - last.offset_us
        if last.host_us > first.host_us:
            since = max(-RATE_HOLD_US, min(at - last.host_us, RATE_HOLD_US))
            at -= _div((last.offset_us - first.offset_us) * since, last.host_us - first.host_us)
        return at

    def host_time(self, device_us: int, now_us: int, stream: int = 0) -> HostTime | None:
        """The time of a sample the board stamped `device_us` and that is here
        at `now_us`: never after `now_us`, never before the one given before on
        the same `stream`. None before the first sync, and for a time that
        cannot be this clock's."""
        check_uint("stream", stream, 8)
        _check_us("now_us", now_us)
        at = self.to_host_us(device_us)
        if at is None or at < self._started_us - STRANGE_US or at > now_us + STRANGE_US:
            return None
        us = min(max(at, self._last_us.get(stream, at)), now_us)
        self._last_us[stream] = max(us, self._last_us.get(stream, us))
        last = self._syncs[-1]
        return HostTime(
            us=us, uncertainty_us=self._uncertainty(last, abs(at - last.host_us)) + abs(us - at)
        )

    @staticmethod
    def _uncertainty(last: _Sync, distance_us: int) -> int:
        """Half the round trip bounds a sync's own error; the drift adds to it."""
        per = 1_000_000 // DRIFT_PPM
        return (last.rtt_us + 1) // 2 + (distance_us + per - 1) // per
