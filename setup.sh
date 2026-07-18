#!/usr/bin/env bash
#
# setup.sh — install the system dependencies needed to build C++ Tetris.
#
# raylib is fetched & compiled by CMake (see CMakeLists.txt), but on Linux it
# links against system windowing/graphics/audio libraries that must be present
# as "-dev"/"-devel" packages. macOS gets these from Apple's frameworks via the
# Xcode Command Line Tools instead. Windows is handled separately (see README).
#
# Usage:  ./setup.sh
# Safe to re-run; package managers skip already-installed packages.

set -euo pipefail   # exit on error, unset var, or failed pipe — fail loudly

# --- macOS ------------------------------------------------------------------
if [[ "$(uname)" == "Darwin" ]]; then
  echo "Detected macOS."

  # raylib uses Cocoa/OpenGL frameworks that come with the Xcode CLT.
  if ! xcode-select -p >/dev/null 2>&1; then
    echo "Installing Xcode Command Line Tools (a GUI prompt will appear)..."
    xcode-select --install
    echo "Re-run this script once the Xcode CLT install finishes."
    exit 0
  fi

  if ! command -v brew >/dev/null 2>&1; then
    echo "Homebrew not found. Install it from https://brew.sh, then re-run."
    exit 1
  fi

  brew install cmake
  echo "macOS setup complete."
  exit 0
fi

# --- Linux ------------------------------------------------------------------
# Detect the package manager and install the matching dev packages. Same set
# of libraries everywhere, just named differently per distro.
if command -v dnf >/dev/null 2>&1; then
  echo "Detected Fedora/RHEL (dnf)."
  sudo dnf install -y \
    cmake gcc-c++ make \
    alsa-lib-devel mesa-libGL-devel libX11-devel libXrandr-devel \
    libXi-devel libXcursor-devel libXinerama-devel \
    wayland-devel libxkbcommon-devel

elif command -v apt >/dev/null 2>&1; then
  echo "Detected Debian/Ubuntu (apt)."
  sudo apt update
  sudo apt install -y \
    build-essential cmake \
    libasound2-dev libgl1-mesa-dev libx11-dev libxrandr-dev \
    libxi-dev libxcursor-dev libxinerama-dev \
    libwayland-dev libxkbcommon-dev

elif command -v pacman >/dev/null 2>&1; then
  echo "Detected Arch (pacman)."
  sudo pacman -S --needed --noconfirm \
    base-devel cmake \
    alsa-lib mesa libx11 libxrandr libxi libxcursor libxinerama \
    wayland libxkbcommon

else
  echo "No supported package manager found (dnf/apt/pacman)."
  echo "Install these manually: a C++ compiler, cmake, and the X11/GL/ALSA/Wayland dev packages."
  exit 1
fi

echo "Linux setup complete. Next: cmake -B build && cmake --build build"
