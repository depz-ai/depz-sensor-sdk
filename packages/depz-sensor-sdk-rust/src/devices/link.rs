//! Links: a blocking byte pipe to one device (contract 07 §1), and the `.depzrec` record / replay
//! wrappers (contract 08).

use std::fs::File;
use std::io::{BufWriter, Write};
use std::path::Path;
use std::sync::{Arc, Condvar, Mutex};
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

use super::device::{host_now_us, TimeSync};
use super::error::{DepzError, Result};
use super::host_time::SyncLink;
use super::stream::deadline_after;
use crate::json::{is_blank_line, Value};

/// A blocking byte pipe to one device: a serial port, a `.depzrec` record / replay wrapper, or
/// anything a host supplies. Device classes accept any link, which keeps every layer above the port
/// testable without hardware. Implementations are shared between the reader thread and callers, so
/// every method takes `&self`.
///
/// # How the SDK calls a link
///
/// Contract 07 §3, "The host-supplied link": what a link given to [`open_on_link`] or a device
/// constructor has to cope with.
///
/// - `read` runs only on the device's own thread `depz-reader-<name()>`, one call at a time, back
///   to back, in short slices: `timeout` is 50 ms today, the SDK's choice, and it may change.
/// - `write` runs on the thread of the call that sends (any program thread; the reader thread when
///   a callback sends; the device's own `depz-sync-<name()>` for the automatic time syncs of
///   [`TimeSyncMode::Auto`](crate::devices::TimeSyncMode)), concurrently with a blocked `read`. The SDK serializes the writes of a
///   device: one at a time, one whole frame per call.
/// - `write` writes everything or returns an error, within a bounded time. The SDK looks at no
///   count, does not retry and passes no timeout: the link picks one. A `write` that never returns
///   holds the device's write lock, so every later request of that device blocks too, whatever its
///   timeout.
/// - `close` runs on the thread that closes the device, possibly during a blocked `read` or a
///   `write`, and after a loss on the reader thread and then again from the program's own
///   `close()` or the drop: it must be idempotent. It must make a blocked `read` return promptly,
///   and so must a `read` that starts just after it. Unlike Python, Java and C#, the device
///   **waits for the reader with no limit**: a `read` that never returns hangs `close()` and the
///   drop.
/// - `is_closed` and `name` are called from any thread.
/// - Every `Err` from `read` is a loss unless the program is closing the device, whichever variant
///   it is, and so is a panic in `read`: the device closes, every later request fails with
///   [`DepzError::DeviceLost`] carrying the error's text. A panic is not rethrown.
/// - An `Err` from `write` fails only that call: the device ends when `read` reports the loss.
///   [`DepzError::LinkClosed`] while the program has not closed the device reaches the caller as
///   [`DepzError::DeviceLost`]; any other as it is.
/// - A panic in `close` is dropped on the reader's path; from the program's own `close()` it
///   reaches the program.
///
/// [`open_on_link`]: crate::devices::open_on_link
pub trait Link: Send + Sync {
    /// The next available chunk (one byte or more), or an empty vector when nothing arrived within
    /// `timeout`. [`DepzError::LinkClosed`] / [`DepzError::DeviceLost`] when the link is gone.
    fn read(&self, timeout: Duration) -> Result<Vec<u8>>;

    fn write(&self, data: &[u8]) -> Result<()>;

    fn close(&self);

    fn is_closed(&self) -> bool;

    /// A name for messages: the port path, or what the link wraps.
    fn name(&self) -> String;

    /// For the SDK's own recording and replay links; a program's link leaves it alone.
    #[doc(hidden)]
    fn sync_link(&self) -> Option<&dyn SyncLink> {
        None
    }
}

pub(crate) fn hex_encode(b: &[u8]) -> String {
    let mut s = String::with_capacity(b.len() * 2);
    for x in b {
        s.push_str(&format!("{x:02x}"));
    }
    s
}

