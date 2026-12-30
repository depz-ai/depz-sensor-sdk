import Foundation

/// Argument checks and little-endian (sensor registers: big-endian) fields.
enum Wire {
    /// `value` when it fits an unsigned field of `bits`, else `invalidArgument`.
    @discardableResult
    static func checkUint(_ name: String, _ value: Int, _ bits: Int) throws -> Int {
        guard value >= 0, bits >= 63 || value < 1 << bits else {
            throw DepzError.invalidArgument("\(name): \(value) out of range for u\(bits)")
        }
        return value
    }

    /// `value` when it fits a signed field of `bits`, else `invalidArgument`.
    @discardableResult
    static func checkInt(_ name: String, _ value: Int, _ bits: Int) throws -> Int {
        let lim = 1 << (bits - 1)
        guard value >= -lim, value < lim else {
            throw DepzError.invalidArgument("\(name): \(value) out of range for i\(bits)")
        }
        return value
    }

    /// Refuses a payload shorter than its fields.
    static func need(_ what: String, _ p: [UInt8], _ n: Int) throws {
        guard p.count >= n else { throw DepzError.invalidArgument("\(what): need \(n) bytes, got \(p.count)") }
    }
}

/// Fields of a payload, by offset. The caller checked the length.
extension Array where Element == UInt8 {
    func u8(_ at: Int) -> Int { Int(self[at]) }
    func i8(_ at: Int) -> Int { Int(Int8(bitPattern: self[at])) }
    func u16le(_ at: Int) -> Int { Int(self[at]) | Int(self[at + 1]) << 8 }
    func i16le(_ at: Int) -> Int { Int(Int16(truncatingIfNeeded: u16le(at))) }
    func u32le(_ at: Int) -> Int { u16le(at) | u16le(at + 2) << 16 }
    func i32le(_ at: Int) -> Int { Int(Int32(truncatingIfNeeded: u32le(at))) }
    func u64le(_ at: Int) -> UInt64 { UInt64(u32le(at)) | UInt64(u32le(at + 4)) << 32 }
    func u16be(_ at: Int) -> Int { Int(self[at]) << 8 | Int(self[at + 1]) }
    func i16be(_ at: Int) -> Int { Int(Int16(truncatingIfNeeded: u16be(at))) }
    func u32be(_ at: Int) -> Int { u16be(at) << 16 | u16be(at + 2) }
    func f32le(_ at: Int) -> Float { Float(bitPattern: UInt32(u32le(at))) }

    /// Appends the low `bytes` bytes of `v`, little-endian; higher bits are dropped.
    mutating func putLE(_ v: Int, _ bytes: Int) {
        for i in 0..<bytes { append(UInt8(truncatingIfNeeded: v >> (8 * i))) }
    }
    mutating func putBE(_ v: Int, _ bytes: Int) {
        for i in stride(from: bytes - 1, through: 0, by: -1) { append(UInt8(truncatingIfNeeded: v >> (8 * i))) }
    }

    /// "a5c3…"
    var hex: String {
        var out = [UInt8]()
        out.reserveCapacity(count * 2)
        let digits = [UInt8]("0123456789abcdef".utf8)
        for b in self {
            out.append(digits[Int(b >> 4)])
            out.append(digits[Int(b & 15)])
        }
        return String(decoding: out, as: UTF8.self)
    }

    /// Nil when `hex` is not pairs of hex digits.
    init?(hex: String) {
        let chars = [UInt8](hex.utf8)
        guard chars.count % 2 == 0 else { return nil }
        func digit(_ c: UInt8) -> UInt8? {
            switch c {
            case 48...57: return c - 48
            case 97...102: return c - 87
            case 65...70: return c - 55
            default: return nil
            }
        }
        self.init()
        reserveCapacity(chars.count / 2)
        for i in stride(from: 0, to: chars.count, by: 2) {
            guard let h = digit(chars[i]), let l = digit(chars[i + 1]) else { return nil }
            append(h << 4 | l)
        }
    }
}

extension NSLocking {
    func locked<R>(_ body: () throws -> R) rethrows -> R {
        lock()
        defer { unlock() }
        return try body()
    }
}
