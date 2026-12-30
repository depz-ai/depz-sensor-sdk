import Foundation

/// VL53L0X. The distance comes from the sensor, its status partly from an error estimate made here.
final class Vl53l0xUld: Vl53lxDriver, Vl53lxCompensated {
    private enum Reg {
        static let start = 0x00, sequence = 0x01, period = 0x04, rangeConfig = 0x09, interruptConfig = 0x0A
        static let interruptClear = 0x0B, interruptStatus = 0x13, result = 0x14, xtalkRate = 0x20, offset = 0x28
        static let phasecalTimeout = 0x30, vcselWidth = 0x32, finalSignalLimit = 0x44, msrcTimeout = 0x46
        static let finalPhaseLow = 0x47, finalPhaseHigh = 0x48, refSpadsRequested = 0x4E, refSpadsOffset = 0x4F
        static let preVcselPeriod = 0x50, preTimeout = 0x51, prePhaseLow = 0x56, prePhaseHigh = 0x57
        static let msrcControl = 0x60, finalVcselPeriod = 0x70, finalTimeout = 0x71, powerForce = 0x80
        static let gpioPolarity = 0x84, refSpads = 0xB0, refSpadStart = 0xB6, modelId = 0xC0, softReset = 0xBF
        static let oscCalibration = 0xF8
    }

    /// The steps of a measurement, as the bits of register 0x01.
    private struct Steps: OptionSet {
        let rawValue: Int
        static let msrc = Steps(rawValue: 0x04), dss = Steps(rawValue: 0x08), tcc = Steps(rawValue: 0x10)
        static let preRange = Steps(rawValue: 0x40), finalRange = Steps(rawValue: 0x80)
    }

    private struct Setting {
        let mode: Vl53lx.RangingMode
        let signalMcps: Int  // 16.16, as all the rates here
        let sigmaMm, budgetUs, prePclks, finalPclks: Int
    }
    private static let settings = [
        Setting(mode: .standard, signalMcps: 0x4000, sigmaMm: 18, budgetUs: 33000, prePclks: 14, finalPclks: 10),
        Setting(mode: .longRange, signalMcps: 0x1999, sigmaMm: 60, budgetUs: 33000, prePclks: 18, finalPclks: 14),
        Setting(mode: .highSpeed, signalMcps: 0x4000, sigmaMm: 32, budgetUs: 30000, prePclks: 14, finalPclks: 10),
        Setting(mode: .highAccuracy, signalMcps: 0x4000, sigmaMm: 18, budgetUs: 200_000, prePclks: 14, finalPclks: 10),
    ]
    private static let minBudgetUs = 20000
    static let modelNumber = 0xEE

    // What the sensor was told or told, kept as ST's driver keeps it.
    private var setting = settings[0]
    private var stopVariable = 0
    private var sequence = 0
    private var budgetUs = 0
    private var timed = false
    private var fractional = false
    private var signalLimit = 0
    private var sigmaLimit = 0
    private var xtalkRate = 0
    private var xtalkOn = false
    private var prePclks = 14, finalPclks = 10
    private var preTimeoutUs = 0, finalTimeoutUs = 0
    private var refSpads = Vl53lx.RefSpads(count: 0, isAperture: false)
    private var goodRefSpads = [UInt8](repeating: 0, count: 6)
    /// Of the tuning: the reference array's error, the pulse and ambient widths, the reference rate wanted.
    private(set) var tuning = [100, 900, 500, 0x0A00]

    override var features: Set<Vl53lx.Feature> {
        [.mode, .timing, .offset, .xtalk, .offsetCalibration, .xtalkCalibration, .refSpads]
    }
    override var addrWidth: Int { 1 }
    override var maxKhz: Int { 400 }
    override var clearSteps: [(Int, Int)] { [(Reg.interruptClear, 1), (Reg.interruptClear, 0)] }
    override var block: (addr: Int, count: Int) { (Reg.result, 12) }
    override var modes: [Vl53lx.RangingMode] { Self.settings.map(\.mode) }
    override var budgetRange: ClosedRange<Int> { 20...200 }

    override func modelId() throws -> Int { try bus.read8(Reg.modelId) }

