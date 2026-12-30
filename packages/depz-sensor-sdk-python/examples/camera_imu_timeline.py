"""A DEPZ camera and a DEPZ IMU on one timeline: for every camera frame, the IMU
samples since the frame before, up to the middle of its exposure.

    pip install depz-sensor-sdk "depz-camera-sdk[cpu]"
    python camera_imu_timeline.py [IMU port]

Both SDKs give times on the same clock of the computer, so they compare as they are:

    IMU sample   host_time.us              microseconds
    frame        timing.mid_exposure_ns    nanoseconds; also each row's exposure

That clock is CLOCK_MONOTONIC on Linux (camera: "linux_monotonic"),
QueryPerformanceCounter on Windows ("windows_qpc"), mach_absolute_time on macOS
("macos_mach"). It is no time of day. In Python time.perf_counter_ns() reads it.

What stays: a constant offset between the camera and the IMU, up to some
milliseconds — the IMU's own filter delay, what is left of either SDK's error.
It is NOT calibrated here. A visual-inertial program estimates it (the "td" of
VINS, Kalibr's time offset), and it does not drift, because neither clock does.
"""

import sys
from collections.abc import Iterable, Iterator
from typing import Any

from depz_sensor_sdk import DepzError, open_device
from depz_sensor_sdk.bno086 import Bno086, SensorId


def with_imu(frames: Iterable[Any], reports: Iterable[Any]) -> Iterator[tuple[Any, int, list[Any]]]:
    """Yields (frame, its mid-exposure in µs, the IMU reports since the last frame)."""
    timed = (rep for rep in reports if rep.host_time is not None)  # None: no sync yet, or time_sync="manual"
    ahead = next(timed, None)
    for frame in frames:
        if frame.timing is None:
            continue
        t = frame.timing.mid_exposure_ns // 1000
        since = []
        while ahead is not None and ahead.host_time.us <= t:
            since.append(ahead)
            ahead = next(timed, None)  # waits: the samples of the exposure may still be on their way
        if ahead is None:
            return  # the IMU's stream ended
        yield frame, t, since


def grabbed(source: Any) -> Iterator[Any]:
    while True:
        frame = source.grab(timeout=1.0)
        if frame is not None:
            yield frame


def main() -> None:
    try:
        from depz_camera_sdk import CameraSource, find_camera  # type: ignore[import-not-found]
    except ImportError:
        sys.exit('this example needs the camera SDK: pip install "depz-camera-sdk[cpu]"')
    try:
        imu = open_device(sys.argv[1] if len(sys.argv) > 1 else None)
    except DepzError as e:
        sys.exit(f"open: {e}")
    with imu:
        if not isinstance(imu, Bno086):
            sys.exit(f"open: found a {type(imu).__name__}, not a BNO086: pass the port of a BNO086")
        camera = CameraSource(find_camera())
        camera.open()
        try:
            reports = imu.reports(4000, where=lambda r: r.sensor_id == SensorId.GYROSCOPE)
            imu.enable(SensorId.GYROSCOPE, hz=200)
            for frame, t, samples in with_imu(grabbed(camera), reports):
                off = frame.timing.timestamp_uncertainty_ns / 1000
                line = f"frame at {t / 1e6:.6f} s ±{off:.0f} µs: {len(samples)} IMU samples"
                if samples:
                    last = samples[-1]
                    line += (f", the last {t - last.host_time.us} µs before it (±{last.host_time.uncertainty_us} µs), "
                             f"rad/s {last.x:+.3f} {last.y:+.3f} {last.z:+.3f}")
                print(line)
        except KeyboardInterrupt:
            pass
        finally:
            camera.close()


if __name__ == "__main__":
    main()
