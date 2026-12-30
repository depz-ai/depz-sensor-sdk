//! A board over USB MIDI on Linux, through the kernel's own files (contract 17 §6):
//! `/dev/snd/umpC*D*` (MIDI 2.0, kernel 6.5 or newer) takes Mixed Data Sets, `/dev/snd/midiC*D*`
//! System Exclusive. For a user who may not open the serial port (outside the group `dialout`) but
//! sits at the computer, whose MIDI devices are theirs.

use std::fs::{canonicalize, File, OpenOptions};
use std::io::{Error, ErrorKind, Read, Write};
use std::os::fd::AsRawFd;
use std::os::unix::fs::OpenOptionsExt;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Mutex, RwLock};
use std::time::{Duration, Instant};

use super::error::{DepzError, Result};
use super::link::Link;
use super::midi_codec::{encode_mds, encode_sysex, Decoder, Message, ACK, BUSY, CLOSE, DATA, OPEN};

/// Bytes of the stream in one message to the board.
const CHUNK: usize = 512;
/// DATA messages the board may have on the way. The kernel keeps 4096 bytes for a reader and drops
/// the rest: a System Exclusive takes at most 96 there, a Mixed Data Set up to 1936.
const fn window(mds: bool) -> u8 {
    if mds {
        2
    } else {
        32
    }
}
const OPEN_TIMEOUT: Duration = Duration::from_secs(2);
const OPEN_AGAIN: Duration = Duration::from_millis(500);
const WRITE_TIMEOUT: Duration = Duration::from_secs(2);
/// The longest a read waits before it looks whether the link was closed.
const SLICE: Duration = Duration::from_millis(50);

struct Rx {
    decoder: Decoder,
    data: Vec<u8>, // of the stream, not read yet
    received: u8,  // DATA messages, modulo 256
    acked: u8,
    ended: bool,
}

/// A session with the board behind one of the kernel's MIDI files. While a program has the board's
/// serial port open the board refuses it, and a program that opens the serial port ends it.
pub(crate) struct MidiLink {
    file: RwLock<Option<File>>, // none once closed: a closed device holds no MIDI file
    mds: bool,
    path: String,
    closed: AtomicBool,
    rx: Mutex<Rx>,
    tx: Mutex<()>, // one message at a time: the reader's ACKs, the program's data
}

fn wait(file: &File, events: libc::c_short, timeout: Duration) -> std::io::Result<bool> {
    let mut fd = libc::pollfd {
        fd: file.as_raw_fd(),
        events,
        revents: 0,
    };
    // rounded up: a wait of 0.4 ms must not spin
    let ms = timeout.as_micros().div_ceil(1000).min(i32::MAX as u128) as libc::c_int;
    // SAFETY: one valid pollfd, for the time of the call.
    match unsafe { libc::poll(&mut fd, 1, ms) } {
        n if n >= 0 => Ok(n > 0),
        _ => match Error::last_os_error() {
            e if e.kind() == ErrorKind::Interrupted => Ok(false),
            e => Err(e),
        },
    }
}

/// Waits until the kernel has sent what was written. It makes room in its buffer before it copies the
/// data there: a USB transfer that ends in between takes the old bytes instead (contract 17 §6).
/// Fails when the board is gone, which the write tells, and on the tests' sockets.
fn drain(file: &File) {
    const RAWMIDI_DRAIN: u32 = 0x4004_5731; // SNDRV_RAWMIDI_IOCTL_DRAIN
    let output: libc::c_int = 0;
    // SAFETY: the call reads one int, for its time.
    unsafe { libc::ioctl(file.as_raw_fd(), RAWMIDI_DRAIN as _, &output) };
}

impl MidiLink {
    fn open(path: &str) -> Result<MidiLink> {
        let file = OpenOptions::new()
            .read(true)
            .write(true)
            .custom_flags(libc::O_NONBLOCK)
            .open(path)
            .map_err(|e| DepzError::DeviceLost(format!("cannot open {path}: {e}")))?;
        MidiLink::on_file(file, real(path).contains("/umpC"), path)
    }

