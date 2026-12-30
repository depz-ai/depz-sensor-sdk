#!/usr/bin/env python3

# Copyright 2026 DEPZ
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in
# all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
# THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
# THE SOFTWARE.


r"""
Give each camera frame the IMU samples taken since the frame before it.

    ros2 run depz_sensors camera_imu_listener.py --ros-args \
        -p image:=/varius_0/left/image_rect -p imu:=/depz/bno086_xxxx/imu

The images of depz_camera (the DEPZ camera's ROS 2 driver) and the samples of
depz_sensors are on one clock, the computer's time of day: an image is stamped
with the middle of its exposure, an IMU sample with the moment the board took
it. Both drivers must run on the same computer, or on computers whose clocks
are kept together (PTP, chrony).

A constant offset between the two, up to some milliseconds, stays: the IMU's own
filter delay and what is left of either driver's error. It is not calibrated
here; a visual-inertial program estimates it.
"""

from collections import deque
import signal

import rclpy
from rclpy.executors import ExternalShutdownException
from rclpy.node import Node
from rclpy.qos import qos_profile_sensor_data, QoSProfile, ReliabilityPolicy
from sensor_msgs.msg import Image, Imu


def ns(msg):
    return msg.header.stamp.sec * 1_000_000_000 + msg.header.stamp.nanosec


class CameraImuListener(Node):

    def __init__(self):
        super().__init__('depz_camera_imu_listener')
        image = self.declare_parameter('image', '/camera/left/image_rect').value
        imu = self.declare_parameter('imu', '/depz/imu').value
        # Not matched yet: the samples wait for the image, which takes longer to arrive.
        self.images: deque[int] = deque(maxlen=100)
        self.samples: deque[Imu] = deque(maxlen=4000)
        self.create_subscription(Image, image, self.on_image, qos_profile_sensor_data)
        # A deeper queue than an image's: samples come by the hundred while one is taken in.
        many = QoSProfile(depth=200, reliability=ReliabilityPolicy.BEST_EFFORT)
        self.create_subscription(Imu, imu, self.on_imu, many)
        self.get_logger().info(f'listening on {image} and {imu}')

    def on_image(self, msg: Image):
        self.images.append(ns(msg))
        self.match()

    def on_imu(self, msg: Imu):
        self.samples.append(msg)
        self.match()

    def match(self):
        # A frame is complete once a sample taken after it has arrived.
        while self.images and self.samples and ns(self.samples[-1]) > self.images[0]:
            at = self.images.popleft()
            since = []
            while ns(self.samples[0]) <= at:
                since.append(self.samples.popleft())
            line = f'frame at {at / 1e9:.6f}: {len(since)} IMU samples'
            if since:
                w = since[-1].angular_velocity
                line += (f', the last {(at - ns(since[-1])) / 1e6:.2f} ms before it: '
                         f'gyro {w.x:.3f} {w.y:.3f} {w.z:.3f} rad/s')
            self.get_logger().info(line)


def main():
    rclpy.init()
    node = CameraImuListener()
    try:
        rclpy.spin(node)
    except (KeyboardInterrupt, ExternalShutdownException):
        pass  # Ctrl+C: which of the two comes depends on how the program was started
    finally:
        # A second Ctrl+C must not break the clean-up: in a terminal `ros2 launch`
        # passes on the one the program got from the keyboard already.
        signal.signal(signal.SIGINT, signal.SIG_IGN)
        node.destroy_node()
        rclpy.try_shutdown()


if __name__ == '__main__':
    main()