/// `s` as bytes when it is hex digit pairs, else `None` (walked by byte: a non-ASCII character
/// is a refusal, never a slice inside it).
pub(crate) fn hex_decode(s: &str) -> Option<Vec<u8>> {
    let b = s.as_bytes();
    if !b.len().is_multiple_of(2) {
        return None;
    }
    let nibble = |c: u8| (c as char).to_digit(16).map(|d| d as u8);
    b.as_chunks::<2>()
        .0
        .iter()
        .map(|[hi, lo]| Some(nibble(*hi)? << 4 | nibble(*lo)?))
        .collect()
}

/// A parsed value as text for an error message (what was parsed always has its JSON form).
fn shown(v: &Value) -> String {
    v.to_json().unwrap_or_default()
}

/// An integer of a time sync: within ±2^53, else the line or header field has no meaning.
fn sync_int(v: Option<&Value>) -> Option<i64> {
    v?.as_i64().filter(|v| v.unsigned_abs() < 1 << 53)
}

/// The result a `sync` line holds (contract 08 "Time syncs").
fn sync_values(ev: &Value) -> Option<TimeSync> {
    Some(TimeSync {
        offset_us: sync_int(ev.get("offset_us"))?,
        rtt_us: sync_int(ev.get("rtt_us"))?,
        synced_at_host_us: sync_int(ev.get("host_us"))?,
    })
}

/// One `.depzrec` event line (contract 08) as (t_us, dir, data, the whole line), else what is wrong
/// with it.
fn replay_event(line: &str) -> std::result::Result<(u64, String, Vec<u8>, Value), String> {
    let ev = Value::parse(line).map_err(|e| format!("not JSON: {e}"))?;
    if ev.entries().is_none() {
        return Err("not a JSON object".into());
    }
    let t_us = match ev.get("t") {
        Some(t) => match t.as_i64() {
            Some(t) if t >= 0 => t as u64,
            _ => {
                return Err(format!(
                    "'t' must be a non-negative integer, got {}",
                    shown(t)
                ))
            }
        },
        None => return Err("'t' must be a non-negative integer, got nothing".into()),
    };
    let dir = match ev.get("dir") {
        Some(d) => d
            .as_str()
            .ok_or_else(|| format!("'dir' must be a string, got {}", shown(d)))?,
        None => return Err("'dir' must be a string, got nothing".into()),
    };
    let data = match ev.get("data") {
        Some(d) => {
            let hex = d
                .as_str()
                .ok_or_else(|| format!("'data' must be a hex string, got {}", shown(d)))?;
            hex_decode(hex).ok_or_else(|| format!("'data' is not hex: {}", shown(d)))?
        }
        None => return Err("'data' must be a hex string, got nothing".into()),
    };
    let dir = dir.to_string();
    Ok((t_us, dir, data, ev))
}

/// `YYYY-MM-DDTHH:MM:SSZ` for now (UTC).
pub(crate) fn utc_now_iso() -> String {
    let secs = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_secs() as i64)
        .unwrap_or(0);
    let days = secs.div_euclid(86_400);
    let rem = secs.rem_euclid(86_400);
    // civil from days (Howard Hinnant)
    let z = days + 719_468;
    let era = z.div_euclid(146_097);
    let doe = z - era * 146_097;
    let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    let y = yoe + era * 400 + if m <= 2 { 1 } else { 0 };
    format!(
        "{y:04}-{m:02}-{d:02}T{:02}:{:02}:{:02}Z",
        rem / 3600,
        rem % 3600 / 60,
        rem % 60
    )
}

struct Rx {
    t_us: u64,
    data: Vec<u8>,
    tx_prefix: usize,
}

struct ReplayState {
    rx_idx: usize,
    tx_written: usize,
    syncs_taken: usize,
    closed: bool,
}

/// Replays the rx side of a `.depzrec` capture causally (contract 08): an rx chunk is served only
/// after the host has written as many tx bytes as preceded it in the capture. With `strict_tx` every
/// written byte must also equal the recorded tx stream ([`DepzError::ReplayMismatch`]). A damaged
/// capture is refused by [`ReplayLink::open`] with [`DepzError::InvalidArgument`] naming the line.
/// Time syncs in the capture give the items of a device opened on it
/// ([`open_on_link`](crate::devices::open_on_link)) the `host_time` they had, on the recording's
/// host clock.
pub struct ReplayLink {
    rx: Vec<Rx>,
    /// The capture's time syncs, each with the number of rx chunks before it.
    syncs: Vec<(usize, TimeSync)>,
    host_t0_us: Option<i64>,
    tx: Vec<u8>,
    strict_tx: bool,
    realtime: bool,
    t0: Instant,
    name: String,
    header: Value,
    state: Mutex<ReplayState>,
    cond: Condvar,
}