    fn on_file(file: File, mds: bool, path: &str) -> Result<MidiLink> {
        let link = MidiLink {
            file: RwLock::new(Some(file)),
            mds,
            path: path.to_string(),
            closed: AtomicBool::new(false),
            rx: Mutex::new(Rx {
                decoder: Decoder::new(mds),
                data: Vec::new(),
                received: 0,
                acked: 0,
                ended: false,
            }),
            tx: Mutex::new(()),
        };
        link.start()?;
        Ok(link)
    }

    fn start(&self) -> Result<()> {
        let end = Instant::now() + OPEN_TIMEOUT;
        let mut rx = self.rx.lock().unwrap();
        while Instant::now() < end {
            self.send(OPEN, &[window(self.mds)])?;
            let again = Instant::now() + OPEN_AGAIN;
            while let Some(left) = again.checked_duration_since(Instant::now()) {
                let mut messages = self.messages(&mut rx, left)?.into_iter();
                // What comes before the answer belongs to a session somebody left open.
                match messages.find(|(kind, _)| matches!(*kind, OPEN | BUSY)) {
                    Some((OPEN, _)) => return self.take(&mut rx, messages),
                    Some(_) => {
                        return Err(DepzError::DeviceLost(format!(
                            "{}: another program has the serial port of this board open",
                            self.path
                        )))
                    }
                    None => {}
                }
            }
        }
        Err(DepzError::DeviceLost(format!(
            "{}: no answer over MIDI",
            self.path
        )))
    }

    fn lost(&self, e: &Error) -> DepzError {
        self.closed.store(true, Ordering::SeqCst);
        DepzError::DeviceLost(format!("{}: device lost ({e})", self.path))
    }

    fn messages(&self, rx: &mut Rx, timeout: Duration) -> Result<Vec<Message>> {
        let guard = self.file.read().unwrap();
        let mut file = guard.as_ref().ok_or_else(|| self.closed_err())?;
        if !wait(file, libc::POLLIN, timeout).map_err(|e| self.lost(&e))? {
            return Ok(Vec::new());
        }
        let mut raw = [0u8; 4096];
        match file.read(&mut raw) {
            Ok(0) => Err(self.lost(&ErrorKind::UnexpectedEof.into())),
            Ok(n) => Ok(rx.decoder.feed(&raw[..n])),
            Err(e) if matches!(e.kind(), ErrorKind::WouldBlock | ErrorKind::Interrupted) => {
                Ok(Vec::new())
            }
            Err(e) => Err(self.lost(&e)),
        }
    }

    fn take(&self, rx: &mut Rx, messages: impl Iterator<Item = Message>) -> Result<()> {
        for (kind, data) in messages {
            match kind {
                DATA => {
                    rx.data.extend(data);
                    rx.received = rx.received.wrapping_add(1);
                    if rx.received.wrapping_sub(rx.acked) >= window(self.mds).div_ceil(2) {
                        rx.acked = rx.received;
                        self.send(ACK, &[rx.received, window(self.mds)])?;
                    }
                }
                // the answer to a repeated OPEN: the board counts from zero again
                OPEN => (rx.received, rx.acked) = (0, 0),
                CLOSE => rx.ended = true,
                _ => {}
            }
        }
        Ok(())
    }

    fn send(&self, kind: u8, data: &[u8]) -> Result<()> {
        let message = if self.mds {
            encode_mds(kind, data)
        } else {
            encode_sysex(kind, data)
        };
        let mut rest = &message[..];
        let _one = self.tx.lock().unwrap();
        let guard = self.file.read().unwrap();
        let mut file = guard.as_ref().ok_or_else(|| self.closed_err())?;
        let end = Instant::now() + WRITE_TIMEOUT;
        while !rest.is_empty() {
            drain(file);
            match file.write(rest) {
                Ok(n) => rest = &rest[n..],
                Err(e) if e.kind() == ErrorKind::Interrupted => {}
                Err(e) if e.kind() == ErrorKind::WouldBlock => {
                    let left = end.saturating_duration_since(Instant::now());
                    if left.is_zero() {
                        return Err(self.lost(&ErrorKind::TimedOut.into()));
                    }
                    wait(file, libc::POLLOUT, left).map_err(|e| self.lost(&e))?;
                }
                Err(e) => return Err(self.lost(&e)),
            }
        }
        Ok(())
    }

