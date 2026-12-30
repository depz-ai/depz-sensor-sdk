import Foundation

/// A board's application firmware, from the contents of a `.fwdepz` file.
public struct FirmwareImage: Sendable {
    /// Where the board keeps it.
    public let address: Int
    public let crc32: UInt32
    public let payload: [UInt8]

    public init(_ file: [UInt8]) throws {
        let headerSize = 64
        guard file.count >= headerSize else { throw DepzError.invalidArgument("firmware file: \(file.count) bytes are too short") }
        guard Array(file[0..<8]) == Array("FWDEPZ00".utf8) else { throw DepzError.invalidArgument("not a .fwdepz file") }
        guard Int(Crc.crc16CcittFalse(file[0..<62])) == file.u16le(62) else {
            throw DepzError.invalidArgument("firmware file: the header is damaged")
        }
        guard file.u32le(12) == file.count - headerSize else {
            throw DepzError.invalidArgument("firmware file: \(file.count - headerSize) bytes of firmware, the header says \(file.u32le(12))")
        }
        guard file[20] == 0, file[21] == 1 else { throw DepzError.invalidArgument("firmware file: section \(file[20]) of \(file[21])") }
        address = file.u32le(8)
        crc32 = UInt32(file.u32le(16))
        payload = Array(file[headerSize...])
    }

    public init(contentsOf url: URL) throws { try self.init([UInt8](Data(contentsOf: url))) }
}

/// Application firmware that DEPZ encrypted for single boards (bootloader BOOTDEPZ_v1.30 on), from the
/// contents of an encrypted firmware file. A board refuses what was not made for it before it erases anything.
public struct EncryptedFirmware: Sendable {
    struct Part: Decodable, Sendable {
        let serial_number: String
        let app_start: Int
        let app_size: Int
        let app_crc32: UInt32
        let begin: Data
        let pages: [Data]
    }
    private struct File: Decodable {
        let format: String
        let version: Int
        let boards: [Part]
    }

    let parts: [Part]
    /// The boards the file is for.
    public var serialNumbers: [String] { parts.map(\.serial_number) }

    public init(_ file: Data) throws {
        let content: File
        do { content = try JSONDecoder().decode(File.self, from: file) } catch {
            throw DepzError.invalidArgument("not an encrypted firmware file")
        }
        guard content.format == "depz-encrypted-firmware", content.version == 1 else {
            throw DepzError.invalidArgument("encrypted firmware file: unknown format \(content.format) \(content.version)")
        }
        parts = content.boards
    }

    public init(contentsOf url: URL) throws { try self.init(Data(contentsOf: url)) }

    func part(for serial: String) throws -> Part {
        guard let part = parts.first(where: { $0.serial_number == serial }) else {
            throw DepzError.invalidArgument("the file has no firmware for the board \(serial)")
        }
        return part
    }
}

extension Depz {
    /// `updateFirmware` for a board that takes only encrypted firmware. Needs no internet.
    public static func updateFirmware(
        _ board: DepzBoard, with firmware: EncryptedFirmware, progress: @escaping @Sendable (Double) -> Void = { _ in }
    ) async throws -> DepzBoard {
        try await update(board, check: { _ = try firmware.part(for: $0) }, progress: progress) {
            try $0.flash(firmware.part(for: $1), progress: progress)
        }
    }

    /// Replaces the firmware of a board; returns the board as it is attached afterwards. Close the board
    /// first. `progress` gets 0…1, from a background thread.
    ///
    ///     let image = try FirmwareImage(contentsOf: url)
    ///     let board = try await Depz.updateFirmware(board, with: image) { print($0) }
    ///
    /// Works over the serial port and over MIDI; over MIDI the board needs the bootloader BOOTDEPZ_v1.30
    /// or newer. With an older one nothing is erased and this throws: the board runs its firmware again
    /// after it was replugged. A board whose update was cut off stays in its bootloader: call this again.
    /// On iPhone and iPad the app has to stay on the screen.
    public static func updateFirmware(
        _ board: DepzBoard, with image: FirmwareImage, progress: @escaping @Sendable (Double) -> Void = { _ in }
    ) async throws -> DepzBoard {
        try await update(board, check: { _ in }, progress: progress) { bootloader, _ in try bootloader.flash(image, progress: progress) }
    }

