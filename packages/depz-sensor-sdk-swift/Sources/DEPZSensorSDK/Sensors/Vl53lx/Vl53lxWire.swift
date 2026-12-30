import Foundation

/// The register bridge of the 1D family: commands and reports.
enum Vl53lxWire {
    enum Cmd: Int {
        case readReg = 0x32, writeReg, xshut, startStream, stopStream, getInfo, setI2cSpeed, setAddrWidth, clearI2cErrors
    }
    enum Rpt: Int { case regData = 0x91, info, stream }

    /// The most data of one register transfer.
    static let maxTransfer = 253
    static let maxClearSteps = 4

    static func readReg(_ addr: Int, _ count: Int) throws -> [UInt8] {
        try checkTransfer(addr, count)
        return words(addr, count)
    }

    static func writeReg(_ addr: Int, _ data: [UInt8]) throws -> [UInt8] {
        try checkTransfer(addr, data.count)
        return words(addr) + data
    }

    private static func checkTransfer(_ addr: Int, _ count: Int) throws {
        try Wire.checkUint("register", addr, 16)
        guard 1...maxTransfer ~= count, addr + count <= 0x10000 else {
            throw DepzError.invalidArgument("a transfer has 1...\(maxTransfer) bytes and ends by 0xFFFF, not \(count) at \(addr)")
        }
    }

    /// `clear`: what the board writes after every read of the block, to let the sensor go on.
    static func startStream(_ addr: Int, _ count: Int, clear: [(Int, Int)], flags: Int = 0) throws -> [UInt8] {
        guard clear.count <= maxClearSteps else {
            throw DepzError.invalidArgument("at most \(maxClearSteps) interrupt-release steps, got \(clear.count)")
        }
        try Wire.checkUint("register", addr, 16)
        try Wire.checkUint("length", count, 16)
        try Wire.checkUint("flags", flags, 8)
        var out = words(addr, count) + [UInt8(flags), UInt8(clear.count)]
        for (addr, value) in clear {
            out.putLE(try Wire.checkUint("register", addr, 16), 2)
            out.putLE(try Wire.checkUint("value", value, 8), 1)
        }
        return out
    }

    static func setI2cSpeed(_ khz: Int) throws -> [UInt8] { words(try Wire.checkUint("speed", khz, 16)) }

    static func setAddrWidth(_ width: Int) throws -> [UInt8] {
        guard 1...2 ~= width else { throw DepzError.invalidArgument("a register address has 1 or 2 bytes, not \(width)") }
        return [UInt8(width)]
    }

    private static func words(_ v: Int...) -> [UInt8] { v.reduce(into: []) { $0.putLE($1, 2) } }

    /// A register block the board read.
    struct Block {
        let timestampUs: UInt64
        let data: [UInt8]

        init(regData p: [UInt8]) throws {
            try Wire.need("RPT_VL53_REG_DATA", p, 9)
            (timestampUs, data) = (p.u64le(1), Array(p[9...]))
        }

        init(stream p: [UInt8]) throws {
            try Wire.need("RPT_VL53_STREAM", p, 12)
            let end = 12 + p.u16le(10)
            try Wire.need("RPT_VL53_STREAM data", p, end)
            (timestampUs, data) = (p.u64le(0), Array(p[12..<end]))
        }
    }
}

extension Vl53lx {
    /// The state of the board's bridge to the sensor. The counters wrap: look at how they grow.
    public struct BridgeInfo: Sendable, Equatable {
        public enum I2cError: Int, Sendable { case none = 0, nack, timeout, bus }
        /// Interrupts of the sensor.
        public let intEdges: Int
        /// Measurements lost since the stream started because the bus was busy; one may be lost to the stop.
        public let slotsSkipped: Int
        /// Since the sensor was initialized.
        public let i2cErrors: Int
        /// Nil: a code this SDK does not know.
        public let lastI2cError: I2cError?
        public let xshutLevel: Int
        public let intLevel: Int
        public let i2cKhz: Int
        /// Bytes of a register address.
        public let addrWidth: Int
        public let nClear: Int
        /// Measurements lost since the stream started because the host did not take them in time.
        public let framesDropped: Int

        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_VL53_INFO", p, 23)
            (intEdges, slotsSkipped, i2cErrors) = (p.u32le(0), p.u32le(4), p.u32le(8))
            (lastI2cError, xshutLevel, intLevel) = (I2cError(rawValue: p.u8(12)), p.u8(13), p.u8(14))
            (i2cKhz, addrWidth, nClear, framesDropped) = (p.u16le(15), p.u8(17), p.u8(18), p.u32le(19))
        }
    }
}

