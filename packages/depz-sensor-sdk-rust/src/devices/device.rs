//! A connection to one DEPZ device in application mode (contracts 02, 07): the reader thread,
//! replies correlated to requests by echoed opcode, events, and the common commands.

use std::any::Any;
use std::collections::HashMap;
use std::panic::{catch_unwind, AssertUnwindSafe};
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::mpsc::{sync_channel, SyncSender};
use std::sync::{Arc, Condvar, Mutex, MutexGuard, OnceLock, PoisonError, RwLock, Weak};
use std::thread::{JoinHandle, ThreadId};
use std::time::Duration;

use super::error::{DepzError, Result};
use super::host_time::{sync_period, HostTimer};
use super::link::{hex_encode, Link};
use super::serial::open_link;
use super::stream::Stream;
use crate::framing::{build_packet, CrcType, Event, Packet, PacketParser};
use crate::protocol::common::{
    self, Cmd, Rpt, SequenceErrorReport, Status, StatusReport, SyncPinConfig, SyncTimeReport,
    TemperatureReport, TextReport,
};
use crate::protocol::host_clock::{LONGEST_RTT, SYNC_SAMPLES, SYNC_SAMPLES_FIRST};
use crate::protocol::identity::{parse_software_name, Identity, Mode};
use crate::tmf8829::Tmf8829Event;

/// The default request timeout, 200 ms (contract 07 §3).
pub const DEFAULT_TIMEOUT: Duration = Duration::from_millis(200);

const READ_SLICE: Duration = Duration::from_millis(50);

/// Something the device or the link reports outside any request (contract 07 §4).
#[derive(Debug, Clone, PartialEq)]
#[non_exhaustive]
pub enum DeviceEvent {
    /// The board saw a gap in host TX (RPT_SEQUENCE_ERROR); `reported_by_device` is always true.
    SequenceError {
        expected_seq: u8,
        received_seq: u8,
        reported_by_device: bool,
    },
    /// The host saw a gap in the board's packets (contract 01 §5 step 5): the packet still
    /// arrives, `missed` = (received − expected) mod 256 did not. Counted in `seq_gaps`.
    SeqGap {
        expected_seq: u8,
        received_seq: u8,
        missed: u8,
    },
    /// A frame whose payload CRC failed (dropped).
    LinkCrcError { cmd: u8, seq: u8 },
    /// Bytes discarded while hunting for a frame.
    Trash(Vec<u8>),
    /// RPT_STATUS not answering a request in flight.
    UnsolicitedStatus(u8),
    /// RPT_TEXT outside a request, or an unrouted report (`text` is then its payload in hex).
    Text { cmd: u8, text: String },
    /// The MCU temperature the board pushed.
    Temperature { timestamp_us: u64, celsius: f64 },
    /// The link dropped or the reader stopped.
    Disconnected(String),
    /// A TMF8829 `RPT_TMF_EVENT` that is not an expected stop artefact: a MOTION / PROXIMITY
    /// interrupt (code 0) or a refused frame header (code 1 — the sensor is lost, run
    /// [`Tmf8829Device::init`](super::Tmf8829Device::init) again).
    Tmf8829Interrupt(Tmf8829Event),
}

/// Link counters (a snapshot).
#[derive(Debug, Clone, Default, PartialEq, Eq)]
#[non_exhaustive]
pub struct LinkStats {
    pub tx_packets: u64,
    pub tx_bytes: u64,
    pub rx_packets: u64,
    pub rx_bytes: u64,
    pub crc_errors: u64,
    pub header_errors: u64,
    pub trash_bytes: u64,
    pub seq_gaps: u64,
    pub device_seq_errors: u64,
    /// Callbacks that panicked on the reader thread (contract 07 §3).
    pub callback_errors: u64,
    /// Reports whose handler panicked: the packet was dropped (contract 07 §3).
    pub report_errors: u64,
}

/// Result of [`DepzDevice::sync_time`]: device clock − host clock, the round trip of the kept
/// sample, and when (host µs) it was taken.
#[derive(Default, Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub struct TimeSync {
    pub offset_us: i64,
    pub rtt_us: i64,
    pub synced_at_host_us: i64,
}

/// Who keeps the board's clock on the host's (contract 07 §3 "Host time"): the `time_sync` option
/// of [`open_device`](super::open_device) and [`open_on_link_with`](super::open_on_link_with).
#[derive(Default, Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum TimeSyncMode {
    /// The SDK syncs at the opening and every 2 s; every sample has a `host_time`.
    #[default]
    Auto,
    /// Nothing the program did not ask for is sent; `host_time` is `None`. Call
    /// [`DepzDevice::sync_time`] and [`DepzDevice::to_host_time_us`] yourself.
    Manual,
}

/// The host clock in µs — the host side of all time-sync math, and a clock other programs on the
/// computer can read too: `CLOCK_MONOTONIC` on Linux and Android, `QueryPerformanceCounter` on
/// Windows, `mach_absolute_time` (`CLOCK_UPTIME_RAW`) on macOS (contract 02 §5).
pub fn host_now_us() -> i64 {
    os_clock_us()
}

#[cfg(unix)]
fn os_clock_us() -> i64 {
    #[cfg(target_vendor = "apple")]
    const CLOCK: libc::clockid_t = libc::CLOCK_UPTIME_RAW;
    #[cfg(not(target_vendor = "apple"))]
    const CLOCK: libc::clockid_t = libc::CLOCK_MONOTONIC;
    let mut t = libc::timespec {
        tv_sec: 0,
        tv_nsec: 0,
    };
    // SAFETY: `t` is a valid timespec to write to.
    let r = unsafe { libc::clock_gettime(CLOCK, &mut t) };
    assert_eq!(r, 0, "clock_gettime"); // only an unknown clock id fails
    #[allow(clippy::unnecessary_cast)] // i32 on 32-bit targets
    let (s, ns) = (t.tv_sec as i64, t.tv_nsec as i64);
    s * 1_000_000 + ns / 1000
}

