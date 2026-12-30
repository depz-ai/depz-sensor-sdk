import Foundation

/// The TMF8829 time-of-flight sensor: 8×8 to 48×32 zones.
///
///     try tof.initialize()
///     try tof.configure(.grid16x16, periodMs: 100)
///     try tof.start()
///     for try await m in tof.measurements { m.distanceMm(row: 8, col: 8) … }
///
/// An interrupt of the sensor's that is no frame comes in `events` as `.sensor(name:values:)`: "interrupt",
/// or "bad_header" when the sensor is lost: `initialize()` again. The values are "timestamp_us",
/// "int_status", "code", "frame_id" and "fifo_status".
public final class Tmf8829: DepzDevice, @unchecked Sendable {
    private enum Reg {
        static let appID = 0x00, cmdStat = 0x08, serial = 0x1C, cidRid = 0x20
        static let intStatus = 0xE1, intEnable = 0xE2, id = 0xE3, revID = 0xE4
        static let reset = 0xF7, enable = 0xF8, fifoStatus = 0xFA, fifo = 0xFF
    }
    private enum AppCmd { static let measure = 0x10, writePage = 0x15, loadPage = 0x16, stop = 0xFF }

    /// From `start()` to `stop()`.
    public let measurements: SensorStream<Tmf8829Measurement>

    private let regLock = NSRecursiveLock()  // the board takes one register command at a time
    private let state = NSLock()  // guards the block below
    private var reassembler = Reassembler()
    private var builder = Builder()
    private var streamingNow = false
    private var stopping = false
    private var version: String?
    private var serial: Int?
    private var applied: Config?

    override init(core: Connection) {
        measurements = Self.stream(core, report: Rpt.frame.rawValue, capacity: 16)
        super.init(core: core)
    }

    /// The version of the sensor's software; nil before `initialize()`.
    public var appVersion: String? { state.locked { version } }
    /// The sensor's own number; nil before `initialize()`.
    public var sensorSerial: Int? { state.locked { serial } }
    /// What the last `configure` did; nil after `initialize()`.
    public var config: Config? { state.locked { applied } }
    public var isStreaming: Bool { state.locked { streamingNow } }

    // MARK: this stream

    /// Frames the board could not send in time.
    public var framesDropped: Int { state.locked { reassembler.seqGaps } }
    /// Frames of which a part is missing.
    public var framesDiscarded: Int { state.locked { reassembler.discarded } }
    /// Reports and frames that did not decode.
    public var frameParseErrors: Int { state.locked { builder.parseErrors } + measurements.parseErrors }
    /// µs of the board for a tick of the sensor, × 65536.
    public var clockRatioQ16: Int { state.locked { builder.clock.ratioQ16 } }

    // MARK: registers

    /// Registers of the sensor. At 0xFF, the FIFO, the address stays.
    public func readRegisters(_ address: Int, count: Int) throws -> [UInt8] {
        try Wire.checkUint("address", address, 8)
        guard count >= 0 else { throw DepzError.invalidArgument("count: \(count)") }
        var out: [UInt8] = []
        try regLock.locked {
            while out.count < count {
                let n = min(count - out.count, Self.readMax)
                out += try request(
                    Cmd.readReg.rawValue, try Self.encodeRead(min(address + out.count, Reg.fifo), count: n), report: Rpt.regData.rawValue, timeout: 1
                ) {
                    let data = try RegData($0).data
                    guard data.count == n else { throw DepzError.invalidArgument("\(data.count) register bytes, not \(n)") }
                    return data
                }
            }
        }
        return out
    }
    public func readRegister(_ address: Int) throws -> Int { try readRegisters(address, count: 1).u8(0) }

