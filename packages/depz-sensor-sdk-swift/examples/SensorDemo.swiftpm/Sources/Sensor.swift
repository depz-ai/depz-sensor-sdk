import DEPZSensorSDK
import Foundation

/// What a sensor shows: a line of text and, for the multizone ones, a distance map.
struct Reading {
    var text: String
    var map: DistanceMap?
}

struct DistanceMap {
    let columns: Int
    /// Row by row, mm; nil: nothing seen there.
    let mm: [Int?]
}

/// Starts the sensor of `device` and calls `show` with each reading, until the task is cancelled or the board is gone.
func watch(_ device: DepzDevice, show: @MainActor (Reading) -> Void) async throws {
    switch device {
    case let sr04 as Sr04:
        try await sr04.run { try $0.start() }
        for try await m in sr04.measurements { await show(Reading(text: millimetres(m.distanceMm))) }

    case let tof as Vl53l8cx:  // also VL53L5CX, VL53L7CX and the CH parts
        try await tof.run {
            try $0.initialize()
            try $0.setResolution(.grid8x8)
            try $0.setRangingFrequencyHz(15)
            try $0.startRanging()
        }
        for try await f in tof.frames {
            let mm = (0..<f.resolution.zones).map { f.distanceMm(zone: $0) }
            await show(Reading(text: "nearest \(millimetres(mm.compactMap { $0 }.min().map(Double.init)))",
                               map: DistanceMap(columns: f.resolution.side, mm: mm)))
        }

    case let tof as Vl53l4cd:
        try await tof.run {
            try $0.initialize()
            try $0.startRanging()
        }
        for try await m in tof.measurements { await show(Reading(text: millimetres(m.valid ? Double(m.distanceMm) : nil))) }

    case let tof as Vl53lx:  // VL53L0X, L1CX, L1CB, L3CX, L4CX
        try await tof.run {
            try $0.initialize()
            try $0.startRanging()
        }
        for try await m in tof.measurements { await show(Reading(text: millimetres(m.valid ? Double(m.distanceMm) : nil))) }

    case let tof as Tmf8829:
        try await tof.run {
            _ = try $0.initialize()
            try $0.start()
        }
        for try await m in tof.measurements {
            let mm = (0..<m.rows * m.cols).map { m.distanceMm(row: $0 / m.cols, col: $0 % m.cols).map { Int($0) } }
            await show(Reading(text: "\(m.cols) × \(m.rows)", map: DistanceMap(columns: m.cols, mm: mm)))
        }

    case let imu as Bno086:
        try await imu.run { _ = try $0.enable(.rotationVector, hz: 50) }
        for try await r in imu.reports {
            if let q = r.quaternion { await show(Reading(text: quaternion(q.real, q.i, q.j, q.k))) }
        }

    case let imu as Bno055:
        try await imu.run {
            try $0.configure()
            try $0.startStream(periodMs: 20)
        }
        for try await s in imu.samples {
            if let q = s.quaternion { await show(Reading(text: quaternion(q.w, q.x, q.y, q.z))) }
        }

    default:
        await show(Reading(text: "This app does not know the sensor of this board."))
    }
}

private func millimetres(_ mm: Double?) -> String { mm.map { String(format: "%.0f mm", $0) } ?? "nothing in range" }

private func quaternion(_ w: Double, _ x: Double, _ y: Double, _ z: Double) -> String {
    String(format: "w %.3f  x %.3f  y %.3f  z %.3f", w, x, y, z)
}
