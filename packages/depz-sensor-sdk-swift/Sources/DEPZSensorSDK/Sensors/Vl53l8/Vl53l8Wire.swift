/// The board's commands: it passes register reads and writes to the sensor and sends its frames.
enum Vl53l8Bridge {
    enum Cmd: Int { case readRegister = 0x32, writeRegister, pinControl, startStream, stopStream, getInfo, setI2cSpeed }
    enum Rpt: Int { case registerData = 0x91, info, frame }

    static let maxFrame = 8192
    static let maxWrite = 2048

    static func encodeRead(_ address: Int, _ count: Int, max: Int) throws -> [UInt8] {
        try check(address, count, max: max)
        var out = [UInt8]()
        out.putLE(address, 2)
        out.putLE(count, 2)
        return out
    }
    static func encodeWrite(_ address: Int, _ data: some Collection<UInt8>) throws -> [UInt8] {
        try check(address, data.count, max: maxWrite)
        var out = [UInt8]()
        out.reserveCapacity(2 + data.count)
        out.putLE(address, 2)
        out += data
        return out
    }
    private static func check(_ address: Int, _ count: Int, max: Int) throws {
        try Wire.checkUint("register address", address, 16)
        guard 1...max ~= count, address + count <= 0x10000 else {
            throw DepzError.invalidArgument("\(count) register bytes at \(address): 1...\(max), up to address 65535")
        }
    }
    static func encodeStartStream(frameSize: Int) throws -> [UInt8] {
        guard 1...maxFrame ~= frameSize else { throw DepzError.invalidArgument("frame size \(frameSize): 1...\(maxFrame)") }
        return [UInt8(frameSize & 0xFF), UInt8(frameSize >> 8)]
    }
    static func encodeI2cSpeed(kHz: Int) throws -> [UInt8] {
        guard 1...0xFFFF ~= kHz else { throw DepzError.invalidArgument("I2C speed \(kHz) kHz: 1...65535") }
        return [UInt8(kHz & 0xFF), UInt8(kHz >> 8)]
    }
}

/// A piece of a frame.
struct Vl53l8Chunk {
    let timestampUs: UInt64
    let fullSize: Int
    let offset: Int
    let data: ArraySlice<UInt8>

    init(_ p: [UInt8]) throws {
        try Wire.need("RPT_VL53_FRAME", p, 12)
        (timestampUs, fullSize, offset, data) = (p.u64le(0), p.u16le(8), p.u16le(10), p[12...])
    }
}

/// Puts frames together from their pieces. A frame with a piece missing or damaged is lost and counted.
struct Vl53l8Reassembler {
    var chunkMax = 1528
    private(set) var completed = 0
    private(set) var discarded = 0
    private var buf: [UInt8] = []
    private var fullSize = 0
    private var timestampUs: UInt64 = 0

    init(chunkMax: Int = 1528) { self.chunkMax = chunkMax }

    mutating func feed(_ c: Vl53l8Chunk) -> (timestampUs: UInt64, data: [UInt8])? {
        let damaged = c.data.count > chunkMax || c.fullSize > Vl53l8Bridge.maxFrame || c.offset + c.data.count > c.fullSize
        if damaged || c.offset == 0 || c.offset != buf.count || c.fullSize != fullSize {
            if !buf.isEmpty { discarded += 1 }
            buf = []
            guard c.offset == 0 else { return nil }
            guard !damaged else {
                discarded += 1
                return nil
            }
            (timestampUs, fullSize) = (c.timestampUs, c.fullSize)
            buf.reserveCapacity(fullSize)
        }
        buf += c.data
        guard fullSize > 0, buf.count == fullSize else { return nil }
        completed += 1
        defer { buf = [] }
        return (timestampUs, buf)
    }
}
