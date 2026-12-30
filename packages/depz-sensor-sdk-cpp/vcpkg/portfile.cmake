# vcpkg port for depz-sensor-sdk-cpp.
#
# Sources come from the public mirror (depz-ai/depz-sensor-sdk), tag v${VERSION}
# — the same tag/tarball as the C SDK, so both ports share one SHA512.
# On release (docs/RELEASING.md): run sync-mirror for the new version first,
# then refresh SHA512 with the hash of the new mirror tarball:
#   curl -fsSL https://github.com/depz-ai/depz-sensor-sdk/archive/refs/tags/v<X.Y.Z>.tar.gz | sha512sum
vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO depz-ai/depz-sensor-sdk
    REF "v${VERSION}"
    SHA512 cc4c71b0e9a44460f4c24d8619f8a7d2d1c92ad1ae6b466a7502af2f31ee93088693d1248cb258be0ec26f55f4761ace779da2777bfdeb5212db44dbb460d4f9
    HEAD_REF main
)

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}/packages/depz-sensor-sdk-cpp"
    OPTIONS
        -DDEPZ_SENSOR_SDK_CPP_BUILD_TESTS=OFF
)

vcpkg_cmake_install()

# Move the CMake config package into vcpkg's expected share/<port> location.
vcpkg_cmake_config_fixup(
    PACKAGE_NAME depz-sensor-sdk-cpp
    CONFIG_PATH lib/cmake/depz-sensor-sdk-cpp
)

# Static-only library: no headers or CMake files belong in the debug tree.
file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")
file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/share")

vcpkg_install_copyright(FILE_LIST
    "${SOURCE_PATH}/packages/depz-sensor-sdk-cpp/LICENSE"
    # the ST VL53L5 / L7 / L8 driver code ported into the library (BSD-3-Clause)
    "${SOURCE_PATH}/packages/depz-sensor-sdk-cpp/licenses/vl53l8/LICENSE-BSD-3-Clause.txt")