    /// `check` gets the serial number while the board still runs its application.
    private static func update(
        _ board: DepzBoard, check: @escaping @Sendable (String) throws -> Void, progress: @escaping @Sendable (Double) -> Void,
        flash: @escaping @Sendable (Bootloader, String) throws -> Void
    ) async throws -> DepzBoard {
        progress(0)
        let serial: String = try await blocking {
            let device = DepzDevice(link: try board.openLink(), timeout: 1)
            defer { device.close() }
            let serial = try device.getSerialNumber()
            try check(serial)
            if try device.identify().mode == .app { try device.enterBootloaderMode() }
            return serial
        }
        let found: (DepzBoard, DepzDevice)
        do {
            found = try await find(serial, like: board, bootloader: true)
        } catch {
            guard case .serial = board.connection else {
                throw DepzError.notSupported(
                    "\(board.name): its bootloader does not answer over MIDI (BOOTDEPZ_v1.30 and newer do); nothing was erased, "
                        + "replug the board and update it over its serial port")
            }
            throw error
        }
        let bootloader = Bootloader(device: found.1)
        try await blocking {
            defer { bootloader.device.close() }
            try flash(bootloader, serial)
            try bootloader.startApplication()
        }
        let (after, device) = try await find(serial, like: board, bootloader: false)
        try await blocking { device.close() }
        progress(1)
        return after
    }

    /// Waits for the board with this serial number to come back from its restart, on the same kind of connection.
    private static func find(_ serial: String, like old: DepzBoard, bootloader: Bool) async throws -> (DepzBoard, DepzDevice) {
        let deadline = Date(timeIntervalSinceNow: 15)
        while Date() < deadline {
            // A MIDI port has only a name: those of its model are asked for the number.
            for board in try await boards() where board.connection.isSerial == old.connection.isSerial {
                guard board.serialNumber.map({ $0 == serial }) ?? (board.pid == old.pid) else { continue }
                let device: DepzDevice? = try await blocking {
                    guard let link = try? board.openLink() else { return nil }
                    let device = DepzDevice(link: link, timeout: 0.6)
                    if let mode = try? device.identify().mode, (mode == .bootloader) == bootloader,
                        (try? device.getSerialNumber()) == serial
                    {
                        return device
                    }
                    device.close()
                    return nil
                }
                if let device { return (board, device) }
            }
            try await Task.sleep(nanoseconds: 300_000_000)
        }
        throw DepzError.noDevice(
            "\(old.name): the board did not come back \(bootloader ? "in its bootloader" : "with its firmware running")")
    }
}

extension DepzBoard.Connection {
    fileprivate var isSerial: Bool {
        if case .serial = self { return true }
        return false
    }
}

/// The commands of a board's bootloader (contract 06). It frames packets as the application does, but the
/// codes mean other things.
struct Bootloader: @unchecked Sendable {
    enum Cmd: Int { case bootApplication = 0x01, getFlashInfo = 0x08, eraseApp = 0x09, writePage = 0x0A, verifyAppCrc = 0x0C, beginUpdate = 0x0E, writePageEnc = 0x0F }
    enum Rpt: Int { case flashInfo = 0x89, writePage = 0x8A, verifyAppCrc = 0x8C }
    static let pageTries = 3
    static let errAuth = 0x07

    let device: DepzDevice

    private func ask<T>(
        _ cmd: Cmd, _ payload: [UInt8], _ report: Rpt, size: Int, timeout: TimeInterval, decode: @escaping ([UInt8]) throws -> T
    ) throws -> T {
        try device.request(cmd.rawValue, payload, timeout: timeout) { p in
            guard p.cmd == report.rawValue, p.payload.first == UInt8(cmd.rawValue), p.payload.count >= size else { return nil }
            return try decode(p.payload)
        }
    }

