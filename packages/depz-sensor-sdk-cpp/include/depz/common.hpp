// Common command/report IDs and payload codecs (contracts/02_COMMON_COMMANDS.md).
//
// Payload codecs return raw integers exactly as on the wire; unit conversions
// (0.1 degC, us) happen in a higher layer.
#pragma once

#include <cstdint>
#include <optional>
#include <string>
#include <utility>

#include <depz_sensor_sdk.h>

#include "depz/span.hpp"

namespace depz {

enum class Cmd : std::uint8_t {
    Bootloader = 0x01,
    DeviceReset = 0x02,
    GetDeviceName = 0x03,
    GetNameActiveSoftware = 0x04,
    GetSerial = 0x05,
    SyncTime = 0x06,
    GetMcuTemperature = 0x07,
    GetPayloadCrcType = 0x08,
    SetPayloadCrcType = 0x09,
    UsbTestTxStart = 0x1C,
    UsbTestTxStop = 0x1D,
    UsbTestRxData = 0x1E,
    UsbTestStats = 0x1F,
    GetBoardSlug = 0x20,
    GetSyncPinConfig = 0x30,
    SetSyncPinConfig = 0x31,
};

enum class Rpt : std::uint8_t {
    Status = 0x80,
    Text = 0x81,
    SyncTime = 0x82,
    Temperature = 0x83,
    SequenceError = 0x84,
    PayloadCrcType = 0x87,
    UsbTestData = 0x88,
    UsbTestStats = 0x8F,
    SyncPinConfig = 0x90,
};

enum class Status : std::uint8_t {
    Ok = 0x00,
    Error = 0x01,
    ErrInvalidCmd = 0x02,
    ErrPayloadFormat = 0x03,
    ErrInvalidParam = 0x04,
    ErrPayloadCrc = 0x05,
    ErrBusy = 0x06,
    ErrCmdNotSupported = 0x07,
    ErrNotInitialized = 0x08,
    ErrHardwareFault = 0x09,
};

enum class SyncPinMode : std::uint8_t {
    Disable = 0x00,
    In = 0x01,
    OutStart = 0x02,
    OutEnd = 0x03,
    OutBoth = 0x04,
};

enum class SyncPinPolarity : std::uint8_t {
    IdleLow = 0x00,
    IdleHigh = 0x01,
};

// Value of the echoed-cmd byte in unsolicited reports.
inline constexpr std::uint8_t UNSOLICITED = 0x00;

struct StatusReport {
    std::uint8_t cmd;  // echoed request opcode; 0x00 = unsolicited
    std::uint8_t status;
    static StatusReport unpack(byte_span payload);
};

struct TextReport {
    std::uint8_t cmd;
    std::string text;
    static TextReport unpack(byte_span payload);
};

struct SyncTimeReport {
    std::uint64_t pc_timestamp_us;  // T1 echoed
    std::uint64_t mcu_rx_us;        // T2
    std::uint64_t mcu_tx_us;        // T3
    static SyncTimeReport unpack(byte_span payload);
};

struct TemperatureReport {
    std::uint64_t timestamp_us;
    std::int16_t raw_decidegrees;  // units of 0.1 degC
    double celsius() const { return raw_decidegrees / 10.0; }
    static TemperatureReport unpack(byte_span payload);
};

struct SequenceErrorReport {
    std::uint8_t expected_seq;
    std::uint8_t received_seq;
    static SequenceErrorReport unpack(byte_span payload);
};

struct SyncPinConfig {
    std::uint8_t pin;  // 1..5
    SyncPinMode mode;
    SyncPinPolarity polarity;
    // std::out_of_range unless pin is 1..5, mode a listed SyncPinMode and
    // polarity a listed SyncPinPolarity (contract 02 §6).
    bytes pack() const;
    static SyncPinConfig unpack(byte_span payload);
};

bytes pack_sync_time(std::uint64_t pc_timestamp_us);
// SET_PAYLOAD_CRC_TYPE payload: crc_type u8; std::out_of_range unless 0..3
// (contract 02 §2).
bytes pack_set_payload_crc_type(std::uint8_t crc_type);

// NTP-style clock math, all us (contract 02 §5). Returns {offset_us, rtt_us}
// where offset = device_clock - host_clock, computed with truncation toward
// zero: offset = ((T2-T1)+(T3-T4)) / 2, rtt = (T4-T1)-(T3-T2).
std::pair<std::int64_t, std::int64_t> sync_time_offset_rtt(std::int64_t t1, std::int64_t t2,
                                                           std::int64_t t3, std::int64_t t4);

// When a sample was taken, on the host clock host_now_us() reads: within
// ± uncertainty_us of `us`.
struct HostTime {
    std::int64_t us;
    std::int64_t uncertainty_us;
};
inline bool operator==(const HostTime& a, const HostTime& b) {
    return a.us == b.us && a.uncertainty_us == b.uncertainty_us;
}
inline bool operator!=(const HostTime& a, const HostTime& b) { return !(a == b); }

// A board's clock on the host's (contract 02 §5.1). A board has no crystal:
// its clock runs up to some hundred ppm off the host's, and not evenly. This
// takes the results of time syncs and gives each sample its host time, with
// how far that may be off. Exact integers. A device opened with
// TimeSyncMode::Auto keeps one by itself; this is the same thing alone.
class HostClock {
public:
    HostClock();
    // Take a time sync: at `host_us` the board's clock was `offset_us` ahead,
    // measured over a round trip of `rtt_us`. One that knows less than the
    // clock does already is left out; one whose offset moved further than any
    // clock drifts (over 1 %) starts the clock anew. std::invalid_argument, the
    // clock unchanged, for a value outside ±2^53.
    void synced(std::int64_t offset_us, std::int64_t rtt_us, std::int64_t host_us);
    // Forget every sync: the board's clock starts again.
    void restart();
    // The host time of the board's `device_us`; nullopt before the first sync,
    // and for a value no board's clock reaches (2^62 µs).
    std::optional<std::int64_t> to_host_us(std::uint64_t device_us) const;
    // The time of a sample the board stamped `device_us` and that is here at
    // `now_us`: never after `now_us`, never before the one given before on the
    // same `stream`. nullopt before the first sync, and for a time that cannot
    // be this clock's. std::invalid_argument for a `now_us` outside ±2^53.
    std::optional<HostTime> host_time(std::uint64_t device_us, std::int64_t now_us, std::uint8_t stream = 0);

private:
    depz_host_clock c_;
};

// Decode an ASCII device string, dropping trailing NUL/0xFF filler (contract
// 02 §4.1): every byte >= 0x80 becomes U+FFFD (UTF-8 "\xEF\xBF\xBD"); an
// embedded 0x00 before the filler is kept as a character.
std::string strip_device_string(byte_span raw);

}  // namespace depz
