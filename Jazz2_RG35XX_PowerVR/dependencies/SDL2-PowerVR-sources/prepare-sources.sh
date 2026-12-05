#!/usr/bin/env bash

set -euo pipefail

P="$(cd "$(dirname "$0")/.." && pwd)"

VERSION="$(cat "$P/SDL2_VERSION")"

NAME="SDL2-$VERSION"
ARCHIVE="$P/downloads/$NAME.tar.gz"
SOURCE="$P/sources/$NAME"

URL="https://github.com/libsdl-org/SDL/releases/download/release-$VERSION/$NAME.tar.gz"

mkdir -p "$P/downloads" "$P/sources"

if [ -e "$SOURCE" ]; then
    echo "ERROR: Source directory already exists:"
    echo "$SOURCE"
    exit 1
fi

if [ ! -f "$ARCHIVE" ]; then
    curl -fL --retry 3 "$URL" \
        -o "$ARCHIVE.part"

    mv "$ARCHIVE.part" "$ARCHIVE"
fi

EXPECTED="$(awk 'NR==1 {print $1}' \
    "$P/docs/upstream-sha256.txt")"

[[ "$EXPECTED" =~ ^[0-9a-fA-F]{64}$ ]]

printf '%s  %s\n' "$EXPECTED" "$ARCHIVE" \
    | sha256sum -c -

TMP="$(mktemp -d "$P/sources/.prepare.XXXXXX")"

trap 'rm -rf -- "$TMP"' EXIT

tar -xzf "$ARCHIVE" -C "$TMP"

test -f "$TMP/$NAME/CMakeLists.txt"

for PATCH in \
    0001-powervr-direct-egl.patch \
    0002-rg35xx-rumble.patch \
    0003-rg35xx-controls.patch
do
    echo "=== Applying $PATCH ==="

    patch --batch --forward --fuzz=0 \
        -d "$TMP/$NAME" -p1 \
        < "$P/patches/$PATCH"
done

cmp "$P/backend/SDL_powervrvideo.c" \
    "$TMP/$NAME/src/video/powervr/SDL_powervrvideo.c"

mv -T "$TMP/$NAME" "$SOURCE"

echo "=== SOURCE PREPARATION COMPLETED ==="
echo "$SOURCE"
echo "All patches applied successfully."
echo "Backend verification: OK"