    override func info() throws -> [String: Double] {
        [
            "signal_mcps": Double(try bus.read16(Reg.finalSignalLimit) << 9) / 65536,
            "sigma_mm": Double(sigmaLimit) / 65536,
            "budget_us": Double(try readBudget()),
            "pre_pclks": Double(try vcselPclks(Reg.preVcselPeriod)),
            "final_pclks": Double(try vcselPclks(Reg.finalVcselPeriod)),
        ]
    }

    override func reachMm() throws -> Int? { [10: 1200, 14: 2000][try vcselPclks(Reg.finalVcselPeriod)] }

    // MARK: init

    override func sensorInit() throws {
        try bus.setAddrWidth(addrWidth)
        try bus.setI2cSpeed(maxKhz)
        try waitModel("the sensor to answer", pauseMs: 1) { $0 == Self.modelNumber }
        try bus.write8(Reg.softReset, 0)
        try waitModel("the sensor's reset") { $0 == 0 }
        sleepMs(1)
        try bus.write8(Reg.softReset, 1)
        try waitModel("the sensor's reset") { $0 != 0 }
        sleepMs(1)
        try dataInit()
        try staticInit()
        try calibrateReference()
        timed = false
        setting = Self.settings[0]
    }

    /// A sensor in reset does not answer: that is a "not yet".
    private func waitModel(_ what: String, pauseMs: Int = 0, _ wanted: (Int) -> Bool) throws {
        try wait(1, for: what, pauseMs: pauseMs) {
            do { return wanted(try modelId()) } catch let error as DepzError where error.isBusFault { return false }
        }
    }

    private func dataInit() throws {
        try bus.write8(0x88, 0)
        (xtalkRate, xtalkOn) = (0, false)
        try bus.write8([(0x80, 1), (0xFF, 1), (0x00, 0)])
        stopVariable = try bus.read8(0x91)
        try bus.write8([(0x00, 1), (0xFF, 0), (0x80, 0)])

        // The two early signal checks: on, then off.
        try bus.write16(Reg.finalSignalLimit, signalLimit >> 9)
        for (keep, set) in [(0xFE, 0), (0xEF, 0), (0xFE, 0x02), (0xEF, 0x10)] {
            try bus.write8(Reg.msrcControl, try bus.read8(Reg.msrcControl) & keep | set)
        }
        sigmaLimit = 18 << 16
        try setSignalLimit(0x4000)
        try setSequence(0xFF)
    }

    private func staticInit() throws {
        try readNvm {
            let spads = try nvm(0x6B)
            refSpads = .init(count: spads >> 8 & 0x7F, isAperture: spads >> 15 & 1 == 1)
            goodRefSpads = []
            goodRefSpads.putBE(try nvm(0x24), 4)
            goodRefSpads.putBE(try nvm(0x25) >> 16, 2)
        }
        let known = refSpads.count <= (refSpads.isAperture ? 32 : 12)
        if known {
            try openRefSpads()
            var map = [UInt8](repeating: 0, count: 6)
            var next = refSpads.isAperture ? Self.skipToAperture(0) : 0
            try enableRefSpads(&map, &next, refSpads.count, aperture: refSpads.isAperture)
        }
        try load(tuning: [UInt8](hex: Self.defaultTuning)!)

        try bus.write8(Reg.interruptConfig, 4)  // a new measurement
        try bus.write8(Reg.gpioPolarity, try bus.read8(Reg.gpioPolarity) & 0xEF)
        try clearInterrupt()
        try bus.write8(0xFF, 1)
        _ = try bus.read16(0x84)
        try bus.write8(0xFF, 0)
        budgetUs = try readBudget()
        fractional = try bus.read8(Reg.rangeConfig) & 1 == 1
        sequence = try bus.read8(Reg.sequence)
        try setStep(.tcc, false)
        try setStep(.msrc, false)
        prePclks = try vcselPclks(Reg.preVcselPeriod)
        finalPclks = try vcselPclks(Reg.finalVcselPeriod)
        preTimeoutUs = try preRangeTimeoutUs()
        finalTimeoutUs = try finalRangeTimeoutUs()
        if !known { try chooseRefSpads() }
    }

    // MARK: factory data

