//! A board's clock on the host's (contract 02 §5.1): pure, no device, no I/O.
//!
//! A board has no crystal: its clock runs up to some hundred ppm off the host's, and not evenly.
//! [`HostClock`] takes the results of time syncs and gives each sample its time on the host clock,
//! with how far that may be off.

use std::collections::{HashMap, VecDeque};
use std::time::Duration;

use super::common::CodecError;

/// From one automatic time sync to the next.
pub(crate) const SYNC_PERIOD: Duration = Duration::from_secs(2);
/// The round trips of the first automatic time sync, and of each later one.
pub(crate) const SYNC_SAMPLES_FIRST: usize = 5;
pub(crate) const SYNC_SAMPLES: usize = 3;

/// The rate is taken over this many syncs,
const RATE_SYNCS: usize = 7;
/// and applied this far from the last sync, at most.
const RATE_HOLD_US: i64 = 60_000_000;
/// A sync that took longer says nothing.
const LONGEST_RTT_US: i64 = 1_000_000;
pub(crate) const LONGEST_RTT: Duration = Duration::from_micros(LONGEST_RTT_US as u64);
/// How fast the uncertainty grows with the distance from the last sync.
const DRIFT_PPM: i64 = 500;
/// A sample this far before the first sync, or after its arrival, has no time.
const STRANGE_US: i64 = 5_000_000;

const US_MAX: i64 = 1 << 53;
/// Past any uptime: no such time (and no overflow below it).
const DEVICE_MAX: u64 = 1 << 62;

/// When a sample was taken, on the host clock [`host_now_us`](crate::devices::host_now_us) reads:
/// within ± `uncertainty_us` of `us`.
#[derive(Default, Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub struct HostTime {
    pub us: i64,
    pub uncertainty_us: i64,
}

#[derive(Clone, Copy)]
struct Sync {
    offset_us: i64,
    rtt_us: i64,
    host_us: i64,
}

impl Sync {
    /// Half the round trip bounds a sync's own error; the drift adds to it.
    fn uncertainty(&self, distance_us: i64) -> i64 {
        let per = 1_000_000 / DRIFT_PPM;
        (self.rtt_us + 1) / 2 + (distance_us + per - 1) / per
    }
}

fn check_us(v: i64) -> Result<(), CodecError> {
    if -US_MAX < v && v < US_MAX {
        Ok(())
    } else {
        Err(CodecError("a host clock value must be within ±2^53 µs"))
    }
}

/// The time syncs of one board as a clock: the offset of the last one, carried on at the rate the
/// last few offsets moved at. A device opened with
/// [`TimeSyncMode::Auto`](crate::devices::TimeSyncMode) keeps one by itself.
#[derive(Default, Clone)]
pub struct HostClock {
    syncs: VecDeque<Sync>,
    /// Host time of the first sync of this clock.
    started_us: i64,
    /// Per stream: the last time given.
    last_us: HashMap<u8, i64>,
}

impl HostClock {
    pub fn new() -> HostClock {
        HostClock::default()
    }

    /// Take a time sync: at `host_us` the board's clock was `offset_us` ahead, measured over a round
    /// trip of `rtt_us`. One that knows less than the clock does already (a round trip slowed by a
    /// busy link) is left out; one whose offset moved further than any clock drifts (over 1 %)
    /// starts the clock anew. A value outside ±2^53 is refused, the clock unchanged.
    pub fn synced(&mut self, offset_us: i64, rtt_us: i64, host_us: i64) -> Result<(), CodecError> {
        check_us(offset_us)?;
        check_us(rtt_us)?;
        check_us(host_us)?;
        let rtt_us = rtt_us.max(0); // a coarse host clock may measure less than nothing
        if rtt_us > LONGEST_RTT_US {
            return Ok(());
        }
        if let Some(last) = self.syncs.back() {
            let elapsed = host_us - last.host_us;
            let moved = (offset_us - last.offset_us).abs();
            if elapsed <= 0 || moved > elapsed / 100 + (rtt_us + last.rtt_us) / 2 {
                self.syncs.clear();
            } else if (rtt_us + 1) / 2 > last.uncertainty(elapsed) {
                return Ok(());
            }
        }
        if self.syncs.is_empty() {
            self.started_us = host_us;
        }
        self.syncs.push_back(Sync {
            offset_us,
            rtt_us,
            host_us,
        });
        while self.syncs.len() > RATE_SYNCS || host_us - self.syncs[0].host_us > RATE_HOLD_US {
            self.syncs.pop_front();
        }
        Ok(())
    }

    /// Forget every sync: the board's clock starts again.
    pub fn restart(&mut self) {
        self.syncs.clear();
    }

    /// The host time of the board's `device_us`; `None` before the first sync, and for a value no
    /// board's clock reaches (2^62 µs).
    pub fn to_host_us(&self, device_us: u64) -> Option<i64> {
        let (first, last) = (self.syncs.front()?, self.syncs.back()?);
        if device_us >= DEVICE_MAX {
            return None;
        }
        let mut at = device_us as i64 - last.offset_us;
        if last.host_us > first.host_us {
            let since = (at - last.host_us).clamp(-RATE_HOLD_US, RATE_HOLD_US);
            // The kept offsets are at most 1 % of 60 s and six round trips of 1 s apart (`synced`):
            // the product stays under 2^49.
            at -= (last.offset_us - first.offset_us) * since / (last.host_us - first.host_us);
        }
        Some(at)
    }

    /// The time of a sample the board stamped `device_us` and that is here at `now_us`: never after
    /// `now_us`, never before the one given before on the same `stream`. `None` before the first
    /// sync, and for a time that cannot be this clock's. A `now_us` outside ±2^53 is refused.
    pub fn host_time(
        &mut self,
        device_us: u64,
        now_us: i64,
        stream: u8,
    ) -> Result<Option<HostTime>, CodecError> {
        check_us(now_us)?;
        let (Some(at), Some(last)) = (self.to_host_us(device_us), self.syncs.back()) else {
            return Ok(None);
        };
        if at < self.started_us - STRANGE_US || at > now_us + STRANGE_US {
            return Ok(None);
        }
        let given = self.last_us.entry(stream).or_insert(i64::MIN);
        let us = at.max(*given).min(now_us);
        *given = us.max(*given);
        Ok(Some(HostTime {
            us,
            uncertainty_us: last.uncertainty((at - last.host_us).abs()) + (us - at).abs(),
        }))
    }
}
