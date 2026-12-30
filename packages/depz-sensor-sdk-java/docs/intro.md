# Java SDK

`depz-sensor-sdk-java` is the **contract-first Java port of the DEPZ sensor
protocol foundation**: pure, host-verifiable codecs that turn wire bytes into
typed Java records and back. It is byte-exact with the protocol contracts and
golden vectors, cross-checked against the Python and TypeScript reference
SDKs. Java 17+, no runtime dependencies.

**Working with one specific sensor?** Each has its own introduction, guide
and API reference:

- **[SR04](sr04/introduction.md)** — ultrasonic ranging: one distance per ping.
- **[VL53L0X](vl53l0x/introduction.md)** · **[VL53L1CX](vl53l1cx/introduction.md)** ·
  **[VL53L1CB](vl53l1cb/introduction.md)** · **[VL53L3CX](vl53l3cx/introduction.md)** ·
  **[VL53L4CX](vl53l4cx/introduction.md)** — the 1D ToF family: single-zone
  ranging from ~2 m to ~8 m, with histograms on the L1/L3/L4.
- **[VL53L4CD](vl53l4cd/introduction.md)** — single-zone ToF: precise
  one-point distance.
- **[VL53L5CX](vl53l5cx/introduction.md)** / **[VL53L7CX](vl53l7cx/introduction.md)**
  — 8×8 ToF depth frames on the I2C board, 63° / 90° field of view.
- **[VL53L7CH](vl53l7ch/introduction.md)** — the VL53L7CX with CNH histograms.
- **[VL53L8CX](vl53l8cx/introduction.md)** — 8×8 ToF depth frames.
- **[VL53L8CH](vl53l8ch/introduction.md)** — the CX superset with CNH histograms.
- **[TMF8829](tmf8829/introduction.md)** — ams-OSRAM dToF: 8×8 up to 48×32
  zones, up to 4 peaks per zone, raw histograms.
- **[BNO055](bno055/introduction.md)** — 9-axis IMU with on-chip fusion:
  orientation from one register block.
- **[BNO085](bno085/introduction.md)** · **[BNO086](bno086/introduction.md)** —
  9-axis IMU: orientation and motion.

## Install

Published on Maven Central as `io.github.depz-ai:depz-sensor-sdk` (1.0.0).

Gradle:

```kotlin
implementation("io.github.depz-ai:depz-sensor-sdk:1.0.0")
```

Maven:

```xml
<dependency>
  <groupId>io.github.depz-ai</groupId>
  <artifactId>depz-sensor-sdk</artifactId>
  <version>1.0.0</version>
</dependency>
```

The Maven group is `io.github.depz-ai`; the Java package namespace you import is
`ai.depz.sensor.*` (they are different on purpose).

## Build from source

The repo itself uses no build system — plain `javac` (verified on JDK 21):

<!-- doc-check: skip — a build command, not an install command -->
```sh
./build.sh          # compile the SDK and the example into ./out
```

The package is a flat source tree under `src/main/java/ai/depz/sensor/`; add
`out/` (or the sources) to your classpath and import `ai.depz.sensor.*`.

## Where to next

- **Your sensor's pages** — [SR04](sr04/introduction.md) ·
  [VL53L0X](vl53l0x/introduction.md) · [VL53L1CX](vl53l1cx/introduction.md) ·
  [VL53L1CB](vl53l1cb/introduction.md) · [VL53L3CX](vl53l3cx/introduction.md) ·
  [VL53L4CD](vl53l4cd/introduction.md) · [VL53L4CX](vl53l4cx/introduction.md) ·
  [VL53L5CX](vl53l5cx/introduction.md) · [VL53L7CX](vl53l7cx/introduction.md) ·
  [VL53L7CH](vl53l7ch/introduction.md) · [VL53L8CX](vl53l8cx/introduction.md) ·
  [VL53L8CH](vl53l8ch/introduction.md) · [TMF8829](tmf8829/introduction.md) ·
  [BNO055](bno055/introduction.md) ·
  [BNO085](bno085/introduction.md) · [BNO086](bno086/introduction.md):
  introduction, hands-on guide, and the sensor's own API reference.
- **[Guide](guide.md)** — the SDK-wide walkthrough: build, scope, the mental
  model, framing & CRCs, USB identity, time-sync, datasets.
- **[API Reference](api.md)** — the whole public surface, generated from the
  Java sources.
- **Docs for LLMs** — the sensor SDK documentation as raw Markdown:
  [depz.ai/llms-full.txt](https://depz.ai/llms-full.txt?utm_source=github&utm_medium=docs&utm_campaign=sensor-sdk&utm_content=llms).
- **Source & license** — the SDKs are open source (MIT):
  [github.com/depz-ai/depz-sensor-sdk](https://github.com/depz-ai/depz-sensor-sdk).