    private func readNvm(_ read: () throws -> Void) throws {
        try bus.write8([(0x80, 1), (0xFF, 1), (0x00, 0), (0xFF, 6)])
        try bus.write8(0x83, try bus.read8(0x83) | 4)
        try bus.write8([(0xFF, 7), (0x81, 1)])
        sleepMs(1)
        try bus.write8(0x80, 1)
        try read()
        try bus.write8([(0x81, 0), (0xFF, 6)])
        try bus.write8(0x83, try bus.read8(0x83) & 0xFB)
        try bus.write8([(0xFF, 1), (0x00, 1), (0xFF, 0), (0x80, 0)])
    }

    /// One word, inside `readNvm`.
    private func nvm(_ index: Int) throws -> Int {
        try bus.write8([(0x94, index), (0x83, 0)])
        try repeatRead("the sensor's factory memory") { try bus.read8(0x83) != 0 }
        try bus.write8(0x83, 1)
        return try bus.read32(0x90)
    }

    private func repeatRead(_ what: String, until done: () throws -> Bool) throws {
        for _ in 0..<2000 where try done() { return }
        throw DepzError.sensor("timeout waiting for \(what)")
    }

    func factoryData() throws -> Vl53l0x.FactoryData {
        var words = [Int]()
        try readNvm { words = try [0x7B, 0x7C, 0x73, 0x74, 0x75, 0x76].map(nvm) }
        func join(_ i: Int) -> Int { (words[i] & 0xFF) << 8 | words[i + 1] >> 24 }
        var offsetUm = 0
        if join(4) != 0 {  // what it measured at 400 mm, 12.4
            let um = (join(4) - 400 << 4) * 1000 & 0xFFFF_FFFF
            offsetUm = Int(Int16(truncatingIfNeeded: -Int(Int16(truncatingIfNeeded: um >> 4))))
        }
        return .init(
            uid: UInt64(words[0]) << 32 | UInt64(words[1]), offsetUm: offsetUm,
            signalAt400mmMcps: Double(join(2) << 9) / 65536)
    }

    // MARK: tuning

    /// Records: a count and an address with so many bytes, or 0xFF and a parameter of the driver; 0 ends.
    func load(tuning buffer: [UInt8]) throws {
        var at = 0
        while buffer[at] != 0 {
            let count = buffer.u8(at)
            if count == 0xFF {
                let select = buffer.u8(at + 1)
                guard tuning.indices.contains(select) else { throw DepzError.sensor("bad tuning parameter \(select) at offset \(at)") }
                tuning[select] = buffer.u16be(at + 2)
                at += 4
            } else {
                guard count <= 4 else { throw DepzError.sensor("bad tuning record at offset \(at + 1)") }
                try bus.write(buffer.u8(at + 1), Array(buffer[(at + 2)..<(at + 2 + count)]))
                at += 2 + count
            }
        }
    }

    private static let defaultTuning: String =
        "01ff0101000001ff000109000110000111000124010125ff01750001ff01014e2c01480001302001ff00013009015400"
        + "0131040132030140830146250160000127000150060151000152960156080157300161000162000164000165000166a0"
        + "01ff010122320147140149ff014a0001ff00017a0a017b0001782101ff010123340142000144ff014526014605014040"
        + "010e0601201a01434001ff0001340301354401ff01013104014b09014c05014d0401ff00014400014520014708014828"
        + "0167000170040171010172fe01760001770001ff01010d0101ff000180010101f801ff01018e0101000101ff00018000"
        + "000000"

    // MARK: calibrations of the sensor's own

    private func setSequence(_ v: Int) throws {
        sequence = v
        try bus.write8(Reg.sequence, v)
    }

    /// Runs `body` with only some of the steps on.
    private func withSequence<T>(_ v: Int, _ body: () throws -> T) throws -> T {
        try bus.write8(Reg.sequence, v)
        let out = try body()
        try bus.write8(Reg.sequence, sequence)
        return out
    }

    private func calibrateReference() throws {
        for (step, start, result) in [(0x01, 0x40, 0xCB), (0x02, 0x00, 0xEE)] {
            try bus.write8(Reg.sequence, step)
            try singleCalibration(start)
            try bus.write8([(0xFF, 1), (0x00, 0), (0xFF, 0)])
            _ = try bus.read8(result)
            try bus.write8([(0xFF, 1), (0x00, 1), (0xFF, 0)])
        }
        try bus.write8(Reg.sequence, sequence)
    }

