import Foundation

/// The BNO055 motion sensor: accelerometer, gyroscope, magnetometer, and the orientation the chip computes
/// from them.
///
///     try imu.configure()
///     try imu.startStream()
///     for try await s in imu.samples { … s.quaternion … }
///
/// The chip takes most settings only while it does not measure: the setters stop it, and wait until it runs
/// again, about 0.1 s. What needs the second register page is refused while a stream runs: `.invalidState`.
public final class Bno055: DepzDevice, @unchecked Sendable {
    private struct Configuration {
        let mode: Mode, units: Units, axisRemap: AxisRemap?, calibration: CalibrationProfile?
    }

    /// The readings of `startStream()`.
    public let samples: SensorStream<Bno055Sample>

    private let turn = NSRecursiveLock()  // one operation at a time; guards the block below
    private var units: Units?  // nil: not read yet
    private var configuration: Configuration?
    private var modeBeforeSuspend: Mode?

    private let state = NSLock()  // guards the block below
    private var isStreaming = false
    private var streamUnits = Units()

    override init(core: Connection) {
        samples = Self.stream(core, report: Rpt.stream.rawValue)
        super.init(core: core)
    }

    // MARK: the board

    public func getBridgeInfo() throws -> BridgeInfo {
        try request(Cmd.getInfo.rawValue, report: Rpt.info.rawValue, decode: BridgeInfo.init(_:))
    }

    /// The sensor answers as what it is.
    public func isAlive() -> Bool {
        guard let info = try? getBridgeInfo() else { return false }
        return info.initialized != 0 && info.idsOk
    }

    /// Restarts the sensor, about 0.6 s. It forgets everything and a stream ends: `configure()` or
    /// `restoreConfiguration()` after.
    public func resetSensor() throws {
        try turn.locked {
            try requestOk(Cmd.reset.rawValue, timeout: 3)
            state.locked { isStreaming = false }
            (units, modeBeforeSuspend) = (nil, nil)
            try waitUntilStarted()
        }
    }

    // MARK: setup

    /// Sets the sensor up and starts it; in a fusion mode it returns when the orientation is there.
    /// - Parameters:
    ///   - axisRemap: nil leaves the sensor's
    ///   - calibration: one you stored: a start, which the sensor improves; nil leaves the sensor's
    public func configure(
        _ mode: Mode = .ndof, units: Units = Units(), axisRemap: AxisRemap? = nil, calibration: CalibrationProfile? = nil
    ) throws {
        let axes = try axisRemap?.pack(), profile = try calibration?.pack()
        try turn.locked {
            try waitUntilStarted()
            try switchMode(.config)
            try write(Reg.units, [units.register])
            self.units = units
            if let axes { try write(Reg.axisMap, axes) }
            if let profile { try write(Reg.calibrationProfile, profile) }
            try switchMode(mode)
            if mode.isFusion, !(try fusionStarted()) { throw DepzError.sensor("the fusion did not start") }
            configuration = Configuration(mode: mode, units: units, axisRemap: axisRemap, calibration: calibration)
        }
    }

    /// The last `configure` once more: after a reset of the sensor, yours or the board's
    /// (`BridgeInfo.sensorResets` grew). A running stream goes on.
    public func restoreConfiguration() throws {
        try turn.locked {
            guard let c = configuration else { throw DepzError.invalidState("call configure() first") }
            try configure(c.mode, units: c.units, axisRemap: c.axisRemap, calibration: c.calibration)
        }
    }

    public func getOperationMode() throws -> Mode { try Self.field(readRegister(Reg.mode) & 0x0F) }
    public func setOperationMode(_ mode: Mode) throws {
        try turn.locked {
            if mode != .config {
                let now = try getOperationMode()
                if now == mode { return }
                // the chip ignores a change from one measuring mode to another
                if now != .config { try switchMode(.config) }
            }
            try switchMode(mode)
        }
    }

    public func getPowerMode() throws -> Power { try Self.field(readRegister(Reg.power) & 3) }
    /// A suspended sensor goes on in the mode it had when it wakes.
    public func setPowerMode(_ power: Power) throws {
        try turn.locked {
            let mode = try getOperationMode(), now = try readRegister(Reg.power) & 3
            var resume: Mode?
            if mode != .config {
                resume = mode
                try switchMode(.config)
            } else if now == Power.suspend.rawValue {
                resume = modeBeforeSuspend ?? .ndof  // asleep, it reads as .config
            }
            try write(Reg.power, [UInt8(power.rawValue)])
            modeBeforeSuspend = power == .suspend ? resume : nil
            if power != .suspend, let resume { try switchMode(resume) }
        }
    }

