import Foundation

extension Vl53l8cx {
    // MARK: ranging

    @discardableResult
    public func getResolution() throws -> Vl53l8Resolution {
        try read {
            let r = try readResolution()
            loaded?.resolution = r
            return r
        }
    }
    /// The highest frequency depends on it: set the frequency afterwards.
    public func setResolution(_ resolution: Vl53l8Resolution) throws { try configure { try applyResolution(resolution) } }

    public func getRangingFrequencyHz() throws -> Int { try read { try readDci(Dci.frequency, 4).u8(1) } }
    /// From 2 Hz (VL53L5 and VL53L7: 1) to 60 Hz with 4x4 zones, 15 Hz with 8x8.
    public func setRangingFrequencyHz(_ hz: Int) throws {
        let resolution = loaded?.resolution ?? .grid4x4
        guard chip.minFrequencyHz...resolution.maxFrequencyHz ~= hz else {
            throw DepzError.invalidArgument("\(hz) Hz: \(chip.minFrequencyHz)...\(resolution.maxFrequencyHz) with \(resolution.zones) zones")
        }
        try configure { try patchDci(Dci.frequency, 4, at: 1, [UInt8(hz)]) }
    }

    public func getRangingMode() throws -> RangingMode { try read { try readDci(Dci.rangingMode, 8)[1] == 1 ? .continuous : .autonomous } }
    public func setRangingMode(_ mode: RangingMode) throws {
        try configure {
            var data = try readDci(Dci.rangingMode, 8)
            (data[1], data[3]) = mode == .continuous ? (1, 3) : (3, 2)
            try writeDci(Dci.rangingMode, data)
            try writeDci(Dci.singleRange, [mode == .continuous ? 0 : 1, 0, 0, 0])
        }
    }

    public func getIntegrationTimeMs() throws -> Int { try read { try readDci(Dci.integrationTime, 20).u32le(0) / 1000 } }
    /// 2...1000. Only the autonomous mode uses it.
    public func setIntegrationTimeMs(_ ms: Int) throws {
        guard 2...1000 ~= ms else { throw DepzError.invalidArgument("integration time \(ms) ms: 2...1000") }
        var us = [UInt8]()
        us.putLE(ms * 1000, 4)
        try configure { try patchDci(Dci.integrationTime, 20, at: 0, us) }
    }

    public func getSharpenerPercent() throws -> Int {
        try read { Int((Double(try readDci(Dci.sharpener, 16).u8(13)) * 100 / 255).rounded(.toNearestOrEven)) }
    }
    /// Sharpens edges between targets, 0...99 %; 0: off.
    public func setSharpenerPercent(_ percent: Int) throws {
        guard 0...99 ~= percent else { throw DepzError.invalidArgument("sharpener \(percent) %: 0...99") }
        try configure { try patchDci(Dci.sharpener, 16, at: 13, [UInt8(percent * 255 / 100)]) }
    }

    public func getTargetOrder() throws -> TargetOrder {
        try read {
            let v = try readDci(Dci.targetOrder, 4).u8(0)
            guard let order = TargetOrder(rawValue: v) else { throw failure("unknown target order \(v)") }
            return order
        }
    }
    public func setTargetOrder(_ order: TargetOrder) throws {
        try configure { try patchDci(Dci.targetOrder, 4, at: 0, [UInt8(order.rawValue)]) }
    }

    // MARK: power

    public func getPowerMode() throws -> PowerMode { try configure { try readPowerMode() } }

    /// `.awake` after `.deepSleep` loads the firmware again, as `initialize()` does: settings are lost.
    public func setPowerMode(_ mode: PowerMode) throws {
        guard mode != .deepSleep || chip.hasDeepSleep else { throw DepzError.notSupported("this sensor has no deep sleep") }
        try configure {
            let now = try readPowerMode()
            guard mode != now else { return }
            if mode == .awake {
                try writeRegisters((0x7FFF, 0), (0x09, 0x04))
                let deep = try chip.hasDeepSleep && readRegister(0x0F) == 0x43
                if deep { try writeRegisters((0x0F, 0x40)) }
                try poll(0x06, mask: 1, for: 1, "waking up")
                try writeRegisters((0x7FFF, 2))
                if deep { try boot(nil) }
            } else {
                try writeRegisters((0x7FFF, 0), (0x09, 0x02))
                try poll(0x06, mask: 1, for: 0, "going to sleep")
                if mode == .deepSleep { try writeRegisters((0x0F, 0x43)) }
                try writeRegisters((0x7FFF, 2))
            }
        }
    }

    // MARK: crosstalk of a cover glass

    /// kcps/SPAD
    public func getXtalkMargin() throws -> Int { try read { try readDci(Dci.xtalk, 16).u32le(0) / 2048 } }
    /// kcps/SPAD, 0...10000.
    public func setXtalkMargin(_ kcps: Int) throws {
        let raw = try Self.encodeXtalkMargin(kcps)
        try configure { try patchDci(Dci.xtalk, 16, at: 0, raw) }
    }
    static func encodeXtalkMargin(_ kcps: Int) throws -> [UInt8] {
        guard 0...10000 ~= kcps else { throw DepzError.invalidArgument("crosstalk margin \(kcps): 0...10000 kcps/SPAD") }
        var out = [UInt8]()
        out.putLE(kcps * 2048, 4)
        return out
    }

