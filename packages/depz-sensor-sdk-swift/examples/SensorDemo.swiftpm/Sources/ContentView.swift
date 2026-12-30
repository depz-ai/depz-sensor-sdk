import DEPZSensorSDK
import SwiftUI

struct ContentView: View {
    @State private var boards: [DepzBoard] = []
    @State private var problem: String?

    var body: some View {
        NavigationStack {
            List(boards) { board in
                NavigationLink(board.name) { SensorView(board: board) }
            }
            .overlay {
                if boards.isEmpty { Text(problem ?? "Connect a DEPZ sensor board").foregroundStyle(.secondary) }
            }
            .navigationTitle("Sensors")
        }
        .task {
            while !Task.isCancelled {
                do { (boards, problem) = (try await Depz.boards(), nil) } catch { (boards, problem) = ([], "\(error)") }
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
        }
    }
}

/// One board, open while the view is shown.
struct SensorView: View {
    let board: DepzBoard
    @State private var reading = Reading(text: "Starting…")
    @State private var problem: String?

    var body: some View {
        VStack(spacing: 24) {
            if let map = reading.map { MapView(map: map) }
            Text(problem ?? reading.text).font(.title2.monospacedDigit()).multilineTextAlignment(.center)
        }
        .padding()
        .navigationTitle(board.name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            do {
                let device = try await Depz.open(board)
                defer { device.close() }
                try await watch(device) { reading = $0 }
            } catch is CancellationError {
            } catch { problem = "\(error)" }
        }
    }
}

/// Near is red, 2 m and farther blue.
struct MapView: View {
    let map: DistanceMap

    var body: some View {
        Canvas { context, size in
            let rows = map.mm.count / map.columns
            let side = min(size.width / Double(map.columns), size.height / Double(rows))
            for (i, mm) in map.mm.enumerated() {
                let cell = CGRect(x: Double(i % map.columns) * side, y: Double(i / map.columns) * side, width: side, height: side)
                let color = mm.map { Color(hue: min(Double($0) / 2000, 1) * 0.66, saturation: 0.9, brightness: 0.9) }
                context.fill(Path(cell.insetBy(dx: 0.5, dy: 0.5)), with: .color(color ?? .gray.opacity(0.2)))
            }
        }
        .aspectRatio(Double(map.columns * map.columns) / Double(map.mm.count), contentMode: .fit)
    }
}
