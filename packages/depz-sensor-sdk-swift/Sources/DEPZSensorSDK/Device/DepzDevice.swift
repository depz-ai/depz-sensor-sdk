import Foundation

/// Methods that wait for the board block their thread. From Swift concurrency, and always from a user
/// interface, call them inside `run`:
///
///     let m = try await sr04.run { try $0.measureOnce() }
public protocol BlockingDevice: AnyObject {}

extension BlockingDevice {
    /// Runs `work` on a background thread. Calls of one device made this way may overlap; the board
    /// answers them one by one.
    public func run<R>(_ work: @escaping (Self) throws -> R) async throws -> R {
        try await blocking { try work(self) }
    }
}

private let blockingQueue = DispatchQueue(label: "ai.depz.sensor", qos: .userInitiated, attributes: .concurrent)

func blocking<R>(_ work: @escaping () throws -> R) async throws -> R {
    try await withCheckedThrowingContinuation { done in
        blockingQueue.async { done.resume(with: Result(catching: work)) }
    }
}

/// An open DEPZ board. `Depz.open` returns the class of its sensor (`Sr04`, `Vl53l8cx`, …), and this
/// class itself for a sensor the SDK does not know.
///
/// Keep the object as long as you use the board: closed by `close()`, or when it goes away. iOS gives
/// an app its MIDI data only while the app is on the screen.
public class DepzDevice: BlockingDevice, @unchecked Sendable {
    let core: Connection

    /// A board on a link you opened; the device closes it. Does not ask the board what it is:
    /// `Depz.open(link:)` does.
    public convenience init(link: Link, timeout: TimeInterval = 0.2) {
        self.init(core: Connection(link, timeout: timeout))
        core.start()
    }

    /// Goes on with an open connection as this class.
    init(core: Connection) {
        self.core = core
        core.own(self)
    }

    deinit { core.released(ObjectIdentifier(self)) }

    // MARK: for the sensor classes

    /// Takes a report nobody asked for; false: not this class's. Runs on the reader thread. Throwing
    /// drops the report.
    func handleReport(_ packet: Packet) throws -> Bool { false }

    /// The program is closing the device: stop what the sensor would go on doing alone.
    func willClose() {}

    /// The time of a sample just received, nil when it is not known. `stream` tells apart samples that
    /// come in several orders.
    func hostTime(_ deviceUs: UInt64, stream: Int = 0) -> HostTime? { core.sync.hostTime(deviceUs, stream: stream) }

    /// A stream of this class's items, ended with the connection.
    static func stream<T>(_ core: Connection, report: Int, capacity: Int = 256) -> SensorStream<T> {
        let s = SensorStream<T>(report: report, capacity: capacity)
        core.onEnd { [weak s] in s?.finish($0) }
        return s
    }

    // MARK: life

    /// The port's path or the board's name.
    public var name: String { core.link.name }
    /// Closed by the program or lost.
    public var isClosed: Bool { core.isClosed }
    /// Why the board was lost; nil while open and after your own `close()`.
    public var lost: DepzError? { core.lost }
    public var stats: LinkStats { core.stats }

    /// How long a request waits for its reply, seconds.
    public var timeout: TimeInterval {
        get { core.timeout }
        set { core.timeout = newValue }
    }
    /// The payload CRC of the packets to the board.
    public var txCrcType: CrcType {
        get { core.txCrcType }
        set { core.txCrcType = newValue }
    }

    /// Ends the connection; requests in flight fail, streams end.
    public func close() {
        if !isClosed { willClose() }
        core.close()
    }

    /// What the board or the link says without being asked.
    public var events: SensorStream<DeviceEvent> { core.events }

    // MARK: requests

    /// Sends a packet and waits for nothing.
    public func send(_ cmd: Int, _ payload: [UInt8] = [], crcType: CrcType? = nil) throws {
        try core.send(cmd, payload, crcType: crcType)
    }

    /// Sends `cmd` and waits for the first packet `match` returns something for. What it throws fails
    /// this request with `.invalidReply`.
    public func request<T>(
        _ cmd: Int, _ payload: [UInt8] = [], timeout: TimeInterval? = nil, match: @escaping (Packet) throws -> T?
    ) throws -> T {
        try core.request(cmd, payload, timeout: timeout) { try match($0) } as! T
    }