    private func singleCalibration(_ start: Int) throws {
        try bus.write8(Reg.start, 1 | start)
        try waitDataReady()
        try clearInterrupt()
        try bus.write8(Reg.start, 0)
    }

    // MARK: reference photodiodes

    private static let refStart = 0xB4, refCount = 44
    private static func isAperture(_ spad: Int) -> Bool { (refStart + spad) >> 6 != 2 }
    private static func skipToAperture(_ spad: Int) -> Int { (spad..<max(spad, refCount)).first(where: isAperture) ?? max(spad, refCount) }
    private func nextGoodSpad(_ from: Int) throws -> Int {
        let isGood = { [goodRefSpads] (spad: Int) -> Bool in (goodRefSpads[spad / 8] >> UInt8(spad % 8)) & 1 == 1 }
        guard let spad = (from..<max(from, 48)).first(where: isGood) else {
            throw DepzError.sensor("ran out of good reference SPADs")
        }
        return spad
    }

    private func openRefSpads() throws {
        try bus.write8([
            (0xFF, 1), (Reg.refSpadsOffset, 0), (Reg.refSpadsRequested, Self.refCount), (0xFF, 0),
            (Reg.refSpadStart, Self.refStart),
        ])
    }

    private func enableRefSpads(_ map: inout [UInt8], _ next: inout Int, _ count: Int, aperture: Bool) throws {
        for _ in 0..<count {
            let spad = try nextGoodSpad(next)
            guard Self.isAperture(spad) == aperture else {
                throw DepzError.sensor("the sensor has too few good reference SPADs of one kind")
            }
            map[spad / 8] |= 1 << (spad % 8)
            next = spad + 1
        }
        try bus.write(Reg.refSpads, map)
        guard try bus.read(Reg.refSpads, map.count) == map else { throw DepzError.sensor("the reference SPADs did not read back") }
    }

    private func referenceRate() throws -> Int {
        try withSequence(0xC0) {
            _ = try measureSingle()
            try bus.write8(0xFF, 1)
            let rate = try bus.read16(0xB6)
            try bus.write8(0xFF, 0)
            return rate
        }
    }

    /// Finds the reference photodiodes that give the rate wanted. Takes about a second.
    func performRefSpadManagement() throws -> Vl53lx.RefSpads {
        try armStopVariable()
        try chooseRefSpads()
        return refSpads
    }

    private func chooseRefSpads() throws {
        let target = tuning[3], fewest = 3
        try openRefSpads()
        try bus.write8(Reg.powerForce, 0)
        try calibrateReference()

        var map = [UInt8](repeating: 0, count: 6)
        var next = 0, count = fewest, aperture = false
        try enableRefSpads(&map, &next, fewest, aperture: false)
        var rate = try referenceRate()
        if rate > target {  // too much light: the ones behind an aperture
            map = [UInt8](repeating: 0, count: 6)
            next = Self.skipToAperture(next)
            aperture = true
            try enableRefSpads(&map, &next, fewest, aperture: true)
            rate = try referenceRate()
        }
        while rate < target {
            let spad = try nextGoodSpad(next)
            guard Self.isAperture(spad) == aperture else { break }
            let (before, previous) = (target - rate, map)
            map[spad / 8] |= 1 << (spad % 8)
            next = spad + 1
            count += 1
            try bus.write(Reg.refSpads, map)
            rate = try referenceRate()
            if rate - target > before {  // the one before came closer
                try bus.write(Reg.refSpads, previous)
                count -= 1
            }
        }
        refSpads = .init(count: count, isAperture: aperture)
    }

    // MARK: ranging

    private func armStopVariable() throws {
        try bus.write8([(0x80, 1), (0xFF, 1), (0x00, 0), (0x91, stopVariable), (0x00, 1), (0xFF, 0), (0x80, 0)])
    }

    override func startRanging() throws {
        try armStopVariable()
        try bus.write8(Reg.start, timed ? 0x04 : 0x02)
    }

    override func stopRanging() throws {
        try bus.write8([(Reg.start, 0), (0xFF, 1), (0x00, 0), (0x91, 0), (0x00, 1), (0xFF, 0)])
    }