    /// A reply with a status and a CRC-32.
    private func askCrc(_ cmd: Cmd, _ payload: [UInt8], _ report: Rpt, timeout: TimeInterval) throws -> UInt32 {
        let (status, crc) = try ask(cmd, payload, report, size: 6, timeout: timeout) { ($0.u8(1), UInt32($0.u32le(2))) }
        guard status == 0 else { throw DepzError.status(cmd: cmd.rawValue, status: status) }
        return crc
    }

    func flash(_ image: FirmwareImage, progress: (Double) -> Void) throws {
        device.txCrcType = .crc16
        let (page, start, size) = try ask(.getFlashInfo, [], .flashInfo, size: 13, timeout: 5) { ($0.u16le(1), $0.u32le(5), $0.u32le(9)) }
        guard page > 0, size % page == 0 else {
            throw DepzError.invalidReply(cmd: Cmd.getFlashInfo.rawValue, "pages of \(page) bytes in \(size)")
        }
        guard image.address == start else {
            throw DepzError.invalidArgument("the firmware is for address 0x\(hexDigits(image.address, 8)), the board has it at 0x\(hexDigits(start, 8))")
        }
        guard image.payload.count <= size else { throw DepzError.invalidArgument("the firmware does not fit the board") }

        try device.requestOk(Cmd.eraseApp.rawValue, timeout: 15)
        progress(0.1)
        for at in stride(from: 0, to: image.payload.count, by: page) {
            let chunk = Array(image.payload[at..<min(at + page, image.payload.count)])
            var request = [UInt8]()
            request.putLE(start + at, 4)
            request.putLE(chunk.count, 2)
            request += chunk
            try write(request, crc: Crc.crc32IsoHdlc(chunk))
            progress(0.1 + 0.8 * Double(at + chunk.count) / Double(image.payload.count))
        }
        guard try askCrc(.verifyAppCrc, [], .verifyAppCrc, timeout: 10) == image.crc32 else {
            throw DepzError.io("the firmware on the board is not the file's")
        }
    }

    func flash(_ firmware: EncryptedFirmware.Part, progress: (Double) -> Void) throws {
        device.txCrcType = .crc16
        let (start, size) = try ask(.getFlashInfo, [], .flashInfo, size: 13, timeout: 5) { ($0.u32le(5), $0.u32le(9)) }
        guard firmware.app_start == start, firmware.app_size <= size else {
            throw DepzError.invalidArgument("the firmware does not fit this board's bootloader")
        }
        do {
            try device.requestOk(Cmd.beginUpdate.rawValue, [UInt8](firmware.begin), timeout: 10)
        } catch DepzError.status(_, Self.errAuth) {
            throw DepzError.invalidArgument("this firmware was not encrypted for this board; nothing was erased")
        }
        try device.requestOk(Cmd.eraseApp.rawValue, timeout: 15)
        progress(0.1)
        for (i, page) in firmware.pages.enumerated() {
            try device.requestOk(Cmd.writePageEnc.rawValue, [UInt8](page), timeout: 5)
            progress(0.1 + 0.8 * Double(i + 1) / Double(firmware.pages.count))
        }
        guard try askCrc(.verifyAppCrc, [], .verifyAppCrc, timeout: 10) == firmware.app_crc32 else {
            throw DepzError.io("the firmware on the board is not the file's")
        }
    }

    private func write(_ request: [UInt8], crc: UInt32) throws {
        for left in (0..<Self.pageTries).reversed() {
            do {
                if try askCrc(.writePage, request, .writePage, timeout: 5) == crc { return }
                if left == 0 { throw DepzError.io("a page of the board's flash does not read back as written") }
            } catch let e as DepzError {
                switch e {
                case .timeout where left > 0, .status where left > 0: continue
                default: throw e
                }
            }
        }
    }

    /// The board leaves without an answer.
    func startApplication() throws {
        try device.send(Cmd.bootApplication.rawValue)
        Thread.sleep(forTimeInterval: 0.2)
    }
}