    /// Only the FIFO, 0xFF, takes more than 1023 bytes. `progress` gets the bytes written and all.
    public func writeRegisters(_ address: Int, _ data: [UInt8], progress: ((Int, Int) -> Void)? = nil) throws {
        try Wire.checkUint("address", address, 8)
        guard address == Reg.fifo || data.count <= Self.writeMax else {
            throw DepzError.invalidArgument("\(data.count) bytes are more than there are registers")
        }
        try regLock.locked {
            for at in stride(from: 0, to: data.count, by: Self.writeMax) {
                let end = min(at + Self.writeMax, data.count)
                try requestOk(Cmd.writeReg.rawValue, try Self.encodeWrite(address, Array(data[at..<end])), timeout: 1)
                progress?(end, data.count)
            }
        }
    }
    public func writeRegister(_ address: Int, _ value: Int) throws {
        try writeRegisters(address, [UInt8(try Wire.checkUint("value", value, 8))])
    }

    private func poll(_ register: Int, _ what: String, timeout: TimeInterval = 0.1, until done: (Int) -> Bool) throws -> Int {
        let deadline = Date(timeIntervalSinceNow: timeout)
        while true {
            let v = try readRegister(register)
            if done(v) { return v }
            if Date() > deadline { throw DepzError.sensor("\(what): timeout, register \(hex8(register)) = \(hex8(v))") }
        }
    }

    /// Raw registers, to look for what is wrong.
    public func sensorState() throws -> [String: Int] {
        let registers = [
            ("ID", Reg.id), ("REVID", Reg.revID), ("ENABLE", Reg.enable), ("RESET", Reg.reset), ("APP_ID", Reg.appID), ("CMD_STAT", Reg.cmdStat),
            ("INT_STATUS", Reg.intStatus), ("INT_ENAB", Reg.intEnable), ("FIFOSTATUS", Reg.fifoStatus),
        ]
        return Dictionary(uniqueKeysWithValues: try registers.map { ($0.0, try readRegister($0.1)) })
    }

    /// The board's counters; also while streaming.
    public func getBridgeInfo() throws -> BridgeInfo {
        try request(Cmd.getInfo.rawValue, report: Rpt.info.rawValue, decode: BridgeInfo.init(_:))
    }

    // MARK: the sensor's software

    static let firmwareAddress = 0x10000

    static func firmware() throws -> [UInt8] {
        guard let url = Bundle.module.url(forResource: "tmf8829_application", withExtension: "bin", subdirectory: "tmf8829") else {
            throw DepzError.io("the SDK's resource tmf8829_application.bin is missing")
        }
        do { return [UInt8](try Data(contentsOf: url)) } catch { throw DepzError.io("\(url.path): \(error.localizedDescription)") }
    }

    private func bootloader(_ command: UInt8, _ params: [UInt8] = []) throws {
        try writeRegisters(Reg.cmdStat, params.isEmpty ? [command] : [command, UInt8(params.count)] + params)
        let what = "sensor bootloader command \(hex8(Int(command)))"
        let status = try poll(Reg.cmdStat, what) { $0 != Int(command) }
        guard status == 0 else {
            throw DepzError.sensor("\(what): \([1: "ERR_PARAM", 2: "ERR_ADDR", 4: "ERR_FIFO"][status] ?? hex8(status))")
        }
    }