    fn closed_err(&self) -> DepzError {
        DepzError::LinkClosed(format!("{} closed", self.path))
    }
}

impl Link for MidiLink {
    fn read(&self, timeout: Duration) -> Result<Vec<u8>> {
        let end = Instant::now().checked_add(timeout);
        let mut rx = self.rx.lock().unwrap();
        loop {
            if self.is_closed() {
                return Err(self.closed_err());
            }
            if !rx.data.is_empty() {
                return Ok(std::mem::take(&mut rx.data));
            }
            if rx.ended {
                self.closed.store(true, Ordering::SeqCst);
                return Err(DepzError::DeviceLost(format!(
                    "{}: a program opened the serial port of this board",
                    self.path
                )));
            }
            let left = end.map_or(SLICE, |end| end.saturating_duration_since(Instant::now()));
            let messages = self.messages(&mut rx, left.min(SLICE))?;
            self.take(&mut rx, messages.into_iter())?;
            if rx.data.is_empty() && left.is_zero() {
                return Ok(Vec::new());
            }
        }
    }

    fn write(&self, data: &[u8]) -> Result<()> {
        for part in data.chunks(CHUNK) {
            if self.is_closed() {
                return Err(self.closed_err());
            }
            self.send(DATA, part)?;
        }
        Ok(())
    }

    /// Waits for a read in progress, one slice at most.
    fn close(&self) {
        if !self.is_closed() {
            let _ = self.send(CLOSE, &[]);
            self.closed.store(true, Ordering::SeqCst);
        }
        self.file.write().unwrap().take();
    }

    fn is_closed(&self) -> bool {
        self.closed.load(Ordering::SeqCst)
    }

    fn name(&self) -> String {
        self.path.clone()
    }
}

// ── which files are the board's ─────────────────────────────────────────────

fn real(path: &str) -> String {
    canonicalize(path).map_or_else(|_| path.to_string(), |p| p.to_string_lossy().into_owned())
}

pub(crate) fn is_midi_path(path: &str) -> bool {
    let path = real(path);
    path.starts_with("/dev/snd/umpC") || path.starts_with("/dev/snd/midiC")
}

/// The sysfs directory of the USB device a MIDI file or a serial port belongs to.
fn usb_dir(path: &str) -> Option<PathBuf> {
    let class = if is_midi_path(path) { "sound" } else { "tty" };
    let real = real(path);
    let name = Path::new(&real).file_name()?;
    let dir = canonicalize(Path::new("/sys/class").join(class).join(name)).ok()?;
    let usb = dir.ancestors().find(|d| d.join("idVendor").exists());
    usb.map(Path::to_path_buf)
}

/// `midi` is a MIDI file of the board with the serial port `port`.
pub(crate) fn same_board(midi: &str, port: &str) -> bool {
    is_midi_path(midi) && usb_dir(midi).is_some_and(|usb| Some(usb) == usb_dir(port))
}

fn may_open(path: &str) -> bool {
    std::ffi::CString::new(path).is_ok_and(|path| {
        // SAFETY: a NUL-terminated path, for the time of the call.
        unsafe { libc::access(path.as_ptr(), libc::R_OK | libc::W_OK) == 0 }
    })
}

/// `port`, or — when it is a serial port this user may not open — a MIDI file of the same board
/// (MIDI 2.0 before 1.0), if this user may open one. For the ports discovery finds; a port the
/// program names is opened as it is.
pub(crate) fn usable_port(port: String) -> String {
    if may_open(&port) || !Path::new(&port).exists() {
        return port;
    }
    let files = std::fs::read_dir("/dev/snd").into_iter().flatten();
    files
        .filter_map(|e| Some(e.ok()?.path().to_string_lossy().into_owned()))
        .filter(|p| may_open(p) && same_board(p, &port))
        .max() // "umpC…" before "midiC…"
        .unwrap_or(port)
}

