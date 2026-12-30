import Foundation

/// One measurement of the board's clock: device clock − host clock, the round trip, and when.
public struct TimeSync: Sendable, Equatable {
    public let offsetUs, rttUs, syncedAtHostUs: Int
}

/// Who keeps the board's clock on the host's.
public enum TimeSyncMode: Sendable {
    /// The SDK, at the opening and every 2 s: every sample has a `hostTime`.
    case auto
    /// Nothing is sent that you did not ask for; `hostTime` is nil.
    case manual
}

/// The time syncs of one connection.
final class ClockSync: @unchecked Sendable {
    private unowned let core: Connection
    let live: Bool
    private let replay: ReplayLink?
    private let turn = NSLock()  // one sync at a time, none while the board restarts
    private let state = NSCondition()  // guards the block below
    private var clock = HostClock()
    private var wanted = TimeSyncMode.manual
    private var latest: TimeSync?
    private var stopped = false

    init(_ core: Connection) {
        self.core = core
        live = RecordingLink.isLive(core.link)
        replay = core.link as? ReplayLink
    }

    /// A replay gives the syncs of its file: before the reader starts.
    func hookReplay() { replay?.onSync = { [weak self] in _ = self?.feed($0) } }

    var mode: TimeSyncMode { state.locked { wanted } }
    var last: TimeSync? { state.locked { latest } }

    func start(_ mode: TimeSyncMode) {
        state.locked { wanted = mode }
        guard mode == .auto, live, automatic(HostClock.syncSamplesFirst) else { return }
        let core = core  // the thread keeps the connection, and with it this object, until it ends
        let t = Thread { [self] in
            while waitForNext(), automatic(HostClock.syncSamples) {}
            withExtendedLifetime(core) {}
        }
        t.name = "depz-sync"
        t.start()
    }

    /// False: no more syncs.
    private func waitForNext() -> Bool {
        let deadline = Date(timeIntervalSinceNow: HostClock.syncPeriod)
        return state.locked {
            while !stopped, state.wait(until: deadline) {}
            return !stopped
        }
    }

    func stop() {
        state.locked {
            stopped = true
            state.broadcast()
        }
    }

    func sync(_ samples: Int) throws -> TimeSync {
        try turn.locked {
            var best = try round(timeout: nil)
            for _ in 1..<max(1, samples) {
                let next = try round(timeout: nil)
                if next.rttUs < best.rttUs { best = next }
            }
            keep(best)
            return best
        }
    }

    /// `request` makes the board leave its application.
    func leave(clockRestarts: Bool, _ request: () throws -> Void) throws {
        try turn.locked {
            try request()
            stop()
            if clockRestarts, mode == .auto {
                state.locked {
                    clock.restart()
                    latest = nil
                }
            }
        }
    }

    func toHostUs(_ deviceUs: UInt64) -> Int? {
        state.locked {
            if wanted == .auto, let at = clock.toHostUs(deviceUs) { return at }
            guard let latest, let us = Int(exactly: deviceUs) else { return nil }
            return us &- latest.offsetUs
        }
    }

    func hostTime(_ deviceUs: UInt64, stream: Int) -> HostTime? {
        let now = replay?.arrivalUs ?? DepzDevice.hostNowUs()
        return state.locked {
            guard wanted == .auto else { return nil }
            return (try? clock.hostTime(deviceUs, nowUs: now, stream: stream)) ?? nil
        }
    }

    /// One automatic sync; a failed one costs accuracy only. False: the board does not know the command.
    private func automatic(_ samples: Int) -> Bool {
        turn.locked {
            var best: TimeSync?
            var goOn = true
            for _ in 0..<samples {
                if state.locked({ stopped }) { return false }
                do {
                    let next = try round(timeout: min(core.timeout, Double(HostClock.longestRttUs) / 1e6))
                    if best == nil || next.rttUs < best!.rttUs { best = next }
                } catch {
                    if case DepzError.status(_, let s) = error {
                        goOn = s != Common.Status.invalidCmd.rawValue && s != Common.Status.cmdNotSupported.rawValue
                    }
                    break
                }
            }
            if let best { keep(best) }
            return goOn
        }
    }

    private func round(timeout: TimeInterval?) throws -> TimeSync {
        let t1 = DepzDevice.hostNowUs()
        var request = [UInt8]()
        request.putLE(t1, 8)
        let link = core.link
        let write: (([UInt8]) throws -> Void)? = mode == .auto ? { try RecordingLink.writeSync(link, $0) } : nil
        let live = live
        return try core.request(Common.Cmd.syncTime.rawValue, request, timeout: timeout, write: write) { p in
            guard p.cmd == Common.Rpt.syncTime.rawValue else { return nil }
            let t4 = DepzDevice.hostNowUs()  // here, not where the waiting caller wakes
            let r = try Common.SyncTimeReport(p.payload)
            if live, r.pcTimestampUs != UInt64(t1) { return nil }  // the late answer to an earlier one
            let (offset, rtt) = Common.syncOffsetRtt(t1, r.mcuRxUs, r.mcuTxUs, t4)
            return TimeSync(offsetUs: offset, rttUs: rtt, syncedAtHostUs: t4)
        } as! TimeSync
    }

    private func keep(_ s: TimeSync) {
        state.locked { latest = s }
        if mode == .auto, live, feed(s) { RecordingLink.syncDone(core.link, s) }
    }

    /// False for numbers no clock has.
    private func feed(_ s: TimeSync) -> Bool {
        state.locked { (try? clock.synced(offsetUs: s.offsetUs, rttUs: s.rttUs, hostUs: s.syncedAtHostUs)) != nil }
    }
}
