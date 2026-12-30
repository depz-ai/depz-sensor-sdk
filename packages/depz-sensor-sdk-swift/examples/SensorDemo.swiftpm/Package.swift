// swift-tools-version:5.9
// An app for iPhone and iPad: open this folder in Xcode or in Swift Playgrounds.
import AppleProductTypes
import PackageDescription

let package = Package(
    name: "SensorDemo",
    platforms: [.iOS("16.0")],
    products: [
        .iOSApplication(
            name: "SensorDemo", targets: ["SensorDemo"], bundleIdentifier: "ai.depz.sensordemo", displayVersion: "1.0",
            bundleVersion: "1", appIcon: .placeholder(icon: .map), accentColor: .presetColor(.blue),
            supportedDeviceFamilies: [.pad, .phone],
            supportedInterfaceOrientations: [.portrait, .portraitUpsideDown, .landscapeLeft, .landscapeRight])
    ],
    // Outside this repository: .package(url: "https://github.com/depz-ai/depz-sensor-sdk", from: "…")
    dependencies: [.package(name: "DEPZSensorSDK", path: "../../../..")],
    targets: [
        .executableTarget(name: "SensorDemo", dependencies: [.product(name: "DEPZSensorSDK", package: "DEPZSensorSDK")], path: "Sources")
    ]
)
