# DEPZ Sensor SDK for Swift

The DEPZ USB sensor boards on **iPhone, iPad and Mac** (iOS 15, macOS 12), and on Linux. Written in Swift: no C library
under it, no dependencies.

An iPhone or iPad has no serial ports for apps. The boards are also USB MIDI devices, and the SDK talks to them through CoreMIDI:
no accessory programme, no entitlement, no permission dialog. A Mac uses the serial port or MIDI.

**Sensors:** HC-SR04 · VL53L0X, VL53L1CX, VL53L1CB, VL53L3CX, VL53L4CD, VL53L4CX · VL53L5CX, VL53L7CX, VL53L7CH, VL53L8CX, VL53L8CH ·
TMF8829 · BNO055, BNO085, BNO086.

## Install

Xcode: *File → Add Package Dependencies…*, `https://github.com/depz-ai/depz-sensor-sdk`. In a `Package.swift`:

<!-- doc-check: skip — a manifest -->
```swift
dependencies: [.package(url: "https://github.com/depz-ai/depz-sensor-sdk", from: "1.2.0")],
targets: [
    .target(name: "App", dependencies: [.product(name: "DEPZSensorSDK", package: "depz-sensor-sdk")])
]
```

**The board needs firmware with MIDI** for an iPhone or iPad: the [guide](docs/guide.md#firmware) has the versions.

## Quick start

```swift
func showDistance() async throws {
    guard let board = try await Depz.boards().first else { return print("no board attached") }
    let device = try await Depz.open(board)
    defer { device.close() }
    guard let sr04 = device as? Sr04 else { return print("another sensor: \(type(of: device))") }

    try await sr04.run { try $0.start() }
    for try await m in sr04.measurements {
        print(m.distanceMm.map { "\($0) mm" } ?? "no echo")
    }
}
```

- [Guide](docs/guide.md): every sensor, streams, errors, time, recording.
- [`examples/SensorDemo.swiftpm`](examples/SensorDemo.swiftpm): an app for iPhone and iPad that lists the boards and shows what they measure.
  Open the folder in Xcode.

MIT licence ([LICENSE](LICENSE)). The firmware images for the ST and ams sensors have their own licences: [ST](licenses/vl53l8/LICENSE-BSD-3-Clause.txt), [ams](Sources/DEPZSensorSDK/Resources/tmf8829/LICENSES-MIT.TXT).
