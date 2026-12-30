import Foundation

/// A distance sensor of ST's 1D family: the VL53L0X, L1CX, L1CB, L3CX, L4CX, and any of them, or a
/// VL53L4CD on the same kind of board, with this class itself.
///
///     try sensor.initialize()
///     try sensor.configure(budgetMs: 50)
///     try sensor.startRanging()
///     for try await m in sensor.measurements { … }
///
/// ST's drivers run in this class, not on the board: an init may take a second, a calibration some more.
/// While it ranges, only `stopRanging`, `bridgeInfo`, `xshut` and the values this class keeps can be used;
/// the rest is `.invalidState`. `initialize` and `configure` set everything they do not name to its default.
public class Vl53lx: DepzDevice, @unchecked Sendable {
    public enum Xshut: Int, Sendable { case off = 0, on, reset }

    /// What the sensor sends after `startRanging`.
    public let measurements: SensorStream<Vl53lxMeasurement>

    private struct Bound {
        let driver: Vl53lxDriver
        let product: Product
        let kind: DriverKind
    }

    private let bus: Vl53lxBridge
    /// One user of the sensor's registers at a time. Never held by the reader.
    private let ops = NSRecursiveLock()
    /// For what follows; never held during a request.
    private let lock = NSLock()
    private var bound: Bound?
    private var streaming: Vl53lxDriver?
    private var ownName: String?

    override init(core: Connection) {
        measurements = Self.stream(core, report: Vl53lxWire.Rpt.stream.rawValue)
        bus = Vl53lxBridge(core)
        super.init(core: core)
    }

    /// The part a class is for.
    var fixedProduct: Product? { nil }

    // MARK: what it is

    /// The name of the board; asked once.
    public func boardName() throws -> String {
        if let name = lock.locked({ ownName }) { return name }
        let name = try getDeviceName()
        lock.locked { ownName = name }
        return name
    }
    /// The part the board's name says it has.
    public func detected() throws -> Product? { Product(boardName: try boardName()) }

    /// These three are nil before `initialize`.
    public var product: Product? { current?.product }
    public var driverKind: DriverKind? { current?.kind }
    /// What this product cannot do with this driver.
    public var caveat: String? { current.flatMap { Vl53lxProducts.caveat($0.product, $0.kind) } }
    public var isInitialized: Bool { current != nil }
    public var isRanging: Bool { lock.locked { streaming != nil } }

    /// The drivers for `product`, by default this board's, its default one first.
    public func driverKinds(of product: Product? = nil) throws -> [DriverKind] {
        try (product ?? fixedProduct ?? detected())?.drivers ?? []
    }

    public struct Identity: Sendable, Equatable {
        public let board: String
        /// By the board's name.
        public let detected: Product?
        public let product: Product
        public let driver: DriverKind
        /// Read from the sensor. `modelIdOk`: it is the product's.
        public let modelId: Int
        public let modelIdOk: Bool
        /// What the part is rated for, and what it reaches in the mode it is in, if known.
        public let reachMm: Int
        public let driverReachMm: Int?
    }

    /// Reads who the sensor is. After `initialize`.
    public func identifyProduct() throws -> Identity {
        try idle { b in
            let detected = try detected(), id = try b.driver.modelId()
            return Identity(
                board: try boardName(), detected: detected, product: b.product, driver: b.kind, modelId: id,
                modelIdOk: id == b.product.modelId, reachMm: (detected ?? b.product).reachMm,
                driverReachMm: try b.driver.reachMm())
        }
    }

    /// What a user should know of this board with this driver, in plain words.
    public func notes() throws -> [String] {
        let me = try identifyProduct()
        let pair = "\(me.product.rawValue)/\(me.driver.rawValue)"
        var out: [String] = []
        if me.detected == nil {
            out.append("\(me.product.rawValue): the board's name carries no product number, named by hand")
        } else if let detected = me.detected, detected != me.product {
            out.append("\(me.product.rawValue): borrowed driver - the board says it is a \(detected.rawValue)")
        }
        if let reach = me.driverReachMm, reach < me.reachMm {
            out.append(
                "\(pair): this pair reaches \(reach) mm, the board is rated \(me.reachMm) mm - farther targets come back with status 4")
        }
        if let caveat = Vl53lxProducts.caveat(me.product, me.driver) { out.append("\(pair): \(caveat)") }
        return out
    }