#[cfg(windows)]
fn os_clock_us() -> i64 {
    use windows_sys::Win32::System::Performance::{
        QueryPerformanceCounter, QueryPerformanceFrequency,
    };
    let (mut ticks, mut hz) = (0i64, 0i64);
    // SAFETY: both write one i64; neither fails on Windows XP and later.
    unsafe {
        QueryPerformanceFrequency(&mut hz);
        QueryPerformanceCounter(&mut ticks);
    }
    // whole seconds apart, so that no product overflows
    ticks / hz * 1_000_000 + ticks % hz * 1_000_000 / hz
}

/// Routes the streaming reports of a sensor class (runs on the reader thread: keep it short).
pub trait ReportHandler: Send + Sync {
    /// Return true when the packet was consumed.
    fn handle_report(&self, packet: &Packet) -> bool;

    /// The reader stopped: end the class's streams and every wait of its own. `lost` is the
    /// cause when the reader ended on its own (the device is lost), `None` after `close()`
    /// (contract 07 §3: a wait in flight fails with the device-lost / closed error at once).
    fn reader_stopped(&self, _lost: Option<&str>) {}
}

type AnyBox = Box<dyn Any + Send>;
type ErasedMatcher = Box<dyn Fn(&Packet) -> Option<Result<AnyBox>> + Send>;

struct Pending {
    // Shared so the reader can run it with `pending` unlocked; only the reader ever locks it.
    matcher: Option<Arc<Mutex<ErasedMatcher>>>,
    ok_completes: bool,
    done: SyncSender<Result<Option<AnyBox>>>,
}

struct Tx {
    seq: u8,
}

pub(crate) struct Core {
    link: Box<dyn Link>,
    stats: Mutex<LinkStats>,
    callback_errors: Arc<AtomicU64>,
    pub(crate) events: Stream<DeviceEvent>,
    timeout: Mutex<Duration>,
    tx_crc: Mutex<CrcType>,
    time_sync: Mutex<Option<TimeSync>>,
    timer: Arc<HostTimer>,
    /// One sync at a time, none during a reset.
    sync_lock: Mutex<()>,
    /// No automatic sync begins once this is true.
    sync_stop: (Mutex<bool>, Condvar),
    sync_thread: Mutex<Option<JoinHandle<()>>>,
    tx: Mutex<Tx>,
    pending: Mutex<HashMap<u8, Pending>>,
    handler: RwLock<Option<Arc<dyn ReportHandler>>>,
    closing: AtomicBool,
    /// Set when the reader ended on its own (not by close()): every later request fails with it.
    lost: Mutex<Option<String>>, // set first: requests fail with it at once
    lost_closed: AtomicBool, // set once the lost device's link close was tried
    reader: Mutex<Option<JoinHandle<()>>>,
    reader_id: OnceLock<ThreadId>,
}

fn better(best: TimeSync, sync: TimeSync) -> TimeSync {
    if sync.rtt_us < best.rtt_us {
        sync
    } else {
        best
    }
}

/// Lock `m` even if a panic poisoned it: a panic on the reader must never turn into a panic in a
/// caller's thread (contract 07 §3). Every critical section below leaves its data consistent.
fn relock<T: ?Sized>(m: &Mutex<T>) -> MutexGuard<'_, T> {
    m.lock().unwrap_or_else(PoisonError::into_inner)
}

/// What a caught panic said, for the error it becomes.
fn panic_message(p: &(dyn Any + Send)) -> String {
    if let Some(s) = p.downcast_ref::<&str>() {
        (*s).to_string()
    } else if let Some(s) = p.downcast_ref::<String>() {
        s.clone()
    } else {
        "a panic".into()
    }
}

/// A connection to one DEPZ device in application mode (contracts 02, 07): a reader thread, replies
/// correlated to requests by echoed opcode (one request in flight per opcode), events, and the common
/// commands. Sensor classes wrap it (and deref to it). Requests block the calling thread up to
/// [`DepzDevice::timeout`] (default 200 ms). Callbacks run on the reader thread: keep them short,
/// never block, never close the device from one. Dropping the device closes the link.
pub struct DepzDevice {
    pub(crate) core: Arc<Core>,
}

impl DepzDevice {
    /// Open a connection on any link; the device owns it and closes it. `timeout` `None`: 200 ms.
    pub fn new(link: impl Link + 'static, timeout: Option<Duration>) -> DepzDevice {
        let callback_errors = Arc::new(AtomicU64::new(0));
        let core = Arc::new(Core {
            link: Box::new(link),
            stats: Mutex::new(LinkStats::default()),
            events: Stream::new(callback_errors.clone(), None),
            callback_errors,
            timeout: Mutex::new(timeout.unwrap_or(DEFAULT_TIMEOUT)),
            tx_crc: Mutex::new(CrcType::None),
            time_sync: Mutex::new(None),
            timer: Arc::new(HostTimer::new()),
            sync_lock: Mutex::new(()),
            sync_stop: (Mutex::new(false), Condvar::new()),
            sync_thread: Mutex::new(None),
            tx: Mutex::new(Tx { seq: 0 }),
            pending: Mutex::new(HashMap::new()),
            handler: RwLock::new(None),
            closing: AtomicBool::new(false),
            lost: Mutex::new(None),
            lost_closed: AtomicBool::new(false),
            reader: Mutex::new(None),
            reader_id: OnceLock::new(),
        });
        let rc = core.clone();
        let handle = std::thread::Builder::new()
            .name(format!("depz-reader-{}", core.link.name()))
            .spawn(move || reader_loop(rc))
            .expect("spawn the reader thread");
        let _ = core.reader_id.set(handle.thread().id());
        *core.reader.lock().unwrap() = Some(handle);
        DepzDevice { core }
    }

