import Foundation

/// A MIDI 2.0 connection to one board: words of Universal MIDI Packets, both ways.
protocol MidiPort: AnyObject {
    /// `receive` gets whole packets, `lost` is called when the board went away; both on any thread.
    func open(receive: @escaping ([UInt32]) -> Void, lost: @escaping (String) -> Void) throws
    func send(_ words: [UInt32]) throws
    func close()
    /// The forms to try, each with the seconds to wait for the answer.
    var forms: [(MidiCodec.Form, TimeInterval)] { get }
    /// DATA messages the board may have on the way (contract 17 §4); 0: any number.
    var window: UInt8 { get }
}

extension MidiPort {
    // The board answers at once. A system that shows it as MIDI 1.0 drops the first form.
    var forms: [(MidiCodec.Form, TimeInterval)] { [(.mixedDataSet, 0.5), (.sysex, 1.5)] }
    var window: UInt8 { 0 }
}

/// The messages of the DEPZ byte link over MIDI: Mixed Data Sets, MIDI 2.0's messages for data that is not
/// MIDI, or 7-bit System Exclusive, which also reaches a system that shows the board as MIDI 1.0.
enum MidiCodec {
    enum Kind: UInt8 { case data = 1, open, close, busy, ack }
    enum Form { case mixedDataSet, sysex }

    private static let head: [UInt8] = [0x7D, 0x44, 0x5A]  // the "development" manufacturer id, "DZ"
    private static let setHead: [UInt32] = [0x0001_0001, 0x007D_0000, 0x445A_0000]  // chunk 1 of 1; the same head

    /// At most 65519 bytes of data.
    static func encode(_ kind: Kind, _ data: ArraySlice<UInt8> = [], as form: Form) -> [UInt32] {
        switch form {
        case .mixedDataSet:
            var words = [0x5080_0000 | UInt32(data.count + 16), setHead[0], setHead[1], setHead[2] | UInt32(kind.rawValue)]
            for i in stride(from: data.startIndex, to: data.endIndex, by: 14) {
                append([0x50, 0x90] + data[i..<min(i + 14, data.endIndex)], size: 16, to: &words)
            }
            return words
        case .sysex:
            var body = head + [kind.rawValue]
            for i in stride(from: data.startIndex, to: data.endIndex, by: 7) {
                let group = data[i..<min(i + 7, data.endIndex)]
                body.append(group.enumerated().reduce(0) { $0 | ($1.element >> 7) << $1.offset })
                body += group.map { $0 & 0x7F }
            }
            var words = [UInt32]()
            for i in stride(from: 0, to: body.count, by: 6) {
                let part = body[i..<min(i + 6, body.count)]
                let first = i == 0, last = i + 6 >= body.count
                let status: UInt8 = first ? (last ? 0 : 1) : (last ? 3 : 2)
                append([0x30, status << 4 | UInt8(part.count)] + part, size: 8, to: &words)
            }
            return words
        }
    }

    private static func append(_ packet: [UInt8], size: Int, to words: inout [UInt32]) {
        let bytes = packet + [UInt8](repeating: 0, count: size - packet.count)
        for w in stride(from: 0, to: size, by: 4) { words.append(UInt32(bytes.u32be(w))) }
    }

    struct Decoder {
        private var words: [UInt32] = []
        private var body: [UInt8]?  // of a System Exclusive message
        private var set: (id: UInt32, kind: Kind, size: Int, data: [UInt8])?

        private static let sizes = [1, 1, 1, 2, 2, 4, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4]

        mutating func feed(_ more: [UInt32], _ message: (Kind, [UInt8], Form) -> Void) {
            words += more
            var at = 0
            while at < words.count {
                let type = Int(words[at] >> 28), size = Self.sizes[type]
                guard at + size <= words.count else { break }
                if type == 3 { sysex(words[at..<at + size], message) }
                if type == 5 { mixedDataSet(words[at..<at + size], message) }
                at += size
            }
            words.removeFirst(at)
        }

        private mutating func mixedDataSet(_ w: ArraySlice<UInt32>, _ message: (Kind, [UInt8], Form) -> Void) {
            let w = Array(w), id = w[0] >> 16 & 15
            switch w[0] >> 20 & 15 {
            case 8:
                set = nil
                let size = Int(w[0] & 0xFFFF) - 16  // it counts the header
                guard size >= 0, w[1] == setHead[0], w[2] == setHead[1], w[3] & 0xFFFF_FF00 == setHead[2],
                    let kind = Kind(rawValue: UInt8(w[3] & 0xFF))
                else { return }
                set = (id, kind, size, [])
            case 9:
                guard let left = set.map({ $0.size - $0.data.count }), set?.id == id else { return }
                var bytes = [UInt8]()
                for x in w { bytes.putBE(Int(x), 4) }
                set?.data += bytes[2..<2 + min(14, left)]
            default: return
            }
            if let whole = set, whole.data.count == whole.size {
                set = nil
                message(whole.kind, whole.data, .mixedDataSet)
            }
        }

        private mutating func sysex(_ w: ArraySlice<UInt32>, _ message: (Kind, [UInt8], Form) -> Void) {
            var bytes = [UInt8]()
            for x in w { bytes.putBE(Int(x), 4) }
            let status = bytes[1] >> 4, part = bytes[2..<2 + min(6, Int(bytes[1] & 15))]
            switch status {
            case 0, 1: body = Array(part)
            case 2, 3: body? += part
            default: body = nil
            }
            guard status == 0 || status == 3, let whole = body else { return }
            body = nil
            guard whole.count > head.count, whole.starts(with: head), let kind = Kind(rawValue: whole[head.count]) else { return }
            let rest = whole[(head.count + 1)...]
            var data = [UInt8]()
            data.reserveCapacity(rest.count)
            for i in stride(from: rest.startIndex, to: rest.endIndex, by: 8) {
                let high = rest[i]
                for (k, b) in rest[(i + 1)..<max(i + 1, min(i + 8, rest.endIndex))].enumerated() {
                    data.append(b | (high >> k & 1) << 7)
                }
            }
            message(kind, data, .sysex)
        }
    }
}

