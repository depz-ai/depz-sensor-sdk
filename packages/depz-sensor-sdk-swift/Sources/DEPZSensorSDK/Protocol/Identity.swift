/// Which firmware a board runs, from its software name ("APP_VL53L8_v1.00").
public struct Identity: Sendable, Equatable {
    public enum Mode: String, Sendable { case app, bootloader, unknown }

    public enum SensorType: String, Sendable {
        case sr04, vl53l4, vl53l8
        /// VL53L5CX, VL53L7CX or VL53L7CH.
        case vl53l7
        /// VL53L0X, L1CX, L1CB, L3CX, L4CX.
        case vl53lx
        case bno086, bno055, tmf8829, unknown
    }

    public let mode: Mode
    /// Nil unless `mode` is `.app`.
    public let sensorType: SensorType?
    public let softwareName: String
    /// "" when the name carries none.
    public let version: String

    private static let tokens: [(String, SensorType)] = [
        ("SR04", .sr04), ("VL53L4", .vl53l4), ("VL53L8", .vl53l8), ("VL53L7", .vl53l7), ("VL53L0_4", .vl53lx),
        ("VL53LX", .vl53lx), ("BNO086", .bno086), ("BNO055", .bno055), ("TMF8829", .tmf8829),
    ]

    public init(softwareName name: String) {
        softwareName = name
        version = Self.version(name)
        if name.hasPrefix("BOOTDEPZ") {
            (mode, sensorType) = (.bootloader, nil)
        } else if name.hasPrefix("APP_") {
            (mode, sensorType) = (.app, Self.tokens.first { name.contains($0.0) }?.1 ?? .unknown)
        } else {
            (mode, sensorType) = (.unknown, nil)
        }
    }

    /// The digits and dots after the last "_v", when they end the name.
    private static func version(_ name: String) -> String {
        let chars = Array(name.utf8)
        guard let v = chars.indices.dropLast().last(where: { chars[$0] == UInt8(ascii: "_") && chars[$0 + 1] == UInt8(ascii: "v") })
        else { return "" }
        let tail = String(decoding: chars[(v + 2)...], as: UTF8.self)
        let parts = tail.split(separator: ".", omittingEmptySubsequences: false)
        return parts.allSatisfy { !$0.isEmpty && $0.utf8.allSatisfy { (48...57).contains($0) } } ? tail : ""
    }
}