    /// Open a plain connection on the serial port `port` ([`SerialPortLink`](crate::devices::SerialPortLink)): the common
    /// commands, no sensor class. On Linux the path of a MIDI file
    /// (`/dev/snd/umpC2D0`, `/dev/snd/midiC2D1`) opens the board over USB MIDI. `timeout` `None`: 200 ms. [`DepzError::DeviceLost`] when the port
    /// does not open.
    pub fn open(port: &str, timeout: Option<Duration>) -> Result<DepzDevice> {
        Ok(DepzDevice::new(open_link(port)?, timeout))
    }

    /// Route this connection's streaming reports to a sensor class (one handler; the last wins).
    /// The reader ends the handler's streams when it stops; a handler set after that is ended
    /// here, so a wait on its streams fails at once instead of hanging (contract 07 §3).
    pub(crate) fn set_report_handler(&self, handler: Arc<dyn ReportHandler>) {
        *self.core.handler.write().unwrap() = Some(handler.clone());
        if self.is_closed() {
            handler.reader_stopped(relock(&self.core.lost).as_deref());
        }
    }

    // ── lifecycle ────────────────────────────────────────────────────────────

    /// The link's name: the port path, or what the link wraps.
    pub fn port(&self) -> String {
        self.core.link.name()
    }

    pub fn is_closed(&self) -> bool {
        // A reader that ended marks the device closed even if closing its link failed — but only
        // after that close was tried, so is_closed() never shows an open link.
        self.core.link.is_closed() || self.core.lost_closed.load(Ordering::SeqCst)
    }

    /// What every request of a lost or closed device returns (contract 07 §3): the device-lost error
    /// after a loss, the closed one after `close()`. A sensor class calls it before a guard of its own
    /// state — "stop the stream first" — so that a board unplugged while it streamed says it is lost,
    /// not that it still streams.
    pub(crate) fn require_open(&self) -> Result<()> {
        self.core.check_open()
    }

    /// The message of the loss that ended this device (with its cause), or `None`: still open, or
    /// ended by the program's own `close()` (contract 07 §3).
    pub fn lost(&self) -> Option<String> {
        relock(&self.core.lost).clone()
    }

    /// The timeout of requests that take none of their own.
    pub fn timeout(&self) -> Duration {
        *self.core.timeout.lock().unwrap()
    }

    pub fn set_timeout(&self, timeout: Duration) -> Result<()> {
        if timeout.is_zero() {
            return Err(DepzError::InvalidArgument(
                "timeout must be positive".into(),
            ));
        }
        *self.core.timeout.lock().unwrap() = timeout;
        Ok(())
    }

    /// The payload CRC the host puts on its packets (contract 01).
    pub fn tx_crc_type(&self) -> CrcType {
        *self.core.tx_crc.lock().unwrap()
    }

    pub fn set_tx_crc_type(&self, crc: CrcType) {
        *self.core.tx_crc.lock().unwrap() = crc;
    }

    pub fn stats(&self) -> LinkStats {
        let mut s = relock(&self.core.stats).clone();
        s.callback_errors = self.core.callback_errors.load(Ordering::Relaxed);
        s
    }