    /// Resets the sensor and loads its software, whatever state it is in: 0.2 s on a serial port. Do this
    /// first. `progress` gets the bytes loaded and all.
    @discardableResult
    public func initialize(progress: ((Int, Int) -> Void)? = nil) throws -> (appVersion: String, sensorSerial: Int) {
        if isStreaming { try stop() }
        var image = try Self.firmware()
        image += [UInt8](repeating: 0xFF, count: -image.count & 3)
        return try regLock.locked {
            try writeRegister(Reg.enable, 0x14)  // on, into the boot monitor
            Thread.sleep(forTimeInterval: 0.003)
            try writeRegister(Reg.reset, 0x40)
            Thread.sleep(forTimeInterval: 0.003)
            let id = try readRegister(Reg.id)
            guard id == 0x9E else { throw DepzError.sensor("sensor id \(hex8(id)), not 0x9E: no TMF8829 there") }
            _ = try poll(Reg.appID, "sensor bootloader") { $0 == 0x80 }
            try bootloader(0x22)  // I2C off: until then ENABLE reads 0
            _ = try poll(Reg.enable, "sensor CPU") { $0 & 0x80 != 0 }
            var target: [UInt8] = []
            target.putLE(Self.firmwareAddress, 4)
            target.putLE(image.count / 4, 2)
            try bootloader(0x45, target)
            try writeRegisters(Reg.fifo, image, progress: progress)
            try bootloader(0x16)  // run it
            _ = try poll(Reg.appID, "sensor software") { $0 == 0x01 }
            try writeRegister(Reg.enable, try readRegister(Reg.enable) & ~0x30 | 0x20)  // wake up into it too
            let v = try readRegisters(Reg.appID, count: 4)
            let (version, serial) = ("\(v[1]).\(v[2]).\(v[3])", try readRegisters(Reg.serial, count: 4).u32le(0))
            state.locked { (self.version, self.serial, applied) = (version, serial, nil) }
            return (version, serial)
        }
    }

    private static let statusNames = [
        "OK", "ACCEPTED", "ERR_CONFIG", "ERR_APPLICATION", "ERR_CONFIG_RESULT_SIZE", "ERR_CONFIG_VCSEL", "ERR_WAKEUP_TIMED",
        "ERR_RESET_UNEXPECTED", "ERR_UNKNOWN_CMD", "ERR_UNKNOWN_CID", "ERR_STOP_0", "ERR_STOP_1", "ERR_STOP_2", "ERR_STOP_3", "ERR_OSC_TUNE",
    ]

    private func command(_ command: Int, accepted: ClosedRange<Int> = 0...0) throws {
        try writeRegister(Reg.cmdStat, command)
        let status = try poll(Reg.cmdStat, "sensor command \(hex8(command))", timeout: 1) { $0 < 0x10 }
        guard accepted.contains(status) else {
            throw DepzError.sensor(
                "sensor command \(hex8(command)): \(Self.statusNames.indices.contains(status) ? Self.statusNames[status] : hex8(status))")
        }
    }

    // MARK: configuration

    /// The configuration in the sensor now.
    public func configPage() throws -> ConfigPage {
        try regLock.locked {
            try command(AppCmd.loadPage)
            let page = try readRegister(Reg.cidRid)
            guard page == AppCmd.loadPage else { throw DepzError.sensor("the sensor loaded page \(hex8(page)), not its configuration") }
            return try ConfigPage(try readRegisters(ConfigPage.register, count: ConfigPage.size))
        }
    }

    /// Sets the sensor up; not while streaming. Nothing of an earlier `configure` stays. The sensor
    /// refuses a page it cannot do, with `.sensor`: "ERR_CONFIG_RESULT_SIZE" means that the grid has too
    /// many zones for all you want of each.
    ///
    /// - Parameters:
    ///   - periodMs: from one measurement to the next; one takes longer when it has to
    ///   - kiloIterations: thousands of laser pulses for a measurement; nil: the preset's
    ///   - nrPeaks: targets for each zone, 1…4
    ///   - histograms: also send the raw histograms: much slower
    ///   - refFrame: also send the frames of the reference SPADs
    ///   - fields: any other field; one named here wins
    @discardableResult
    public func configure(
        _ preset: Preset = .grid8x8, periodMs: Int = 33, kiloIterations: Int? = nil, nrPeaks: Int = 1, signalStrength: Bool = false,
        noiseStrength: Bool = false, xtalk: Bool = false, histograms: Bool = false, refFrame: Bool = false, fields: [Field: Int] = [:]
    ) throws -> Config {
        let want: [Field: Int] = [
            .periodMs: periodMs, .kiloIterations: kiloIterations ?? preset.kiloIterations, .nrPeaks: nrPeaks,
            .signalStrength: signalStrength ? 1 : 0, .noiseStrength: noiseStrength ? 1 : 0, .xtalk: xtalk ? 1 : 0,
            .dumpHistograms: histograms ? 1 : 0, .refSpadFrame: refFrame ? 1 : 0,
        ].merging(fields) { $1 }
        for (field, value) in want { try Wire.checkUint(field.rawValue, value, field.place.width) }
        guard let peaks = want[.nrPeaks], (1...4).contains(peaks) else { throw DepzError.invalidArgument("nrPeaks must be 1...4") }
        try core.checkOpen()
        return try regLock.locked {
            guard !isStreaming else { throw DepzError.invalidState("configure() while streaming: stop() first") }
            try command(preset.command)
            var page = try configPage()
            for (field, value) in want { try page.set(field, value) }
            try writeRegisters(ConfigPage.register, page.bytes)
            try command(AppCmd.writePage)
            let config = Config(preset: preset, page: try configPage())
            let stuck = Field.allCases.filter { want[$0] != nil && want[$0] != config[$0] }
            guard stuck.isEmpty else {
                let list = stuck.map { "\($0.rawValue) wrote \(want[$0] ?? 0), reads \(config[$0])" }
                throw DepzError.sensor("the sensor did not take " + list.joined(separator: ", "))
            }
            state.locked { applied = config }
            return config
        }
    }

