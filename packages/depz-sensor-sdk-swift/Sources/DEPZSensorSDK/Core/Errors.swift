import Foundation

/// Everything the SDK throws.
public enum DepzError: Error, Sendable, Equatable {
    /// No reply (or no stream item) in time; `cmd` is the request's opcode, nil when it was not a request.
    case timeout(cmd: Int?, String)
    /// The board answered with an error status.
    case status(cmd: Int, status: Int)
    /// The board is busy with this, or the same request is already in flight.
    case busy(cmd: Int)
    /// The board's answer does not decode. Only that call fails.
    case invalidReply(cmd: Int, String)
    /// An argument was refused before anything was sent.
    case invalidArgument(String)
    /// The connected sensor or its firmware does not have this.
    case notSupported(String)
    /// Not valid in the current state: call something else first.
    case invalidState(String)
    /// The program closed the device.
    case closed(String)
    /// The board is gone: unplugged, or its link failed.
    case deviceLost(String)
    /// No DEPZ board there, or none that answers.
    case noDevice(String)
    /// The board runs its bootloader, not a sensor application.
    case bootloaderMode
    /// The sensor itself failed.
    case sensor(String)
    /// The SDK wrote what the replayed capture does not hold.
    case replayMismatch(String)
    /// A file or a system call failed.
    case io(String)
}

extension DepzError: LocalizedError, CustomStringConvertible {
    public var errorDescription: String? { description }

    public var description: String {
        switch self {
        case .timeout(_, let m), .invalidArgument(let m), .notSupported(let m), .invalidState(let m), .closed(let m),
            .deviceLost(let m), .noDevice(let m), .sensor(let m), .replayMismatch(let m), .io(let m):
            return m
        case .status(let cmd, let status):
            return "cmd \(hex8(cmd)) failed: \(Common.Status.name(status)) (\(hex8(status)))"
        case .busy(let cmd): return "cmd \(hex8(cmd)): busy (ERR_BUSY or already in flight)"
        case .invalidReply(let cmd, let m): return "reply to cmd \(hex8(cmd)) does not decode: \(m)"
        case .bootloaderMode: return "the board is in bootloader mode"
        }
    }

    static func noReply(_ cmd: Int, _ timeout: TimeInterval) -> DepzError {
        .timeout(cmd: cmd, "no reply to cmd \(hex8(cmd)) within \(seconds(timeout))")
    }

    static func seconds(_ t: TimeInterval) -> String { "\((t * 1000).rounded() / 1000) s" }
}

func hex8(_ v: Int) -> String { "0x" + hexDigits(v, 2) }

func hexDigits(_ v: Int, _ width: Int) -> String {
    let s = String(v, radix: 16, uppercase: true)
    return String(repeating: "0", count: max(0, width - s.count)) + s
}
