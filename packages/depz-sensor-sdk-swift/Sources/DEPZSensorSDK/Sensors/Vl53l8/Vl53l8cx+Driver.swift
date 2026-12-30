import Foundation

// ST's Ultra Lite Driver over the board's register bridge. The callers hold `io`; order, values and
// waits of the register accesses are ST's.

/// The sensor's configuration blocks.
enum Dci {
    static let frameSize = 0x5440, zones = 0x5450, frequency = 0x5458, integrationTime = 0x545C, calibration = 0x5470
    static let thresholdsConfig = 0x5488, thresholdsGlobal = 0xB6E0, thresholds = 0xB6E8, thresholdsValid = 0xB9F0
    static let rangingMode = 0xAD30, dss = 0xAD38, xtalk = 0xAD94, targetOrder = 0xAE64, sharpener = 0xAED8
    static let motion = 0xBFAC, singleRange = 0xD964, outputConfig = 0xD968, outputEnables = 0xD970, outputList = 0xD980
    static let pipeControl = 0xDB80, flags = 0xE0C4
}

extension Vl53l8cx {
    private static let command = 0x2C04, commandEnd = 0x3000
    /// Clears the command area's last word and starts what is set up.
    private static let start: [UInt8] = [0, 3, 0, 0]

    func failure(_ what: String) -> DepzError { .sensor("\(type(of: self)): \(what)") }

    // MARK: registers

    private var bridgeTimeout: TimeInterval { max(2, timeout) }

    func readRegisters(_ address: Int, _ count: Int) throws -> [UInt8] {
        var out = [UInt8]()
        out.reserveCapacity(count)
        while out.count < count {
            let n = min(count - out.count, chip.maxRead)
            out += try request(
                Vl53l8Bridge.Cmd.readRegister.rawValue, try Vl53l8Bridge.encodeRead(address + out.count, n, max: chip.maxRead),
                report: Vl53l8Bridge.Rpt.registerData.rawValue, timeout: bridgeTimeout
            ) { p in
                guard p.count == 9 + n else { throw DepzError.invalidArgument("\(p.count) bytes instead of \(9 + n)") }
                return p[9...]
            }
        }
        return out
    }
    func readRegister(_ address: Int) throws -> UInt8 { try readRegisters(address, 1)[0] }

    func writeRegisters(_ address: Int, _ data: [UInt8], written: (Int) -> Void = { _ in }) throws {
        for i in stride(from: 0, to: data.count, by: Vl53l8Bridge.maxWrite) {
            let end = min(i + Vl53l8Bridge.maxWrite, data.count)
            try requestOk(
                Vl53l8Bridge.Cmd.writeRegister.rawValue, try Vl53l8Bridge.encodeWrite(address + i, data[i..<end]), timeout: bridgeTimeout)
            written(end)
        }
    }
    /// Register 0x7FFF selects the bank of the others.
    func writeRegisters(_ values: (Int, UInt8)...) throws {
        for (address, value) in values { try writeRegisters(address, [value]) }
    }

    private func sleep(ms: Int) { Thread.sleep(forTimeInterval: Double(ms) / 1000) }

    /// Waits until `register & mask` is `value`: 2 s and the requests' own time.
    func poll(_ register: Int, mask: UInt8, for value: UInt8, _ what: String) throws {
        for _ in 0..<200 {
            let now = try readRegister(register)
            sleep(ms: 10)
            if now & mask == value { return }
        }
        throw failure("no answer while \(what)")
    }

    /// Waits for the sensor's controller to carry a command out.
    private func finish(_ what: @autoclosure () -> String, at: Int = 1, for value: UInt8 = 3) throws {
        for _ in 0..<200 {
            let status = try readRegisters(0x2C00, 4)
            sleep(ms: 10)
            if status[2] >= 0x7F { throw failure("the sensor reports an error while \(what())") }
            if status[at] == value { return }
        }
        throw failure("no answer while \(what())")
    }

    // MARK: configuration blocks