    override func dataReady() throws -> Bool {
        let status = try bus.read8(Reg.interruptStatus)
        guard status & 0x18 == 0 else { throw DepzError.sensor("the sensor reports a range error, interrupt status \(hex8(status))") }
        return status & 7 == 4
    }

    override func clearInterrupt() throws {
        for _ in 0..<3 {
            try bus.write8(clearSteps)
            if try bus.read8(Reg.interruptStatus) & 7 == 0 { return }
        }
        throw DepzError.sensor("the sensor's interrupt does not clear")
    }

    private func measureSingle() throws -> Result {
        try armStopVariable()
        try bus.write8(Reg.start, 1)
        try repeatRead("a single measurement to start") { try bus.read8(Reg.start) & 1 == 0 }
        try waitDataReady()
        let result = try result(bus.read(block.addr, block.count))
        try clearInterrupt()
        return result
    }

    // MARK: timing

    private func steps() throws -> Steps { Steps(rawValue: try bus.read8(Reg.sequence)) }

    private func setStep(_ step: Steps, _ on: Bool) throws {
        let old = try bus.read8(Reg.sequence)
        let new = on ? old | step.rawValue : old & ~step.rawValue
        guard new != old else { return }
        try setSequence(new)
        try setBudget(budgetUs)
    }

    private func vcselPclks(_ reg: Int) throws -> Int { (try bus.read8(reg) + 1) << 1 }

    private static func macroPeriodNs(_ pclks: Int) -> Int { (2304 * 1655 * pclks + 500) / 1000 }
    private static func mclks(_ us: Int, _ pclks: Int) -> Int { (us * 1000 + macroPeriodNs(pclks) / 2) / macroPeriodNs(pclks) }
    private static func us(_ mclks: Int, _ pclks: Int) -> Int { (mclks * macroPeriodNs(pclks) + 500) / 1000 }

    /// One timeout for TCC, DSS and MSRC.
    private func msrcTimeoutUs() throws -> Int {
        let pclks = try vcselPclks(Reg.preVcselPeriod)
        return Self.us(try bus.read8(Reg.msrcTimeout) + 1, pclks)
    }

    private func preRangeTimeoutUs() throws -> Int {
        let pclks = try vcselPclks(Reg.preVcselPeriod)
        return Self.us(Vl53lxTimeout.decode(try bus.read16(Reg.preTimeout)), pclks)
    }

    private func setPreRangeTimeout(_ us: Int) throws {
        let pclks = try vcselPclks(Reg.preVcselPeriod)
        try bus.write16(Reg.preTimeout, Vl53lxTimeout.encode(Self.mclks(us, pclks)))
        preTimeoutUs = us
    }

    /// The final range's timeout register counts from the start of the pre-range.
    private func finalRangeStart() throws -> (mclks: Int, pclks: Int) {
        let mclks = try steps().contains(.preRange) ? Vl53lxTimeout.decode(try bus.read16(Reg.preTimeout)) : 0
        return (mclks, try vcselPclks(Reg.finalVcselPeriod))
    }

    private func finalRangeTimeoutUs() throws -> Int {
        let start = try finalRangeStart()
        return Self.us((Vl53lxTimeout.decode(try bus.read16(Reg.finalTimeout)) - start.mclks) & 0xFFFF, start.pclks)
    }

    private func setFinalRangeTimeout(_ us: Int) throws {
        let start = try finalRangeStart()
        try bus.write16(Reg.finalTimeout, Vl53lxTimeout.encode(Self.mclks(us, start.pclks) + start.mclks))
        finalTimeoutUs = us
    }

    /// What a measurement takes besides the final range's timeout, and whether that step is on.
    private func overheadUs() throws -> (us: Int, hasFinalRange: Bool) {
        let on = try steps()
        var us = 1910 + 960
        if !on.isDisjoint(with: [.tcc, .msrc, .dss]) {
            let shared = try msrcTimeoutUs()
            if on.contains(.tcc) { us += shared + 590 }
            if on.contains(.dss) { us += 2 * (shared + 690) } else if on.contains(.msrc) { us += shared + 660 }
        }
        if on.contains(.preRange) { us += try preRangeTimeoutUs() + 660 }
        return (on.contains(.finalRange) ? us + 550 : us, on.contains(.finalRange))
    }

