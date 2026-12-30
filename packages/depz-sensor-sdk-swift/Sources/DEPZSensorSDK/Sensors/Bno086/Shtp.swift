/// The frames between the board and the BNO08x hub.
enum Shtp {
    enum Channel: Int, CaseIterable { case command = 0, executable, control, input, inputWake, gyroRotation }
    /// The one byte of a cargo on the executable channel. The hub sends 1 when it has reset.
    enum Executable: UInt8 { case reset = 1, on, sleep }

    static let headerSize = 4
    /// A transmit slot of the board.
    static let maxTxFrame = 64

    struct Header: Equatable {
        var length, channel, seq: Int
        var continuation = false

        func pack() throws -> [UInt8] {
            try Wire.checkUint("length", length, 15)
            try Wire.checkUint("channel", channel, 8)
            try Wire.checkUint("seq", seq, 8)
            var out = [UInt8]()
            out.putLE(length | (continuation ? 0x8000 : 0), 2)
            return out + [UInt8(channel), UInt8(seq)]
        }
    }

    struct Cargo: Equatable {
        let channel, seq: Int
        let payload: [UInt8]
        /// When its first piece was captured, the board's clock.
        let captureUs: UInt64
    }

    /// Numbers the frames to the hub, puts together the cargos from it.
    struct Layer {
        private struct Partial {
            let seq, expected: Int
            let captureUs: UInt64
            var data: [UInt8]
        }
        /// Cargos that did not become whole, and frames of no channel.
        private(set) var discarded = 0
        private var txSeqs = [Int](repeating: 0, count: Channel.allCases.count)
        private var partials: [Int: Partial] = [:]

        mutating func nextFrame(_ channel: Int, _ payload: [UInt8]) throws -> [UInt8] {
            let length = headerSize + payload.count
            guard length <= maxTxFrame else {
                throw DepzError.invalidArgument("\(payload.count) bytes are too many for one frame to the hub")
            }
            guard txSeqs.indices.contains(channel) else { throw DepzError.invalidArgument("no hub channel \(channel)") }
            let header = try Header(length: length, channel: channel, seq: txSeqs[channel]).pack()
            txSeqs[channel] = (txSeqs[channel] + 1) & 0xFF
            return header + payload
        }

        /// The cargo that `frame` completes.
        mutating func feed(_ frame: [UInt8], captureUs: UInt64) -> Cargo? {
            guard frame.count >= headerSize, frame.u16le(0) & 0x7FFF >= headerSize else { return nil }  // nothing to read
            let channel = frame.u8(2)
            guard txSeqs.indices.contains(channel) else {
                discarded += 1
                return nil
            }
            let old = partials.removeValue(forKey: channel)
            var now: Partial
            if frame.u16le(0) & 0x8000 != 0 {
                guard let old else {
                    discarded += 1
                    return nil
                }
                now = old
            } else {
                if old != nil { discarded += 1 }
                now = Partial(seq: frame.u8(3), expected: frame.u16le(0) - headerSize, captureUs: captureUs, data: [])
            }
            now.data += frame[headerSize...]
            if now.data.count == now.expected {
                return Cargo(channel: channel, seq: now.seq, payload: now.data, captureUs: now.captureUs)
            }
            if now.data.count < now.expected { partials[channel] = now } else { discarded += 1 }
            return nil
        }

        /// The hub counts from 0 again.
        mutating func resetTx() { txSeqs = txSeqs.map { _ in 0 } }
    }
}