    public func getUnits() throws -> Units {
        try turn.locked {
            let u = Units(register: UInt8(try readRegister(Reg.units)))
            units = u
            return u
        }
    }
    /// A running stream keeps the units it was started with: start it again after.
    public func setUnits(_ units: Units) throws {
        try inConfigMode {
            try write(Reg.units, [units.register])
            self.units = units
        }
    }

    public func getAxisRemap() throws -> AxisRemap {
        let p = try readRegisters(Reg.axisMap, count: 2)
        return try AxisRemap(config: p.u8(0), sign: p.u8(1))
    }
    public func setAxisRemap(_ remap: AxisRemap) throws {
        let packed = try remap.pack()
        try inConfigMode { try write(Reg.axisMap, packed) }
    }

    /// Which sensor's temperature the samples have.
    public func getTemperatureSource() throws -> TemperatureSource { try Self.field(readRegister(Reg.temperatureSource) & 3) }
    public func setTemperatureSource(_ source: TemperatureSource) throws {
        try inConfigMode { try write(Reg.temperatureSource, [UInt8(source.rawValue)]) }
    }

    // MARK: status and calibration

    public func getSystemStatus() throws -> SystemStatus {
        try turn.locked {
            // not in one piece: the register between them forgets the interrupts when it is read
            let test = try readRegister(Reg.selfTest), p = try readRegisters(Reg.clockStatus, count: 3)
            return SystemStatus(selfTest: test, clkStatus: p.u8(0), status: p.u8(1), error: p.u8(2))
        }
    }

    /// Lets the sensor test itself, about 0.5 s. Not while a stream runs.
    public func selfTest() throws -> SystemStatus {
        try turn.locked {
            try checkNotStreaming()
            let before = try getOperationMode()
            return try inConfigMode(before) {
                try trigger(0x01)
                Thread.sleep(forTimeInterval: 0.45)
                let status = try getSystemStatus()
                if before == .config { try clearSelfTestStatus() }
                return status
            }
        }
    }

    public func getCalibrationStatus() throws -> CalibrationStatus {
        CalibrationStatus(register: try readRegister(Reg.calibration))
    }

    public func readCalibrationProfile() throws -> CalibrationProfile {
        try inConfigMode { try CalibrationProfile(readRegisters(Reg.calibrationProfile, count: CalibrationProfile.length)) }
    }
    /// A start for the sensor, which goes on calibrating itself.
    public func writeCalibrationProfile(_ profile: CalibrationProfile) throws {
        let packed = try profile.pack()
        try inConfigMode { try write(Reg.calibrationProfile, packed) }
    }

    /// The matrix that corrects for iron near the sensor.
    public static let softIronIdentity = [16384, 0, 0, 0, 16384, 0, 0, 0, 16384]
    /// Nine numbers, row by row; 16384 is 1.0.
    public func getSoftIronMatrix() throws -> [Int] { Self.unpackWords(try readRegisters(Reg.softIron, count: 18)) }
    public func setSoftIronMatrix(_ matrix: [Int] = softIronIdentity) throws {
        guard matrix.count == 9 else { throw DepzError.invalidArgument("soft-iron matrix: \(matrix.count) numbers, not 9") }
        let packed = try Self.packWords(matrix)
        try inConfigMode { try write(Reg.softIron, packed) }
    }

    // MARK: the three sensors. Their settings count outside the fusion modes; not while a stream runs.

    public func getAccelConfig() throws -> AccelConfig { try AccelConfig(register: readRegister(Reg1.accelConfig, page: 1)) }
    public func setAccelConfig(_ c: AccelConfig) throws { try writeSetting(Reg1.accelConfig, [UInt8(c.register)]) }

    public func getGyroConfig() throws -> GyroConfig { try GyroConfig(readRegisters(Reg1.gyroConfig, count: 2, page: 1)) }
    public func setGyroConfig(_ c: GyroConfig) throws { try writeSetting(Reg1.gyroConfig, c.pack()) }

    public func getMagConfig() throws -> MagConfig { try MagConfig(register: readRegister(Reg1.magConfig, page: 1)) }
    public func setMagConfig(_ c: MagConfig) throws { try writeSetting(Reg1.magConfig, [UInt8(c.register)]) }

