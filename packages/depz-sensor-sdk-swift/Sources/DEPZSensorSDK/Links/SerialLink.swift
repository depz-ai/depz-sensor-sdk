#if os(macOS) || os(Linux)
import Foundation
#if os(Linux)
import Glibc
#else
import IOKit
import IOKit.serial
#endif

/// A board's USB serial port. 115200 8N1; the boards ignore the speed.
public final class SerialLink: Link, @unchecked Sendable {
    public let name: String
    private let fd: Int32
    private let wakeRead, wakeWrite: Int32  // close() wakes a waiting read
    private let reading = NSLock(), writing = NSLock()  // held while the descriptor is in use
    private let state = NSLock()
    private var closed = false

    public init(path: String) throws {
        name = path
        var ends: [Int32] = [-1, -1]
        guard pipe(&ends) == 0 else { throw DepzError.io("pipe: \(Self.error())") }
        fd = open(path, O_RDWR | O_NOCTTY | O_NONBLOCK | O_CLOEXEC)
        (wakeRead, wakeWrite) = (ends[0], ends[1])
        var why: String?
        if fd < 0 {
            why = Self.error()
        } else if flock(fd, LOCK_EX | LOCK_NB) != 0 {
            why = "in use by another program"  // two readers would each get half of the bytes
        }
        if let why {
            if fd >= 0 { _ = Self.closeFd(fd) }
            ends.forEach { _ = Self.closeFd($0) }
            closed = true  // deinit runs after this throw too: the numbers may be another file's by then
            throw DepzError.io("cannot open \(path): \(why)")
        }
        var t = termios()
        if tcgetattr(fd, &t) == 0 {
            cfmakeraw(&t)
            t.c_cflag |= tcflag_t(CLOCAL | CREAD)
            Self.setWait(&t, min: 0)
            cfsetispeed(&t, speed_t(B115200))
            cfsetospeed(&t, speed_t(B115200))
            tcsetattr(fd, TCSANOW, &t)
        }
        tcflush(fd, TCIFLUSH)
    }

    deinit { close() }

    private static func closeFd(_ fd: Int32) -> Int32 {
        #if os(Linux)
        return Glibc.close(fd)
        #else
        return Darwin.close(fd)
        #endif
    }
    private static func error() -> String { String(cString: strerror(errno)) }

    private static func setWait(_ t: inout termios, min: UInt8) {
        withUnsafeMutableBytes(of: &t.c_cc) {
            $0[Int(VMIN)] = min
            $0[Int(VTIME)] = 0
        }
    }

    public var isClosed: Bool { state.locked { closed } }

    public func read(timeout: TimeInterval) throws -> [UInt8] {
        try reading.locked {
            if isClosed { throw DepzError.closed("\(name): closed") }
            var fds = [pollfd(fd: fd, events: Int16(POLLIN), revents: 0), pollfd(fd: wakeRead, events: Int16(POLLIN), revents: 0)]
            let n = poll(&fds, 2, Int32(max(0, timeout * 1000)))
            if n < 0 {
                if errno == EINTR { return [] }
                throw DepzError.deviceLost("\(name): poll: \(Self.error())")
            }
            if fds[1].revents != 0 { throw DepzError.closed("\(name): closed") }
            if n == 0 { return [] }
            if Int32(fds[0].revents) & (POLLERR | POLLNVAL) != 0 { throw DepzError.deviceLost("\(name): the device is gone") }
            var got = 0
            let data = [UInt8](unsafeUninitializedCapacity: 16384) { buffer, count in
                #if os(Linux)
                got = Glibc.read(fd, buffer.baseAddress, 16384)
                #else
                got = Darwin.read(fd, buffer.baseAddress, 16384)
                #endif
                count = max(0, got)
            }
            if got > 0 || (got < 0 && (errno == EAGAIN || errno == EINTR)) { return data }
            throw DepzError.deviceLost("\(name): the device is gone")  // 0: hung up
        }
    }

    public func write(_ data: [UInt8]) throws {
        try writing.locked {
            if isClosed { throw DepzError.closed("\(name): closed") }
            let deadline = Date(timeIntervalSinceNow: 2)
            var at = 0
            while at < data.count {
                let n = data.withUnsafeBytes { p -> Int in
                    #if os(Linux)
                    return Glibc.write(fd, p.baseAddress! + at, data.count - at)
                    #else
                    return Darwin.write(fd, p.baseAddress! + at, data.count - at)
                    #endif
                }
                if n > 0 {
                    at += n
                } else if n < 0, errno == EAGAIN {
                    let left = deadline.timeIntervalSinceNow
                    guard left > 0, !isClosed else { throw DepzError.timeout(cmd: nil, "\(name): write timed out") }
                    var p = pollfd(fd: fd, events: Int16(POLLOUT), revents: 0)
                    _ = poll(&p, 1, Int32(min(left, 0.1) * 1000))
                } else if !(n < 0 && errno == EINTR) {
                    throw DepzError.deviceLost("\(name): write: \(Self.error())")
                }
            }
        }
    }

