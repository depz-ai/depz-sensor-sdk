// swift-tools-version:5.9
// The DEPZ sensor SDK for Swift: iPhone, iPad, Mac and Linux. This file is at the root of the
// repository because Swift Package Manager takes a package by its repository's URL only.
import Foundation
import PackageDescription

// The tests run on vectors of the development repository; the published one has neither.
let tests = "packages/depz-sensor-sdk-swift/Tests/DEPZSensorSDKTests"
let hasTests = FileManager.default.fileExists(atPath: Context.packageDirectory + "/" + tests)

let package = Package(
    name: "DEPZSensorSDK",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [.library(name: "DEPZSensorSDK", targets: ["DEPZSensorSDK"])],
    targets: [
        .target(
            name: "DEPZSensorSDK",
            path: "packages/depz-sensor-sdk-swift/Sources/DEPZSensorSDK",
            resources: [.copy("Resources/vl53l8"), .copy("Resources/tmf8829")]
        ),
    ] + (hasTests ? [.testTarget(name: "DEPZSensorSDKTests", dependencies: ["DEPZSensorSDK"], path: tests)] : [])
)
