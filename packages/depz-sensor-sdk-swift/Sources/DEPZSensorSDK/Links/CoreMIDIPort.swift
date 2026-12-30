#if canImport(CoreMIDI)
import CoreMIDI
import Foundation

/// The process's one CoreMIDI client. It lives as long as the process: once the last client is gone the
/// system may refuse a new one. Its thread has a run loop, where CoreMIDI tells of boards that come and go.
private final class MidiClient: @unchecked Sendable {
    static let shared = MidiClient()
    private(set) var ref = MIDIClientRef()
    private var status: OSStatus = -1
    private let ready = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var isReady = false
    private var watchers: [ObjectIdentifier: () -> Void] = [:]

    private init() {
        let t = Thread { [self] in
            status = MIDIClientCreateWithBlock("DEPZ sensors" as CFString, &ref) { [weak self] note in
                guard note.pointee.messageID == .msgObjectRemoved || note.pointee.messageID == .msgSetupChanged else { return }
                guard let self else { return }
                for w in self.lock.locked({ Array(self.watchers.values) }) { w() }
            }
            ready.signal()
            RunLoop.current.add(Port(), forMode: .default)
            while true { RunLoop.current.run(mode: .default, before: .distantFuture) }
        }
        t.name = "depz-midi"
        t.start()
    }

    func client() throws -> MIDIClientRef {
        try lock.locked {
            if !isReady {
                guard ready.wait(timeout: .now() + 5) == .success else { throw DepzError.io("the system's MIDI service does not answer") }
                isReady = true
            }
            guard status == noErr else { throw DepzError.io("CoreMIDI: no client (\(status))") }
            return ref
        }
    }

    func watch(_ owner: AnyObject, _ changed: (() -> Void)?) {
        lock.locked { watchers[ObjectIdentifier(owner)] = changed }
    }
}

private func check(_ status: OSStatus, _ what: String) throws {
    guard status == noErr else { throw DepzError.io("CoreMIDI: \(what): \(status)") }
}

private func string(_ object: MIDIObjectRef, _ key: CFString) -> String? {
    var value: Unmanaged<CFString>?
    guard MIDIObjectGetStringProperty(object, key, &value) == noErr else { return nil }
    return value?.takeRetainedValue() as String?
}

private func integer(_ object: MIDIObjectRef, _ key: CFString) -> Int32? {
    var value: Int32 = 0
    if MIDIObjectGetIntegerProperty(object, key, &value) == noErr { return value }
    // macOS 27 refuses some properties here that it has in the list
    var list: Unmanaged<CFPropertyList>?
    guard MIDIObjectGetProperties(object, &list, false) == noErr, let all = list?.takeRetainedValue() as? [String: Any] else {
        return nil
    }
    return (all[key as String] as? NSNumber)?.int32Value
}

private func device(of endpoint: MIDIEndpointRef) -> MIDIDeviceRef {
    var entity = MIDIEntityRef(), device = MIDIDeviceRef()
    guard MIDIEndpointGetEntity(endpoint, &entity) == noErr, MIDIEntityGetDevice(entity, &device) == noErr else { return 0 }
    return device
}

/// The other half of the port that carries all of a board's MIDI 2.0 packets, as the system pairs them
/// (iOS 18, macOS 15).
private func partner(of endpoint: MIDIEndpointRef) -> MIDIEndpointRef? {
    guard #available(iOS 18, macOS 15, *), let id = integer(endpoint, kMIDIPropertyAssociatedEndpoint) else { return nil }
    var object = MIDIObjectRef(), type = MIDIObjectType.other
    return MIDIObjectFindByUniqueID(id, &object, &type) == noErr ? object : nil
}

private func destination(for source: MIDIEndpointRef) -> MIDIEndpointRef? {
    let all = (0..<MIDIGetNumberOfDestinations()).map(MIDIGetDestination)
    if let p = partner(of: source), all.contains(p) { return p }
    let owner = device(of: source)
    let name = string(source, kMIDIPropertyDisplayName)
    let same = all.filter { owner != 0 ? device(of: $0) == owner : string($0, kMIDIPropertyDisplayName) == name }
    // The groups of a board come first, the port for the whole of it last.
    return same.last { string($0, kMIDIPropertyDisplayName) == name } ?? same.last
}

