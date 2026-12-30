/// The outputs of the BNO085 / BNO086. Its hub calculates each one on its own: enable those you want.
public enum Bno086Sensor: Int, Sendable, CaseIterable {
    case accelerometer = 0x01, gyroscope, magnetometer
    /// The acceleration without gravity.
    case linearAcceleration
    /// The orientation from all three sensors, north by the magnetometer.
    case rotationVector
    case gravity, uncalibratedGyroscope
    /// The orientation without the magnetometer: no north, and no jumps from magnets.
    case gameRotationVector
    /// The orientation without the gyroscope.
    case geomagneticRotationVector
    /// These five need a sensor wired to the chip.
    case pressure, ambientLight, humidity, proximity, temperature
    case uncalibratedMagnetometer, tapDetector, stepCounter, significantMotion, stabilityClassifier
    case rawAccelerometer, rawGyroscope, rawMagnetometer
    case stepDetector = 0x18, shakeDetector, flipDetector, pickupDetector, stabilityDetector
    case activityClassifier = 0x1E, sleepDetector, tiltDetector, pocketDetector, circleDetector, heartRate
    /// Orientations for a headset: corrections come in while the head moves.
    case arvrRotationVector = 0x28, arvrGameRotationVector
    /// The orientation with the least delay, and the angular velocity: up to 1000 Hz.
    case gyroIntegratedRotationVector
    /// What the hub wants the device to do while it calibrates; BNO086 only.
    case motionRequest

    /// A value is its raw integer / 2^q; nil: no such value.
    var q: Int? {
        switch self {
        case .accelerometer, .linearAcceleration, .gravity, .ambientLight, .humidity: return 8
        case .gyroscope, .uncalibratedGyroscope: return 9
        case .magnetometer, .uncalibratedMagnetometer, .proximity: return 4
        case .rotationVector, .gameRotationVector, .geomagneticRotationVector, .arvrRotationVector, .arvrGameRotationVector,
            .gyroIntegratedRotationVector:
            return 14
        case .pressure: return 20
        case .temperature: return 7
        case .rawAccelerometer, .rawGyroscope, .rawMagnetometer: return 0
        default: return nil
        }
    }

    /// Bytes of its report.
    var reportSize: Int {
        switch self {
        case .accelerometer, .gyroscope, .magnetometer, .linearAcceleration, .gravity: return 10
        case .rotationVector, .geomagneticRotationVector, .arvrRotationVector, .gyroIntegratedRotationVector: return 14
        case .uncalibratedGyroscope, .uncalibratedMagnetometer, .rawAccelerometer, .rawGyroscope, .rawMagnetometer, .activityClassifier:
            return 16
        case .gameRotationVector, .arvrGameRotationVector, .stepCounter: return 12
        case .pressure, .ambientLight, .stepDetector, .pickupDetector: return 8
        case .tapDetector: return 5
        default: return 6
        }
    }
}

/// x, y, z as the sensor sent them, and scaled.
public struct Bno086Vector: Sendable, Equatable {
    public let xRaw, yRaw, zRaw: Int
    let q: Int

    public var x: Double { Double(xRaw) / Double(1 << q) }
    public var y: Double { Double(yRaw) / Double(1 << q) }
    public var z: Double { Double(zRaw) / Double(1 << q) }

    init(_ p: [UInt8], _ at: Int, q: Int) {
        (xRaw, yRaw, zRaw, self.q) = (p.i16le(at), p.i16le(at + 2), p.i16le(at + 4), q)
    }
}

/// A unit quaternion: i, j, k and the real part, as the sensor sent them, and scaled.
public struct Bno086Quaternion: Sendable, Equatable {
    public let iRaw, jRaw, kRaw, realRaw: Int

    public var i: Double { Double(iRaw) / 16384 }
    public var j: Double { Double(jRaw) / 16384 }
    public var k: Double { Double(kRaw) / 16384 }
    public var real: Double { Double(realRaw) / 16384 }

    init(_ p: [UInt8], _ at: Int) {
        (iRaw, jRaw, kRaw, realRaw) = (p.i16le(at), p.i16le(at + 2), p.i16le(at + 4), p.i16le(at + 6))
    }
}