    /// A stream of this device's for a sensor class: its panicking callbacks count in
    /// [`LinkStats::callback_errors`], its `next` waits for the report `what`.
    pub(crate) fn stream<T: Clone + Send + 'static>(&self, what: u8) -> Stream<T> {
        Stream::new(self.core.callback_errors.clone(), Some(what))
    }

    /// Close the link and stop the reader; pending requests and streams end. Dropping does the same.
    pub fn close(&self) {
        self.core.closing.store(true, Ordering::SeqCst);
        self.core.stop_sync();
        self.core.link.close();
        let handle = self.core.reader.lock().unwrap().take();
        if let Some(h) = handle {
            if h.thread().id() != std::thread::current().id() {
                let _ = h.join();
            }
        }
        // From a callback the sync ends soon after: its request in flight fails once the callback
        // has returned.
        if self.core.reader_id.get() != Some(&std::thread::current().id()) {
            let sync = relock(&self.core.sync_thread).take();
            if let Some(h) = sync.filter(|h| h.thread().id() != std::thread::current().id()) {
                let _ = h.join();
            }
        }
    }

    // ── events ───────────────────────────────────────────────────────────────

    /// The unsolicited / diagnostic events (contract 07 §2, [`DeviceEvent`]) as a stream:
    /// `events().on(cb)` calls back on the reader thread, `events().subscribe(capacity)` is a
    /// bounded drop-oldest queue, `events().dropped_counts()` its queues' drops. There is no
    /// single report to wait for, so `events().next()` is [`DepzError::InvalidState`].
    pub fn events(&self) -> &Stream<DeviceEvent> {
        &self.core.events
    }

    // ── TX / requests ────────────────────────────────────────────────────────

    /// Send a packet without waiting for anything (escape hatch; prefer a request).
    pub fn send(&self, cmd: u8, payload: &[u8]) -> Result<()> {
        let crc = self.tx_crc_type();
        self.core.send(cmd, payload, crc, false)
    }

    /// Send `cmd` and wait for the first packet `matcher` claims (escape hatch, contract 07 §2).
    /// The matcher answers `None` for "not mine", `Some(Err)` for "mine, but it does not decode". A
    /// non-OK RPT_STATUS echoing `cmd` fails with [`DepzError::Status`]; one request per opcode may
    /// be in flight.
    pub fn request<T: Send + 'static>(
        &self,
        cmd: u8,
        payload: &[u8],
        matcher: impl Fn(&Packet) -> Option<Result<T>> + Send + 'static,
        timeout: Option<Duration>,
    ) -> Result<T> {
        self.requester().request(cmd, payload, matcher, timeout)
    }

    /// Send `cmd` and wait for RPT_STATUS OK echoing it.
    pub fn request_ok(&self, cmd: u8, payload: &[u8], timeout: Option<Duration>) -> Result<()> {
        self.core
            .request(
                cmd,
                payload,
                None,
                true,
                timeout.unwrap_or_else(|| self.timeout()),
            )
            .map(|_| ())
    }

    // ── common commands (contract 02) ────────────────────────────────────────

    pub fn get_device_name(&self) -> Result<String> {
        self.request(
            Cmd::GetDeviceName as u8,
            &[],
            expect_text(Cmd::GetDeviceName as u8),
            None,
        )
    }

    pub fn get_software_name(&self) -> Result<String> {
        self.request(
            Cmd::GetNameActiveSoftware as u8,
            &[],
            expect_text(Cmd::GetNameActiveSoftware as u8),
            None,
        )
    }

    pub fn get_serial_number(&self) -> Result<String> {
        self.request(
            Cmd::GetSerial as u8,
            &[],
            expect_text(Cmd::GetSerial as u8),
            None,
        )
    }

    /// `"tof-sensor-vl53l8ch-usb_v2.1"`: the board's model and hardware version, the same with and
    /// without an enclosure. Empty when it was not written (a bootloader before v1.30); older
    /// firmware refuses the command.
    pub fn get_board_slug(&self) -> Result<String> {
        self.request(
            Cmd::GetBoardSlug as u8,
            &[],
            expect_text(Cmd::GetBoardSlug as u8),
            None,
        )
    }

    /// The running firmware: the software name parsed into mode, sensor type and version (contract 02 §4).
    pub fn identify(&self) -> Result<Identity> {
        Ok(parse_software_name(&self.get_software_name()?))
    }

    /// The MCU temperature the device last cached, °C (it refreshes about twice a second).
    pub fn read_mcu_temperature(&self) -> Result<f64> {
        let r = self.request(
            Cmd::GetMcuTemperature as u8,
            &[],
            expect_report(Rpt::Temperature as u8, TemperatureReport::unpack),
            None,
        )?;
        Ok(r.celsius())
    }

    /// NTP-style time sync keeping the lowest-RTT of `samples` rounds (contract 02 §5). A device
    /// opened with [`TimeSyncMode::Auto`] (the default) does this by itself every 2 s; a call here
    /// waits for the one in progress and feeds the same clock.
    pub fn sync_time(&self, samples: usize) -> Result<TimeSync> {
        let _one = relock(&self.core.sync_lock);
        let timeout = self.timeout();
        let mut best = self.core.sync_round(timeout)?;
        for _ in 1..samples {
            best = better(best, self.core.sync_round(timeout)?);
        }
        self.core.synced(best);
        Ok(best)
    }

    /// The last time sync, the program's or the SDK's own.
    pub fn time_sync(&self) -> Option<TimeSync> {
        *relock(&self.core.time_sync)
    }

    /// Who syncs: the `time_sync` option this device was opened with. A device made without the
    /// probe ([`DepzDevice::new`], `attach`) is [`TimeSyncMode::Manual`].
    pub fn time_sync_mode(&self) -> TimeSyncMode {
        if self.core.timer.auto() {
            TimeSyncMode::Auto
        } else {
            TimeSyncMode::Manual
        }
    }

    /// Device µs → host µs ([`host_now_us`]); needs a time sync first. With [`TimeSyncMode::Auto`]
    /// it follows the board's clock as the SDK keeps it, and a sample carries the result as
    /// `host_time` already; with [`TimeSyncMode::Manual`] it subtracts the one offset of the last
    /// [`DepzDevice::sync_time`], which is up to 24 ms off a minute later.
    pub fn to_host_time_us(&self, device_timestamp_us: u64) -> Result<i64> {
        if self.core.timer.auto() {
            if let Some(at) = self.core.timer.to_host_us(device_timestamp_us) {
                return Ok(at);
            }
        }
        match self.time_sync() {
            Some(s) => Ok(device_timestamp_us as i64 - s.offset_us),
            None => Err(DepzError::InvalidState("call sync_time() first".into())),
        }
    }

    /// What a sensor class stamps its samples with.
    pub(crate) fn host_timer(&self) -> Arc<HostTimer> {
        self.core.timer.clone()
    }

    /// False on a replay: there is no board.
    pub(crate) fn live(&self) -> bool {
        self.core.live()
    }

    /// Called once by whoever probed this device. The automatic sync is for applications: another
    /// program (a bootloader, an unknown name) may take its opcode for something else.
    pub(crate) fn start_time_sync(&self, software_name: &str, mode: TimeSyncMode) {
        let core = &self.core;
        if mode == TimeSyncMode::Manual || parse_software_name(software_name).mode != Mode::App {
            return;
        }
        core.timer.set_auto(true);
        if !core.live() || !core.auto_sync(SYNC_SAMPLES_FIRST) {
            return;
        }
        let c = core.clone();
        let handle = std::thread::Builder::new()
            .name(format!("depz-sync-{}", core.link.name()))
            .spawn(move || while c.wait_sync_period() && c.auto_sync(SYNC_SAMPLES) {})
            .expect("spawn the time sync thread");
        *relock(&core.sync_thread) = Some(handle);
    }

    /// The device → host payload CRC mode.
    pub fn get_report_payload_crc(&self) -> Result<CrcType> {
        let v = self.request(
            Cmd::GetPayloadCrcType as u8,
            &[],
            expect_report(Rpt::PayloadCrcType as u8, |p| {
                p.first()
                    .copied()
                    .ok_or(common::CodecError("RPT_PAYLOAD_CRC_TYPE: need 1 byte"))
            }),
            None,
        )?;
        CrcType::from_value(v)
            .ok_or_else(|| DepzError::InvalidReply(format!("payload CRC type {v}")))
    }

    /// Set the device → host payload CRC mode (host → device is per packet: [`DepzDevice::set_tx_crc_type`]).
    pub fn set_report_payload_crc(&self, crc: CrcType) -> Result<()> {
        self.request_ok(
            Cmd::SetPayloadCrcType as u8,
            &common::pack_set_payload_crc_type(crc as u8),
            None,
        )
    }

    pub fn get_sync_pin(&self, pin: u8) -> Result<SyncPinConfig> {
        if !(common::SYNC_PIN_MIN..=common::SYNC_PIN_MAX).contains(&pin) {
            return Err(DepzError::InvalidArgument(format!(
                "sync pin must be {}..{}, got {pin}",
                common::SYNC_PIN_MIN,
                common::SYNC_PIN_MAX
            )));
        }
        self.request(
            Cmd::GetSyncPinConfig as u8,
            &[pin],
            expect_report(Rpt::SyncPinConfig as u8, SyncPinConfig::unpack),
            None,
        )
    }

    pub fn set_sync_pin(&self, config: &SyncPinConfig) -> Result<()> {
        let payload = config
            .try_pack()
            .map_err(|e| DepzError::InvalidArgument(e.0.to_string()))?;
        self.request_ok(Cmd::SetSyncPinConfig as u8, &payload, None)
    }

    /// DEVICE_RESET: the device acknowledges, then reboots; the link drops.
    pub fn reset(&self) -> Result<()> {
        let _none = relock(&self.core.sync_lock);
        self.request_ok(Cmd::DeviceReset as u8, &[], None)?;
        self.core.stop_sync();
        if self.core.timer.auto() {
            self.core.timer.restart();
            *relock(&self.core.time_sync) = None;
        }
        Ok(())
    }

    /// Reboot into the resident bootloader and close this connection (flashing: contract 06).
    pub fn enter_bootloader_mode(&self) -> Result<()> {
        {
            let _none = relock(&self.core.sync_lock); // its opcode 0x06 is another command there
            self.request_ok(Cmd::Bootloader as u8, &[], None)?;
            self.core.stop_sync();
        }
        self.close();
        Ok(())
    }
}