    func readDci(_ index: Int, _ count: Int) throws -> [UInt8] {
        var cmd = [UInt8]()
        cmd.putBE(index, 2)
        cmd.putBE(count << 4, 2)
        cmd += [0, 0, 0, 0x0F, 0, 2, 0, 8]
        try writeRegisters(Self.commandEnd - cmd.count, cmd)
        try finish("reading block \(hexDigits(index, 4))")
        return Array(try readRegisters(Self.command, count + 12).wordsSwapped()[4..<4 + count])
    }

    func writeDci(_ index: Int, _ data: [UInt8]) throws {
        var cmd = [UInt8]()
        cmd.putBE(index, 2)
        cmd.putBE(data.count << 4, 2)
        cmd += data.wordsSwapped() + [0, 0, 0, 0x0F, 5, 1]
        cmd.putBE(data.count + 8, 2)
        try writeRegisters(Self.commandEnd - cmd.count, cmd)
        try finish("writing block \(hexDigits(index, 4))")
    }

    func patchDci(_ index: Int, _ count: Int, at: Int, _ bytes: [UInt8]) throws {
        var data = try readDci(index, count)
        data.set(bytes, at: at)
        try writeDci(index, data)
    }

    private func writeDciWords(_ index: Int, _ words: [Int]) throws {
        var data = [UInt8]()
        for w in words { data.putLE(w, 4) }
        try writeDci(index, data)
    }

    // MARK: the start

    func readIds() throws -> (device: Int, revision: Int) {
        try writeRegisters((0x7FFF, 0))
        let ids = (Int(try readRegister(0)), Int(try readRegister(1)))
        try writeRegisters((0x7FFF, 2))
        return ids
    }

    func boot(_ progress: ((Double) -> Void)?) throws {
        let i2c = chip.onI2c
        let firmware = try chip.firmware(), configuration = try chip.defaultConfiguration()
        let xtalk = try Vl53l8Chip.defaultXtalk(), getNvm = try Vl53l8Chip.getNvmCommand()
        if i2c {
            let ids = try readIds()
            guard chip.isOwn(device: ids.device, revision: ids.revision) else {
                throw failure("another sensor on the board: device \(hex8(ids.device)), revision \(hex8(ids.revision))")
            }
        }
        forgetSensor()

        // Restart of the sensor
        try writeRegisters((0x7FFF, 0), (0x09, 0x04), (0x0F, 0x40), (0x0A, 0x03))
        _ = try readRegister(0x7FFF)
        try writeRegisters(
            (0x0C, 1), (0x101, 0), (0x102, 0), (0x10A, 1), (0x4002, 1), (0x4002, 0), (0x10A, 3), (0x103, 1), (0x0C, 0), (0x0F, 0x43))
        sleep(ms: 1)
        try writeRegisters((0x0F, 0x40), (0x0A, 1))
        sleep(ms: 100)
        try writeRegisters((0x7FFF, 0))
        try poll(0x06, mask: 0xFF, for: 1, "it starts")
        try writeRegisters((0x0E, 1), (0x7FFF, 2))

        // Access to its memory
        try writeRegisters(i2c ? (0x03, 0x0D) : (0x7FFF, 1), i2c ? (0x7FFF, 1) : (0x06, 1))
        try poll(0x21, mask: i2c ? 0x10 : 0xFF, for: i2c ? 0x10 : 0x04, "it opens its memory")
        try writeRegisters((0x7FFF, 0))
        _ = try readRegister(0x7FFF)
        try writeRegisters(
            (0x0C, 1), (0x7FFF, 0), (0x101, 0), (0x102, 0), (0x10A, 1), (0x4002, 1), (0x4002, 0), (0x10A, 3), (0x103, 1),
            (0x400F, 0), (0x21A, 0x43), (0x21A, 0x03), (0x21A, 0x01), (0x21A, 0), (0x219, 0), (0x21B, 0), (0x7FFF, 0))
        _ = try readRegister(0x7FFF)
        if i2c { try writeRegisters((0x0C, 0)) }
        try writeRegisters((0x7FFF, 1))
        if i2c { try writeRegisters((0x20, 0x07), (0x20, 0x06)) }

        // The firmware, in banks of 32 KB
        for (bank, at) in stride(from: 0, to: firmware.count, by: 0x8000).enumerated() {
            try writeRegisters((0x7FFF, UInt8(9 + bank)))
            try writeRegisters(0, Array(firmware[at..<min(at + 0x8000, firmware.count)])) {
                progress?(Double(at + $0) / Double(firmware.count))
            }
        }
        try writeRegisters((0x7FFF, 1))
        if i2c {
            try writeRegisters((0x7FFF, 2), (0x03, 0x0D), (0x7FFF, 1))
            try poll(0x21, mask: 0x10, for: 0x10, "it takes the firmware")
        } else {
            try writeRegisters((0x7FFF, 1), (0x06, 3))
            sleep(ms: 5)
        }

        // Start of the firmware
        try writeRegisters((0x7FFF, 0))
        _ = try readRegister(0x7FFF)
        try writeRegisters((0x0C, 1), (0x7FFF, 0), (0x114, 0), (0x115, 0), (0x116, 0x42), (0x117, 0), (0x0B, 0))
        _ = try readRegister(0x7FFF)
        try writeRegisters((0x0C, 0), (0x0B, 1))
        try waitForFirmware()
        try writeRegisters((0x7FFF, 2))
        if let want = chip.firmwareChecksum {
            let got = try readRegisters(0x2FFC, 4).u32be(0)
            guard got == want else { throw failure("the firmware did not arrive whole: checksum \(hexDigits(got, 8))") }
        }

        // Its data
        try writeRegisters(0x2FD8, getNvm)
        try finish("reading its calibration", at: 0, for: 2)
        let offset = Array(try readRegisters(Self.command, 492)[..<488])
        try sendOffset(offset, .grid4x4)
        try sendXtalk(xtalk, .grid4x4)
        try writeRegisters(0x2C34, configuration)
        try finish("writing the default settings")
        try writeDci(Dci.pipeControl, [1, 0, 1, 0])  // one target a zone
        try writeDci(Dci.singleRange, [1, 0, 0, 0])
        loaded = Loaded(offset: offset, xtalk: xtalk, moduleType: i2c ? Int(try readDci(Dci.flags, 8)[1]) : nil)
    }

