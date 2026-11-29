#!/bin/sh
# Download a pinned MKVToolNix AppImage, extract mkvmerge/mkvpropedit and copy
# their complete shared-library closure so the final AppImage does not depend
# on the host's MKVToolNix installation.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
BUILD_DIR="$ROOT/build/appimage"
DOWNLOAD_DIR="$BUILD_DIR/downloads"
EXTRACT_DIR="$BUILD_DIR/mkvtoolnix-extract"
OUT_DIR="$BUILD_DIR/mkvtoolnix"

VERSION="${MKVTOOLNIX_VERSION:-104.0}"
URL="${MKVTOOLNIX_URL:-https://mkvtoolnix.download/appimage/MKVToolNix_GUI-${VERSION}-x86_64.AppImage}"
SHA256="${MKVTOOLNIX_SHA256:-17bb380878322e33fa4a80a8f7129c7ddbdc51769ac5e856f22a7c8fb4229a6a}"

mkdir -p "$DOWNLOAD_DIR" "$OUT_DIR"
APPIMAGE="$DOWNLOAD_DIR/MKVToolNix_GUI-${VERSION}-x86_64.AppImage"

if [ ! -f "$APPIMAGE" ]; then
    echo "Downloading MKVToolNix $VERSION..."
    curl -fL --retry 3 --retry-delay 2 -o "$APPIMAGE" "$URL"
fi

echo "$SHA256  $APPIMAGE" | sha256sum -c -
chmod +x "$APPIMAGE"

rm -rf "$EXTRACT_DIR"
mkdir -p "$EXTRACT_DIR"
echo "Extracting MKVToolNix $VERSION..."
(cd "$EXTRACT_DIR" && "$APPIMAGE" --appimage-extract >/dev/null)
EXTRACTED="$EXTRACT_DIR/squashfs-root"

for tool in mkvmerge mkvpropedit; do
    if [ ! -x "$EXTRACTED/usr/bin/$tool" ]; then
        echo "ERROR: $tool not found in the MKVToolNix AppImage" >&2
        exit 1
    fi
    cp "$EXTRACTED/usr/bin/$tool" "$OUT_DIR/$tool"
    chmod +x "$OUT_DIR/$tool"
done

rm -rf "$OUT_DIR/lib"
mkdir -p "$OUT_DIR/lib"
python3 "$ROOT/packaging/AppImage/collect-libs.py" \
    --search-dir "$EXTRACTED/usr/lib" \
    --search-dir "$EXTRACTED/usr/lib/x86_64-linux-gnu" \
    --dest "$OUT_DIR/lib" \
    "$OUT_DIR/mkvmerge" "$OUT_DIR/mkvpropedit"

cp "$ROOT/Resources/Tools/Linux/LICENSE" "$OUT_DIR/LICENSE"
cat > "$OUT_DIR/README.md" <<EOF
MKVToolNix $VERSION
===================

This directory contains mkvmerge and mkvpropedit from the official
MKVToolNix $VERSION AppImage (https://mkvtoolnix.download/appimage/),
together with their complete shared-library closure in lib/.

License: GPL-2.0-or-later. See LICENSE.
EOF

echo "Checking MKVToolNix binaries without host libraries..."
if ! env -i LD_LIBRARY_PATH="$OUT_DIR/lib" "$OUT_DIR/mkvmerge" -V >/dev/null; then
    echo "ERROR: mkvmerge does not run with its bundled libraries" >&2
    exit 1
fi
if ! env -i LD_LIBRARY_PATH="$OUT_DIR/lib" "$OUT_DIR/mkvpropedit" -V >/dev/null; then
    echo "ERROR: mkvpropedit does not run with its bundled libraries" >&2
    exit 1
fi

env -i LD_LIBRARY_PATH="$OUT_DIR/lib" "$OUT_DIR/mkvmerge" -V | sed -n '1p'
env -i LD_LIBRARY_PATH="$OUT_DIR/lib" "$OUT_DIR/mkvpropedit" -V | sed -n '1p'

if [ "${KEEP_MKVTOOLNIX_EXTRACT:-0}" != "1" ]; then
    rm -rf "$EXTRACT_DIR"
fi

echo "MKVToolNix $VERSION staged at $OUT_DIR"
du -sh "$OUT_DIR"
