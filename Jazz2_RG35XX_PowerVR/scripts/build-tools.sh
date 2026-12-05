#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .work/host-zlib
tar -xf dependencies/downloads/zlib-1.3.tar.gz -C .work/host-zlib --strip-components=1
HOST_ZLIB="${HOST_ZLIB:-/usr/lib/x86_64-linux-gnu/libz.so.1}"
cmake -S sources/jazz2-native -B .work/host-tools \
 -DCMAKE_BUILD_TYPE=Release -DNCINE_BUILD_GAME=OFF \
 -DNCINE_BUILD_ASSET_PACKER=ON -DNCINE_BUILD_SHADER_COMPILER=OFF \
 -DNCINE_DOWNLOAD_DEPENDENCIES=OFF -DNCINE_WITH_BACKWARD=OFF \
 -DZLIB_INCLUDE_DIR="$PWD/.work/host-zlib" -DZLIB_LIBRARY="$HOST_ZLIB"
cmake --build .work/host-tools -j"${JOBS:-6}"
