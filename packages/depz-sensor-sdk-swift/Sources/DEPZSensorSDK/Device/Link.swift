import Foundation

/// A byte pipe to one board: a serial port, a MIDI session, a replay, or your own.
///
/// The device reads on a thread of its own, one `read` after the other. `write` runs on the caller's
/// thread, one whole packet a call, never two at once. `close` may come while a `read` waits and may
/// come twice: that `read` must then return or throw soon. What `read` throws ends the device.
public protocol Link: AnyObject {
    /// For messages: the port's path or the board's name.
    var name: String { get }
    var isClosed: Bool { get }
    /// The bytes that are there, at least one; empty when none came within `timeout` seconds.
    func read(timeout: TimeInterval) throws -> [UInt8]
    /// Writes all of `data` or throws, within a bounded time.
    func write(_ data: [UInt8]) throws
    func close()
}

/// Link counters.
public final class LinkStats: @unchecked Sendable {
    public struct Counts: Sendable, Equatable {
        public var txPackets = 0, rxPackets = 0, txBytes = 0, rxBytes = 0
        public var crcErrors = 0, headerErrors = 0, trashBytes = 0
        /// Gaps in the board's packet numbers.
        public var seqGaps = 0
        /// Gaps the board saw in ours.
        public var deviceSeqErrors = 0
        /// Reports a sensor class failed to handle: dropped.
        public var reportErrors = 0
    }
    private let lock = NSLock()
    private var counts = Counts()

    /// All of them at one moment.
    public var now: Counts { lock.locked { counts } }
    func add(_ change: (inout Counts) -> Void) { lock.locked { change(&counts) } }
}

/// What a device tells without being asked.
public enum DeviceEvent: Sendable, Equatable {
    /// The board missed packets of ours.
    case sequenceError(expected: Int, received: Int)
    /// We missed packets of the board's.
    case seqGap(expected: Int, received: Int, missed: Int)
    case crcError(cmd: Int, seq: Int)
    /// Bytes that were no packet.
    case trash([UInt8])
    case status(Int)
    /// A text, or a report nothing here handles, as hex.
    case text(cmd: Int, String)
    case temperature(timestampUs: UInt64, celsius: Double)
    case disconnected(String)
    /// An event of one sensor class; see its documentation.
    case sensor(name: String, values: [String: Int])
}
