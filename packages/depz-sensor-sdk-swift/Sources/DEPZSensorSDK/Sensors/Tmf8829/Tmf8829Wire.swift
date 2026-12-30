extension Tmf8829 {
    enum Cmd: Int { case readReg = 0x32, writeReg, startStream = 0x35, stopStream, getInfo }
    enum Rpt: Int { case regData = 0x91, info, frame, event }

    static let readMax = 1024, writeMax = 1023

    static func encodeRead(_ address: Int, count: Int) throws -> [UInt8] {
        try Wire.checkUint("address", address, 8)
        guard (1...readMax).contains(count) else { throw DepzError.invalidArgument("count: \(count), must be 1...\(readMax)") }
        return [UInt8(address), UInt8(count & 0xFF), UInt8(count >> 8)]
    }
    static func encodeWrite(_ address: Int, _ data: [UInt8]) throws -> [UInt8] {
        try Wire.checkUint("address", address, 8)
        guard (1...writeMax).contains(data.count) else { throw DepzError.invalidArgument("\(data.count) bytes, must be 1...\(writeMax)") }
        return [UInt8(address)] + data
    }
    /// `interrupts` 1: results, 2: motion, 4: proximity, 8: histograms; `flags` 1: reference frames.
    static func encodeStart(interrupts: Int, flags: Int) throws -> [UInt8] {
        guard (1...15).contains(interrupts) else { throw DepzError.invalidArgument("interrupts: \(interrupts), must be 1...15") }
        guard (0...1).contains(flags) else { throw DepzError.invalidArgument("flags: \(flags), must be 0 or 1") }
        return [UInt8(interrupts), UInt8(flags)]
    }

    struct RegData {
        let timestampUs: UInt64
        let data: [UInt8]
        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_TMF_REG_DATA", p, 9)
            guard p.u8(0) == Cmd.readReg.rawValue else { throw DepzError.invalidArgument("RPT_TMF_REG_DATA: answers cmd \(hex8(p.u8(0)))") }
            (timestampUs, data) = (p.u64le(1), Array(p[9...]))
        }
    }

    /// Counters of the board. Those of frames begin again at `start()`.
    public struct BridgeInfo: Sendable, Equatable {
        /// Since the board was powered.
        public let intEdges: Int
        public let frames, framesAborted, frameErrors, spiTimeouts: Int
        /// The sensor's interrupt line now; 0: asserted.
        public let intLevel: Int
        public let streaming: Bool
        public let intMask, lastIntStatus, lastFifoStatus: Int

        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_TMF_INFO", p, 25)
            (intEdges, frames, framesAborted, frameErrors, spiTimeouts) = (p.u32le(0), p.u32le(4), p.u32le(8), p.u32le(12), p.u32le(16))
            (intLevel, streaming, intMask, lastIntStatus, lastFifoStatus) = (p.u8(20), p[21] != 0, p.u8(22), p.u8(23), p.u8(24))
        }
    }

    struct Event {
        static let badHeader = 1
        let timestampUs: UInt64
        let intStatus, code, frameId, fifoStatus: Int
        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_TMF_EVENT", p, 12)
            (timestampUs, intStatus, code, frameId, fifoStatus) = (p.u64le(0), p.u8(8), p.u8(9), p.u8(10), p.u8(11))
        }
    }

    /// A piece of a frame.
    struct Chunk {
        /// When the frame's header was read: with the sensor's clock in it, a pair of times.
        let timestampUs: UInt64
        let fullSize, offset, frameSeq: Int
        /// The interrupt that announced the frame; 0: not known.
        let edgeUs: UInt64
        let data: [UInt8]
        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_TMF_FRAME", p, 21)
            (timestampUs, fullSize, offset, frameSeq, edgeUs) = (p.u64le(0), p.u16le(8), p.u16le(10), p.u8(12), p.u64le(13))
            data = Array(p[21...])
        }
    }

    /// Puts frames together.
    struct Reassembler {
        struct Frame {
            let timestampUs, edgeUs: UInt64
            let frameSeq: Int
            let data: [UInt8]
        }
        private(set) var completed = 0, discarded = 0
        /// Frames the board dropped.
        private(set) var seqGaps = 0
        private var head: Chunk?
        private var held: [UInt8] = []
        private var nextSeq: Int?

        /// The frame that `chunk` completes.
        mutating func feed(_ chunk: Chunk) -> Frame? {
            if chunk.offset == 0 {
                if head != nil { discarded += 1 }
                if let nextSeq { seqGaps += (chunk.frameSeq - nextSeq) & 0xFF }
                nextSeq = (chunk.frameSeq + 1) & 0xFF
                (head, held) = (chunk, chunk.data)
            } else if let head, chunk.frameSeq == head.frameSeq, chunk.fullSize == head.fullSize, chunk.offset == held.count {
                held += chunk.data
            } else {
                if head != nil { discarded += 1 }
                head = nil
                return nil
            }
            guard held.count >= chunk.fullSize else { return nil }
            head = nil
            guard held.count == chunk.fullSize else {
                discarded += 1
                return nil
            }
            completed += 1
            return Frame(timestampUs: chunk.timestampUs, edgeUs: chunk.edgeUs, frameSeq: chunk.frameSeq, data: held)
        }
    }
}