pub(crate) fn open(path: &str) -> Result<MidiLink> {
    MidiLink::open(path)
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::os::fd::OwnedFd;
    use std::os::unix::net::UnixStream;
    use std::thread::JoinHandle;

    /// The board's end of a MIDI file, over a socket pair: answers OPEN with `answer`, returns what
    /// it got when the host's end is closed.
    fn board(mds: bool, answer: u8) -> (File, UnixStream, JoinHandle<Vec<Message>>) {
        let (host, end) = UnixStream::pair().unwrap();
        host.set_nonblocking(true).unwrap();
        let mut io = end.try_clone().unwrap();
        let run = std::thread::spawn(move || {
            let (mut decoder, mut got, mut raw) = (Decoder::new(mds), Vec::new(), [0u8; 512]);
            while let Ok(n @ 1..) = io.read(&mut raw) {
                for m in decoder.feed(&raw[..n]) {
                    if m.0 == OPEN && answer == OPEN {
                        send(&io, mds, DATA, b"old"); // of an older session
                        send(&io, mds, OPEN, &[1]);
                    } else if m.0 == OPEN && answer != 0 {
                        send(&io, mds, answer, &[]);
                    }
                    got.push(m);
                }
            }
            got
        });
        (File::from(OwnedFd::from(host)), end, run)
    }

    fn send(mut io: &UnixStream, mds: bool, kind: u8, data: &[u8]) {
        let encode = if mds { encode_mds } else { encode_sysex };
        io.write_all(&encode(kind, data)).unwrap();
    }

    #[test]
    fn a_session() {
        for mds in [false, true] {
            let (file, end, run) = board(mds, OPEN);
            let link = MidiLink::on_file(file, mds, "port").unwrap();
            assert_eq!(link.name(), "port");
            assert_eq!(link.read(Duration::from_millis(5)).unwrap(), b"");
            let out: Vec<u8> = (0..700).map(|i| (i * 7) as u8).collect();
            link.write(&out).unwrap();
            for i in 0..300 {
                send(&end, mds, DATA, &[i as u8, 0xA5]); // past a wrap of the count
                let got = link.read(Duration::from_secs(1)).unwrap();
                assert_eq!(got, [i as u8, 0xA5]);
            }
            link.close();
            link.close();
            let closed = |r: Result<()>| assert!(matches!(r, Err(DepzError::LinkClosed(_))));
            closed(link.read(SLICE).map(|_| ()));
            closed(link.write(b"x"));
            drop(link);
            let got = run.join().unwrap();
            let of = |kind| got.iter().filter(move |m| m.0 == kind).map(|m| &m.1);
            assert_eq!(of(OPEN).collect::<Vec<_>>(), [&vec![window(mds)]]);
            assert_eq!(of(DATA).flatten().copied().collect::<Vec<u8>>(), out);
            let every = if mds { 1 } else { 16 };
            let acks: Vec<u8> = of(ACK).map(|a| a[0]).collect();
            assert_eq!(
                acks,
                (1..=300 / every)
                    .map(|n| (n * every) as u8)
                    .collect::<Vec<_>>()
            );
            assert_eq!(got.last().unwrap(), &(CLOSE, vec![]));
        }
    }

    #[test]
    fn the_serial_port_wins() {
        let text = |r: Result<MidiLink>| r.err().unwrap().to_string();
        let (file, _end, _) = board(true, BUSY);
        assert!(text(MidiLink::on_file(file, true, "x")).contains("another program has"));
        let (file, _end, run) = board(true, 0);
        assert!(text(MidiLink::on_file(file, true, "x")).contains("no answer over MIDI"));
        assert!(run.join().unwrap().len() >= 4, "asked again");
        let (file, end, _) = board(true, OPEN);
        let link = MidiLink::on_file(file, true, "x").unwrap();
        send(&end, true, CLOSE, &[]);
        let e = link.read(Duration::from_secs(1)).unwrap_err();
        assert!(e.to_string().contains("opened the serial port"), "{e}");
        assert!(link.is_closed());
    }
}
