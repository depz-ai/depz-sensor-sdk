//! The live device layer (contract 07): a connection with its reader thread, requests and replies,
//! streams, events, time sync, `.depzrec` record / replay, and one class per sensor family.
//!
//! Every device runs on a [`Link`] — the board's USB serial port ([`SerialPortLink`], over the
//! `serialport` crate), a replay of a capture ([`ReplayLink`]), a recording wrapper
//! ([`RecordingLink`]), or a byte pipe of the host's own — so every layer above the port is testable
//! without hardware. [`open_device`] finds, probes and opens a port as its sensor class (contract 02
//! §4.3–4.4; [`OpenOptions`] says which board, [`list_depz_devices`] lists them); [`open_on_link`]
//! probes a link that cannot be reopened and continues it as its sensor class.

mod bno055;
mod bno086;
pub(crate) mod device;
mod driver_slot;
mod error;
pub(crate) mod host_time;
mod link;
#[cfg(target_os = "linux")]
mod midi;
#[doc(hidden)]
pub mod midi_codec;
mod open;
mod serial;
mod sr04;
mod stream;
mod tmf8829;
mod vl53l4cd;
mod vl53l7;
mod vl53l8;
mod vl53lx;

pub use crate::protocol::host_clock::HostTime;
pub use bno055::{Bno055Device, Bno055Sample, Bno055SystemStatus};
pub use bno086::{Bno086Device, RATE_HIGH_FACTOR, RATE_LOW_FACTOR};
pub use device::{
    expect_report, expect_text, host_now_us, DepzDevice, DeviceEvent, LinkStats, TimeSync,
    TimeSyncMode, DEFAULT_TIMEOUT,
};
pub use error::{DepzError, Result};
pub use link::{Link, RecordingLink, ReplayLink, RECORDING_SCHEMA};
pub use open::{
    attach_sensor_class, list_depz_devices, open_device, open_on_link, open_on_link_with,
    probe_port, AnyDevice, DeviceInfo, LinkOptions, OpenOptions,
};
pub use serial::{
    by_serial, find_port, list_depz_ports, list_serial_ports, SerialPortInfo, SerialPortLink,
    DEFAULT_BAUD_RATE,
};
pub use sr04::{Sr04Device, Sr04Measurement};
pub(crate) use stream::{call_guarded, deadline_after};
pub use stream::{Hook, Stream, Subscription};
pub use tmf8829::{Tmf8829AppliedConfig, Tmf8829Device, Tmf8829InitResult, Tmf8829Options};
pub use vl53l4cd::{Vl53l4Measurement, Vl53l4cdDevice};
// The value types a user meets through the device API; their ST ULD port modules are crate-private.
pub use crate::vl53l4::driver::DetectionThresholds;
pub use crate::vl53l8::advanced::DetectionThreshold;
pub use crate::vl53l8::driver::{Vl53l8CnhSetup, Vl53l8Frame, Vl53l8Motion};
pub use crate::vl53lx::bare::HistogramBinData;
pub use crate::vl53lx::driver::{ExtraValue, Thresholds, Vl53lxRange, Vl53lxTarget};
pub use vl53l7::{Vl53l5cxDevice, Vl53l7chDevice, Vl53l7cxDevice};
pub use vl53l8::{
    max_ranging_frequency_hz as vl53l8_max_ranging_frequency_hz, BridgeUld, Vl53l8chDevice,
    Vl53l8cxDevice, MIN_RANGING_FREQUENCY_HZ as VL53L8_MIN_RANGING_FREQUENCY_HZ,
};
pub use vl53lx::{
    Vl53l0xDevice, Vl53l1cbDevice, Vl53l1cxDevice, Vl53l3cxDevice, Vl53l4cxDevice, Vl53lxDevice,
    Vl53lxMeasurement, Vl53lxProductInfo, PLOTTABLE_STATUSES,
};