    private func setBudget(_ us: Int) throws {
        guard us >= Self.minBudgetUs else { throw Self.tooShort(us) }
        let overhead = try overheadUs()
        guard overhead.us < us else {
            throw DepzError.sensor("timing budget \(us) us is too small for the enabled sequence steps")
        }
        guard overhead.hasFinalRange else { return }
        try setFinalRangeTimeout(us - overhead.us)
        budgetUs = us
    }

    private static func tooShort(_ us: Int) -> DepzError {
        .invalidArgument("timing budget \(us) us is below the \(minBudgetUs) us minimum")
    }

    private func readBudget() throws -> Int {
        let overhead = try overheadUs()
        return try overhead.us + (overhead.hasFinalRange ? finalRangeTimeoutUs() : 0)
    }

    override func check(_ budgetMs: Int, _ periodMs: Int, _ mode: Vl53lx.RangingMode?) throws {
        try super.check(budgetMs, periodMs, mode)
        guard budgetMs <= 10000 else { throw DepzError.invalidArgument("the budget must be 20...10000 ms, not \(budgetMs)") }
        guard budgetMs * 1000 >= Self.minBudgetUs else { throw Self.tooShort(max(budgetMs, 0) * 1000) }
    }

    override func setRangeTiming(_ budgetMs: Int, _ periodMs: Int) throws {
        try check(budgetMs, periodMs, nil)
        try setBudget(budgetMs * 1000)
        let osc = try bus.read16(Reg.oscCalibration)
        try bus.write32(Reg.period, periodMs * max(osc, 1))
        timed = periodMs != 0
    }

    override func rangeTiming() throws -> Vl53lx.RangeTiming {
        let budgetMs = try readBudget() / 1000
        let osc = try bus.read16(Reg.oscCalibration)
        return .init(budgetMs: budgetMs, periodMs: try bus.read32(Reg.period) / max(osc, 1))
    }

    // MARK: modes

    private func setSignalLimit(_ mcps: Int) throws {
        try bus.write16(Reg.finalSignalLimit, mcps >> 9)
        signalLimit = mcps
    }

    override func mode() -> Vl53lx.RangingMode { setting.mode }

    override func setMode(_ mode: Vl53lx.RangingMode) throws -> Int? {
        try check(mode)
        let new = Self.settings.first { $0.mode == mode }!
        try setSignalLimit(signalLimit)
        try setSignalLimit(new.signalMcps)
        sigmaLimit = new.sigmaMm << 16
        try setBudget(new.budgetUs)

        try bus.write8([(Reg.prePhaseHigh, new.prePclks == 18 ? 0x50 : 0x30), (Reg.prePhaseLow, 8)])
        let pre = try preRangeTimeoutUs(), msrc = try msrcTimeoutUs()
        try bus.write8(Reg.preVcselPeriod, new.prePclks / 2 - 1)
        try setPreRangeTimeout(pre)
        let msrcMclks = Self.mclks(msrc, try vcselPclks(Reg.preVcselPeriod))
        try bus.write8(Reg.msrcTimeout, msrcMclks > 256 ? 255 : msrcMclks - 1)
        prePclks = new.prePclks
        try finishVcselPeriod()

        let long = new.finalPclks == 14
        try bus.write8([
            (Reg.finalPhaseHigh, long ? 0x48 : 0x28), (Reg.finalPhaseLow, 8), (Reg.vcselWidth, 3),
            (Reg.phasecalTimeout, long ? 7 : 9), (0xFF, 1), (0x30, 0x20), (0xFF, 0),
        ])
        let final = try finalRangeTimeoutUs()
        try bus.write8(Reg.finalVcselPeriod, new.finalPclks / 2 - 1)
        try setFinalRangeTimeout(final)
        finalPclks = new.finalPclks
        try finishVcselPeriod()
        setting = new
        return nil
    }

    private func finishVcselPeriod() throws {
        try setBudget(budgetUs)
        try withSequence(0x02) { try singleCalibration(0) }
    }

    // MARK: offset and crosstalk

    let offsetRange = -512...511
    let xtalkRange = 0...7999