    // MARK: init

    /// Resets the sensor and loads its configuration. First of all.
    ///
    /// - Parameters:
    ///   - driver: Nil: the product's default one.
    ///   - product: For a board whose name does not tell, or to drive one part as another.
    public func initialize(_ driver: DriverKind? = nil, product: Product? = nil) throws {
        try exclusively {
            guard let product = try product ?? fixedProduct ?? detected() else {
                throw DepzError.invalidState("board '\(try boardName())' carries no product number: pass the product")
            }
            let kind = driver ?? product.drivers[0]
            let new = try Vl53lxProducts.driver(product, kind, bus)
            try bus.setAddrWidth(new.addrWidth)  // again in the init: as in the recorded sessions
            try new.sensorInit()
            try bus.clearI2cErrors()
            lock.locked { bound = Bound(driver: new, product: product, kind: kind) }
        }
    }

    /// Initializes the sensor again and sets it up. What is nil gets its default.
    ///
    /// - Parameters:
    ///   - budgetMs: How long a measurement takes: longer is more precise and reaches farther. See
    ///     `budgetRange` and `budgetChoices`.
    ///   - interMeasurementMs: From one measurement to the next; 0: one right after the other.
    ///   - mode: One of `modes`. The histogram driver keeps the one it has when this is nil.
    ///   - offsetMm: Added to the distance.
    ///   - xtalkKcps: The light a cover glass sends back, per photodiode.
    ///   - signalKcps: The least light for a valid distance.
    public func configure(
        budgetMs: Int = 50, interMeasurementMs: Int = 0, mode: RangingMode? = nil, offsetMm: Int? = nil,
        xtalkKcps: Int? = nil, signalKcps: Int? = nil
    ) throws {
        try idle { b in
            let driver = b.driver
            if mode != nil { try need(.mode, b) }
            try driver.check(budgetMs, interMeasurementMs, mode)
            let offset = try offsetMm.map { try compensated(.offset, b, $0, \.offsetRange) }
            let xtalk = try xtalkKcps.map { try compensated(.xtalk, b, $0, \.xtalkRange) }
            let signal = try signalKcps.map { kcps in
                try Self.check("signal threshold", kcps, 0...0xFFFF)
                return try die(.signalThreshold, b)
            }
            try driver.sensorInit()
            try bus.clearI2cErrors()
            if let mode { try driver.setMode(mode) }
            try driver.setRangeTiming(budgetMs, interMeasurementMs)
            if let offsetMm { try offset?.setOffset(offsetMm) }
            if let xtalkKcps { try xtalk?.setXtalk(xtalkKcps) }
            if let signalKcps { try signal?.setSignalThreshold(signalKcps) }
        }
    }

    /// The sensor's reset line. It loses its configuration: `initialize` again.
    public func xshut(_ action: Xshut) throws {
        try ops.locked {
            try bus.xshut(action)
            lock.locked { (bound, streaming) = (nil, nil) }
        }
    }

    /// The state of the board's bridge to the sensor. Any time.
    public func bridgeInfo() throws -> BridgeInfo {
        try request(Vl53lxWire.Cmd.getInfo.rawValue, report: Vl53lxWire.Rpt.info.rawValue, decode: BridgeInfo.init)
    }

    // MARK: ranging

    /// Measures again and again, into `measurements`.
    public func startRanging() throws {
        try idle { b in
            let driver = b.driver
            let start = try Vl53lxWire.startStream(driver.block.addr, driver.block.count, clear: driver.clearSteps)
            try driver.startRanging()
            lock.locked { streaming = driver }  // the first report may come before the reply
            do { try bus.ok(.startStream, start) } catch {
                lock.locked { streaming = nil }
                try? driver.stopRanging()
                throw error
            }
        }
    }

