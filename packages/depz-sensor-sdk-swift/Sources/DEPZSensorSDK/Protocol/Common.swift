/// The commands and reports every board has.
public enum Common {
    public enum Cmd: Int, Sendable {
        case bootloader = 0x01, deviceReset, getDeviceName, getNameActiveSoftware, getSerial, syncTime
        case getMcuTemperature, getPayloadCrcType, setPayloadCrcType
        case usbTestTxStart = 0x1C, usbTestTxStop, usbTestRxData, usbTestStats, getBoardSlug
        case getSyncPinConfig = 0x30, setSyncPinConfig
    }

    public enum Rpt: Int, Sendable {
        case status = 0x80, text, syncTime, temperature, sequenceError
        case payloadCrcType = 0x87, usbTestData
        case usbTestStats = 0x8F, syncPinConfig
    }

    public enum Status: Int, Sendable, CaseIterable {
        case ok = 0, error, invalidCmd, payloadFormat, invalidParam, payloadCrc, busy, cmdNotSupported
        case notInitialized, hardwareFault

        static func name(_ status: Int) -> String {
            let names = [
                "OK", "ERROR", "ERR_INVALID_CMD", "ERR_PAYLOAD_FORMAT", "ERR_INVALID_PARAM", "ERR_PAYLOAD_CRC",
                "ERR_BUSY", "ERR_CMD_NOT_SUPPORTED", "ERR_NOT_INITIALIZED", "ERR_HARDWARE_FAULT",
            ]
            return names.indices.contains(status) ? names[status] : "STATUS_" + hex8(status)
        }
    }

    struct StatusReport: Equatable {
        let cmd, status: Int
        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_STATUS", p, 2)
            (cmd, status) = (p.u8(0), p.u8(1))
        }
    }

    struct TextReport: Equatable {
        let cmd: Int
        let text: String
        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_TEXT", p, 1)
            cmd = p.u8(0)
            text = Common.deviceString(p.dropFirst())
        }
    }

    struct SyncTimeReport: Equatable {
        let pcTimestampUs, mcuRxUs, mcuTxUs: UInt64
        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_SYNC_TIME", p, 24)
            (pcTimestampUs, mcuRxUs, mcuTxUs) = (p.u64le(0), p.u64le(8), p.u64le(16))
        }
    }

    struct TemperatureReport: Equatable {
        let timestampUs: UInt64
        let rawDecidegrees: Int
        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_TEMPERATURE", p, 10)
            (timestampUs, rawDecidegrees) = (p.u64le(0), p.i16le(8))
        }
        var celsius: Double { Double(rawDecidegrees) / 10 }
    }

    struct SequenceErrorReport: Equatable {
        let expectedSeq, receivedSeq: Int
        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_SEQUENCE_ERROR", p, 2)
            (expectedSeq, receivedSeq) = (p.u8(0), p.u8(1))
        }
    }

    /// Offset (device clock − host clock) and round trip of one time sync, µs; the offset is truncated
    /// toward zero. T1, T4: host; T2, T3: board.
    static func syncOffsetRtt(_ t1: Int, _ t2: UInt64, _ t3: UInt64, _ t4: Int) -> (offset: Int, rtt: Int) {
        let (b2, b3) = (Int(truncatingIfNeeded: t2), Int(truncatingIfNeeded: t3))
        return (((b2 &- t1) &+ (b3 &- t4)) / 2, (t4 &- t1) &- (b3 &- b2))
    }

    /// An ASCII device string without its trailing NUL / 0xFF filler.
    static func deviceString(_ raw: some BidirectionalCollection<UInt8>) -> String {
        var end = raw.endIndex
        while end > raw.startIndex {
            let i = raw.index(before: end)
            guard raw[i] == 0 || raw[i] == 0xFF else { break }
            end = i
        }
        return String(String.UnicodeScalarView(raw[..<end].map { $0 < 0x80 ? Unicode.Scalar($0) : "\u{FFFD}" }))
    }
}

/// What an AUX sync pin does.
public struct SyncPinConfig: Sendable, Equatable {
    public enum Mode: Int, Sendable { case disable = 0, `in`, outStart, outEnd, outBoth }
    public enum Polarity: Int, Sendable { case idleLow = 0, idleHigh }

    /// 1…5
    public var pin: Int
    public var mode: Mode
    public var polarity: Polarity

    public init(pin: Int, mode: Mode, polarity: Polarity = .idleLow) {
        (self.pin, self.mode, self.polarity) = (pin, mode, polarity)
    }

    static func check(pin: Int) throws {
        guard (1...5).contains(pin) else { throw DepzError.invalidArgument("pin: \(pin) is not a sync pin 1..5") }
    }

    func pack() throws -> [UInt8] {
        try Self.check(pin: pin)
        return [UInt8(pin), UInt8(mode.rawValue), UInt8(polarity.rawValue)]
    }

    init(_ p: [UInt8]) throws {
        try Wire.need("RPT_SYNC_PIN_CONFIG", p, 3)
        guard let mode = Mode(rawValue: p.u8(1)), let polarity = Polarity(rawValue: p.u8(2)) else {
            throw DepzError.invalidArgument("RPT_SYNC_PIN_CONFIG: mode \(p[1]), polarity \(p[2])")
        }
        self.init(pin: p.u8(0), mode: mode, polarity: polarity)
    }
}
