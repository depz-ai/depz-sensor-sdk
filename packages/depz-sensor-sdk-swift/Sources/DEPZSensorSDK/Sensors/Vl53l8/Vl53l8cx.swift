import Foundation

/// The VL53L8CX multizone ranger: 8x8 or 4x4 zones, up to 4 m.
///
///     try await sensor.run {
///         try $0.initialize()
///         try $0.setResolution(.grid8x8)
///         try $0.setRangingFrequencyHz(15)
///         try $0.startRanging()
///     }
///     for try await frame in sensor.frames { … }
///
/// The sensor has no firmware of its own: `initialize()` loads it, and everything but `isAlive()` needs
/// that first. While it ranges it takes no settings: they throw `.invalidState`. What a method refuses
/// or the sensor does not answer throws; calls from several threads wait for each other.
public class Vl53l8cx: DepzDevice, @unchecked Sendable {
    public enum RangingMode: Int, Sendable {
        case continuous = 1
        /// Ranges for the integration time, then waits for the next period.
        case autonomous = 3
    }
    /// Which target of a zone is reported.
    public enum TargetOrder: Int, Sendable { case closest = 1, strongest }
    public enum PowerMode: Int, Sendable {
        /// Keeps the firmware and the settings.
        case sleep = 0
        case awake
        /// Keeps nothing. Not on the VL53L5CX and VL53L7CX.
        case deepSleep
    }

    /// What the sensor holds since `initialize()`.
    struct Loaded {
        let offset: [UInt8]
        var xtalk: [UInt8]
        var resolution = Vl53l8Resolution.grid4x4
        var motion = false
        var cnh: Vl53l8CnhSetup?
        var moduleType: Int?
        var xtalkFailed = false
        var frameSizeMismatch: (firmware: Int, expected: Int)?
    }

    /// One per measurement of all zones.
    public let frames: SensorStream<Vl53l8Frame>

    let io = NSRecursiveLock()  // held through each operation of several requests
    private let state = NSLock()  // guards the block below, for a moment only
    private var loadedNow: Loaded?
    private var rangingNow = false
    private var reassembler = Vl53l8Reassembler()
    private var format: Vl53l8FrameFormat?

    override init(core: Connection) {
        frames = Self.stream(core, report: Vl53l8Bridge.Rpt.frame.rawValue, capacity: 8)
        super.init(core: core)
    }

    var chip: Vl53l8Chip { .l8cx }

    var loaded: Loaded? {
        get { state.locked { loadedNow } }
        set { state.locked { loadedNow = newValue } }
    }

    // MARK: the session

    /// True when the sensor answers and is the right one. Works before `initialize()`.
    public func isAlive() throws -> Bool {
        try idle {
            do {
                let (device, revision) = try readIds()
                return chip.isOwn(device: device, revision: revision)
            } catch DepzError.status, DepzError.timeout, DepzError.invalidReply {
                return false
            }
        }
    }

    /// Loads the sensor's firmware and default settings: 4x4 zones, no CNH, no motion indicator. Takes
    /// a second or more. `progress` gets the part of the firmware that is loaded, 0...1.
    public func initialize(progress: ((Double) -> Void)? = nil) throws { try idle { try boot(progress) } }

    public var isRanging: Bool { state.locked { rangingNow } }
    /// Frames lost because a piece of them did not arrive.
    public var discardedFrames: Int { state.locked { reassembler.discarded } }
    /// The sizes of a frame, bytes, when the firmware named another one than ST's formula. The firmware
    /// is right.
    public var frameSizeMismatch: (firmware: Int, expected: Int)? { loaded?.frameSizeMismatch }

    /// Measures into `frames`.
    public func startRanging() throws {
        try configure {
            try getResolution()
            let (resolution, size) = try startSensor()
            state.locked {
                reassembler = Vl53l8Reassembler(chunkMax: chip.maxChunk)
                format = Vl53l8FrameFormat(resolution: resolution, footerOffset: chip.footerOffset, motion: loadedNow?.motion ?? false)
            }
            do {
                try requestOk(Vl53l8Bridge.Cmd.startStream.rawValue, try Vl53l8Bridge.encodeStartStream(frameSize: size))
            } catch {
                try? stopSensor()  // else it ranges and stopRanging() does not know
                throw error
            }
            state.locked { rangingNow = true }
        }
    }

    /// Does nothing when it does not range.
    public func stopRanging() throws {
        try io.locked {
            guard isRanging else { return }
            defer { state.locked { rangingNow = false } }
            let stopped = Result { try requestOk(Vl53l8Bridge.Cmd.stopStream.rawValue) }
            let sensor = Result { try stopSensor() }
            try stopped.get()
            try sensor.get()
        }
    }

    override func willClose() {
        guard isRanging, io.lock(before: Date(timeIntervalSinceNow: 1)) else { return }
        defer { io.unlock() }
        try? stopRanging()
    }

    /// The sensor lost its firmware.
    func forgetSensor() {
        state.locked { (loadedNow, rangingNow, format) = (nil, false, nil) }
    }

    override func handleReport(_ packet: Packet) throws -> Bool {
        guard packet.cmd == Vl53l8Bridge.Rpt.frame.rawValue else { return false }
        do {
            let chunk = try Vl53l8Chunk(packet.payload)
            let (raw, format) = state.locked { (reassembler.feed(chunk), self.format) }
            guard let raw, let format else { return true }
            var frame = try Vl53l8Frame(raw.data, timestampUs: raw.timestampUs, format: format)
            frame.hostTime = hostTime(frame.timestampUs)
            frames.emit(frame)
        } catch { frames.countParseError() }
        return true
    }

    /// Runs `body` when the sensor does not range: the frames come from the registers that are selected.
    func idle<R>(_ body: () throws -> R) throws -> R {
        try io.locked {
            try core.checkOpen()
            guard !isRanging else { throw DepzError.invalidState("call stopRanging() first") }
            return try body()
        }
    }
    /// Runs `body` when the sensor is loaded and does not range.
    func configure<R>(_ body: () throws -> R) throws -> R {
        try idle {
            _ = try needLoaded()
            return try body()
        }
    }
    /// Reads a setting: also while the sensor ranges.
    func read<R>(_ body: () throws -> R) throws -> R {
        try io.locked {
            try core.checkOpen()
            _ = try needLoaded()
            return try body()
        }
    }
    func needLoaded() throws -> Loaded {
        guard let loaded else { throw DepzError.invalidState("call initialize() first") }
        return loaded
    }
}

/// The VL53L8CH: a VL53L8CX that also gives the histograms (CNH).
public final class Vl53l8ch: Vl53l8cx, Vl53l8CnhDevice, @unchecked Sendable {
    override var chip: Vl53l8Chip { .l8ch }
}

/// A sensor with histograms of the returned light: VL53L8CH and VL53L7CH.
public protocol Vl53l8CnhDevice: Vl53l8cx {}

extension Vl53l8CnhDevice {
    /// The setup in use, which decodes `Vl53l8Frame.cnhRaw`.
    public var cnhSetup: Vl53l8CnhSetup? { loaded?.cnh }

    /// Every frame carries histograms from the next `startRanging()` on. Turns the motion indicator off:
    /// the sensor does one or the other.
    public func configureCnh(_ setup: Vl53l8CnhSetup) throws {
        try configure {
            try writeDci(Dci.motion, try setup.packed())
            loaded?.motion = false
            loaded?.cnh = setup
        }
    }
}
