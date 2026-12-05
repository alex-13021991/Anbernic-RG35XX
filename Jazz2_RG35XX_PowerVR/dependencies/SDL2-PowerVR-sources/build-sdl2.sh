#!/usr/bin/env bash

set -euo pipefail

P="$(cd "$(dirname "$0")/.." && pwd)"

SDK="${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}"

S="$P/sources/SDL2-2.28.4"
B="$P/build/arm-powervr"
D="$P/dist"
T="$SDK/share/buildroot/toolchainfile.cmake"

mkdir -p "$B" "$D" "$P/logs"

test -f "$T"
test -f "$S/CMakeLists.txt"

cmp "$P/backend/SDL_powervrvideo.c" \
    "$S/src/video/powervr/SDL_powervrvideo.c"

export PATH="$SDK/bin:$PATH"

FLAGS="-mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard"

cmake -S "$S" -B "$B" \
    -DCMAKE_TOOLCHAIN_FILE="$T" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$D" \
    -DCMAKE_C_FLAGS="$FLAGS" \
    -DCMAKE_CXX_FLAGS="$FLAGS" \
    -DSDL_SHARED=ON \
    -DSDL_STATIC=OFF \
    -DSDL_TEST=OFF \
    -DSDL_TESTS=OFF \
    -DSDL_POWERVR=ON \
    -DSDL_VIDEO=ON \
    -DSDL_OPENGL=OFF \
    -DSDL_OPENGLES=ON \
    -DSDL_X11=OFF \
    -DSDL_WAYLAND=OFF \
    -DSDL_KMSDRM=OFF \
    -DSDL_RPI=OFF \
    -DSDL_VIVANTE=OFF \
    -DSDL_DIRECTFB=OFF \
    -DSDL_OFFSCREEN=OFF \
    -DSDL_VULKAN=OFF \
    -DSDL_AUDIO=ON \
    -DSDL_ALSA=ON \
    -DSDL_PULSEAUDIO=OFF \
    -DSDL_PIPEWIRE=OFF \
    -DSDL_JOYSTICK=ON \
    -DSDL_HAPTIC=ON \
    2>&1 | tee "$P/logs/configure.log"

cmake --build "$B" --parallel "$(nproc)" \
    2>&1 | tee "$P/logs/build.log"

cmake --install "$B" \
    2>&1 | tee "$P/logs/install.log"

echo "=== BUILD COMPLETED ==="

find "$D" -name 'libSDL2*.so*' -ls