    private func setOffset(um: Int) throws {
        let steps = min(max(um, -512_000), 511_000) / 250
        try bus.write16(Reg.offset, steps < 0 ? steps + 4096 : steps)
    }
    func setOffset(_ mm: Int) throws { try setOffset(um: mm * 1000) }
    func offset() throws -> Int {
        let raw = try bus.read16(Reg.offset) & 0xFFF
        return Int((Double(raw > 2047 ? raw - 4096 : raw) / 4).rounded(.toNearestOrEven))
    }

    private func setXtalk(on: Bool) throws {
        try bus.write16(Reg.xtalkRate, on ? xtalkRate >> 3 : 0)
        xtalkOn = on
    }
    private func enableXtalk(_ mcps: Int) throws {
        try setXtalk(on: true)
        xtalkRate = mcps
        try setXtalk(on: true)
    }
    func setXtalk(_ kcps: Int) throws { try enableXtalk((kcps << 16) / 1000) }
    func xtalk() throws -> Int { ((try bus.read16(Reg.xtalkRate) << 3) * 1000) >> 16 }

    func checkCalibration(targetMm: Int, samples: Int?, xtalk: Bool) throws {
        guard 1...1000 ~= samples ?? 50, 1...8000 ~= targetMm else {
            throw DepzError.invalidArgument("a calibration takes 1...1000 samples of a target at 1...8000 mm")
        }
    }

    private func validSamples(_ count: Int?) throws -> [Result] {
        let valid = try (0..<(count ?? 50)).map { _ in try measureSingle() }.filter { $0.status == 0 }
        guard !valid.isEmpty else {
            throw DepzError.sensor("the calibration got no valid measurement: check that a target is in front of the sensor")
        }
        return valid
    }

    func calibrateOffset(targetMm: Int, samples: Int?) throws -> Int {
        try setOffset(um: 0)
        let tcc = try steps().contains(.tcc)
        try setStep(.tcc, false)
        let valid = try validSamples(samples)
        let mean = (2 * valid.reduce(0) { $0 + $1.distanceMm } + valid.count) / (2 * valid.count)
        guard mean != 0 else {
            throw DepzError.sensor("the target measures 0 mm: put it 100...400 mm away and calibrate again")
        }
        try setOffset(um: (targetMm - mean) * 1000)
        if tcc { try setStep(.tcc, true) }
        return targetMm - mean
    }

    func calibrateXtalk(targetMm: Int, samples: Int?) throws -> Int {
        try setXtalk(on: false)
        let valid = try validSamples(samples)
        func sum(_ field: (Result) -> Int) -> Int { valid.reduce(0) { $0 + field($1) } }
        let range = (sum(\.distanceMm) << 16) / valid.count
        let spads = ((sum { $0.spads >> 8 } << 16) / valid.count + 0x8000) >> 16
        var rate = 0
        if spads != 0, range < targetMm << 16 {
            rate = (sum(\.signalMcps) / valid.count / spads * (1 << 16 - range / targetMm) + 0x8000) >> 16
        }
        try enableXtalk(rate)
        return (rate * 1000) >> 16
    }

    // MARK: results

    struct Result {
        var status = 0
        var distanceMm = 0
        var signalMcps = 0, ambientMcps = 0  // 16.16
        var spads = 0  // 8.8
        var sigma = 0  // 16.16, mm
        var deviceStatus = 0
    }

    private static let statusNames = [
        0: "Range Valid", 1: "Sigma Fail", 2: "Signal Fail", 3: "Min Range Fail", 4: "Phase Fail", 5: "Hardware Fail",
        255: "No Update",
    ]

    override func decode(_ raw: [UInt8]) throws -> Vl53lxMeasurement {
        let r = try result(raw)
        return Vl53lxMeasurement(
            distanceMm: r.distanceMm, status: r.status, statusText: Self.statusNames[r.status]!,
            signalKcps: (r.signalMcps * 1000) >> 16, ambientKcps: (r.ambientMcps * 1000) >> 16, sigmaMm: r.sigma >> 16,
            spads: r.spads >> 8, extra: ["dmax_mm": Self.dmaxMm(r.ambientMcps), "device_range_status": r.deviceStatus])
    }

