#!/bin/bash
set -euo pipefail
if test "$#" -lt 1; then
 echo "Usage: bash scripts/convert-resources.sh /path/to/original/game [output-directory]" >&2
 exit 2
fi
ORIGINALS="$(realpath "$1")"
OUTPUT="${2:-.work/private-content}"
cd "$(dirname "$0")/.."
test -f .work/host-tools/Utilities/AssetPacker/AssetPacker || bash scripts/build-tools.sh
test -d .work/engine || bash scripts/prepare-sources.sh
.work/host-tools/Utilities/AssetPacker/AssetPacker convert "$ORIGINALS" "$OUTPUT" \
 --target=console --content="$PWD/.work/engine/Content" \
 --originals-only --skip-non-episode-levels
.work/host-tools/Utilities/AssetPacker/AssetPacker verify-formats "$OUTPUT"