    /// The chip's own 16 bytes. Not while a stream runs.
    public func getUniqueId() throws -> [UInt8] { try readRegisters(Reg1.uniqueId, count: 16, page: 1) }

    // MARK: interrupts. Not while a stream runs, but for the last two.

    /// The ones the sensor looks for.
    public func getInterruptEnable() throws -> Interrupts { try interrupts(Reg1.interruptEnable, page: 1) }
    public func setInterruptEnable(_ on: Interrupts) throws { try writeRegisters(Reg1.interruptEnable, [on.rawValue], page: 1) }

    /// Those of them that reach the interrupt pin.
    public func getInterruptMask() throws -> Interrupts { try interrupts(Reg1.interruptMask, page: 1) }
    public func setInterruptMask(_ pin: Interrupts) throws { try writeRegisters(Reg1.interruptMask, [pin.rawValue], page: 1) }

    /// A threshold, duration or axis register of the interrupts, 0x11...0x1F, as the chip's datasheet has it.
    public func setInterruptSetting(_ register: Int, _ value: Int) throws {
        guard Reg1.interruptSettings.contains(register) else {
            throw DepzError.invalidArgument("\(register): not an interrupt setting, 0x11...0x1F")
        }
        try writeSetting(register, [UInt8(try Wire.checkUint("value", value, 8))])
    }

    /// The ones that came. Reading forgets them.
    public func readInterruptStatus() throws -> Interrupts { try interrupts(Reg.interruptStatus, page: 0) }
    /// Forgets them and releases the pin.
    public func clearInterrupt() throws { try turn.locked { try trigger(0x40) } }

    private func interrupts(_ register: Int, page: Int) throws -> Interrupts {
        Interrupts(rawValue: UInt8(try readRegister(register, page: page)))
    }

    // MARK: samples

    /// Reads once. Also while a stream runs.
    public func readSample(_ block: Block = .all) throws -> Bno055Sample {
        try Self.checkBlock(block.addr, block.count)
        return try turn.locked {
            let units = try units ?? getUnits()
            let r = try read(block.addr, block.count)
            var s = Bno055Sample(timestampUs: r.timestampUs, addr: block.addr, r.data, units: units)
            s.hostTime = hostTime(s.timestampUs, stream: 1)  // not in one order with the stream's
            return s
        }
    }

    public func readQuaternion() throws -> Bno055Sample.Quaternion {
        guard let q = try readSample(.quaternion).quaternion else { throw DepzError.sensor("no quaternion") }
        return q
    }

    /// Reads `block` every `periodMs`, 1...60000, into `samples`. The orientation is new every 10 ms. With
    /// the trigger `.interrupt` it reads when the pin says so, and after `periodMs` without it; 0: never.
    /// Takes the place of a running stream.
    public func startStream(periodMs: Int = 10, block: Block = .all, trigger: Trigger = .timer) throws {
        let payload = try Self.encodeStartStream(trigger, block, periodMs: periodMs)
        try turn.locked {
            let units = try units ?? getUnits()
            // before the request: the first sample may come before its reply
            state.locked { streamUnits = units }
            try requestOk(Cmd.startStream.rawValue, payload)
            state.locked { isStreaming = true }
        }
    }

    public func stopStream() throws {
        try turn.locked {
            guard streaming else { return }
            defer { state.locked { isStreaming = false } }
            try requestOk(Cmd.stopStream.rawValue)
        }
    }

    public var streaming: Bool { state.locked { isStreaming } }

    override func willClose() {
        if streaming { try? requestOk(Cmd.stopStream.rawValue) }
    }

    override func handleReport(_ packet: Packet) throws -> Bool {
        guard packet.cmd == Rpt.stream.rawValue else { return false }
        do {
            let b = try StreamBlock(packet.payload)
            var s = Bno055Sample(timestampUs: b.timestampUs, addr: b.addr, b.data, units: state.locked { streamUnits })
            s.hostTime = hostTime(s.timestampUs)
            samples.emit(s)
        } catch { samples.countParseError() }
        return true
    }

    // MARK: registers

    /// The sensor's registers as they are. Page 1 not while a stream runs.
    public func readRegisters(_ addr: Int, count: Int, page: Int = 0) throws -> [UInt8] {
        try Self.checkBlock(addr, count)
        return try onPage(page) { try read(addr, count).data }
    }
    /// Writes the sensor's registers with no check of what they do. In a mode other than `.config` it ignores
    /// most.
    public func writeRegisters(_ addr: Int, _ data: [UInt8], page: Int = 0) throws {
        try Self.checkBlock(addr, data.count)
        try onPage(page) { try write(addr, data) }
    }