/// A cloneable handle for requests on a device's connection — what a sensor class gives its driver's
/// platform. It does not keep the device open: requests fail once the device closes. It holds the
/// connection weakly: the driver it lives in is owned by the connection's report handler, and a
/// strong reference back would keep the whole connection alive after the device is dropped.
#[derive(Clone)]
pub(crate) struct Requester {
    core: Weak<Core>,
}

impl Requester {
    fn core(&self) -> Result<Arc<Core>> {
        self.core
            .upgrade()
            .ok_or_else(|| DepzError::LinkClosed("device closed".into()))
    }

    pub(crate) fn request<T: Send + 'static>(
        &self,
        cmd: u8,
        payload: &[u8],
        matcher: impl Fn(&Packet) -> Option<Result<T>> + Send + 'static,
        timeout: Option<Duration>,
    ) -> Result<T> {
        let core = self.core()?;
        let erased: ErasedMatcher =
            Box::new(move |p| matcher(p).map(|r| r.map(|v| Box::new(v) as AnyBox)));
        let t = timeout.unwrap_or_else(|| *core.timeout.lock().unwrap());
        match core.request(cmd, payload, Some(erased), false, t)? {
            Some(b) => Ok(*b.downcast::<T>().expect("matcher type")),
            None => Err(DepzError::InvalidReply(format!(
                "cmd 0x{cmd:02X}: no reply value"
            ))),
        }
    }

    pub(crate) fn request_ok(
        &self,
        cmd: u8,
        payload: &[u8],
        timeout: Option<Duration>,
    ) -> Result<()> {
        let core = self.core()?;
        let t = timeout.unwrap_or_else(|| *core.timeout.lock().unwrap());
        core.request(cmd, payload, None, true, t).map(|_| ())
    }

    /// [`DepzDevice::read_mcu_temperature`] through the handle.
    pub(crate) fn read_mcu_temperature(&self) -> Result<f64> {
        let r = self.request(
            Cmd::GetMcuTemperature as u8,
            &[],
            expect_report(Rpt::Temperature as u8, TemperatureReport::unpack),
            None,
        )?;
        Ok(r.celsius())
    }
}

impl DepzDevice {
    pub(crate) fn requester(&self) -> Requester {
        Requester {
            core: Arc::downgrade(&self.core),
        }
    }
}

impl Drop for DepzDevice {
    fn drop(&mut self) {
        self.close();
    }
}

