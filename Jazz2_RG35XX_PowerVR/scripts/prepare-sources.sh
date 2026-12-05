#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .work
if test -e .work/engine; then
 echo "Working sources already exist. Use a clean checkout for a clean build." >&2
 exit 1
fi
cp -a sources/jazz2-native .work/engine
while IFS= read -r patch; do
 test -z "$patch" && continue
 patch --batch --fuzz=0 -d .work/engine -p1 < "patches/$patch"
done < patches/series
python3 scripts/msgfmt.py .work/engine/Content/Translations/ru.po