/// One report of the hub:
///
///     switch report.value {
///     case .rotation(let q, _): …          // q.i, q.j, q.k, q.real
///     case .acceleration(let a): …         // a.x, a.y, a.z in m/s²
///     default: break
///     }
public struct Bno086Report: Sendable, Equatable {
    public enum Value: Sendable, Equatable {
        /// m/s²; `sensor` tells the accelerometer, the linear acceleration and gravity apart.
        case acceleration(Bno086Vector)
        /// rad/s
        case gyroscope(Bno086Vector)
        /// µT
        case magnetometer(Bno086Vector)
        /// rad/s, and what the hub takes for the gyroscope's offset
        case uncalibratedGyroscope(Bno086Vector, bias: Bno086Vector)
        /// µT, and the field of the iron near the sensor
        case uncalibratedMagnetometer(Bno086Vector, bias: Bno086Vector)
        /// The orientation; the accuracy of its heading is nil for the game rotation vectors.
        case rotation(Bno086Quaternion, accuracyRad: Double?)
        /// The orientation and the angular velocity, rad/s.
        case gyroIntegratedRotation(Bno086Quaternion, angularVelocity: Bno086Vector)
        /// Pressure in hPa, light in lux, humidity in %, proximity in cm or temperature in °C.
        case environment(raw: Int, value: Double)
        /// Bits 0…5: the axis and its sign.
        case tap(flags: Int, double: Bool)
        /// The steps since the start, and how long ago the last one was.
        case steps(Int, latencyUs: Int)
        case step(latencyUs: Int)
        /// 1: motion. The sensor then disables itself.
        case significantMotion(Int)
        /// 0: unknown, 1: on a table, 2: stationary, 3: stable, 4: in motion
        case stability(Int)
        /// Bits 0, 1, 2: shaken along x, y, z.
        case shake(axes: Int)
        case activity(Activity)
        /// ADC counts. The time is the sensor's own clock; the temperature is the gyroscope's, else 0.
        case rawCounts(Bno086Vector, sensorTimestampUs: Int, temperature: Int)
        /// The motion the hub was told, and what it asks for: 1, 3, 4: hold still.
        case motionRequest(intent: Int, request: Int)
        /// The flip, pickup, stability, sleep, tilt, pocket, circle and heart rate detectors.
        case event(Int)
        /// `flush` of the sensor with this id is through.
        case flushCompleted(sensorId: Int)
        /// A report the SDK does not know, with everything after it.
        case unknown([UInt8])
    }

    /// Percentages for the states 0…9 of a page.
    public struct Activity: Sendable, Equatable {
        public let page: Int
        public let isLastPage: Bool
        /// 0: unknown, 1: in a vehicle, 2: on a bicycle, 3: on foot, 4: still, 5: tilting, 6: walking, 7: running, 8: on stairs
        public let mostLikelyState: Int
        public let confidences: [Int]
    }

    /// Nil for what no `Bno086Sensor` names.
    public var sensor: Bno086Sensor? { Bno086Sensor(rawValue: sensorId) }
    public let sensorId: Int
    /// When it was measured, the board's clock.
    public let timestampUs: UInt64
    /// Counts this sensor's samples, modulo 256. Nil, like the next two, for the gyro-integrated rotation
    /// vector, a completed flush and an unknown report.
    public private(set) var seq: Int?
    /// 0: unreliable … 3: high
    public private(set) var accuracy: Int?
    /// How long the hub held it back; `timestampUs` counts it in.
    public private(set) var delayUs: Int?
    public let value: Value
    /// When it was measured; nil: not known.
    public internal(set) var hostTime: HostTime?

    /// The orientation, of the reports that have one.
    public var quaternion: Bno086Quaternion? {
        switch value {
        case .rotation(let q, _), .gyroIntegratedRotation(let q, _): return q
        default: return nil
        }
    }

    // MARK: decoding

    static let accuracyQ = 12, angularVelocityQ = 10
    static let flushCompletedID = 0xEF
    private static let timeBaseID = 0xFB, timeRebaseID = 0xFA

    private init(_ id: Int, _ timestampUs: UInt64, _ value: Value) {
        (sensorId, self.timestampUs, self.value) = (id, timestampUs, value)
    }

    /// Hub times are in ticks of 100 µs; a nonsense one wraps.
    private static func shift(_ us: UInt64, _ ticks: Int) -> UInt64 { us &+ UInt64(bitPattern: Int64(ticks * 100)) }