    func result(_ raw: [UInt8]) throws -> Result {
        try Wire.need("the result block", raw, block.count)
        var r = Result()
        r.deviceStatus = raw.u8(0)
        r.spads = raw.u16be(2)
        r.signalMcps = raw.u16be(6) << 9
        r.ambientMcps = raw.u16be(8) << 9
        r.distanceMm = fractional ? raw.u16be(10) >> 2 : raw.u16be(10)
        r.sigma = sigmaEstimate(r)
        switch r.deviceStatus >> 3 & 0xF {
        case 1, 2, 3: r.status = 5
        case 4: r.status = 2
        case 6, 9: r.status = 4
        case 8, 10: r.status = 3
        case 11: r.status = sigmaLimit > 0 && r.sigma > sigmaLimit ? 1 : 0
        default: r.status = 255
        }
        return r
    }

    /// The bit-by-bit square root of ST's driver.
    private static func isqrt(_ v: Int) -> Int {
        var (num, res, bit) = (v, 0, 1 << 30)
        while bit > num { bit >>= 2 }
        while bit != 0 {
            if num >= res + bit {
                num -= res + bit
                res = res >> 1 + bit
            } else {
                res >>= 1
            }
            bit >>= 2
        }
        return res
    }

    /// The standard error of a distance, mm, 16.16. ST's arithmetic: 32 bits, wraps where it is masked.
    private func sigmaEstimate(_ r: Result) -> Int {
        let worst = 0x028F_87AE
        let xtalk = xtalkOn ? (r.spads * xtalkRate + 0x80) >> 8 : 0
        let signal = r.signalMcps + xtalk
        let signalKcps = (signal * 1000 + 0x8000) >> 16
        guard signalKcps > 0 else { return worst }
        let ambientKcps = (r.ambientMcps * 1000) >> 16
        let xtalkKcps = min(xtalk * 1000, 0x0032_0000)

        let macroPeriods = Self.mclks(preTimeoutUs, prePclks) + Self.mclks(finalTimeoutUs, finalPclks)
        var pulseUs = (finalPclks == 8 ? 2 : 3) * 2048 * macroPeriods
        pulseUs = ((pulseUs + 500) / 1000 * 1655 + 500) / 1000
        let events = max(1, ((signal + 0x80) >> 8 * pulseUs + 0x80) >> 8)

        let ambientRatio = min((ambientKcps << 16) / signalKcps, 0xF000_0000 / 600) * 600
        let diff1 = (((signalKcps << 16 - 2 * xtalkKcps) & 0xFFFF_FFFF + 500) & 0xFFFF_FFFF) / 1000
        let diff2 = (signalKcps << 16 + 500) / 1000
        let correction = (diff1 << 8 / diff2) << 8

        var width = r.distanceMm * 0x0006_999A / 4700
        width = (width * ((1 << 16 - correction) & 0xFFFF_FFFF)) & 0xFFFF_FFFF
        width = ((width + 0x8000) >> 16 + 1 << 16) >> 1
        width = (width * width) >> 14
        let pulsePart = (width * 800 + 0x8000) >> 16, ambientPart = (ambientRatio + 0x8000) >> 16
        let root = Self.isqrt(pulsePart * pulsePart + ambientPart * ambientPart) << 16
        var sigma = (root + 50) / 100 / (2 * Self.isqrt(events * 12))
        sigma = min((sigma * 2997 + 5000) / 10000, 0xF000)

        let integrationMs = max(1, (finalTimeoutUs + preTimeoutUs + 500) / 1000)
        let reference = (Self.isqrt((0x0019_0000 + integrationMs / 2) / integrationMs) << 8 + 500) / 1000
        return min(1000 * Self.isqrt(sigma * sigma + reference * reference), worst)
    }

    /// How far a white target could be seen in this ambient light, mm.
    private static func dmaxMm(_ ambient: Int) -> Int {
        let table = [
            (0, 1200), (0xB333, 1100), (0x20000, 900), (0x3CCCC, 750), (0x74CCC, 550), (0xA0000, 500), (0xF0000, 400),
        ]
        guard let i = table.firstIndex(where: { ambient <= $0.0 }) else { return 400 }
        guard i > 0 else { return 1200 }
        let (a0, d0) = table[i - 1], (a1, d1) = table[i]
        let slope = ((d0 - d1) << 16) / ((a1 - a0) >> 8)
        return ((a1 - ambient) >> 8 * slope + d1 << 16) >> 16
    }
}
