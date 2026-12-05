#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
sha256sum -c dependencies/SHA256SUMS
test -f sources/jazz2-native/CMakeLists.txt
echo "Pinned upstream snapshot and original source tree are included. See UPSTREAM.md."