    private func waitForFirmware() throws {
        for _ in 0..<500 {
            let status = try readRegister(0x06)
            if status & 0x80 != 0, try readRegister(0x07) & 1 != 0 { return }
            sleep(ms: 1)
            if status & 1 != 0 { return }
        }
        throw failure("the firmware does not start")
    }

    // MARK: calibration data

    /// `count` values of an 8x8 grid at `at`, `bytes` wide, made 4x4: each the mean of four.
    private static func average(_ data: inout [UInt8], at: Int, bytes: Int) {
        let grid = (0..<64).map { bytes == 4 ? data.u32le(at + 4 * $0) : data.i16le(at + 2 * $0) }
        for i in 0..<64 {
            let k = 16 * (i / 4) + 2 * (i % 4)
            data.setLE(i < 16 ? (grid[k] + grid[k + 1] + grid[k + 8] + grid[k + 9]) >> 2 : 0, at: at + bytes * i, bytes: bytes)
        }
    }

    private func sendOffset(_ offset: [UInt8], _ resolution: Vl53l8Resolution) throws {
        var data = offset
        if resolution == .grid4x4 {
            data.set([0x0F, 0x04, 0x04, 0x00, 0x08, 0x10, 0x10, 0x07], at: 0x10)
            data = data.wordsSwapped()
            Self.average(&data, at: 0x3C, bytes: 4)
            Self.average(&data, at: 0x140, bytes: 2)
            data = data.wordsSwapped()
        }
        try writeRegisters(0x2E18, data[8...] + [0, 0, 0, 0x0F, 3, 1, 1, 0xE4])
        try finish("writing its calibration")
    }

