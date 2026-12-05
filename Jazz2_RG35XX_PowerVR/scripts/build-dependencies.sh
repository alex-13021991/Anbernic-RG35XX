#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/fetch-dependencies.sh
echo "OpenAL, Vorbis, Ogg, mpg123 and zlib: target SDK. libopenmpt: compiled by upstream CMake from included source."
