/// The VL53L7CX multizone ranger: a `Vl53l8cx` with a 90° view, on a board with a few commands of its
/// own. It ranges from 1 Hz; it has no deep sleep and no automatic stop.
public class Vl53l7cx: Vl53l8cx, @unchecked Sendable {
    /// What the sensor says it is.
    public enum ModuleType: Int, Sendable {
        /// VL53L5CX
        case mz = 0
        /// VL53L7CX and VL53L7CH
        case mzevo
        case mzplus
    }

    public enum PinAction: Int, Sendable, CaseIterable {
        /// Turns the sensor's bus off, and its frames.
        case lpnOff = 0
        case lpnOn
        /// Resets the sensor's bus only.
        case i2cReset
        /// Off, on, and a reset of the bus. Clears the bus's error counters.
        case softCycle
    }

    /// The state of the board. Its counters run from the board's start.
    public struct BridgeInfo: Sendable, Equatable {
        /// Times the sensor said that a frame is ready.
        public let intEdges: Int
        public let framesDropped: Int
        public let i2cErrors: Int
        /// 0: none, 1: no acknowledge, 2: timeout, 3: bus error.
        public let lastI2cError: Int
        public let lpnLevel: Int
        public let intLevel: Int
        public let i2cKhz: Int
        public let frameSize: Int
        public let streaming: Bool

        init(_ p: [UInt8]) throws {
            try Wire.need("RPT_VL53_INFO", p, 20)
            (intEdges, framesDropped, i2cErrors, lastI2cError) = (p.u32le(0), p.u32le(4), p.u32le(8), p.u8(12))
            (lpnLevel, intLevel, i2cKhz, frameSize, streaming) = (p.u8(13), p.u8(14), p.u16le(15), p.u16le(17), p[19] != 0)
        }
    }

    override var chip: Vl53l8Chip { .l7cx }
    var expectedModuleType: ModuleType { .mzevo }

    /// Known after `initialize()`.
    public var moduleType: ModuleType? { loaded?.moduleType.flatMap(ModuleType.init) }

    /// Also refuses a sensor of another family. One of this family that is not the board's gives the
    /// event `.sensor(name: "module_type_mismatch", …)`: it works, with another field of view.
    public override func initialize(progress: ((Double) -> Void)? = nil) throws {
        try super.initialize(progress: progress)
        if let type = loaded?.moduleType, type != expectedModuleType.rawValue {
            core.events.emit(.sensor(name: "module_type_mismatch", values: ["expected": expectedModuleType.rawValue, "reported": type]))
        }
    }

    /// While the sensor ranges, each call can cost a frame.
    public func getBridgeInfo() throws -> BridgeInfo {
        try request(Vl53l8Bridge.Cmd.getInfo.rawValue, report: Vl53l8Bridge.Rpt.info.rawValue, decode: BridgeInfo.init)
    }

    /// The speed of the sensor's bus: the board takes the nearest of 100, 200, 400, 500, 600 … 1000 kHz
    /// and this returns it. `.busy` while the sensor ranges.
    @discardableResult
    public func setI2cSpeed(kHz: Int) throws -> Int {
        try requestOk(Vl53l8Bridge.Cmd.setI2cSpeed.rawValue, try Vl53l8Bridge.encodeI2cSpeed(kHz: kHz))
        return try getBridgeInfo().i2cKhz
    }

    /// Drives the sensor's pins. After `.lpnOff` and `.softCycle` call `initialize()` again.
    public func setPins(_ action: PinAction) throws {
        try io.locked {
            try requestOk(Vl53l8Bridge.Cmd.pinControl.rawValue, [UInt8(action.rawValue)])
            if action == .lpnOff || action == .softCycle { forgetSensor() }
        }
    }
}

/// The VL53L5CX multizone ranger: a `Vl53l7cx` with a 63° view.
public final class Vl53l5cx: Vl53l7cx, @unchecked Sendable {
    override var expectedModuleType: ModuleType { .mz }
}

/// The VL53L7CH: a VL53L7CX that also gives the histograms (CNH), and has deep sleep and automatic stop.
public final class Vl53l7ch: Vl53l7cx, Vl53l8CnhDevice, @unchecked Sendable {
    override var chip: Vl53l8Chip { .l7ch }
}