    /// Measures the crosstalk against a flat target `distanceMm` (600...3000) away that reflects
    /// `reflectancePercent` (1...99), over `samples` (1...16) measurements. Takes seconds; the settings
    /// stay, but detection thresholds must be enabled again. Read the result with `getXtalkCalibration()`
    /// and see `xtalkCalibrationFailed`.
    public func calibrateXtalk(reflectancePercent: Int, samples: Int, distanceMm: Int) throws {
        guard 1...99 ~= reflectancePercent, 1...16 ~= samples, 600...3000 ~= distanceMm else {
            throw DepzError.invalidArgument("crosstalk calibration: reflectance 1...99 %, 1...16 samples, distance 600...3000 mm")
        }
        try configure { try runXtalkCalibration(reflectancePercent: reflectancePercent, samples: samples, distanceMm: distanceMm) }
    }
    /// The last calibration found nothing to correct: no cover glass, or a very good one.
    public var xtalkCalibrationFailed: Bool { loaded?.xtalkFailed ?? false }

    /// 776 bytes to keep, for `setXtalkCalibration(_:)`.
    public func getXtalkCalibration() throws -> [UInt8] {
        try configure {
            let resolution = try readResolution()
            try applyResolution(.grid8x8)
            let data = try readXtalk()
            loaded?.xtalk = data
            try applyResolution(resolution)
            return data
        }
    }
    /// After each `initialize()`: the sensor does not keep it.
    public func setXtalkCalibration(_ data: [UInt8]) throws {
        guard data.count == Vl53l8Chip.xtalkSize else {
            throw DepzError.invalidArgument("crosstalk calibration of \(data.count) bytes: \(Vl53l8Chip.xtalkSize)")
        }
        try configure {
            let resolution = try readResolution()
            loaded?.xtalk = data
            try applyResolution(resolution)
        }
    }

    // MARK: detection thresholds

    public func getDetectionThresholdsEnabled() throws -> Bool { try read { try readDci(Dci.thresholdsGlobal, 8)[1] != 0 } }
    /// Enabled, only frames that meet the thresholds come.
    public func setDetectionThresholdsEnabled(_ enabled: Bool) throws {
        try configure {
            try patchDci(Dci.thresholdsGlobal, 8, at: 0, [1, enabled ? 1 : 0, 1, 0])
            try patchDci(Dci.thresholdsConfig, 20, at: 17, [enabled ? 0x04 : 0x0C])
        }
    }
    /// All 64; those not in use are zero.
    public func getDetectionThresholds() throws -> [Vl53l8DetectionThreshold] {
        try read { Vl53l8DetectionThreshold.unpack(try readDci(Dci.thresholds, Vl53l8DetectionThreshold.maxCount * 12)) }
    }
    /// At most 64, in place of all there were.
    public func setDetectionThresholds(_ thresholds: [Vl53l8DetectionThreshold]) throws {
        let data = try Vl53l8DetectionThreshold.pack(thresholds)
        try configure {
            try writeDci(Dci.thresholdsValid, Self.thresholdsValid)
            try writeDci(Dci.thresholds, data)
        }
    }
    static let thresholdsValid = [UInt8](repeating: 5, count: 8)

    /// The sensor stops at the first frame that meets the thresholds. Not on the VL53L5CX and VL53L7CX.
    public func setDetectionThresholdsAutoStop(_ on: Bool) throws {
        guard chip.hasAutoStop else { throw DepzError.notSupported("this sensor has no automatic stop") }
        try configure { try patchDci(Dci.pipeControl, 4, at: 3, [on ? 1 : 0]) }
    }

    // MARK: motion

    /// Every frame carries `motion` from the next `startRanging()` on: movement between `minMm` and
    /// `maxMm`, 400...4000 and at most 1500 apart. Set the resolution first. Turns CNH off: the sensor
    /// does one or the other. Returns the setup, to be changed and set again.
    @discardableResult
    public func configureMotionIndicator(minMm: Int = 400, maxMm: Int = 1500) throws -> Vl53l8MotionConfig {
        _ = try Vl53l8MotionConfig(resolution: .grid4x4, minMm: minMm, maxMm: maxMm)
        return try configure {
            let resolution = try getResolution()
            try configureMotionIndicator(Vl53l8MotionConfig(resolution: resolution))
            let config = try Vl53l8MotionConfig(resolution: resolution, minMm: minMm, maxMm: maxMm)
            try configureMotionIndicator(config)
            return config
        }
    }
    public func configureMotionIndicator(_ config: Vl53l8MotionConfig) throws {
        let data = try config.packed()
        try configure {
            try writeDci(Dci.motion, data)
            loaded?.motion = true
            loaded?.cnh = nil
        }
    }

    // MARK: anything else

    /// Reads `count` bytes, 4...1008 and whole words, of the sensor's configuration block `index`: what
    /// ST's driver does with `dci_read_data`.
    public func readConfiguration(_ index: Int, count: Int) throws -> [UInt8] {
        try Self.checkDci(index, count)
        return try read { try readDci(index, count) }
    }
    /// Writes one, as ST's `dci_write_data`. The SDK does not know what it changes.
    public func writeConfiguration(_ index: Int, _ data: [UInt8]) throws {
        try Self.checkDci(index, data.count)
        try configure { try writeDci(index, data) }
    }
    private static func checkDci(_ index: Int, _ count: Int) throws {
        try Wire.checkUint("index", index, 16)
        guard 4...1008 ~= count, count % 4 == 0 else { throw DepzError.invalidArgument("\(count) bytes: whole words, 4...1008") }
    }
}