/// The way of the drivers to the sensor's registers. Words are big-endian.
protocol Vl53lxBus: AnyObject {
    func read(_ addr: Int, _ count: Int) throws -> [UInt8]
    func write(_ addr: Int, _ data: [UInt8]) throws
    func setI2cSpeed(_ khz: Int) throws
    func setAddrWidth(_ width: Int) throws
    /// Restarts the sensor with its reset line.
    func resetSensor() throws
}

extension Vl53lxBus {
    func read8(_ addr: Int) throws -> Int { try read(addr, 1).u8(0) }
    func read16(_ addr: Int) throws -> Int { try read(addr, 2).u16be(0) }
    func read32(_ addr: Int) throws -> Int { try read(addr, 4).u32be(0) }

    /// These write the low bits of `v`.
    func write8(_ addr: Int, _ v: Int) throws { try write(addr, [UInt8(truncatingIfNeeded: v)]) }
    func write16(_ addr: Int, _ v: Int) throws { try write(addr, v, 2) }
    func write32(_ addr: Int, _ v: Int) throws { try write(addr, v, 4) }
    private func write(_ addr: Int, _ v: Int, _ bytes: Int) throws {
        var data = [UInt8]()
        data.putBE(v, bytes)
        try write(addr, data)
    }

    /// For registers written one after another.
    func write8(_ pairs: [(Int, Int)]) throws {
        for (addr, v) in pairs { try write8(addr, v) }
    }
}

/// The registers over the board's connection.
final class Vl53lxBridge: Vl53lxBus {
    private let core: Connection
    /// When the board read the last block.
    private(set) var lastTimestampUs: UInt64 = 0

    init(_ core: Connection) { self.core = core }

    func read(_ addr: Int, _ count: Int) throws -> [UInt8] {
        var out = [UInt8]()
        while out.count < count {
            let n = min(count - out.count, Vl53lxWire.maxTransfer)
            let payload = try Vl53lxWire.readReg(addr + out.count, n)
            let block = try core.request(Vl53lxWire.Cmd.readReg.rawValue, payload, timeout: 2) { p in
                guard p.cmd == Vl53lxWire.Rpt.regData.rawValue else { return nil }
                let block = try Vl53lxWire.Block(regData: p.payload)
                guard block.data.count == n else {
                    throw DepzError.invalidArgument("register \(addr): expected \(n) bytes, got \(block.data.count)")
                }
                return block
            } as! Vl53lxWire.Block
            lastTimestampUs = block.timestampUs
            out += block.data
        }
        return out
    }

    func write(_ addr: Int, _ data: [UInt8]) throws {
        for at in stride(from: 0, to: data.count, by: Vl53lxWire.maxTransfer) {
            let piece = Array(data[at..<min(at + Vl53lxWire.maxTransfer, data.count)])
            try ok(.writeReg, Vl53lxWire.writeReg(addr + at, piece), timeout: 2)
        }
    }

    func setI2cSpeed(_ khz: Int) throws { try ok(.setI2cSpeed, Vl53lxWire.setI2cSpeed(khz)) }
    func setAddrWidth(_ width: Int) throws { try ok(.setAddrWidth, Vl53lxWire.setAddrWidth(width)) }
    func resetSensor() throws { try xshut(.reset) }
    func xshut(_ action: Vl53lx.Xshut) throws { try ok(.xshut, [UInt8(action.rawValue)], timeout: 1) }

    /// After an init: a sensor that restarts does not answer for a moment, and that is no bus fault.
    func clearI2cErrors() throws {
        do { try ok(.clearI2cErrors) } catch DepzError.status(_, Common.Status.invalidCmd.rawValue) {
            throw DepzError.notSupported("the board's firmware is older than v0.24 and cannot run this SDK's drivers: update it")
        }
    }

    func ok(_ cmd: Vl53lxWire.Cmd, _ payload: [UInt8] = [], timeout: TimeInterval? = nil) throws {
        _ = try core.request(cmd.rawValue, payload, timeout: timeout, matcher: nil)
    }
}
