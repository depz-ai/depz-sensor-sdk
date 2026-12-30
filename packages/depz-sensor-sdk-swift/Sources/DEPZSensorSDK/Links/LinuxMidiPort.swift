#if os(Linux)
import Foundation
import Glibc

/// A board's MIDI function on Linux, through the kernel's own files (contract 17 §6): `/dev/snd/umpC*D*` (MIDI 2.0,
/// kernel 6.5 or newer) or `/dev/snd/midiC*D*`, a MIDI 1.0 byte stream. For a user who may not open the serial port
/// (outside the group `dialout`) but sits at the computer, whose MIDI devices are theirs.
final class LinuxMidiPort: MidiPort, @unchecked Sendable {
    private static let rawMidiDrain: UInt = 0x4004_5731  // SNDRV_RAWMIDI_IOCTL_DRAIN
    private let path: String, ump: Bool
    private let fd: Int32
    private let writing = NSLock(), state = NSLock()
    private let done = DispatchSemaphore(value: 0)  // the reader thread has ended
    private var closed = false, reading = false

    var forms: [(MidiCodec.Form, TimeInterval)] { ump ? [(.mixedDataSet, 2)] : [(.sysex, 2)] }
    /// The kernel keeps 4096 bytes for a reader and drops the rest: a System Exclusive takes at most 96 there, a Mixed
    /// Data Set up to 1936.
    var window: UInt8 { ump ? 2 : 32 }

    init(path: String) throws {
        self.path = path
        ump = LinuxMidiPort.real(path).hasPrefix("/dev/snd/umpC")
        fd = Glibc.open(path, O_RDWR | O_NONBLOCK | O_CLOEXEC)
        if fd < 0 { throw DepzError.io("cannot open \(path): \(String(cString: strerror(errno)))") }
    }

    deinit { close() }

    func open(receive: @escaping ([UInt32]) -> Void, lost: @escaping (String) -> Void) throws {
        state.locked { reading = true }
        let thread = Thread { [self] in
            read(receive, lost)
            done.signal()
        }
        thread.name = "depz-midi-\(path)"
        thread.start()
    }

    private func read(_ receive: ([UInt32]) -> Void, _ lost: (String) -> Void) {
        var bytes = MidiBytes(), rest: [UInt8] = []
        while !state.locked({ closed }) {
            var p = pollfd(fd: fd, events: Int16(POLLIN), revents: 0)
            if poll(&p, 1, 50) == 0 { continue }
            var got = 0
            let raw = [UInt8](unsafeUninitializedCapacity: 4096) { buffer, count in
                got = Glibc.read(fd, buffer.baseAddress, 4096)
                count = max(0, got)
            }
            if got > 0 {
                if ump {
                    rest += raw
                    let whole = rest.count / 4 * 4
                    receive(rest[..<whole].withUnsafeBytes { p in (0..<whole / 4).map { p.loadUnaligned(fromByteOffset: 4 * $0, as: UInt32.self) } })
                    rest.removeFirst(whole)
                } else {
                    receive(bytes.words(raw))
                }
            } else if got == 0 || (errno != EAGAIN && errno != EINTR) {
                return lost("\(path): the board is gone")
            }
        }
    }

    func send(_ words: [UInt32]) throws {
        let data = ump ? words.withUnsafeBytes { [UInt8]($0) } : MidiBytes.bytes(words)
        try writing.locked {
            let deadline = Date(timeIntervalSinceNow: 2)
            var at = 0
            while at < data.count {
                if state.locked({ closed }) { throw DepzError.closed("\(path): closed") }
                // Wait until the kernel has sent what was written. It makes room in its buffer before it copies the data
                // there: a USB transfer that ends in between takes the old bytes instead (contract 17 §6). Fails when
                // the board is gone, which the write tells.
                var output: Int32 = 0
                _ = ioctl(fd, Self.rawMidiDrain, &output)
                let n = data.withUnsafeBytes { Glibc.write(fd, $0.baseAddress! + at, data.count - at) }
                if n > 0 {
                    at += n
                } else if n < 0, errno == EAGAIN {
                    guard deadline.timeIntervalSinceNow > 0 else { throw DepzError.timeout(cmd: nil, "\(path): write timed out") }
                    var p = pollfd(fd: fd, events: Int16(POLLOUT), revents: 0)
                    _ = poll(&p, 1, 50)
                } else if !(n < 0 && errno == EINTR) {
                    throw DepzError.deviceLost("\(path): the board is gone")
                }
            }
        }
    }

    func close() {
        let (first, wait): (Bool, Bool) = state.locked {
            defer { closed = true }
            return (!closed, reading)
        }
        guard first else { return }
        if wait { done.wait() }  // 50 ms at most
        writing.locked { _ = Glibc.close(fd) }
    }

    // MARK: which files are the board's

    private static func real(_ path: String) -> String {
        guard let p = realpath(path, nil) else { return path }
        defer { free(p) }
        return String(cString: p)
    }

    /// The MIDI file of the board with the serial port `port`, when this user may not open that and may open this;
    /// MIDI 2.0 before 1.0.
    static func instead(of port: String, usb: URL) -> String? {
        guard access(port, R_OK | W_OK) != 0, errno == EACCES else { return nil }
        let files = (try? FileManager.default.contentsOfDirectory(atPath: "/dev/snd")) ?? []
        return files.filter { file in
            (file.hasPrefix("umpC") || file.hasPrefix("midiC")) && access("/dev/snd/\(file)", R_OK | W_OK) == 0
                && real("/sys/class/sound/\(file)").hasPrefix(usb.path + "/")
        }.max().map { "/dev/snd/\($0)" }  // "umpC…" sorts after "midiC…"
    }
}
#endif
