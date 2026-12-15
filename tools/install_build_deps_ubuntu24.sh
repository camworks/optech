#!/usr/bin/env bash
# Install Ubuntu 24.04 build dependencies for the optech-hkg-dev x86_64 SCons build.
# Run from the repository root: bash tools/install_build_deps_ubuntu24.sh

set -euo pipefail

if [[ "$( . /etc/os-release && echo "${VERSION_ID:-}" )" != "24.04" ]]; then
  echo "This script targets Ubuntu 24.04. Detected:"
  . /etc/os-release
  echo "${PRETTY_NAME:-unknown}"
  exit 1
fi

if [[ "$(uname -m)" != "x86_64" ]]; then
  echo "This script targets x86_64 Codespaces/Linux builds, not Android/EON/TICI device builds."
  exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
  echo "sudo is required to install system packages."
  exit 1
fi

sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  build-essential clang llvm lld scons pkg-config git cmake ninja-build \
  python3 python3-dev python3-pip python3-venv python3-setuptools python3-wheel \
  python3-numpy python3-cython python3-cryptodome \
  capnproto libcapnp-dev libzmq3-dev libusb-1.0-0-dev \
  libssl-dev libcurl4-openssl-dev libbz2-dev zlib1g-dev libjpeg-dev \
  libavcodec-dev libavformat-dev libavutil-dev libswscale-dev libswresample-dev \
  libsystemd-dev \
  qtbase5-dev qtbase5-dev-tools qt5-qmake qtdeclarative5-dev \
  qtmultimedia5-dev qtlocation5-dev qtpositioning5-dev qtquickcontrols2-5-dev \
  qttools5-dev-tools libqt5svg5-dev \
  libgl1-mesa-dev libegl1-mesa-dev libgles2-mesa-dev ocl-icd-opencl-dev opencl-headers

echo
echo "Checking key development packages..."
for package in libavcodec libavformat libavutil libswscale libswresample libsystemd libzmq libusb-1.0 capnp; do
  if pkg-config --exists "$package"; then
    printf '  OK %-16s %s\n' "$package" "$(pkg-config --modversion "$package")"
  else
    printf '  MISSING %s (pkg-config metadata not found)\n' "$package"
  fi
done

for header in \
  /usr/include/x86_64-linux-gnu/libavcodec/avcodec.h \
  /usr/include/systemd/sd-journal.h; do
  if [[ -f "$header" ]]; then
    echo "  OK $header"
  else
    echo "  MISSING $header"
  fi
done

echo
echo "System dependencies installed. From the repository root, run:"
echo "  scons -j2"
echo
echo "Note: this installs host build dependencies only. It does not install or build"
echo "the vehicle/device runtime, Android SDK/NDK, SNPE, or Panda firmware toolchain."
