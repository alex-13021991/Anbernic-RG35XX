#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
sha256sum -c dependencies/SHA256SUMS
mkdir -p dependencies/SDL2-PowerVR dependencies/build/openmpt
unzip -oq dependencies/downloads/SDL2-PowerVR-SDK-0.1.0.zip -d dependencies/SDL2-PowerVR
echo '2fc0e5600155ac4f5ba0508eb2bceaeaaef990ea21843e9ed5740222baa7cb4d  dependencies/SDL2-PowerVR/lib/libSDL2-2.0.so.0' | sha256sum -c -
tar -xf dependencies/downloads/libopenmpt-0.7.1.tar.gz -C dependencies/build/openmpt --strip-components=1