enum CoreMIDIPorts {
    /// One board per USB device, though the system shows several ports for it.
    static func boards() throws -> [DepzBoard] {
        _ = try MidiClient.shared.client()
        var best: [String: (source: MIDIEndpointRef, name: String, paired: Bool)] = [:]
        var order: [String] = []
        for i in 0..<MIDIGetNumberOfSources() {
            let source = MIDIGetSource(i)
            let owner = device(of: source)
            let shown = string(source, kMIDIPropertyDisplayName) ?? ""
            let model = (owner != 0 ? string(owner, kMIDIPropertyModel) : nil) ?? string(source, kMIDIPropertyModel) ?? ""
            let name = model.contains("DEPZ") ? model : shown
            guard name.contains("DEPZ"), let pid = UsbIds.pid(inName: name), pid != 0 else { continue }
            let key = owner != 0 ? "\(owner)" : name
            let p = partner(of: source)
            let paired = p.map { partner(of: $0) == source } ?? false
            if best[key] == nil { order.append(key) }
            if paired || !(best[key]?.paired ?? false) { best[key] = (source, name, paired) }
        }
        return order.compactMap { best[$0] }.compactMap { b in
            integer(b.source, kMIDIPropertyUniqueID).map {
                DepzBoard(connection: .midi($0), name: b.name, serialNumber: nil, vid: UsbIds.vid, pid: UsbIds.pid(inName: b.name))
            }
        }
    }
}

final class CoreMIDIPort: MidiPort, @unchecked Sendable {
    private let source, target: MIDIEndpointRef
    private let client: MIDIClientRef
    private var input = MIDIPortRef(), output = MIDIPortRef()
    private let lock = NSLock()
    private var isOpen = false

    init(source id: Int32) throws {
        client = try MidiClient.shared.client()
        var object = MIDIObjectRef(), type = MIDIObjectType.other
        guard MIDIObjectFindByUniqueID(id, &object, &type) == noErr, type == .source, let to = destination(for: object) else {
            throw DepzError.noDevice("the board is not attached any more")
        }
        (source, target) = (object, to)
    }

    func open(receive: @escaping ([UInt32]) -> Void, lost: @escaping (String) -> Void) throws {
        lock.locked { isOpen = true }
        do {
            try check(
                MIDIInputPortCreateWithProtocol(client, "DEPZ in" as CFString, ._2_0, &input) { list, _ in
                    // In place: a packet may be longer than the 64 words its Swift type has room for.
                    var packet = UnsafeRawPointer(list).advanced(by: MemoryLayout<MIDIEventList>.offset(of: \.packet)!)
                        .assumingMemoryBound(to: MIDIEventPacket.self)
                    var words = [UInt32]()
                    for _ in 0..<list.pointee.numPackets {
                        let first = UnsafeRawPointer(packet).advanced(by: MemoryLayout<MIDIEventPacket>.offset(of: \.words)!)
                        words += UnsafeBufferPointer(
                            start: first.assumingMemoryBound(to: UInt32.self), count: Int(packet.pointee.wordCount))
                        packet = UnsafePointer(MIDIEventPacketNext(packet))
                    }
                    receive(words)
                }, "input port")
            try check(MIDIOutputPortCreate(client, "DEPZ out" as CFString, &output), "output port")
            try check(MIDIPortConnectSource(input, source, nil), "connect")
        } catch {
            close()
            throw error
        }
        let source = source
        MidiClient.shared.watch(self) {
            if !(0..<MIDIGetNumberOfSources()).contains(where: { MIDIGetSource($0) == source }) { lost("the board was unplugged") }
        }
    }

    func send(_ words: [UInt32]) throws {
        let size = MemoryLayout<MIDIEventList>.size + words.count * 4 + 64
        let memory = UnsafeMutableRawPointer.allocate(byteCount: size, alignment: 8)
        defer { memory.deallocate() }
        let list = memory.bindMemory(to: MIDIEventList.self, capacity: 1)
        let packet = MIDIEventListInit(list, ._2_0)
        // Imported as never null; it is null when the words do not fit, and then the list stays empty.
        _ = words.withUnsafeBufferPointer { MIDIEventListAdd(list, size, packet, 0, words.count, $0.baseAddress!) }
        guard list.pointee.numPackets > 0 else { throw DepzError.io("CoreMIDI: a message of \(words.count) words") }
        try check(MIDISendEventList(output, target, list), "send")
    }

    func close() {
        let was: Bool = lock.locked {
            defer { isOpen = false }
            return isOpen
        }
        guard was else { return }
        MidiClient.shared.watch(self, nil)
        if input != 0 {
            MIDIPortDisconnectSource(input, source)
            MIDIPortDispose(input)
        }
        if output != 0 { MIDIPortDispose(output) }
    }
}
#endif
