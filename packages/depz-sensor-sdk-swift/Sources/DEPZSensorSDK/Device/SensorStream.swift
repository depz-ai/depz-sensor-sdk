import Foundation

/// The items a device sends: measurements, frames, samples, reports, events.
///
///     for try await m in sr04.measurements { … }          // ends when the device is closed, throws when it is lost
///     let queue = sr04.measurements.subscribe()           // or from a thread: try queue.take(timeout: 1)
///     let handle = sr04.measurements.on { m in … }        // or a callback on the device's reader thread
///
/// Each use is a subscription of its own that keeps the newest items when its reader is slow.
public final class SensorStream<Element>: AsyncSequence, @unchecked Sendable {
    public typealias AsyncIterator = AsyncThrowingStream<Element, Error>.Iterator

    /// Ends the callback when it is cancelled or goes away.
    public final class Handle: @unchecked Sendable {
        private let lock = NSLock()
        private var action: (() -> Void)?
        init(_ action: @escaping () -> Void) { self.action = action }
        public func cancel() {
            let a: (() -> Void)? = lock.locked {
                defer { action = nil }
                return action
            }
            a?()
        }
        deinit { cancel() }
    }

    private struct Entry {
        let item: (Element) -> Void
        let end: (DepzError) -> Void
    }

    private let lock = NSLock()
    private var entries: [Int: Entry] = [:]
    private var nextID = 0
    private var ended: DepzError?
    private var errors = 0
    private let report: Int?  // what next() names in its timeout
    private let capacity: Int

    init(report: Int?, capacity: Int = 256) { (self.report, self.capacity) = (report, capacity) }

    /// Reports of this stream that did not decode: dropped.
    public var parseErrors: Int { lock.locked { errors } }

    /// Calls `callback` for every item on the device's reader thread: be quick, never call the device
    /// from it. `onEnd` runs once with why the stream ended: `.closed` or `.deviceLost`.
    public func on(_ callback: @escaping (Element) -> Void, onEnd: @escaping (DepzError) -> Void = { _ in }) -> Handle {
        let id = add(Entry(item: callback, end: onEnd))
        return Handle { [weak self] in self?.remove(id) }
    }

    /// A queue of the items from now on, only those `keep` is true for when it is there: it runs on the
    /// device's reader thread.
    public func subscribe(capacity: Int? = nil, where keep: ((Element) -> Bool)? = nil) -> Subscription<Element> {
        let queue = Subscription<Element>(capacity: Swift.max(1, capacity ?? self.capacity))
        let id = add(Entry(item: { [weak queue] in if keep?($0) ?? true { queue?.put($0) } }, end: { [weak queue] in queue?.end($0) }))
        queue.onClose = { [weak self] in self?.remove(id) }
        return queue
    }

    /// Waits on this thread for the next item.
    public func next(timeout: TimeInterval = 2) throws -> Element {
        let queue = subscribe(capacity: 1)
        defer { queue.close() }
        do {
            return try queue.take(timeout: timeout)
        } catch DepzError.timeout where report != nil {
            throw DepzError.noReply(report!, timeout)
        }
    }

    public func makeAsyncIterator() -> AsyncIterator {
        AsyncThrowingStream(Element.self, bufferingPolicy: .bufferingNewest(capacity)) { out in
            let id = add(
                Entry(
                    item: { out.yield($0) },
                    end: { why in
                        if case .closed = why { out.finish() } else { out.finish(throwing: why) }
                    }))
            out.onTermination = { [weak self] _ in self?.remove(id) }
        }.makeAsyncIterator()
    }

    // MARK: the device's side

    private func add(_ e: Entry) -> Int {
        let (id, why): (Int, DepzError?) = lock.locked {
            nextID += 1
            if ended == nil { entries[nextID] = e }
            return (nextID, ended)
        }
        if let why { e.end(why) }
        return id
    }

    private func remove(_ id: Int) { lock.locked { entries[id] = nil } }

    func emit(_ item: Element) {
        for e in lock.locked({ Array(entries.values) }) { e.item(item) }
    }

    var subscriberCount: Int { lock.locked { entries.count } }
    func countParseError() { lock.locked { errors += 1 } }
    func resetParseErrors() { lock.locked { errors = 0 } }

    func finish(_ why: DepzError) {
        let all: [Entry] = lock.locked {
            guard ended == nil else { return [] }
            ended = why
            defer { entries.removeAll() }
            return Array(entries.values)
        }
        for e in all { e.end(why) }
    }
}

/// A queue of a stream's items; full, it drops the oldest.
public final class Subscription<Element>: @unchecked Sendable {
    private let cond = NSCondition()
    private var items: [Element] = []
    private let capacity: Int
    private var dropped = 0
    private var ended: DepzError?
    fileprivate var onClose: (() -> Void)?

    fileprivate init(capacity: Int) { self.capacity = capacity }
    deinit { onClose?() }

    /// Items that were dropped because nobody took them in time.
    public var droppedCount: Int { cond.locked { dropped } }

    /// The oldest item, waiting for one up to `timeout` seconds. What is queued still comes after the
    /// device ended; then `.closed` or `.deviceLost`.
    public func take(timeout: TimeInterval) throws -> Element {
        let deadline = Date(timeIntervalSinceNow: timeout)
        return try cond.locked {
            while items.isEmpty {
                if let ended { throw ended }
                if !cond.wait(until: deadline), items.isEmpty, ended == nil {
                    throw DepzError.timeout(cmd: nil, "no stream item within \(DepzError.seconds(timeout))")
                }
            }
            return items.removeFirst()
        }
    }

    /// Everything that waits now.
    public func drain() -> [Element] {
        cond.locked {
            defer { items.removeAll() }
            return items
        }
    }

    public func close() {
        end(.closed("this subscription is closed"))
        onClose?()
    }

    fileprivate func put(_ item: Element) {
        cond.locked {
            guard ended == nil else { return }
            if items.count >= capacity {
                items.removeFirst()
                dropped += 1
            }
            items.append(item)
            cond.signal()
        }
    }

    fileprivate func end(_ why: DepzError) {
        cond.locked {
            if ended == nil { ended = why }
            cond.broadcast()
        }
    }
}