/// A matcher for a report identified by its report id alone.
pub fn expect_report<T, E: Into<DepzError>>(
    report_id: u8,
    unpack: impl Fn(&[u8]) -> std::result::Result<T, E> + Send + 'static,
) -> impl Fn(&Packet) -> Option<Result<T>> + Send + 'static {
    move |p: &Packet| {
        if p.cmd == report_id {
            Some(unpack(&p.payload).map_err(Into::into))
        } else {
            None
        }
    }
}

/// A matcher for RPT_TEXT echoing `request_cmd`.
pub fn expect_text(request_cmd: u8) -> impl Fn(&Packet) -> Option<Result<String>> + Send + 'static {
    move |p: &Packet| {
        if p.cmd == Rpt::Text as u8 && !p.payload.is_empty() && p.payload[0] == request_cmd {
            Some(
                TextReport::unpack(&p.payload)
                    .map(|r| r.text)
                    .map_err(Into::into),
            )
        } else {
            None
        }
    }
}

impl Core {
    /// A lost or closed device refuses every request at once with its own error (contract 07 §3),
    /// before a slot is taken or anything is written.
    fn check_open(&self) -> Result<()> {
        if let Some(m) = relock(&self.lost).clone() {
            return Err(DepzError::DeviceLost(m));
        }
        // From the moment close() began: the reader may have failed what was pending and ended, and
        // a request that goes out now has nobody to answer or fail it (a link that closes slowly).
        if self.closing.load(Ordering::SeqCst) {
            return Err(DepzError::LinkClosed("device closed".into()));
        }
        Ok(())
    }

    /// `sync`: the request of a time sync the link is to know as one (contract 08 "Time syncs").
    fn send(&self, cmd: u8, payload: &[u8], crc: CrcType, sync: bool) -> Result<()> {
        self.check_open()?;
        let mut tx = relock(&self.tx);
        let frame = build_packet(cmd, payload, tx.seq as u32, crc)
            .map_err(|e| DepzError::InvalidArgument(e.to_string()))?;
        let written = match self.link.sync_link() {
            Some(l) if sync => l.write_sync(&frame),
            _ => self.link.write(&frame),
        };
        if let Err(e) = written {
            return Err(match e {
                // The link closed under this side's feet, not by close(): the reader is marking the
                // device lost (it closes the link after setting `lost`) — the caller sees the loss,
                // not a "closed" of a device it never closed (contract 07 §3; bug hunt 2026-11-05
                // F-JAVA-2).
                DepzError::LinkClosed(m) if !self.closing.load(Ordering::SeqCst) => {
                    match relock(&self.lost).clone() {
                        Some(dead) => DepzError::DeviceLost(dead),
                        None => DepzError::DeviceLost(format!(
                            "{}: link closed under a request: {m}",
                            self.link.name()
                        )),
                    }
                }
                other => other,
            });
        }
        tx.seq = tx.seq.wrapping_add(1);
        let mut s = relock(&self.stats);
        s.tx_packets += 1;
        s.tx_bytes += frame.len() as u64;
        Ok(())
    }

    fn request(
        &self,
        cmd: u8,
        payload: &[u8],
        matcher: Option<ErasedMatcher>,
        ok_completes: bool,
        timeout: Duration,
    ) -> Result<Option<AnyBox>> {
        self.request_as(cmd, payload, matcher, ok_completes, timeout, false)
    }

    /// `sync` as in `send`.
    fn request_as(
        &self,
        cmd: u8,
        payload: &[u8],
        matcher: Option<ErasedMatcher>,
        ok_completes: bool,
        timeout: Duration,
        sync: bool,
    ) -> Result<Option<AnyBox>> {
        // Before the opcode's slot is taken: on a closed or lost device every request fails with
        // that error, never with "busy" because another caller is giving the slot up at this moment
        // (bug hunt 2026-11-05 F-JAVA-1). send() checks again, for a close() that began in between.
        self.check_open()?;
        let (done, wait) = sync_channel(1);
        {
            let mut pending = relock(&self.pending);
            if pending.contains_key(&cmd) {
                return Err(DepzError::Status {
                    cmd,
                    status: Status::ErrBusy as u8,
                });
            }
            pending.insert(
                cmd,
                Pending {
                    matcher: matcher.map(|m| Arc::new(Mutex::new(m))),
                    ok_completes,
                    done,
                },
            );
        }
        let crc = *self.tx_crc.lock().unwrap();
        if let Err(e) = self.send(cmd, payload, crc, sync) {
            relock(&self.pending).remove(&cmd);
            return Err(e);
        }
        match wait.recv_timeout(timeout) {
            Ok(r) => r,
            Err(_) => {
                relock(&self.pending).remove(&cmd);
                // The reply may have landed between the wait and the removal.
                match wait.try_recv() {
                    Ok(r) => r,
                    Err(_) => Err(DepzError::timeout(cmd, timeout)),
                }
            }
        }
    }

    // ── time sync (contract 02 §5, contract 07 §3 "Host time") ───────────────

    fn live(&self) -> bool {
        self.link.sync_link().is_none_or(|l| l.live())
    }