impl ReplayLink {
    /// Load `path`; `strict_tx` fails a write that differs from the recorded tx stream, `realtime`
    /// paces rx chunks by their recorded timestamps. A damaged capture (contract 08: an empty file,
    /// a header that is not a JSON object, an event line that is not one or whose `t` / `dir` /
    /// `data` are not a non-negative integer / a string / hex digit pairs) is
    /// [`DepzError::InvalidArgument`] naming the line; blank lines are skipped, any `dir` other
    /// than `"rx"` counts as tx.
    pub fn open(path: impl AsRef<Path>, strict_tx: bool, realtime: bool) -> Result<ReplayLink> {
        let path = path.as_ref();
        // not UTF-8 (a gzip container, ERRATA A6) is a damaged capture, not an I/O failure
        let text = String::from_utf8(std::fs::read(path)?).map_err(|e| {
            DepzError::InvalidArgument(format!("{}: not UTF-8 text: {e}", path.display()))
        })?;
        let bad = |lineno: usize, m: String| {
            DepzError::InvalidArgument(format!("{}:{lineno}: {m}", path.display()))
        };
        let mut lines = text.lines().enumerate();
        let header = match lines.next() {
            Some((_, l)) => Value::parse(l).map_err(|e| bad(1, format!("not JSON: {e}")))?,
            None => {
                return Err(DepzError::InvalidArgument(format!(
                    "{}: empty, not a .depzrec capture (no header line)",
                    path.display()
                )))
            }
        };
        if header.entries().is_none() {
            return Err(bad(1, "header is not a JSON object".into()));
        }
        let host_t0_us = sync_int(header.get("host_t0_us"));
        let mut rx = Vec::new();
        let mut tx = Vec::new();
        let mut syncs = Vec::new();
        for (idx, line) in lines {
            if is_blank_line(line) {
                continue;
            }
            let (t_us, dir, data, ev) = replay_event(line).map_err(|m| bad(idx + 1, m))?;
            if dir == "sync" && host_t0_us.is_some() {
                syncs.extend(sync_values(&ev).map(|s| (rx.len(), s)));
            }
            if dir == "rx" {
                rx.push(Rx {
                    t_us,
                    data,
                    tx_prefix: tx.len(),
                });
            } else {
                tx.extend_from_slice(&data);
            }
        }
        Ok(ReplayLink {
            rx,
            syncs,
            host_t0_us,
            tx,
            strict_tx,
            realtime,
            t0: Instant::now(),
            name: format!(
                "replay:{}",
                path.file_name()
                    .map(|n| n.to_string_lossy().into_owned())
                    .unwrap_or_default()
            ),
            header,
            state: Mutex::new(ReplayState {
                rx_idx: 0,
                tx_written: 0,
                syncs_taken: 0,
                closed: false,
            }),
            cond: Condvar::new(),
        })
    }

    /// The capture's header object (contract 08).
    pub fn header(&self) -> &Value {
        &self.header
    }

    /// Every rx chunk was delivered.
    pub fn rx_exhausted(&self) -> bool {
        self.state.lock().unwrap().rx_idx >= self.rx.len()
    }

    /// Recorded rx chunks not delivered yet.
    pub fn rx_remaining(&self) -> usize {
        self.rx.len() - self.state.lock().unwrap().rx_idx
    }

    /// Recorded tx bytes the host has not written yet.
    pub fn tx_remaining(&self) -> usize {
        self.tx
            .len()
            .saturating_sub(self.state.lock().unwrap().tx_written)
    }
}

