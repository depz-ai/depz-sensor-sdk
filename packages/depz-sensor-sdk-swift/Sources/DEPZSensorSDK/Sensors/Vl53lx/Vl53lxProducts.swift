extension Vl53lx {
    /// The parts of the family.
    public enum Product: String, Sendable, CaseIterable {
        case vl53l0x = "VL53L0X", vl53l1cx = "VL53L1CX", vl53l1cb = "VL53L1CB", vl53l3cx = "VL53L3CX"
        case vl53l4cd = "VL53L4CD", vl53l4cx = "VL53L4CX"

        /// Two pairs of parts share theirs: L1CX and L1CB, L4CD and L4CX.
        public var modelId: Int {
            switch self {
            case .vl53l0x: return 0x00EE
            case .vl53l1cx, .vl53l1cb: return 0xEACC
            case .vl53l3cx: return 0xEAAA
            case .vl53l4cd, .vl53l4cx: return 0xEBAA
            }
        }

        /// How far the part is rated to measure, mm.
        public var reachMm: Int {
            switch self {
            case .vl53l0x: return 2000
            case .vl53l1cx: return 4000
            case .vl53l1cb: return 8000
            case .vl53l3cx: return 3000
            case .vl53l4cd: return 1300
            case .vl53l4cx: return 6000
            }
        }

        /// The drivers it has, its default one first.
        public var drivers: [DriverKind] {
            switch self {
            case .vl53l0x: return [.uld]
            case .vl53l1cx, .vl53l1cb, .vl53l4cd: return [.uld, .histogram]
            case .vl53l3cx: return [.ulp, .histogram]
            case .vl53l4cx: return [.histogram]
            }
        }

        /// The first "VL53L<digit>…" of a board's name, when it is a part of the family.
        public init?(boardName: String) {
            let bytes = Array(boardName.uppercased().utf8)
            let head = Array("VL53L".utf8)
            for i in bytes.indices where bytes[i...].starts(with: head) {
                let rest = bytes[(i + head.count)...].prefix { (48...57).contains($0) || (65...90).contains($0) }
                guard let first = rest.first, (48...57).contains(first) else { continue }
                self.init(rawValue: "VL53L" + String(decoding: rest, as: UTF8.self))
                return
            }
            return nil
        }
    }

    /// Who computes the distance.
    public enum DriverKind: String, Sendable, CaseIterable {
        /// The sensor: one target, all the settings and calibrations.
        case uld
        /// The sensor, in its low-power configuration (VL53L3CX only).
        case ulp
        /// The SDK, from the sensor's photon histogram: up to four targets, no calibrations.
        case histogram
    }
}

enum Vl53lxProducts {
    /// The class of a board of the family: the product its USB id names, else the one in its device
    /// name, else the generic class, which is also the VL53L4CD's.
    static func className(usbModel: String, deviceName: String) -> String {
        guard let product = Vl53lx.Product(rawValue: usbModel.uppercased()) ?? Vl53lx.Product(boardName: deviceName),
            product != .vl53l4cd
        else { return "vl53lx" }
        return product.rawValue.lowercased()
    }

    /// The driver of one pair; a pair that does not exist is refused.
    static func driver(_ product: Vl53lx.Product, _ kind: Vl53lx.DriverKind, _ bus: Vl53lxBus) throws -> Vl53lxDriver {
        guard product.drivers.contains(kind) else {
            let has = product.drivers.map(\.rawValue).joined(separator: ", ")
            throw DepzError.notSupported("\(product.rawValue) has no '\(kind.rawValue)' driver - it has \(has)")
        }
        switch (kind, product) {
        case (.histogram, _): return Vl53lxHistogramDriver(bus)
        case (.ulp, _): return Vl53l3Ulp(bus)
        case (.uld, .vl53l0x): return Vl53l0xUld(bus)
        case (.uld, .vl53l4cd): return Vl53l4Uld(bus)
        case (.uld, _): return Vl53l1Uld(bus)
        }
    }

    /// What to tell the user about a pair.
    static func caveat(_ product: Vl53lx.Product, _ kind: Vl53lx.DriverKind) -> String? {
        switch (kind, product) {
        case (.histogram, _): return "the histogram driver has no calibrations and no detection thresholds - the light drivers are the ones with those"
        case (.ulp, _): return "single-target ranging only - the histogram driver gives several targets instead"
        case (.uld, .vl53l0x): return "no detection thresholds; there is no ROI on this die at all"
        default: return nil
        }
    }
}