    /// One round trip; `sync_lock` is held.
    fn sync_round(&self, timeout: Duration) -> Result<TimeSync> {
        let live = self.live();
        let t1 = host_now_us();
        let matcher: ErasedMatcher = Box::new(move |p| {
            if p.cmd != Rpt::SyncTime as u8 {
                return None;
            }
            let t4 = host_now_us();
            Some(match SyncTimeReport::unpack(&p.payload) {
                // the late answer to a request that timed out
                Ok(rep) if live && rep.pc_timestamp_us != t1 as u64 => return None,
                Ok(rep) => Ok(Box::new((rep, t4)) as AnyBox),
                Err(e) => Err(e.into()),
            })
        });
        let payload = common::pack_sync_time(t1 as u64);
        let (rep, t4) = *self
            .request_as(
                Cmd::SyncTime as u8,
                &payload,
                Some(matcher),
                false,
                timeout,
                self.timer.auto(),
            )?
            .and_then(|b| b.downcast::<(SyncTimeReport, i64)>().ok())
            .expect("matcher type");
        let (offset_us, rtt_us) =
            common::sync_time_offset_rtt(t1, rep.mcu_rx_us as i64, rep.mcu_tx_us as i64, t4);
        Ok(TimeSync {
            offset_us,
            rtt_us,
            synced_at_host_us: t4,
        })
    }

    fn synced(&self, sync: TimeSync) {
        *relock(&self.time_sync) = Some(sync);
        // A result no clock can have (a board that answers nonsense) says nothing.
        if self.timer.auto() && self.live() && self.timer.synced(&sync).is_ok() {
            if let Some(l) = self.link.sync_link() {
                l.sync_done(&sync);
            }
        }
    }

    /// One automatic sync; a failed one only costs accuracy. False when no other shall follow.
    fn auto_sync(&self, samples: usize) -> bool {
        let _one = relock(&self.sync_lock);
        // a longer round trip says nothing, and a silent board must not hold up the opening
        let timeout = (*relock(&self.timeout)).min(LONGEST_RTT);
        let mut best: Option<TimeSync> = None;
        let mut go_on = true;
        for _ in 0..samples {
            if *relock(&self.sync_stop.0) {
                return false;
            }
            match self.sync_round(timeout) {
                Ok(s) => best = Some(best.map_or(s, |b| better(b, s))),
                Err(e) => {
                    go_on = !matches!(e, DepzError::Status { status, .. }
                        if status == Status::ErrInvalidCmd as u8
                            || status == Status::ErrCmdNotSupported as u8);
                    break;
                }
            }
        }
        if let Some(s) = best {
            self.synced(s);
        }
        go_on
    }

    /// Until the next automatic sync is due; false when none shall be made any more.
    fn wait_sync_period(&self) -> bool {
        let (stop, cv) = &self.sync_stop;
        let stopped = cv
            .wait_timeout_while(relock(stop), sync_period(), |stop| !*stop)
            .unwrap_or_else(PoisonError::into_inner)
            .0;
        !*stopped
    }

    fn stop_sync(&self) {
        *relock(&self.sync_stop.0) = true;
        self.sync_stop.1.notify_all();
    }

    fn fail_all(&self, make: impl Fn() -> DepzError) {
        let all: Vec<Pending> = relock(&self.pending).drain().map(|(_, p)| p).collect();
        for p in all {
            let _ = p.done.try_send(Err(make()));
        }
    }

    fn emit(&self, e: DeviceEvent) {
        self.events.emit(e);
    }