    private func readRegister(_ addr: Int, page: Int = 0) throws -> Int { try readRegisters(addr, count: 1, page: page).u8(0) }

    private func onPage<R>(_ page: Int, _ body: () throws -> R) throws -> R {
        guard page == 0 || page == 1 else { throw DepzError.invalidArgument("register page \(page): 0 or 1") }
        return try turn.locked {
            if page == 0 { return try body() }
            try checkNotStreaming()
            return try attempt {
                try write(Reg.page, [1])
                return try body()
            } finally: {
                try write(Reg.page, [0])
            }
        }
    }

    private func checkNotStreaming() throws {
        try core.checkOpen()
        if streaming { throw DepzError.invalidState("call stopStream() first") }
    }

    private func read(_ addr: Int, _ count: Int) throws -> (timestampUs: UInt64, data: [UInt8]) {
        var out = (timestampUs: UInt64(0), data: [UInt8]())
        while out.data.count < count {
            let n = min(count - out.data.count, Self.maxTransfer)
            let part = try request(
                Cmd.readReg.rawValue, try Self.encodeReadReg(addr + out.data.count, n), report: Rpt.regData.rawValue
            ) { p in
                let r = try RegData(p)
                guard r.data.count == n else { throw DepzError.invalidArgument("\(r.data.count) register bytes, not \(n)") }
                return r
            }
            out = (part.timestampUs, out.data + part.data)
        }
        return out
    }
    private func write(_ addr: Int, _ data: [UInt8]) throws {
        for at in stride(from: 0, to: data.count, by: Self.maxTransfer) {
            let part = Array(data[at..<min(at + Self.maxTransfer, data.count)])
            try requestOk(Cmd.writeReg.rawValue, try Self.encodeWriteReg(addr + at, part))
        }
    }

    /// A page 1 register that the chip takes in `.config` only.
    private func writeSetting(_ addr: Int, _ data: [UInt8]) throws {
        try turn.locked {
            try checkNotStreaming()
            try inConfigMode { try writeRegisters(addr, data, page: 1) }
        }
    }

    /// Sets a bit of the trigger register and keeps the choice of the clock.
    private func trigger(_ bit: UInt8) throws {
        try write(Reg.trigger, [UInt8(try readRegister(Reg.trigger)) & 0x80 | bit])
    }

    // MARK: modes

    private func switchMode(_ mode: Mode) throws {
        try write(Reg.mode, [UInt8(mode.rawValue)])
        Thread.sleep(forTimeInterval: mode == .config ? 0.025 : 0.01)
        // a suspended sensor never starts: no error here
        if mode.isFusion { _ = try fusionStarted() }
    }

    /// Runs `body` in `.config` and goes back to the mode before, `mode` when it is known.
    private func inConfigMode<R>(_ mode: Mode? = nil, _ body: () throws -> R) throws -> R {
        try turn.locked {
            let before = try mode ?? getOperationMode()
            if before == .config { return try body() }
            try switchMode(.config)
            return try attempt(body) { try switchMode(before) }
        }
    }

    /// Waits up to 1 s for an orientation: until the fusion runs it reads all zeros.
    private func fusionStarted() throws -> Bool {
        let deadline = Date(timeIntervalSinceNow: 1)
        while try read(Reg.quaternion, 8).data.allSatisfy({ $0 == 0 }) {
            if Date() > deadline { return false }
            Thread.sleep(forTimeInterval: 0.01)
        }
        return true
    }

    /// A self-test in `.config` leaves the status "executing self-test" until the mode changes.
    private func clearSelfTestStatus() throws {
        try switchMode(.accel)
        try switchMode(.config)
    }

    /// Waits for the end of the sensor's start: a mode written before that is lost.
    private func waitUntilStarted() throws {
        let deadline = Date(timeIntervalSinceNow: 1)
        var testing = 0, cleared = false
        while true {
            let status = try readRegister(Reg.systemStatus)
            guard (2...4).contains(status) else { return }
            testing = status == 4 ? testing + 1 : 0
            if testing >= 20, !cleared {  // no start takes that long
                try clearSelfTestStatus()
                (cleared, testing) = (true, 0)
                continue
            }
            guard Date() < deadline else { throw DepzError.sensor("the sensor did not start: status \(status)") }
            Thread.sleep(forTimeInterval: 0.005)
        }
    }
}