    /// Sends `cmd` and decodes the report `report`.
    func request<T>(
        _ cmd: Int, _ payload: [UInt8] = [], report: Int, timeout: TimeInterval? = nil, decode: @escaping ([UInt8]) throws -> T
    ) throws -> T {
        try request(cmd, payload, timeout: timeout) { $0.cmd == report ? try decode($0.payload) : nil }
    }

    /// Sends `cmd` and waits for its OK.
    public func requestOk(_ cmd: Int, _ payload: [UInt8] = [], timeout: TimeInterval? = nil) throws {
        _ = try core.request(cmd, payload, timeout: timeout, matcher: nil)
    }

    private func text(_ cmd: Common.Cmd) throws -> String {
        try request(cmd.rawValue) { p in
            guard p.cmd == Common.Rpt.text.rawValue, p.payload.first == UInt8(cmd.rawValue) else { return nil }
            return try Common.TextReport(p.payload).text
        }
    }

    // MARK: what every board has

    /// "DEPZ ToF Sensor VL53L8CX USB v2.1 …"
    public func getDeviceName() throws -> String { try text(.getDeviceName) }
    /// "APP_VL53L8_v1.00"
    public func getSoftwareName() throws -> String { try text(.getNameActiveSoftware) }
    public func getSerialNumber() throws -> String { try text(.getSerial) }
    /// "tof-sensor-vl53l8ch-usb_v2.1": the board's model and hardware version, the same with and without an enclosure.
    /// Empty when it was not written (a bootloader before v1.30); older firmware refuses the command.
    public func getBoardSlug() throws -> String { try text(.getBoardSlug) }
    public func identify() throws -> Identity { Identity(softwareName: try getSoftwareName()) }

    /// The temperature of the board's controller, °C.
    public func readMcuTemperature() throws -> Double {
        try request(Common.Cmd.getMcuTemperature.rawValue, report: Common.Rpt.temperature.rawValue) {
            try Common.TemperatureReport($0).celsius
        }
    }

    public func getReportPayloadCrc() throws -> CrcType {
        try request(Common.Cmd.getPayloadCrcType.rawValue, report: Common.Rpt.payloadCrcType.rawValue) { p in
            guard let v = p.first, let type = CrcType(rawValue: Int(v)) else {
                throw DepzError.invalidArgument("RPT_PAYLOAD_CRC_TYPE: \(p.hex)")
            }
            return type
        }
    }
    /// The payload CRC of the packets from the board.
    public func setReportPayloadCrc(_ type: CrcType) throws {
        try requestOk(Common.Cmd.setPayloadCrcType.rawValue, [UInt8(type.rawValue)])
    }

    public func getSyncPin(_ pin: Int) throws -> SyncPinConfig {
        try SyncPinConfig.check(pin: pin)
        return try request(
            Common.Cmd.getSyncPinConfig.rawValue, [UInt8(pin)], report: Common.Rpt.syncPinConfig.rawValue,
            decode: SyncPinConfig.init(_:))
    }
    public func setSyncPin(_ config: SyncPinConfig) throws {
        try requestOk(Common.Cmd.setSyncPinConfig.rawValue, try config.pack())
    }

    /// Restarts the board: the link drops.
    public func reset() throws {
        try core.sync.leave(clockRestarts: true) { try requestOk(Common.Cmd.deviceReset.rawValue) }
    }
    /// Restarts the board into its bootloader and closes. `Depz.updateFirmware` does this itself.
    public func enterBootloaderMode() throws {
        try core.sync.leave(clockRestarts: false) { try requestOk(Common.Cmd.bootloader.rawValue) }
        close()
    }

    // MARK: time

    /// The host's monotonic clock, µs: the clock of every `hostTime`.
    public static func hostNowUs() -> Int { Int(DispatchTime.now().uptimeNanoseconds / 1000) }

    /// Measures the board's clock against the host's. A device opened with `.auto` does this itself.
    @discardableResult
    public func syncTime(samples: Int = 5) throws -> TimeSync { try core.sync.sync(samples) }
    /// The last one, yours or the SDK's.
    public var timeSync: TimeSync? { core.sync.last }
    public var timeSyncMode: TimeSyncMode { core.sync.mode }
    /// A board's time on the host's clock.
    public func toHostTimeUs(_ deviceUs: UInt64) throws -> Int {
        guard let at = core.sync.toHostUs(deviceUs) else { throw DepzError.invalidState("call syncTime() first") }
        return at
    }
    /// This plays a capture: its `hostTime`s are on the clock of the recording.
    public var isReplay: Bool { !core.sync.live }
}