/// System Exclusive between its Universal MIDI Packets, as `MidiCodec` has it, and a MIDI 1.0 byte stream.
struct MidiBytes {
    private var body: [UInt8]?
    private var started = false

    static func bytes(_ words: [UInt32]) -> [UInt8] {
        var out = [UInt8]()
        for i in stride(from: 0, to: words.count - 1, by: 2) where words[i] >> 28 == 3 {
            var b = [UInt8]()
            b.putBE(Int(words[i]), 4)
            b.putBE(Int(words[i + 1]), 4)
            let status = b[1] >> 4
            if status < 2 { out.append(0xF0) }
            out += b[2..<2 + min(6, Int(b[1] & 15))]
            if status == 0 || status == 3 { out.append(0xF7) }
        }
        return out
    }

    /// The packets of the next piece, a piece of any size.
    mutating func words(_ stream: [UInt8]) -> [UInt32] {
        var out = [UInt32]()
        func put(_ part: [UInt8], _ status: UInt8) {
            let b = [0x30, status << 4 | UInt8(part.count)] + part + [UInt8](repeating: 0, count: 6 - part.count)
            out += [UInt32(b.u32be(0)), UInt32(b.u32be(4))]
        }
        for b in stream {
            switch b {
            case 0xF8...: continue  // real-time messages may stand inside a System Exclusive
            case 0xF0: (body, started) = ([], false)
            case 0xF7:
                if let part = body { put(part, started ? 3 : 0) }
                body = nil
            case 0x80...: body = nil
            default:
                guard let part = body else { continue }
                if part.count == 6 {
                    put(part, started ? 2 : 1)
                    (body, started) = ([], true)
                }
                body?.append(b)
            }
        }
        return out
    }
}

/// A board over MIDI. The board has one byte link: while a program has its serial port open this one
/// is refused, and a program that opens the serial port ends it.
final class MidiLink: Link, @unchecked Sendable {
    static let chunk = 512  // bytes of the stream in one message to the board
    let name: String
    private let port: MidiPort
    private let state = NSCondition()  // guards the block below
    private var decoder = MidiCodec.Decoder()
    private var incoming: [UInt8] = []
    private var answer: MidiCodec.Kind?
    private var form = MidiCodec.Form.mixedDataSet
    private var opened = false
    private var received: UInt8 = 0, acked: UInt8 = 0  // DATA messages, modulo 256
    private var end: DepzError?

    init(name: String, port: MidiPort) throws {
        (self.name, self.port) = (name, port)
        try port.open(
            receive: { [weak self] in self?.receive($0) },
            lost: { [weak self] in self?.finish(.deviceLost($0)) })
        do {
            for (form, wait) in port.forms {
                try port.send(MidiCodec.encode(.open, port.window > 0 ? [port.window] : [], as: form))
                let deadline = Date(timeIntervalSinceNow: wait)
                let got: MidiCodec.Kind? = try state.locked {
                    while answer == nil {
                        if let end { throw end }
                        if !state.wait(until: deadline) { break }
                    }
                    return answer
                }
                if got == .busy { throw DepzError.io("\(name): another program has the serial port of this board open") }
                if got == .open { return }
            }
            throw DepzError.noDevice("\(name): no answer over MIDI")
        } catch {
            port.close()
            throw error
        }
    }

    deinit { close() }

    private func receive(_ words: [UInt32]) {
        let window = port.window
        let ack: [UInt32]? = state.locked {
            decoder.feed(words) { kind, data, form in
                switch kind {
                case .open where !opened:
                    (answer, self.form, opened) = (.open, form, true)
                    incoming.removeAll()  // what came before belongs to a session somebody left open
                case .open: break  // the answer to the other form, late
                case .busy: if !opened { answer = .busy }
                case .data:
                    if opened {
                        incoming += data
                        received &+= 1
                    }
                case .ack: break
                case .close: if opened, end == nil { end = .deviceLost("\(name): the board ended the MIDI session") }
                }
            }
            state.broadcast()
            guard window > 0, received &- acked >= (window + 1) / 2 else { return nil }
            acked = received
            return MidiCodec.encode(.ack, [received, window], as: form)
        }
        if let ack { try? port.send(ack) }  // a board that is gone: the port tells
    }

    private func finish(_ why: DepzError) {
        state.locked {
            if end == nil { end = why }
            state.broadcast()
        }
    }

    var isClosed: Bool { state.locked { end != nil } }

    func read(timeout: TimeInterval) throws -> [UInt8] {
        let deadline = Date(timeIntervalSinceNow: timeout)
        return try state.locked {
            while incoming.isEmpty {
                if let end { throw end }
                if !state.wait(until: deadline) { return [] }
            }
            defer { incoming = [] }
            return incoming
        }
    }

    func write(_ data: [UInt8]) throws {
        let form: MidiCodec.Form = try state.locked {
            if let end { throw end }
            return self.form
        }
        for i in stride(from: 0, to: data.count, by: Self.chunk) {
            try port.send(MidiCodec.encode(.data, data[i..<min(i + Self.chunk, data.count)], as: form))
        }
    }

    func close() {
        let live: Bool = state.locked {
            defer {
                if end == nil { end = .closed("\(name): closed") }
                state.broadcast()
            }
            return opened && end == nil
        }
        if live { try? port.send(MidiCodec.encode(.close, as: state.locked { form })) }
        port.close()
    }
}
