/// The CRCs of the DEPZ transport.
public enum Crc {
    private static func table<T: FixedWidthInteger & UnsignedInteger>(_ poly: T) -> [T] {
        (0..<256).map { i in
            var crc = T(i)
            for _ in 0..<8 { crc = crc & 1 != 0 ? (crc >> 1) ^ poly : crc >> 1 }
            return crc
        }
    }
    private static let table8: [UInt8] = table(0x8C)
    private static let table16: [UInt16] = table(0xA001)
    private static let table32: [UInt32] = table(0xEDB8_8320)

    /// CRC-8/MAXIM.
    public static func crc8Maxim(_ data: some Sequence<UInt8>) -> UInt8 {
        data.reduce(0) { table8[Int($0 ^ $1)] }
    }
    /// CRC-16/MODBUS.
    public static func crc16Modbus(_ data: some Sequence<UInt8>) -> UInt16 {
        data.reduce(0xFFFF) { ($0 >> 8) ^ table16[Int(UInt8(truncatingIfNeeded: $0) ^ $1)] }
    }
    /// CRC-32/ISO-HDLC.
    public static func crc32IsoHdlc(_ data: some Sequence<UInt8>) -> UInt32 {
        ~data.reduce(0xFFFF_FFFF) { ($0 >> 8) ^ table32[Int(UInt8(truncatingIfNeeded: $0) ^ $1)] }
    }
    /// CRC-16/CCITT-FALSE: the header of a `.fwdepz` file only.
    public static func crc16CcittFalse(_ data: some Sequence<UInt8>) -> UInt16 {
        data.reduce(0xFFFF) { crc, b in
            var c = crc ^ UInt16(b) << 8
            for _ in 0..<8 { c = c & 0x8000 != 0 ? (c << 1) ^ 0x1021 : c << 1 }
            return c
        }
    }
}

/// The payload CRC of a packet, in the two top bits of its size field.
public enum CrcType: Int, Sendable, CaseIterable {
    case none = 0, crc8, crc16, crc32

    var size: Int { [0, 1, 2, 4][rawValue] }
}

/// Packet framing. An empty payload never carries CRC bytes, whatever its header says.
public enum Framing {
    public static let magic: [UInt8] = [0xA5, 0xC3]
    public static let headerSize = 7
    public static let maxPayload = 0x3FFF

    static func trailer(_ type: CrcType, _ payload: some Collection<UInt8>) -> [UInt8] {
        guard !payload.isEmpty else { return [] }
        var out = [UInt8]()
        switch type {
        case .none: break
        case .crc8: out.append(Crc.crc8Maxim(payload))
        case .crc16: out.putLE(Int(Crc.crc16Modbus(payload)), 2)
        case .crc32: out.putLE(Int(Crc.crc32IsoHdlc(payload)), 4)
        }
        return out
    }

    /// One packet. `seq` goes on the wire modulo 256.
    public static func buildPacket(cmd: Int, payload: [UInt8] = [], seq: Int = 0, crcType: CrcType = .none) throws -> [UInt8] {
        guard payload.count <= maxPayload else {
            throw DepzError.invalidArgument("payload too long: \(payload.count) > \(maxPayload)")
        }
        try Wire.checkUint("cmd", cmd, 8)
        try Wire.checkUint("seq", seq, 32)
        var out = magic
        out.reserveCapacity(headerSize + payload.count + 4)
        out.putLE(payload.count | crcType.rawValue << 14, 2)
        out.append(UInt8(cmd))
        out.append(UInt8(seq & 0xFF))
        out.append(Crc.crc8Maxim(out[2..<6]))
        out += payload
        out += trailer(crcType, payload)
        return out
    }
}

/// A decoded packet.
public struct Packet: Sendable, Equatable {
    public let cmd: Int
    public let seq: Int
    public let payload: [UInt8]
}

/// Takes bytes in any pieces, gives packets.
public struct PacketParser {
    public enum Event: Sendable, Equatable {
        case packet(Packet)
        /// Skipped while looking for a header. Where one such event ends and the next begins depends on
        /// how the bytes came in; their concatenation does not.
        case trash([UInt8])
        /// The header was right, the payload's CRC was not.
        case crcError(cmd: Int, seq: Int)
    }

    /// Bytes not consumed yet.
    public private(set) var residue: [UInt8] = []
    public private(set) var headerErrors = 0

    public init() {}

    public mutating func feed(_ data: [UInt8]) -> [Event] {
        residue += data
        var out: [Event] = []
        var at = 0
        while let event = next(&at) { out.append(event) }
        residue.removeFirst(at)
        return out
    }

    private mutating func next(_ at: inout Int) -> Event? {
        let left = residue.count - at
        var pos = at
        while pos + 1 < residue.count, !(residue[pos] == Framing.magic[0] && residue[pos + 1] == Framing.magic[1]) { pos += 1 }
        func trash(_ n: Int) -> Event {
            defer { at += n }
            return .trash(Array(residue[at..<at + n]))
        }
        if pos + 1 >= residue.count {
            // the last byte may be the first half of a magic
            return left > 1 ? trash(left - 1) : nil
        }
        if pos > at { return trash(pos - at) }
        guard left >= Framing.headerSize else { return nil }
        guard Crc.crc8Maxim(residue[at + 2..<at + 6]) == residue[at + 6] else {
            headerErrors += 1
            return trash(1)
        }
        let field = residue.u16le(at + 2)
        let size = field & Framing.maxPayload
        let type = CrcType(rawValue: field >> 14)!
        let crcAt = at + Framing.headerSize + size
        let end = crcAt + (size > 0 ? type.size : 0)
        guard end <= residue.count else { return nil }
        let cmd = residue.u8(at + 4), seq = residue.u8(at + 5)
        let payload = Array(residue[at + Framing.headerSize..<crcAt])
        let good = end == crcAt || Framing.trailer(type, payload) == Array(residue[crcAt..<end])
        at = end
        return good ? .packet(Packet(cmd: cmd, seq: seq, payload: payload)) : .crcError(cmd: cmd, seq: seq)
    }
}