impl Link for ReplayLink {
    fn read(&self, timeout: Duration) -> Result<Vec<u8>> {
        // `None`: no deadline (`Duration::MAX`) — wait for a chunk or the close
        let deadline = deadline_after(timeout);
        let idx;
        {
            let mut s = self.state.lock().unwrap();
            loop {
                if s.closed {
                    return Err(DepzError::LinkClosed("replay link closed".into()));
                }
                // exhausted: wait like a quiet port (until the timeout or close), else the
                // reader loop spins a core on empty reads
                if s.rx_idx < self.rx.len() && s.tx_written >= self.rx[s.rx_idx].tx_prefix {
                    break;
                }
                let Some(deadline) = deadline else {
                    s = self.cond.wait(s).unwrap();
                    continue;
                };
                let now = Instant::now();
                if now >= deadline {
                    return Ok(Vec::new());
                }
                s = self.cond.wait_timeout(s, deadline - now).unwrap().0;
            }
            idx = s.rx_idx;
        }
        let ev = &self.rx[idx];
        if self.realtime {
            let due = self.t0 + Duration::from_micros(ev.t_us);
            let now = Instant::now();
            if due > now {
                if deadline.is_some_and(|d| due > d) {
                    std::thread::sleep(deadline.unwrap().saturating_duration_since(now));
                    return Ok(Vec::new());
                }
                std::thread::sleep(due - now);
            }
        }
        self.state.lock().unwrap().rx_idx += 1;
        Ok(ev.data.clone())
    }

    fn write(&self, data: &[u8]) -> Result<()> {
        let mut s = self.state.lock().unwrap();
        if s.closed {
            return Err(DepzError::LinkClosed("replay link closed".into()));
        }
        if self.strict_tx {
            let at = s.tx_written;
            let end = at + data.len();
            if end > self.tx.len() || self.tx[at..end] != *data {
                let from = at.min(self.tx.len());
                let to = end.min(self.tx.len());
                return Err(DepzError::ReplayMismatch(format!(
                    "replay strict_tx mismatch at offset {at}: expected {}, got {}",
                    hex_encode(&self.tx[from..to]),
                    hex_encode(data)
                )));
            }
        }
        s.tx_written += data.len();
        self.cond.notify_all();
        Ok(())
    }

    fn close(&self) {
        self.state.lock().unwrap().closed = true;
        self.cond.notify_all();
    }

    fn is_closed(&self) -> bool {
        self.state.lock().unwrap().closed
    }

    fn name(&self) -> String {
        self.name.clone()
    }

    fn sync_link(&self) -> Option<&dyn SyncLink> {
        Some(self)
    }
}

impl SyncLink for ReplayLink {
    fn live(&self) -> bool {
        false
    }

    fn write_sync(&self, data: &[u8]) -> Result<()> {
        self.write(data)
    }

    fn replayed(&self) -> Option<(Vec<TimeSync>, i64)> {
        let mut s = self.state.lock().unwrap();
        let served = s.rx_idx;
        // the syncs before the chunk served last: the later ones come up with the next chunk
        let new: Vec<TimeSync> = self.syncs[s.syncs_taken..]
            .iter()
            .take_while(|(before, _)| *before < served)
            .map(|(_, sync)| *sync)
            .collect();
        s.syncs_taken += new.len();
        let arrival = match (self.host_t0_us, served.checked_sub(1)) {
            (Some(t0), Some(i)) => t0.saturating_add_unsigned(self.rx[i].t_us),
            _ => 0,
        };
        Some((new, arrival))
    }
}

impl<L: Link + ?Sized> Link for Arc<L> {
    fn read(&self, timeout: Duration) -> Result<Vec<u8>> {
        (**self).read(timeout)
    }

    fn write(&self, data: &[u8]) -> Result<()> {
        (**self).write(data)
    }

    fn close(&self) {
        (**self).close()
    }

    fn is_closed(&self) -> bool {
        (**self).is_closed()
    }

    fn name(&self) -> String {
        (**self).name()
    }

    fn sync_link(&self) -> Option<&dyn SyncLink> {
        (**self).sync_link()
    }
}

