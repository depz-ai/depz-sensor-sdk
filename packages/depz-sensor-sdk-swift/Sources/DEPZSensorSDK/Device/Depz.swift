import Foundation

/// Finding and opening boards.
///
///     let board = try await Depz.boards().first!
///     let device = try await Depz.open(board)
///     if let sr04 = device as? Sr04 { … }
public enum Depz {
    /// The boards attached now, by name. iPhone and iPad reach them over MIDI, the Mac over MIDI or the
    /// serial port: there a board with both is listed once, on its serial port. On Linux a board whose serial
    /// port this user may not open (outside the group `dialout`) is listed on its MIDI file.
    public static func boards() async throws -> [DepzBoard] {
        try await blocking {
            var found: [DepzBoard] = []
            #if os(macOS) || os(Linux)
            found += SerialPorts.boards()
            #endif
            #if canImport(CoreMIDI)
            // The name of a MIDI port ends with the serial number, unless the system cut it.
            let serials = found.compactMap(\.serialNumber)
            found += try CoreMIDIPorts.boards().filter { b in !serials.contains { b.name.contains($0) } }
            #endif
            return found
        }
    }

    /// Opens a board as the class of its sensor.
    public static func open(_ board: DepzBoard, timeout: TimeInterval = 0.2, timeSync: TimeSyncMode = .auto) async throws
        -> DepzDevice
    {
        try await blocking { try open(link: board.openLink(), vid: board.vid, pid: board.pid, timeout: timeout, timeSync: timeSync) }
    }

    /// Asks the board on `link` what it is and opens it so, on this thread. Closes the link when that fails.
    public static func open(
        link: Link, vid: Int? = nil, pid: Int? = nil, timeout: TimeInterval = 0.2, timeSync: TimeSyncMode = .auto
    ) throws -> DepzDevice {
        let plain = DepzDevice(link: link, timeout: timeout)
        do {
            let software = try plain.getSoftwareName()
            let name = (try? plain.getDeviceName()) ?? ""
            _ = try? plain.getSerialNumber()
            let device = try attach(plain, Discovery.resolve(softwareName: software, deviceName: name, vid: vid, pid: pid))
            device.core.sync.start(Identity(softwareName: software).mode == .app ? timeSync : .manual)
            return device
        } catch {
            plain.close()
            switch error {
            case DepzError.bootloaderMode, DepzError.replayMismatch: throw error
            default: throw DepzError.noDevice("no DEPZ board answered on \(link.name): \(error)")
            }
        }
    }

    /// Goes on with the connection of `device` as the class `name`. Use the result from here on.
    static func attach(_ device: DepzDevice, _ name: String) throws -> DepzDevice {
        let core = device.core
        switch name {
        case "bootloader": throw DepzError.bootloaderMode
        case "sr04": return Sr04(core: core)
        case "vl53l4cd": return Vl53l4cd(core: core)
        case "bno055": return Bno055(core: core)
        case "vl53l8cx": return Vl53l8cx(core: core)
        case "vl53l8ch": return Vl53l8ch(core: core)
        case "vl53l5cx": return Vl53l5cx(core: core)
        case "vl53l7cx": return Vl53l7cx(core: core)
        case "vl53l7ch": return Vl53l7ch(core: core)
        case "bno086": return Bno086(core: core)
        case "tmf8829": return Tmf8829(core: core)
        case "vl53lx": return Vl53lx(core: core)
        case "vl53l0x": return Vl53l0x(core: core)
        case "vl53l1cx": return Vl53l1cx(core: core)
        case "vl53l1cb": return Vl53l1cb(core: core)
        case "vl53l3cx": return Vl53l3cx(core: core)
        case "vl53l4cx": return Vl53l4cx(core: core)
        default: return device
        }
    }
}

/// A board that is attached, not open.
public struct DepzBoard: Identifiable, Sendable, Hashable {
    public enum Connection: Hashable, Sendable {
        /// The path of a serial port.
        case serial(String)
        /// The unique id of a CoreMIDI source.
        case midi(Int32)
        /// Linux: the path of a MIDI file, `/dev/snd/umpC…` or `/dev/snd/midiC…`.
        case midiFile(String)
    }
    public let connection: Connection
    /// The board's USB product name, or its port's path when the system does not tell.
    public let name: String
    /// Nil over MIDI, which has only the name.
    public let serialNumber: String?
    public let vid: Int?
    public let pid: Int?
    public var id: Connection { connection }

    /// The link to it, to record it or to use it on your own.
    public func openLink() throws -> Link {
        switch connection {
        case .serial(let path):
            #if os(macOS) || os(Linux)
            return try SerialLink(path: path)
            #else
            throw DepzError.notSupported("\(path): no serial ports on this system")
            #endif
        case .midi(let id):
            #if canImport(CoreMIDI)
            return try MidiLink(name: name, port: CoreMIDIPort(source: id))
            #else
            throw DepzError.notSupported("MIDI port \(id): no CoreMIDI on this system")
            #endif
        case .midiFile(let path):
            #if os(Linux)
            return try MidiLink(name: path, port: LinuxMidiPort(path: path))
            #else
            throw DepzError.notSupported("\(path): MIDI files are Linux'")
            #endif
        }
    }
}