    /// The reports of a cargo of the two input channels, captured at `capturedUs`. A report whose length
    /// is not known ends it.
    static func parse(_ p: [UInt8], capturedUs: UInt64) -> [Bno086Report] {
        var out: [Bno086Report] = []
        var base = capturedUs
        var at = 0
        while at < p.count {
            let id = p.u8(at), left = p.count - at
            if id == timeBaseID, left >= 5 {
                base = shift(capturedUs, -p.i32le(at + 1))
                at += 5
            } else if id == timeRebaseID, left >= 5 {
                base = shift(base, p.i32le(at + 1))
                at += 5
            } else if id == flushCompletedID, left >= 2 {
                out.append(Bno086Report(id, base, .flushCompleted(sensorId: p.u8(at + 1))))
                at += 2
            } else if let sensor = Bno086Sensor(rawValue: id), left >= sensor.reportSize {
                let ticks = (p.u8(at + 2) >> 2) << 8 | p.u8(at + 3)
                var r = Bno086Report(id, shift(base, ticks), decode(sensor, p, at + 4))
                (r.seq, r.accuracy, r.delayUs) = (p.u8(at + 1), p.u8(at + 2) & 3, ticks * 100)
                out.append(r)
                at += sensor.reportSize
            } else {
                out.append(Bno086Report(id, base, .unknown(Array(p[at...]))))
                break
            }
        }
        return out
    }

    /// The fields at `at`; the caller checked the report's length.
    private static func decode(_ sensor: Bno086Sensor, _ p: [UInt8], _ at: Int) -> Value {
        func vector(_ offset: Int = 0) -> Bno086Vector { Bno086Vector(p, at + offset, q: sensor.q ?? 0) }
        func environment(_ raw: Int) -> Value { .environment(raw: raw, value: Double(raw) / Double(1 << (sensor.q ?? 0))) }
        switch sensor {
        case .accelerometer, .linearAcceleration, .gravity: return .acceleration(vector())
        case .gyroscope: return .gyroscope(vector())
        case .magnetometer: return .magnetometer(vector())
        case .uncalibratedGyroscope: return .uncalibratedGyroscope(vector(), bias: vector(6))
        case .uncalibratedMagnetometer: return .uncalibratedMagnetometer(vector(), bias: vector(6))
        case .rotationVector, .geomagneticRotationVector, .arvrRotationVector:
            return .rotation(Bno086Quaternion(p, at), accuracyRad: Double(p.i16le(at + 8)) / Double(1 << accuracyQ))
        case .gameRotationVector, .arvrGameRotationVector: return .rotation(Bno086Quaternion(p, at), accuracyRad: nil)
        case .pressure, .ambientLight: return environment(p.u32le(at))
        case .humidity, .proximity: return environment(p.u16le(at))
        case .temperature: return environment(p.i16le(at))
        case .tapDetector: return .tap(flags: p.u8(at), double: p.u8(at) & 0x40 != 0)
        case .stepCounter: return .steps(p.u16le(at + 4), latencyUs: p.u32le(at))
        case .stepDetector: return .step(latencyUs: p.u32le(at))
        case .significantMotion: return .significantMotion(p.u16le(at))
        case .stabilityClassifier: return .stability(p.u8(at))
        case .shakeDetector: return .shake(axes: p.u16le(at))
        case .activityClassifier:
            let page = p.u8(at)
            return .activity(
                Activity(
                    page: page & 0x7F, isLastPage: page & 0x80 != 0, mostLikelyState: p.u8(at + 1),
                    confidences: (2..<12).map { p.u8(at + $0) }))
        case .rawAccelerometer, .rawMagnetometer: return .rawCounts(vector(), sensorTimestampUs: p.u32le(at + 8), temperature: 0)
        case .rawGyroscope: return .rawCounts(vector(), sensorTimestampUs: p.u32le(at + 8), temperature: p.i16le(at + 6))
        case .motionRequest: return .motionRequest(intent: p.u8(at), request: p.u8(at + 1))
        case .flipDetector, .pickupDetector, .stabilityDetector, .sleepDetector, .tiltDetector, .pocketDetector, .circleDetector,
            .heartRate, .gyroIntegratedRotationVector:
            return .event(p.u16le(at))
        }
    }

    /// The gyro-integrated rotation vector: it has a channel of its own, and no header. Nil when it is too short.
    static func parseGyroIntegrated(_ p: [UInt8], capturedUs: UInt64) -> Bno086Report? {
        var (at, time) = (0, capturedUs)
        if p.first == UInt8(timeBaseID) {
            guard p.count >= 21 else { return nil }
            time = shift(capturedUs, p.u16le(5) - p.i32le(1))
            at = 7
        }
        guard p.count - at >= 14 else { return nil }
        return Bno086Report(
            Bno086Sensor.gyroIntegratedRotationVector.rawValue, time,
            .gyroIntegratedRotation(Bno086Quaternion(p, at), angularVelocity: Bno086Vector(p, at + 8, q: angularVelocityQ)))
    }
}
