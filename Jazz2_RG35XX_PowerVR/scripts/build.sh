#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
P="$PWD"
SDK="${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}"
SDL="$P/dependencies/SDL2-PowerVR"
test -d .work/engine || bash scripts/prepare-sources.sh
test -f "$SDL/lib/libSDL2.so" || bash scripts/build-dependencies.sh
cmake -S .work/engine -B .work/build \
 -DCMAKE_TOOLCHAIN_FILE="$SDK/share/buildroot/toolchainfile.cmake" \
 -DCMAKE_BUILD_TYPE=Release -DNCINE_PREFERRED_BACKEND=SDL2 \
 -DNCINE_PREFERRED_RHI=OpenGL -DNCINE_RHI_GL_PROFILE=ES2 \
 -DNCINE_BUILD_GAME=ON -DNCINE_BUILD_LIBRETRO=OFF \
 -DSDL2_INCLUDE_DIR="$SDL/include/SDL2" -DSDL2_LIBRARY="$SDL/lib/libSDL2.so" \
 -DSDL2_LIBRARY_TEMP="$SDL/lib/libSDL2.so" \
 -DCMAKE_C_FLAGS='-mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard' \
 -DCMAKE_CXX_FLAGS='-mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard -DRG35XX_POWERVR=1' \
 -DCMAKE_BUILD_RPATH='$ORIGIN/lib' -DCMAKE_INSTALL_RPATH='$ORIGIN/lib' \
 -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
 -DFETCHCONTENT_SOURCE_DIR_LIBOPENMPTGIT="$P/dependencies/build/openmpt" \
 -DNCINE_WITH_BACKWARD=OFF
cmake --build .work/build -j"${JOBS:-6}"