    // MARK: streaming

    /// Measures again and again, into `measurements`. Without a `configure` since `initialize()`: 8×8 zones.
    public func start() throws {
        try core.checkOpen()
        try regLock.locked {
            if isStreaming { return }
            let config = try self.config ?? configure()
            let interrupts = config.histograms ? 9 : 1
            try writeRegister(Reg.fifoStatus, 0x30)  // clear its errors
            try writeRegister(Reg.intStatus, 0xFF)
            try writeRegister(Reg.intEnable, interrupts)
            state.locked { (reassembler, builder) = (Reassembler(), Builder()) }
            measurements.resetParseErrors()
            try requestOk(Cmd.startStream.rawValue, try Self.encodeStart(interrupts: interrupts, flags: config.refFrame ? 1 : 0))
            state.locked { streamingNow = true }
            do {
                try command(AppCmd.measure, accepted: 0...1)
            } catch {
                state.locked { streamingNow = false }
                try? requestOk(Cmd.stopStream.rawValue)
                throw error
            }
        }
    }

    public func stop() throws {
        try regLock.locked {
            state.locked { stopping = true }
            defer { state.locked { (streamingNow, stopping) = (false, false) } }
            try command(AppCmd.stop)
            try writeRegister(Reg.intEnable, 0)
            try writeRegister(Reg.intStatus, 0xFF)
            if isStreaming { try requestOk(Cmd.stopStream.rawValue) }
        }
    }

    override func willClose() {
        if isStreaming { try? stop() }
    }

    override func handleReport(_ packet: Packet) throws -> Bool {
        switch Rpt(rawValue: packet.cmd) {
        case .frame:
            guard let chunk = try? Chunk(packet.payload) else {
                measurements.countParseError()
                return true
            }
            let measurement: Tmf8829Measurement? = state.locked {
                reassembler.feed(chunk).flatMap { builder.add($0.data, timestampUs: $0.timestampUs, edgeUs: $0.edgeUs) }
            }
            guard var m = measurement else { return true }
            m.hostTime = hostTime(m.timestampUs)
            measurements.emit(m)
        case .event:
            guard let e = try? Event(packet.payload) else {
                measurements.countParseError()
                return true
            }
            let isBadHeader = e.code == Event.badHeader
            if isBadHeader, state.locked({ stopping }) { return true }  // stopped within its histograms: normal
            core.events.emit(
                .sensor(
                    name: isBadHeader ? "bad_header" : "interrupt",
                    values: [
                        "timestamp_us": Int(clamping: e.timestampUs), "int_status": e.intStatus, "code": e.code, "frame_id": e.frameId,
                        "fifo_status": e.fifoStatus,
                    ]))
        default: return false
        }
        return true
    }
}
