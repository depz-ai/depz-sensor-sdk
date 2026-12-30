//! The device's side of host time (contract 07 §3 "Host time"): the board's clock as the stream
//! handlers read it, and what the SDK's own links tell a device about time syncs.

use std::sync::atomic::{AtomicBool, AtomicI64, AtomicU64, Ordering};
use std::sync::{Mutex, MutexGuard, PoisonError};
use std::time::Duration;

use super::device::{host_now_us, TimeSync};
use super::error::Result;
use crate::protocol::common::CodecError;
use crate::protocol::host_clock::{HostClock, HostTime, SYNC_PERIOD};

/// What a recording or replay link does about time syncs (contract 08 "Time syncs"):
/// [`Link::sync_link`](super::Link::sync_link). A program's own link has nothing to do here.
pub trait SyncLink {
    /// False on a replay: there is no board to ask.
    fn live(&self) -> bool;

    /// Write the request of a sync whose result `sync_done` gets.
    fn write_sync(&self, data: &[u8]) -> Result<()>;

    /// The result of that sync.
    fn sync_done(&self, _sync: &TimeSync) {}

    /// A replay: the capture's syncs up to the chunk `read` returned last, each once, and when that
    /// chunk arrived on the recording's clock.
    fn replayed(&self) -> Option<(Vec<TimeSync>, i64)> {
        None
    }
}

/// The board's clock, shared by the device and its stream handlers.
pub(crate) struct HostTimer {
    auto: AtomicBool,
    clock: Mutex<HostClock>,
    replay: AtomicBool,
    arrival_us: AtomicI64, // a replay: when the chunk served last arrived
}

impl HostTimer {
    /// Manual until the probe has shown an application (contract 07 §3).
    pub(crate) fn new() -> HostTimer {
        HostTimer {
            auto: AtomicBool::new(false),
            clock: Mutex::new(HostClock::new()),
            replay: AtomicBool::new(false),
            arrival_us: AtomicI64::new(0),
        }
    }

    pub(crate) fn auto(&self) -> bool {
        self.auto.load(Ordering::SeqCst)
    }

    pub(crate) fn set_auto(&self, auto: bool) {
        self.auto.store(auto, Ordering::SeqCst);
    }

    fn clock(&self) -> MutexGuard<'_, HostClock> {
        self.clock.lock().unwrap_or_else(PoisonError::into_inner)
    }

    pub(crate) fn synced(&self, s: &TimeSync) -> std::result::Result<(), CodecError> {
        self.clock()
            .synced(s.offset_us, s.rtt_us, s.synced_at_host_us)
    }

    pub(crate) fn restart(&self) {
        self.clock().restart();
    }

    pub(crate) fn to_host_us(&self, device_us: u64) -> Option<i64> {
        self.clock().to_host_us(device_us)
    }

    /// On the reader thread, after each read of a replay.
    pub(crate) fn replayed(&self, syncs: &[TimeSync], arrival_us: i64) {
        self.replay.store(true, Ordering::SeqCst);
        for s in syncs {
            let _ = self.synced(s); // the link has checked the range
        }
        self.arrival_us.store(arrival_us, Ordering::SeqCst);
    }

    /// When a sample the board stamped `device_us` was taken (it has just arrived); `stream` as in
    /// [`HostClock::host_time`].
    pub(crate) fn host_time(&self, device_us: impl TryInto<u64>, stream: u8) -> Option<HostTime> {
        if !self.auto() {
            return None;
        }
        let device_us = device_us.try_into().ok()?;
        let mut clock = self.clock();
        // under the lock: a time never lies after the arrival of a later sample
        let now = if self.replay.load(Ordering::SeqCst) {
            self.arrival_us.load(Ordering::SeqCst)
        } else {
            host_now_us()
        };
        clock.host_time(device_us, now, stream).ok()?
    }
}

/// From one automatic sync to the next, µs; shorter in the crate's own tests.
static PERIOD_US: AtomicU64 = AtomicU64::new(SYNC_PERIOD.as_micros() as u64);

pub(crate) fn sync_period() -> Duration {
    Duration::from_micros(PERIOD_US.load(Ordering::Relaxed))
}

pub fn set_sync_period(period: Duration) {
    PERIOD_US.store(period.as_micros() as u64, Ordering::Relaxed);
}