    /// Nothing happens when it does not range.
    public func stopRanging() throws {
        try ops.locked {
            guard let driver = lock.locked({ streaming }) else { return }
            let stopped = Result { try bus.ok(.stopStream) }
            lock.locked { streaming = nil }
            try driver.stopRanging()
            try stopped.get()
        }
    }

    /// One measurement, waited for up to `timeout` seconds; not while it ranges. The histogram driver's
    /// has no measurement before it to compare with: status 6 at best.
    public func measureOnce(timeout: TimeInterval = 1) throws -> Vl53lxMeasurement {
        try idle { b in
            let driver = b.driver
            try driver.startRanging()
            let measured = Result {
                try driver.waitDataReady(timeout)
                var m = try driver.decode(bus.read(driver.block.addr, driver.block.count))
                m.timestampUs = bus.lastTimestampUs
                m.hostTime = hostTime(m.timestampUs)
                try driver.clearInterrupt()
                return m
            }
            let stopped = Result { try driver.stopRanging() }
            let m = try measured.get()
            try stopped.get()
            return m
        }
    }

    override func handleReport(_ packet: Packet) throws -> Bool {
        guard packet.cmd == Vl53lxWire.Rpt.stream.rawValue else { return false }
        do {
            let block = try Vl53lxWire.Block(stream: packet.payload)
            guard var m = try lock.locked({ try streaming?.decode(block.data) }) else { return true }
            m.timestampUs = block.timestampUs
            m.hostTime = hostTime(m.timestampUs)
            measurements.emit(m)
        } catch { measurements.countParseError() }
        return true
    }

    // MARK: mode and timing

    public func supports(_ feature: Feature) throws -> Bool { try bind().driver.features.contains(feature) }
    /// The first is the one after `initialize`, but for the histogram driver, which starts in medium.
    public var modes: [RangingMode] { get throws { try bind().driver.modes } }
    /// The timing budgets to choose from, ms.
    public var budgetRange: ClosedRange<Int> { get throws { try bind().driver.budgetRange } }
    /// The only budgets there are in this mode; empty: all in `budgetRange`.
    public var budgetChoices: [Int] { get throws { try bind().driver.budgetChoices } }
    /// The budget nearest to `budgetMs`.
    public func snapBudget(_ budgetMs: Int) throws -> Int {
        let range = try budgetRange
        return try budgetChoices.min { ($0 - budgetMs).magnitude < ($1 - budgetMs).magnitude }
            ?? min(max(budgetMs, range.lowerBound), range.upperBound)
    }
    /// How far the sensor reaches in the mode it is in, mm; nil: not known.
    public func driverReachMm() throws -> Int? { try idle { try $0.driver.reachMm() } }
    /// Numbers of the driver's, by name, for a diagnostic view.
    public func driverInfo() throws -> [String: Double] { try idle { try $0.driver.info() } }

    public func getRangeTiming() throws -> RangeTiming { try idle { try $0.driver.rangeTiming() } }
    /// Nil: the driver has no modes.
    public func getMode() throws -> RangingMode? {
        try idle { $0.driver.features.contains(.mode) ? try $0.driver.mode() : nil }
    }

    // MARK: offset and crosstalk

    public func getOffsetMm() throws -> Int { try idle { try compensated(.offset, $0).offset() } }
    /// Added to the distance.
    public func setOffsetMm(_ mm: Int) throws { try idle { try compensated(.offset, $0, mm, \.offsetRange).setOffset(mm) } }

    public func getXtalkKcps() throws -> Int { try idle { try compensated(.xtalk, $0).xtalk() } }
    /// The light a cover glass sends back, per photodiode.
    public func setXtalkKcps(_ kcps: Int) throws { try idle { try compensated(.xtalk, $0, kcps, \.xtalkRange).setXtalk(kcps) } }