    private func sendXtalk(_ xtalk: [UInt8], _ resolution: Vl53l8Resolution) throws {
        var data = xtalk
        if resolution == .grid4x4 {
            data.set([0x0F, 0x04, 0x04, 0x17, 0x08, 0x10, 0x10, 0x07], at: 0x08)
            data.set([0x00, 0x78, 0x00, 0x08, 0x00, 0x00, 0x00, 0x08], at: 0x20)
            data = data.wordsSwapped()
            Self.average(&data, at: 0x34, bytes: 4)
            data = data.wordsSwapped()
            data.set([0xA0, 0xFC, 0x01, 0x00], at: 0x134)
            data.set([0, 0, 0, 0], at: 0x78)
        }
        try writeRegisters(0x2CF8, data)
        try finish("writing the crosstalk calibration")
    }

    func readXtalk() throws -> [UInt8] {
        try writeRegisters(0x2FB8, Vl53l8Chip.getXtalkCommand)
        try finish("reading the crosstalk calibration")
        let data = try readRegisters(Self.command, Vl53l8Chip.xtalkSize + 4)
        return data[8..<Vl53l8Chip.xtalkSize] + [0, 0, 0, 0x0F, 0, 1, 3, 4]
    }

    // MARK: settings that are more than one block

    func readResolution() throws -> Vl53l8Resolution {
        let data = try readDci(Dci.zones, 8)
        guard let r = Vl53l8Resolution(rawValue: data.u8(0) * data.u8(1)) else {
            throw failure("it is set to \(data[0])x\(data[1]) zones: call setResolution(_:)")
        }
        return r
    }

    func applyResolution(_ resolution: Vl53l8Resolution) throws {
        let data = try needLoaded()
        let small = resolution == .grid4x4
        var dss = try readDci(Dci.dss, 16)
        (dss[4], dss[6], dss[9]) = small ? (64, 64, 4) : (16, 16, 1)
        try writeDci(Dci.dss, dss)
        var zones = try readDci(Dci.zones, 8)
        (zones[0], zones[1], zones[4], zones[5]) = small ? (4, 4, 8, 8) : (8, 8, 4, 4)
        try writeDci(Dci.zones, zones)
        try sendOffset(data.offset, resolution)
        try sendXtalk(data.xtalk, resolution)
        loaded?.resolution = resolution
    }

    func readPowerMode() throws -> PowerMode {
        try writeRegisters((0x7FFF, 0))
        let v = try readRegister(0x09)
        var mode: PowerMode?
        if v == 0x04 { mode = .awake }
        if v == 0x02 { mode = try chip.hasDeepSleep && readRegister(0x0F) == 0x43 ? .deepSleep : .sleep }
        try writeRegisters((0x7FFF, 2))
        guard let mode else { throw failure("unknown power mode \(hex8(Int(v)))") }
        return mode
    }

    // MARK: ranging

    /// Tells the sensor what a frame consists of; returns its size. `sized`: whether the block of this
    /// index has one value a zone, rather than the count in its header.
    private func writeOutputs(_ blocks: [Int], zones: Int, enables3: Int, tail: Int, sized: (Int) -> Bool) throws -> Int {
        var blocks = blocks, size = tail
        for (i, block) in blocks.enumerated() {
            let type = block & 0xF
            var count = block >> 4 & 0xFFF
            if 1..<13 ~= type {
                if sized(block >> 16) { count = zones }
                blocks[i] = block & ~0xFFF0 | count << 4
                count *= type
            }
            size += count + 4
        }
        try writeDciWords(Dci.outputList, blocks)
        try writeDciWords(Dci.outputConfig, [size, blocks.count + 1])
        try writeDciWords(Dci.outputEnables, [1 << blocks.count - 1, 0, 0, enables3])
        return size
    }