    fn dispatch(&self, pkt: &Packet, last_rx_seq: &mut Option<u8>) {
        // The first packet after open is no gap; a gap is surfaced ahead of its packet.
        if let Some(last) = *last_rx_seq {
            let expected = last.wrapping_add(1);
            if pkt.seq != expected {
                relock(&self.stats).seq_gaps += 1;
                self.emit(DeviceEvent::SeqGap {
                    expected_seq: expected,
                    received_seq: pkt.seq,
                    missed: pkt.seq.wrapping_sub(expected),
                });
            }
        }
        *last_rx_seq = Some(pkt.seq);
        let payload = &pkt.payload;
        if pkt.cmd == Rpt::Status as u8 && payload.len() >= 2 {
            if let Ok(rep) = StatusReport::unpack(payload) {
                if rep.cmd != common::UNSOLICITED {
                    let mut pending = relock(&self.pending);
                    if let Some(p) = pending.get(&rep.cmd) {
                        let outcome = if rep.status != Status::Ok as u8 {
                            Some(Err(DepzError::Status {
                                cmd: rep.cmd,
                                status: rep.status,
                            }))
                        } else if p.ok_completes {
                            Some(Ok(None))
                        } else {
                            None // an OK ack while the data report is still to come — keep waiting
                        };
                        if let Some(o) = outcome {
                            let p = pending.remove(&rep.cmd).unwrap();
                            drop(pending);
                            let _ = p.done.try_send(o);
                        }
                        return;
                    }
                }
                self.emit(DeviceEvent::UnsolicitedStatus(rep.status));
                return;
            }
        }

        // Pending matchers get the first shot at any other packet. They are user code: they run
        // with `pending` unlocked and under catch_unwind — a matcher that panics has claimed the
        // packet and failed to decode it, so only its own request fails (contract 07 §3).
        let matchers: Vec<(u8, Arc<Mutex<ErasedMatcher>>)> = relock(&self.pending)
            .iter()
            .filter_map(|(cmd, p)| p.matcher.as_ref().map(|m| (*cmd, m.clone())))
            .collect();
        for (cmd, m) in matchers {
            let out = match catch_unwind(AssertUnwindSafe(|| (*relock(&m))(pkt))) {
                Ok(None) => continue,
                Ok(Some(Ok(v))) => Ok(Some(v)),
                Ok(Some(Err(e))) => Err(DepzError::InvalidReply(format!(
                    "reply to cmd 0x{cmd:02X} does not decode: {e}"
                ))),
                Err(panic) => Err(DepzError::InvalidReply(format!(
                    "reply to cmd 0x{cmd:02X} does not decode: the matcher panicked: {}",
                    panic_message(&*panic)
                ))),
            };
            // The request may have timed out (and another of its opcode begun) meanwhile.
            let claimed = {
                let mut pending = relock(&self.pending);
                match pending.get(&cmd) {
                    Some(p) if p.matcher.as_ref().is_some_and(|x| Arc::ptr_eq(x, &m)) => {
                        pending.remove(&cmd)
                    }
                    _ => None,
                }
            };
            if let Some(p) = claimed {
                let _ = p.done.try_send(out);
                return;
            }
        }

        if pkt.cmd == Rpt::SyncTime as u8 && self.timer.auto() {
            return; // the late answer to a sync that timed out: nobody waits for it
        }

        // Contract 07 §3: a report longer than its fields is decoded and the
        // tail ignored (a newer firmware may append fields); a shorter one is
        // not a report of that kind and stays visible as hex text below.
        if pkt.cmd == Rpt::SequenceError as u8 && payload.len() >= 2 {
            if let Ok(rep) = SequenceErrorReport::unpack(payload) {
                relock(&self.stats).device_seq_errors += 1;
                self.emit(DeviceEvent::SequenceError {
                    expected_seq: rep.expected_seq,
                    received_seq: rep.received_seq,
                    reported_by_device: true,
                });
                return;
            }
        }
        if pkt.cmd == Rpt::Text as u8 && !payload.is_empty() {
            if let Ok(rep) = TextReport::unpack(payload) {
                self.emit(DeviceEvent::Text {
                    cmd: rep.cmd,
                    text: rep.text,
                });
                return;
            }
        }
        if pkt.cmd == Rpt::Temperature as u8 && payload.len() >= 10 {
            if let Ok(rep) = TemperatureReport::unpack(payload) {
                self.emit(DeviceEvent::Temperature {
                    timestamp_us: rep.timestamp_us,
                    celsius: rep.celsius(),
                });
                return;
            }
        }
        // The report path runs guarded like the matchers: a stream handler that panics drops this
        // one packet, counted — it never ends the reader (contract 07 §3).
        let handler = self
            .handler
            .read()
            .unwrap_or_else(PoisonError::into_inner)
            .clone();
        if let Some(h) = handler {
            match catch_unwind(AssertUnwindSafe(|| h.handle_report(pkt))) {
                Ok(true) => return,
                Ok(false) => {}
                Err(_) => {
                    relock(&self.stats).report_errors += 1;
                    // The panic hook has already printed the panic itself.
                    eprintln!(
                        "depz-sensor-sdk: report 0x{:02X} handler panicked on {}; dropped",
                        pkt.cmd,
                        self.link.name()
                    );
                    return;
                }
            }
        }
        // An unrouted report stays visible, so new firmware is debuggable.
        self.emit(DeviceEvent::Text {
            cmd: pkt.cmd,
            text: hex_encode(payload),
        });
    }
}

fn reader_loop(core: Arc<Core>) {
    let mut parser = PacketParser::new();
    let mut last_rx_seq: Option<u8> = None;
    // Some(cause) when the reader ends on its own; None when close() ended it.
    let outcome = catch_unwind(AssertUnwindSafe(|| {
        while !core.closing.load(Ordering::SeqCst) {
            let data = match core.link.read(READ_SLICE) {
                Ok(d) => d,
                Err(e) => return Some(e.to_string()),
            };
            if let Some((syncs, arrival_us)) = core.link.sync_link().and_then(|l| l.replayed()) {
                core.timer.replayed(&syncs, arrival_us);
            }
            if data.is_empty() {
                continue;
            }
            relock(&core.stats).rx_bytes += data.len() as u64;
            for ev in parser.feed(&data) {
                match ev {
                    Event::Packet(pkt) => {
                        relock(&core.stats).rx_packets += 1;
                        core.dispatch(&pkt, &mut last_rx_seq);
                    }
                    Event::CrcError { cmd, seq } => {
                        relock(&core.stats).crc_errors += 1;
                        core.emit(DeviceEvent::LinkCrcError { cmd, seq });
                    }
                    Event::Trash(t) => {
                        relock(&core.stats).trash_bytes += t.len() as u64;
                        core.emit(DeviceEvent::Trash(t));
                    }
                }
            }
            relock(&core.stats).header_errors = parser.header_errors;
        }
        None
    }));
    let ended = match outcome {
        Ok(cause) => cause,
        Err(panic) => Some(format!("reader ended: {}", panic_message(&*panic))),
    };
    // A reader that ends on its own must not leave a device that looks open and times every
    // request out: close the link, fail what is pending and every later request, say why
    // (contract 07 §3). Nothing here may panic again, or the queues would never close.
    let lost = ended.filter(|_| !core.closing.load(Ordering::SeqCst));
    if let Some(msg) = &lost {
        *relock(&core.lost) = Some(msg.clone());
        core.stop_sync();
        let _ = catch_unwind(AssertUnwindSafe(|| core.link.close()));
        core.lost_closed.store(true, Ordering::SeqCst);
        core.fail_all(|| DepzError::DeviceLost(msg.clone()));
        let _ = catch_unwind(AssertUnwindSafe(|| {
            core.emit(DeviceEvent::Disconnected(msg.clone()))
        }));
    }
    core.fail_all(|| DepzError::LinkClosed("device closed".into()));
    let handler = core
        .handler
        .read()
        .unwrap_or_else(PoisonError::into_inner)
        .clone();
    if let Some(h) = handler {
        let _ = catch_unwind(AssertUnwindSafe(|| h.reader_stopped(lost.as_deref())));
    }
    let _ = catch_unwind(AssertUnwindSafe(|| core.events.close(lost.as_deref())));
}