/// Wraps any link and tees both directions into a `.depzrec` file (contract 08). TX is journaled
/// before the physical write: a fast device reply could otherwise reach the reader and be journaled
/// ahead of its own request, which breaks the causal rx gating replay relies on. The automatic time
/// syncs of a device ([`TimeSyncMode::Auto`](crate::devices::TimeSyncMode)) are kept as `sync` lines
/// instead of their requests, so the capture plays without them and its items have the same
/// `host_time`; for a strict replay record in the manual mode.
pub struct RecordingLink<L: Link> {
    inner: L,
    file: Mutex<Option<BufWriter<File>>>,
    t0_us: i64, // on the clock of host_now_us
}

/// The schema id of a `.depzrec` capture.
pub const RECORDING_SCHEMA: &str = "depz.rec/1";

impl<L: Link> RecordingLink<L> {
    /// Record `inner` into `path` (overwritten); `header_extra` adds header fields (contract 08),
    /// e.g. `device`. Closing this link closes `inner`.
    pub fn create(
        inner: L,
        path: impl AsRef<Path>,
        header_extra: Vec<(String, Value)>,
    ) -> Result<RecordingLink<L>> {
        let t0_us = host_now_us();
        let mut header = vec![
            ("schema".to_string(), Value::String(RECORDING_SCHEMA.into())),
            ("created_utc".to_string(), Value::String(utc_now_iso())),
            ("host_t0_us".to_string(), Value::int(t0_us)),
        ];
        header.extend(header_extra);
        // before the file is touched: refused, it stays as it was
        let refused = |e: crate::json::JsonError| DepzError::InvalidArgument(e.to_string());
        let line = Value::Object(header).to_json().map_err(refused)?;
        crate::json::check_depth(&line).map_err(refused)?;
        let mut file = BufWriter::new(File::create(path)?);
        writeln!(file, "{line}")?;
        Ok(RecordingLink {
            inner,
            file: Mutex::new(Some(file)),
            t0_us,
        })
    }

    fn emit(&self, dir: &str, data: &[u8]) -> Result<()> {
        if data.is_empty() {
            return Ok(());
        }
        self.emit_line(dir, data, &[])
    }

    fn emit_line(&self, dir: &str, data: &[u8], extra: &[(&str, i64)]) -> Result<()> {
        let mut f = self.file.lock().unwrap();
        if let Some(file) = f.as_mut() {
            let mut ev = vec![
                ("t".into(), Value::int(host_now_us() - self.t0_us)),
                ("dir".into(), Value::String(dir.into())),
                ("data".into(), Value::String(hex_encode(data))),
            ];
            ev.extend(extra.iter().map(|&(k, v)| (k.into(), Value::int(v))));
            let line = Value::Object(ev)
                .to_json()
                .map_err(|e| DepzError::InvalidArgument(e.to_string()))?;
            writeln!(file, "{line}")?;
        }
        Ok(())
    }
}

impl<L: Link> Link for RecordingLink<L> {
    fn read(&self, timeout: Duration) -> Result<Vec<u8>> {
        let data = self.inner.read(timeout)?;
        self.emit("rx", &data)?;
        Ok(data)
    }

    fn write(&self, data: &[u8]) -> Result<()> {
        self.emit("tx", data)?; // journal first: see the type's comment
        self.inner.write(data)
    }

    fn close(&self) {
        if let Some(mut f) = self.file.lock().unwrap().take() {
            let _ = f.flush(); // the capture is as complete as it gets
        }
        self.inner.close();
    }

    fn is_closed(&self) -> bool {
        self.inner.is_closed()
    }

    fn name(&self) -> String {
        self.inner.name()
    }

    fn sync_link(&self) -> Option<&dyn SyncLink> {
        Some(self)
    }
}

impl<L: Link> SyncLink for RecordingLink<L> {
    fn live(&self) -> bool {
        self.inner.sync_link().is_none_or(|l| l.live())
    }

    fn write_sync(&self, data: &[u8]) -> Result<()> {
        self.inner.write(data)
    }

    fn sync_done(&self, s: &TimeSync) {
        let values = [
            ("offset_us", s.offset_us),
            ("rtt_us", s.rtt_us),
            ("host_us", s.synced_at_host_us),
        ];
        let _ = self.emit_line("sync", &[], &values); // a write that fails shows at the next chunk
    }
}
