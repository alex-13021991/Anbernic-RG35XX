#!/usr/bin/env bash
set -euo pipefail
P=$(cd "$(dirname "$0")/.." && pwd)
B=${CPU_PORT:-"$P/../Jazz2_RG35XX"}
G=${GPU_PORT:-"$P/../Jazz2_RG35XX_PowerVR"}
SDK=${SDK:-"$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot"}
S="$P/.work/src"
SDL="$P/.work/sdl"
MPT="$P/.work/openmpt"
if [[ ! -e "$S/CMakeLists.txt" ]]; then
    mkdir -p "$P/.work"
    stage=$(mktemp -d "$P/.work/source.XXXXXX")
    tar xf "$B/vendor/jazz2-native-b8cba705.tar.gz" -C "$stage"
    (
        cd "$stage"
        export GIT_CEILING_DIRECTORIES="$P/.work"
        for patch in "$B"/patches/{miyoo,rg35xx}/*.patch; do git apply "$patch"; done
        cp "$B"/platform/*.h Sources/nCine/Backends/
        git apply "$P/patches/hybrid.patch"
    )
    mv "$stage" "$S"
fi
if [[ ! -e "$SDL/lib/libSDL2.so" ]]; then
    mkdir -p "$SDL"
    unzip -oq "$G/dependencies/downloads/SDL2-PowerVR-SDK-0.1.0.zip" -d "$SDL"
fi
if [[ ! -f "$MPT/libopenmpt/libopenmpt.h" ]]; then
    mkdir -p "$MPT"
    tar xf "$G/dependencies/downloads/libopenmpt-0.7.1.tar.gz" --strip-components=1 -C "$MPT"
fi
if ! grep -q '^target_link_libraries(jazz2 PRIVATE GLESv2)' "$S/CMakeLists.txt"; then
    printf '\ntarget_link_libraries(jazz2 PRIVATE GLESv2)\n' >> "$S/CMakeLists.txt"
fi
cp "$P/platform/RgPowerVrPresent.h" "$S/Sources/nCine/Backends/"
CPU="-marm -mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard"
DEFS="-DJAZZ2_RG35XX -DJAZZ2_LOGICAL_WIDTH=304 -DJAZZ2_LOGICAL_HEIGHT=228 -I$S/Sources/nCine/Backends -I$SDL/include/SDL2"
cmake -S "$S" -B "$P/.work/build" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$SDK/share/buildroot/toolchainfile.cmake" -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_FLAGS="$CPU $DEFS" -DCMAKE_CXX_FLAGS="$CPU $DEFS" \
    -DCMAKE_C_FLAGS_RELEASE="-O2 -DNDEBUG" -DCMAKE_CXX_FLAGS_RELEASE="-O2 -DNDEBUG" \
    -DJAZZ2_RG35XX=ON -DNCINE_OVERRIDE_CONTENT_PATH=Content/ \
    -DNCINE_PREFERRED_RHI=Software -DNCINE_PREFERRED_BACKEND=SDL2 -DNCINE_RHI_USE_FB16=ON \
    -DSDL2_INCLUDE_DIR="$SDL/include/SDL2" -DSDL2_LIBRARY="$SDL/lib/libSDL2.so" -DSDL2_LIBRARY_TEMP="$SDL/lib/libSDL2.so" \
    -DNCINE_WITH_AUDIO=ON -DNCINE_WITH_VORBIS=OFF -DNCINE_WITH_OPENMPT=ON -DNCINE_COMPILE_OPENMPT=ON \
    -DFETCHCONTENT_SOURCE_DIR_LIBOPENMPTGIT="$MPT" -DNCINE_DOWNLOAD_DEPENDENCIES=OFF \
    -DWITH_MULTIPLAYER=OFF -DWITH_ONLINE_MULTIPLAYER=OFF -DCMAKE_DISABLE_FIND_PACKAGE_CURL=ON \
    -DNCINE_WITH_BACKWARD=OFF -DNCINE_LINKTIME_OPTIMIZATION=OFF -DDEATH_CPU_USE_IFUNC=OFF -DNCINE_VERSION_FROM_GIT=OFF \
    -DCMAKE_INSTALL_RPATH='$ORIGIN/lib' -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON
cmake --build "$P/.work/build" --target jazz2 --parallel "${JOBS:-8}"