    /// Measures a target at `targetMm`, sets the offset and returns it, mm. Best without a cover glass and with
    /// a target about 100 mm away. `samples` nil: as many as ST takes. Keep the value: the sensor forgets it.
    @discardableResult
    public func calibrateOffset(targetMm: Int, samples: Int? = nil) throws -> Int {
        try idle { b in
            let driver = try compensated(.offsetCalibration, b)
            try driver.checkCalibration(targetMm: targetMm, samples: samples, xtalk: false)
            return try driver.calibrateOffset(targetMm: targetMm, samples: samples)
        }
    }

    /// The same for the crosstalk, kcps, after the offset's: with the cover glass, and a target so far away
    /// that it measures too near.
    @discardableResult
    public func calibrateXtalk(targetMm: Int, samples: Int? = nil) throws -> Int {
        try idle { b in
            let driver = try compensated(.xtalkCalibration, b)
            try driver.checkCalibration(targetMm: targetMm, samples: samples, xtalk: true)
            return try driver.calibrateXtalk(targetMm: targetMm, samples: samples)
        }
    }

    // MARK: limits

    public func getDetectionThresholds() throws -> Thresholds { try idle { try die(.thresholds, $0).thresholds() } }
    /// Only measurements on that side of the limits are reported from now on.
    public func setDetectionThresholds(_ t: Thresholds) throws {
        try idle { b in
            let die = try die(.thresholds, b)
            try Self.check("low limit", t.lowMm, 0...0xFFFF)
            try Self.check("high limit", t.highMm, 0...0xFFFF)
            try die.setThresholds(t)
        }
    }

    /// The least light for a valid distance, in steps of 8 kcps.
    public func getSignalThresholdKcps() throws -> Int { try idle { try die(.signalThreshold, $0).signalThreshold() } }
    public func setSignalThresholdKcps(_ kcps: Int) throws {
        try idle { b in
            let die = try die(.signalThreshold, b)
            try Self.check("signal threshold", kcps, 0...0xFFFF)
            try die.setSignalThreshold(kcps)
        }
    }

    /// The largest error for a valid distance.
    public func getSigmaThresholdMm() throws -> Int { try idle { try die(.sigmaThreshold, $0).sigmaThreshold() } }
    public func setSigmaThresholdMm(_ mm: Int) throws {
        try idle { b in
            let die = try die(.sigmaThreshold, b)
            try Self.check("sigma threshold", mm, 0...0x3FFF)
            try die.setSigmaThreshold(mm)
        }
    }

    /// The part of the 16 × 16 photodiodes in use: smaller sees a narrower field.
    public func getRoi() throws -> (width: Int, height: Int) { try idle { try die(.roi, $0).roi() } }
    /// 4…16 each. Puts the centre back: set that after the size.
    public func setRoi(width: Int, height: Int) throws {
        try idle { b in
            let die = try die(.roi, b)
            try Self.check("ROI width", width, 4...16)
            try Self.check("ROI height", height, 4...16)
            try die.setRoi(width, height)
        }
    }

    /// The photodiode in the middle, by ST's numbers; 199 is the middle of all.
    public func getRoiCenter() throws -> Int { try idle { try die(.roi, $0).bus.read8(Vl53l1Die.Reg.roiCentre) } }
    public func setRoiCenter(_ spad: Int) throws {
        try idle { b in
            let die = try die(.roi, b)
            try Self.check("ROI centre", spad, 0...0xFF)
            try die.bus.write8(Vl53l1Die.Reg.roiCentre, spad)
        }
    }

    // MARK: the sensor's own calibrations

    /// Do this when the temperature changed by more than 8 °C since the last start.
    public func startTemperatureUpdate() throws { try idle { try die(.temperatureUpdate, $0).temperatureUpdate() } }

    /// Chooses the reference photodiodes of a VL53L0X anew, for one behind a cover glass. A second or so.
    @discardableResult
    public func performRefSpadManagement() throws -> RefSpads {
        try idle { b in
            try need(.refSpads, b)
            guard let driver = b.driver as? Vl53l0xUld else { throw Self.unsupported(.refSpads, b) }
            return try driver.performRefSpadManagement()
        }
    }