    func startSensor() throws -> (Vl53l8Resolution, frameSize: Int) {
        let resolution = try readResolution()
        var blocks = [
            0x0000_000D, 0x54B4_00C0, 0x54C0_0040, 0x54D0_0104, 0x55D0_0404, 0xDB84_0401, 0xDBC4_0404, 0xDEC4_0402, 0xDF44_0402,
            0xE044_0401, 0xE084_0401, 0xD858_08C0,
        ]
        if let cnh = loaded?.cnh { blocks.append(Vl53l8Frame.Block.cnh << 16 | (cnh.byteCount / 4) << 4 | 4) }
        let expected = try writeOutputs(blocks, zones: resolution.zones, enables3: chip.outputEnables3, tail: chip.frameTail) {
            chip.onI2c ? $0 < 0x6C90 : $0 != Vl53l8Frame.Block.cnh
        }
        try writeRegisters((0x7FFF, 0), (0x09, 0x05), (0x7FFF, 2))
        try writeRegisters(Self.commandEnd - 4, Self.start)
        try finish("starting")
        let size = try readDci(Dci.frameSize, 12).u16le(8)
        loaded?.frameSizeMismatch = size == expected ? nil : (size, expected)
        guard try readDci(Dci.flags, 8)[6] == 0 else {
            try? stopSensor()
            throw failure("its laser safety check failed")
        }
        return (resolution, size)
    }

    func stopSensor() throws {
        if try readRegisters(0x2FFC, 4).u32le(0) != 0x4FF {  // else it stopped by itself
            try writeRegisters((0x7FFF, 0), (0x15, 0x16), (0x14, 1))
            for _ in 0...500 {
                let status = try readRegister(0x06)
                sleep(ms: 10)
                if status & 0x80 != 0 { break }
            }
        }
        if try readRegister(0x06) & 0x80 != 0 { _ = try readRegister(0x07) }
        try writeRegisters((0x7FFF, 0), (0x14, 0), (0x15, 0), (0x09, 0x04), (0x7FFF, 2))
    }

    // MARK: crosstalk calibration

    func runXtalkCalibration(reflectancePercent: Int, samples: Int, distanceMm: Int) throws {
        let resolution = try readResolution()
        // the bytes themselves: what is there goes back, whatever it is
        let kept = try [(Dci.frequency, 4, 1..<2), (Dci.integrationTime, 20, 0..<4), (Dci.sharpener, 16, 13..<14),
            (Dci.targetOrder, 4, 0..<1), (Dci.xtalk, 16, 0..<4)].map { block, count, part in
            (block, count, part.lowerBound, Array(try readDci(block, count)[part]))
        }
        let mode = try getRangingMode()

        try applyResolution(.grid8x8)
        try writeRegisters(0x2C28, chip.calibrateXtalkCommand)
        try finish("preparing the crosstalk calibration")
        for (at, value, bytes) in [(0, distanceMm * 4, 2), (2, reflectancePercent * 16, 2), (4, samples, 1)] {
            var data = [UInt8]()
            data.putLE(value, bytes)
            try patchDci(Dci.calibration, 8, at: at, data)
        }
        let blocks = [
            0x0000_000D, 0x5400_0040, 0x9FD8_00C0, 0x9FE4_0140, 0x9FF8_0040, 0x9FFC_0404, 0xA0FC_0100, 0xA10C_0100, 0xA11C_00C0,
            0xA128_0902, 0xA248_0040, 0xA24C_0081, 0xA254_0081, 0xA25C_0081, 0xA264_0081, 0xA26C_0084, 0xA28C_0082,
        ]
        _ = try writeOutputs(blocks, zones: 64, enables3: 0xC000_0000, tail: 24) { _ in true }
        try writeRegisters(Self.commandEnd - 4, Self.start)
        try finish("starting the crosstalk calibration")

        loaded?.xtalkFailed = false
        var polls = 0
        while true {
            let status = try readRegisters(0, 4)
            if status[0] != 0xFF {
                loaded?.xtalkFailed = status[2] >= 0x7F && status[3] & 0x80 != 0
                break
            }
            guard polls < 400 else { throw failure("the crosstalk calibration does not end") }
            polls += 1
            sleep(ms: 50)
        }
        loaded?.xtalk = try readXtalk()
        try writeRegisters(0x2C34, try chip.defaultConfiguration())
        try finish("writing the default settings")

        try applyResolution(resolution)
        for (block, count, at, bytes) in kept { try patchDci(block, count, at: at, bytes) }
        try setRangingMode(mode)
    }
}
