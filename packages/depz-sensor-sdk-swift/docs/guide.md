# Swift guide

## Install

Xcode: *File → Add Package Dependencies…*, `https://github.com/depz-ai/depz-sensor-sdk`. In a `Package.swift`:

<!-- doc-check: skip — a manifest -->
```swift
dependencies: [.package(url: "https://github.com/depz-ai/depz-sensor-sdk", from: "1.2.0")],
targets: [
    .target(name: "App", dependencies: [.product(name: "DEPZSensorSDK", package: "depz-sensor-sdk")])
]
```

### Firmware

On an iPhone or iPad the board needs firmware with the MIDI function. Older firmware works on a Mac, over the serial port.

| Board | From |
|---|---|
| HC-SR04 | 1.07 |
| VL53L0X, VL53L1CX, VL53L1CB, VL53L3CX, VL53L4CX | 0.36 |
| VL53L4CD | 0.94 |
| VL53L5CX, VL53L7CX, VL53L7CH | 0.62 |
| VL53L8CX, VL53L8CH | 1.00 |
| TMF8829 | 0.59 |
| BNO055 | 0.21 |
| BNO085, BNO086 | 1.07 |

A board made before this firmware is updated once on a computer, in Chrome or Edge, at <https://depz.ai/developers/sensors/update?utm_source=github&utm_medium=docs&utm_campaign=sensor-sdk&utm_content=firmware-update>. That also brings the bootloader BOOTDEPZ_v1.30, which takes updates over MIDI, and only firmware that DEPZ encrypted for the single board. Ask DEPZ for a file with your serial numbers; the app installs it without internet:

```swift
let firmware = try EncryptedFirmware(contentsOf: url)
let updated = try await Depz.updateFirmware(board, with: firmware) { print($0) }
```

Close the board first, and keep the app on the screen.

### Cable

A USB‑C iPhone or iPad takes a USB‑C cable. The board is powered by the phone.

## The first measurement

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

`Depz.boards()` lists what is attached. `Depz.open` asks the board what it is and returns the class of its sensor.

## Calls

The methods of a device block until the board has answered, and throw. `run` runs them on a background thread:

```swift
let distance = try await sr04.run { sensor in
    try sensor.setSamplePeriodUs(100_000)
    return try sensor.measureOnce().distanceMm
}
```

On a thread of your own, call them directly. Do not call them on the main thread or in a stream's callback.

## Streams

Every sensor has a stream of its measurements: `measurements`, `frames`, `samples` or `reports`. Read it in one of three ways.

```swift
for try await m in sr04.measurements { print(m.echoTimeUs) }
```

```swift
let handle = sr04.measurements.on { m in print(m.echoTimeUs) } onEnd: { error in print("ended: \(error)") }
// … until you do not want them any more:
handle.cancel()
```

```swift
let queue = sr04.measurements.subscribe()
let m = try queue.take(timeout: 1)  // blocks: not on the main thread
queue.close()
```

A stream ends with an error when the board is unplugged.

## Sensors

### VL53L8CX, VL53L8CH, VL53L5CX, VL53L7CX, VL53L7CH

```swift
guard let tof = device as? Vl53l8cx else { return }
try await tof.run {
    try $0.initialize()
    try $0.setResolution(.grid8x8)
    try $0.setRangingFrequencyHz(15)
    try $0.startRanging()
}
for try await frame in tof.frames {
    print(frame.distanceMm(row: 3, column: 4) ?? "nothing there")  // mm
}
```

All five are a `Vl53l8cx`; `Vl53l8ch` and `Vl53l7ch` add the CNH histograms (`configureCnh`).

### VL53L0X, VL53L1CX, VL53L1CB, VL53L3CX, VL53L4CX

```swift
guard let tof = device as? Vl53lx else { return }  // Vl53l0x, Vl53l1cx, Vl53l1cb, Vl53l3cx, Vl53l4cx
try await tof.run {
    try $0.initialize()
    try $0.startRanging()
}
for try await m in tof.measurements where m.valid { print("\(m.distanceMm) mm") }
```

### VL53L4CD

```swift
guard let tof = device as? Vl53l4cd else { return }
try await tof.run {
    try $0.initialize()
    try $0.setRangeTiming(budgetMs: 50)
    try $0.startRanging()
}
for try await m in tof.measurements where m.valid { print("\(m.distanceMm) mm") }
```

### TMF8829

```swift
guard let tof = device as? Tmf8829 else { return }
try await tof.run {
    _ = try $0.initialize()
    try $0.start()
}
for try await m in tof.measurements {
    print(m.distanceMm(row: m.rows / 2, col: m.cols / 2) ?? "nothing there")  // mm
}
```

### BNO085, BNO086

```swift
guard let imu = device as? Bno086 else { return }
try await imu.run { _ = try $0.enable(.rotationVector, hz: 100) }
for try await report in imu.reports {
    if let q = report.quaternion { print(q.real, q.i, q.j, q.k) }
}
```

### BNO055

```swift
guard let imu = device as? Bno055 else { return }
try await imu.run {
    try $0.configure()
    try $0.startStream(periodMs: 10)
}
for try await sample in imu.samples {
    if let e = sample.euler { print(e.heading, e.roll, e.pitch) }
}
```

## Errors

```swift
do {
    let device = try await Depz.open(board)
    let celsius = try await device.run { try $0.readMcuTemperature() }
    print(celsius)
} catch DepzError.busy {
    print("the sensor is busy: stop its stream first")
} catch {
    print(error)  // every error says what happened
}
```

What the board tells unasked, such as lost packets, comes in `device.events`; `device.stats` counts the link's packets and errors.

One program at a time has a board. When another program on a Mac opens its serial port, a MIDI session ends.

## Time

A measurement has the board's own `timestampUs`, and `hostTime`: when it was taken on the clock of `DepzDevice.hostNowUs()`.

```swift
for try await m in sr04.measurements {
    guard let t = m.hostTime else { continue }  // not known yet
    print("taken \(DepzDevice.hostNowUs() - t.us) µs ago, ± \(t.uncertaintyUs)")
}
```

The SDK keeps the two clocks together by itself. `Depz.open(board, timeSync: .manual)` turns that off.

## Recording and replaying

```swift
let link = try RecordingLink(board.openLink(), to: file)
let device = try Depz.open(link: link)
```

```swift
let replay = try Depz.open(link: ReplayLink(url: file, realtime: true))
```

The file is the `.depzrec` of the other DEPZ SDKs. A replay is a board that answers from the file, also in a simulator or a test.

## In the background

iOS gives an app its MIDI data while the app is on the screen. Close the device when the app leaves it, and open the board again when
the app is back.