    public func close() {
        let first: Bool = state.locked {
            defer { closed = true }
            return !closed
        }
        guard first else { return }
        var b: UInt8 = 1
        #if os(Linux)
        _ = Glibc.write(wakeWrite, &b, 1)
        #else
        _ = Darwin.write(wakeWrite, &b, 1)
        #endif
        reading.locked {
            writing.locked {
                restoreSane()
                _ = flock(fd, LOCK_UN)
                for f in [fd, wakeRead, wakeWrite] { _ = Self.closeFd(f) }
            }
        }
    }

    /// The kernel keeps a terminal's settings after the last close: Chrome's Web Serial starts from them
    /// and could not talk to a board left in raw mode.
    private func restoreSane() {
        var t = termios()
        guard tcgetattr(fd, &t) == 0 else { return }
        t.c_iflag |= tcflag_t(BRKINT | ICRNL | IMAXBEL | PARMRK)
        t.c_iflag &= ~tcflag_t(IGNBRK | INLCR | IGNCR | IXOFF | IXON)
        t.c_oflag |= tcflag_t(OPOST | ONLCR)
        t.c_lflag |= tcflag_t(ISIG | ICANON | IEXTEN | ECHO | ECHOE | ECHOK | ECHOCTL | ECHOKE)
        Self.setWait(&t, min: 1)
        tcsetattr(fd, TCSANOW, &t)
    }
}

/// The boards on the system's serial ports, known by their USB ids.
enum SerialPorts {
    static func boards() -> [DepzBoard] {
        let known = all().filter { UsbIds.isKnownDepz(vid: $0.vid, pid: $0.pid) }
        return UsbIds.ordered(known, serial: \.serialNumber) { "\($0.connection)" }
    }

    #if os(Linux)
    private static func all() -> [DepzBoard] {
        let ttys = (try? FileManager.default.contentsOfDirectory(atPath: "/sys/class/tty")) ?? []
        return ttys.filter { $0.hasPrefix("ttyACM") || $0.hasPrefix("ttyUSB") }.compactMap { tty in
            // device: the USB interface; the USB device is above it
            guard let real = realpath("/sys/class/tty/\(tty)/device", nil) else { return nil }
            defer { free(real) }
            let usb = URL(fileURLWithPath: String(cString: real)).deletingLastPathComponent()
            func field(_ f: String) -> String? {
                guard let s = try? String(contentsOf: usb.appendingPathComponent(f), encoding: .utf8) else { return nil }
                return s.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            let midi = LinuxMidiPort.instead(of: "/dev/\(tty)", usb: usb)
            return DepzBoard(
                connection: midi.map { .midiFile($0) } ?? .serial("/dev/\(tty)"), name: field("product") ?? "/dev/\(tty)", serialNumber: field("serial"),
                vid: field("idVendor").flatMap { Int($0, radix: 16) }, pid: field("idProduct").flatMap { Int($0, radix: 16) })
        }
    }
    #else
    private static func all() -> [DepzBoard] {
        var it: io_iterator_t = 0
        // 0: the main port, under both of its names
        guard let match = IOServiceMatching(kIOSerialBSDServiceValue),
            IOServiceGetMatchingServices(0, match, &it) == KERN_SUCCESS
        else { return [] }
        defer { IOObjectRelease(it) }
        var found: [DepzBoard] = []
        while case let service = IOIteratorNext(it), service != 0 {
            defer { IOObjectRelease(service) }
            guard
                let path = IORegistryEntryCreateCFProperty(service, kIOCalloutDeviceKey as CFString, kCFAllocatorDefault, 0)?
                    .takeRetainedValue() as? String
            else { continue }
            func above<T>(_ key: String) -> T? {
                IORegistryEntrySearchCFProperty(
                    service, kIOServicePlane, key as CFString, kCFAllocatorDefault,
                    IOOptionBits(kIORegistryIterateRecursively | kIORegistryIterateParents)) as? T
            }
            found.append(
                DepzBoard(
                    connection: .serial(path), name: above("USB Product Name") ?? path,
                    serialNumber: above("USB Serial Number"), vid: above("idVendor"), pid: above("idProduct")))
        }
        return found
    }
    #endif
}
#endif
