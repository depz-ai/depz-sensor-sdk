# Swift SDK

`DEPZSensorSDK` brings the DEPZ USB sensor boards to **iPhone, iPad and Mac**, and to Linux. It is written in Swift, with no C
library under it and no dependencies.

An iPhone or iPad gives apps no serial ports. The boards are USB MIDI devices as well, and the SDK reaches them through
CoreMIDI: plug the board in, and the app has it. A Mac uses the serial port, or MIDI.

| | |
|---|---|
| Systems | iOS and iPadOS 15, macOS 12, Linux |
| Swift | 5.9 or newer |
| Package | `https://github.com/depz-ai/depz-sensor-sdk`, product `DEPZSensorSDK` |

## Where to next

- [Guide](guide.md): install, the first measurement, every sensor, streams, errors, time, recording.
- [`examples/SensorDemo.swiftpm`](../examples/SensorDemo.swiftpm): a small app for iPhone and iPad.
