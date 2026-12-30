/// The USB identities of DEPZ boards.
public enum UsbIds {
    public static let vid = 0x1BCF
    /// Every sensor's product id is in this block.
    public static let pidRange = 60536...65535
    /// A board whose identity was not programmed yet.
    public static let devVid = 0x0483
    public static let devPid = 0x56DC

    public static let models: [Int: String] = [
        0xEC78: "sr04", 0xED40: "vl53l8ch", 0xED41: "vl53l0x", 0xED42: "vl53l1cb", 0xED43: "vl53l1cx",
        0xED44: "vl53l3cx", 0xED45: "vl53l4cd", 0xED46: "vl53l4cx", 0xED47: "vl53l4ed", 0xED48: "vl53l5cx",
        0xED49: "vl53l7cx", 0xED4A: "vl53l7ch", 0xED4B: "vl53l8cx", 0xED4C: "tmf8829", 0xEE08: "bno086",
        0xEE09: "bno085", 0xEE0A: "bno055",
    ]

    public static func isKnownDepz(vid: Int?, pid: Int?) -> Bool {
        guard let vid, let pid else { return false }
        return (vid == devVid && pid == devPid) || (vid == Self.vid && pidRange.contains(pid))
    }

    /// The model the ids name ("vl53l8cx"; "dev" for an unprogrammed board). The board's own answer decides.
    public static func modelHint(vid: Int?, pid: Int?) -> String? {
        guard let vid, let pid else { return nil }
        if vid == devVid && pid == devPid { return "dev" }
        return vid == Self.vid ? models[pid] : nil
    }

    /// The product id of the model a board's USB product name carries: a MIDI port has no ids, only the name.
    static func pid(inName name: String) -> Int? {
        let lower = name.lowercased()
        return models.filter { lower.contains($0.value) }.max { $0.value.count < $1.value.count }?.key
    }

    /// Ports by the board's USB serial number, those without one last, then by path.
    static func ordered<P>(_ ports: [P], serial: (P) -> String?, path: (P) -> String) -> [P] {
        ports.sorted {
            let (a, b) = (serial($0) ?? "", serial($1) ?? "")
            if a.isEmpty != b.isEmpty { return !a.isEmpty }
            return a != b ? a < b : path($0) < path($1)
        }
    }
}

/// Which class a board opens as.
enum Discovery {
    static let classNames = [
        "sr04", "vl53l4cd", "vl53l8cx", "vl53l8ch", "vl53l5cx", "vl53l7cx", "vl53l7ch", "vl53l0x", "vl53l1cx",
        "vl53l1cb", "vl53l3cx", "vl53l4cx", "vl53lx", "bno086", "bno055", "tmf8829", "device", "bootloader",
    ]

    /// From the board's software name, its device name and its port's USB ids (nil: unknown).
    static func resolve(softwareName: String, deviceName: String, vid: Int?, pid: Int?) -> String {
        let id = Identity(softwareName: softwareName)
        if id.mode == .bootloader { return "bootloader" }
        let model = UsbIds.modelHint(vid: vid, pid: pid) ?? ""
        switch id.sensorType {
        case .sr04, .bno086, .bno055, .tmf8829: return id.sensorType!.rawValue
        case .vl53l4: return "vl53l4cd"
        case .vl53l8: return model == "vl53l8ch" ? model : "vl53l8cx"  // only the product id tells them apart
        case .vl53l7:
            let parts = ["vl53l5cx", "vl53l7cx", "vl53l7ch"]
            if parts.contains(model) { return model }
            // also "VL53L5CH", which is no part: the base class
            return firstPart(deviceName, ["VL53L5CX", "VL53L5CH", "VL53L7CX", "VL53L7CH"]).flatMap { parts.contains($0) ? $0 : nil }
                ?? "vl53l7cx"
        case .vl53lx: return Vl53lxProducts.className(usbModel: model, deviceName: deviceName)
        case .unknown, nil: return "device"
        }
    }

    /// The part name that comes first in `text`, lowercased.
    static func firstPart(_ text: String, _ parts: [String]) -> String? {
        let bytes = Array(text.utf8)
        for i in bytes.indices {
            for p in parts where bytes[i...].starts(with: p.utf8) { return p.lowercased() }
        }
        return nil
    }
}