    // MARK: -

    private var current: Bound? { lock.locked { bound } }

    private func bind() throws -> Bound {
        try core.checkOpen()
        guard let bound = current else { throw DepzError.invalidState("call initialize() first") }
        return bound
    }

    private func exclusively<T>(_ body: () throws -> T) throws -> T {
        try ops.locked {
            try core.checkOpen()
            guard !isRanging else { throw DepzError.invalidState("the sensor is ranging: stopRanging() first") }
            return try body()
        }
    }

    /// With the driver, while the sensor does not range.
    func idle<T>(_ body: (Vl53lxDriver, Product) throws -> T) throws -> T { try idle { try body($0.driver, $0.product) } }
    private func idle<T>(_ body: (Bound) throws -> T) throws -> T { try exclusively { try body(try bind()) } }

    private static func unsupported(_ feature: Feature, _ b: Bound) -> DepzError {
        let why = Vl53lxProducts.caveat(b.product, b.kind).map { " (\($0))" } ?? ""
        return .notSupported("\(b.product.rawValue)/\(b.kind.rawValue) does not support '\(feature.rawValue)'\(why)")
    }
    private func need(_ feature: Feature, _ b: Bound) throws {
        guard b.driver.features.contains(feature) else { throw Self.unsupported(feature, b) }
    }
    private func die(_ feature: Feature, _ b: Bound) throws -> Vl53l1Die {
        try need(feature, b)
        guard let die = b.driver as? Vl53l1Die else { throw Self.unsupported(feature, b) }
        return die
    }
    private func compensated(_ feature: Feature, _ b: Bound) throws -> any Vl53lxCompensated {
        try need(feature, b)
        guard let driver = b.driver as? any Vl53lxCompensated else { throw Self.unsupported(feature, b) }
        return driver
    }
    private func compensated(
        _ feature: Feature, _ b: Bound, _ value: Int, _ range: (any Vl53lxCompensated) -> ClosedRange<Int>
    ) throws -> any Vl53lxCompensated {
        let driver = try compensated(feature, b)
        try Self.check(feature.rawValue, value, range(driver))
        return driver
    }
    private static func check(_ what: String, _ value: Int, _ range: ClosedRange<Int>) throws {
        guard range.contains(value) else {
            throw DepzError.invalidArgument("\(what) must be \(range.lowerBound)...\(range.upperBound), not \(value)")
        }
    }
}

/// VL53L0X: up to 2 m.
public final class Vl53l0x: Vl53lx, @unchecked Sendable {
    /// What ST wrote into the sensor.
    public struct FactoryData: Sendable, Equatable {
        public let uid: UInt64
        /// The offset it measured with a target at 400 mm, µm; 0: it did not.
        public let offsetUm: Int
        /// The light that came back then.
        public let signalAt400mmMcps: Double
    }

    override var fixedProduct: Product? { .vl53l0x }

    public func getFactoryData() throws -> FactoryData {
        try idle { driver, product in
            guard let driver = driver as? Vl53l0xUld else {
                throw DepzError.notSupported("driven as a \(product.rawValue), it does not tell its factory data")
            }
            return try driver.factoryData()
        }
    }
}

/// VL53L1CX: up to 4 m.
public final class Vl53l1cx: Vl53lx, @unchecked Sendable {
    override var fixedProduct: Product? { .vl53l1cx }
}

/// VL53L1CB: up to 8 m.
public final class Vl53l1cb: Vl53lx, @unchecked Sendable {
    override var fixedProduct: Product? { .vl53l1cb }
}

/// VL53L3CX: up to 3 m, several targets with the histogram driver.
public final class Vl53l3cx: Vl53lx, @unchecked Sendable {
    override var fixedProduct: Product? { .vl53l3cx }
}

/// VL53L4CX: up to 6 m, several targets.
public final class Vl53l4cx: Vl53lx, @unchecked Sendable {
    override var fixedProduct: Product? { .vl53l4cx }
}
