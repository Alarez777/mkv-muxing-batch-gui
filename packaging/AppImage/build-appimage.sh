#!/bin/sh
# Build a Linux x86_64 AppImage using PyInstaller + uruntime (through the
# pkgforge appimagetool). For release builds run this on Ubuntu 22.04 (glibc
# 2.35) or with packaging/AppImage/Dockerfile.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
BUILD_DIR="$ROOT/build/appimage"
APPDIR="$BUILD_DIR/AppDir"
DIST="$ROOT/dist"
VENV="$BUILD_DIR/venv"
PYINSTALLER_DIST="$BUILD_DIR/pyinstaller-dist"
PYINSTALLER_WORK="$BUILD_DIR/pyinstaller-work"
APPIMAGETOOL="$BUILD_DIR/appimagetool"
APPIMAGETOOL_URL="https://github.com/pkgforge-dev/appimagetool/releases/download/0.7.1/appimagetool-full-x86_64-linux"
APPIMAGETOOL_SHA256="072f5650fd6bc480f33598cddb1ac96a4676f41bb3f38cdef88d381ab1916d10"
PYTHON_VERSION="${PYTHON_VERSION:-3.14.10}"

mkdir -p "$BUILD_DIR" "$DIST"
export UV_PYTHON_INSTALL_DIR="$BUILD_DIR/python"
export UV_CACHE_DIR="$BUILD_DIR/uv-cache"
export UV_LINK_MODE=copy

if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
fi
echo "Build host: ${PRETTY_NAME:-unknown}"

GLIBC_VERSION=$(ldd --version | head -n 1 | sed 's/.* //')
GLIBC_MAJOR=${GLIBC_VERSION%%.*}
GLIBC_REST=${GLIBC_VERSION#*.}
GLIBC_MINOR=${GLIBC_REST%%.*}
if [ "$GLIBC_MAJOR" -gt 2 ] || { [ "$GLIBC_MAJOR" -eq 2 ] && [ "$GLIBC_MINOR" -gt 35 ]; }; then
    echo "WARNING: building on glibc $GLIBC_VERSION; the AppImage will require glibc > 2.35." >&2
    echo "         Use the Docker image described in packaging/AppImage/README.md for releases." >&2
fi

# 1. Reproducible Python environment (CPython 3.14 + PySide6 6.12)
if ! command -v uv >/dev/null 2>&1; then
    echo "ERROR: uv is required. Install uv or use the Docker image." >&2
    exit 1
fi
REQ_FILE="$ROOT/packaging/linux-requirements.txt"
REQ_HASH=$(sha256sum "$REQ_FILE" | cut -d' ' -f1)
STAMP="$VENV/.requirements.sha256"
RECREATE_VENV=0
if [ ! -x "$VENV/bin/python" ]; then
    RECREATE_VENV=1
elif ! "$VENV/bin/python" -c 'import sys; raise SystemExit(0 if sys.version_info[:2] == (3, 14) else 1)' >/dev/null 2>&1; then
    RECREATE_VENV=1
elif [ ! -f "$STAMP" ] || [ "$(cat "$STAMP")" != "$REQ_HASH" ]; then
    RECREATE_VENV=1
fi
if [ "$RECREATE_VENV" = 1 ]; then
    rm -rf "$VENV"
    uv venv --python "$PYTHON_VERSION" "$VENV"
    uv pip install --python "$VENV/bin/python" -r "$REQ_FILE"
    echo "$REQ_HASH" > "$STAMP"
fi
"$VENV/bin/python" -V

# 2. PyInstaller onedir build
rm -rf "$PYINSTALLER_DIST" "$PYINSTALLER_WORK" "$APPDIR"
"$VENV/bin/pyinstaller" --noconfirm --clean \
    --distpath "$PYINSTALLER_DIST" \
    --workpath "$PYINSTALLER_WORK" \
    "$ROOT/packaging/AppImage/mkv-muxing-batch-gui.spec"

# 3. Self-contained MKVToolNix
"$ROOT/packaging/AppImage/fetch-mkvtoolnix.sh"

# 4. AppDir layout
mkdir -p "$APPDIR/usr/bin"
cp -a "$PYINSTALLER_DIST/mkv-muxing-batch-gui/." "$APPDIR/usr/bin/"

# Windows-only resources are not used on Linux.
rm -rf "$APPDIR/usr/bin/Resources/DLL"
rm -rf "$APPDIR/usr/bin/Resources/Tools/Windows32"
rm -rf "$APPDIR/usr/bin/Resources/Tools/Windows64"
rm -rf "$APPDIR/usr/bin/Resources/Tools/Other Systems"

# Replace the old bundled Linux tools with the complete MKVToolNix set.
rm -rf "$APPDIR/usr/bin/Resources/Tools/Linux"
mkdir -p "$APPDIR/usr/bin/Resources/Tools/Linux"
cp -a "$BUILD_DIR/mkvtoolnix/." "$APPDIR/usr/bin/Resources/Tools/Linux/"
chmod +x "$APPDIR/usr/bin/Resources/Tools/Linux/mkvmerge"
chmod +x "$APPDIR/usr/bin/Resources/Tools/Linux/mkvpropedit"

# PySide6 6.12 ships the Adwaita Wayland decoration plugin. Make sure it is
# present even if the PyInstaller hook only collected the default bradient one.
PYSIDE_DIR=$("$VENV/bin/python" -c 'import PySide6, os; print(os.path.dirname(PySide6.__file__))')
ADWAITA_SRC="$PYSIDE_DIR/Qt/plugins/wayland-decoration-client/libadwaita.so"
ADWAITA_DEST="$APPDIR/usr/bin/PySide6/Qt/plugins/wayland-decoration-client"
if [ -f "$ADWAITA_SRC" ]; then
    mkdir -p "$ADWAITA_DEST"
    cp "$ADWAITA_SRC" "$ADWAITA_DEST/"
else
    echo "WARNING: libadwaita.so not found in PySide6; Wayland will use bradient." >&2
fi

# 5. AppImage metadata
python3 "$ROOT/packaging/AppImage/extract-ico.py" \
    "$ROOT/Resources/Icons/App.ico" "$APPDIR/mkv-muxing-batch-gui.png"
cp "$ROOT/packaging/AppImage/mkv-muxing-batch-gui.desktop" "$APPDIR/"
cp "$ROOT/packaging/AppImage/AppRun" "$APPDIR/AppRun"
chmod +x "$APPDIR/AppRun"
cp "$APPDIR/mkv-muxing-batch-gui.png" "$APPDIR/.DirIcon"

# 6. Bundle the Qt/XCB libraries that PySide6 does not ship. They are
#    placed in PySide6/Qt/lib, which is on the RUNPATH of the Qt platform
#    plugins, instead of in usr/bin. Keeping them out of the global search
#    path avoids shadowing the host's X11/GLib libraries.
copy_xcb() {
    for lib in $1; do
        [ -e "$lib" ] || continue
        cp -L "$lib" "$XCB_DEST/"
    done
}
XCB_DIR="/usr/lib/x86_64-linux-gnu"
XCB_DEST="$APPDIR/usr/bin/PySide6/Qt/lib"
mkdir -p "$XCB_DEST"
if [ ! -e "$XCB_DIR/libxcb-cursor.so.0" ]; then
    echo "WARNING: libxcb-cursor0 is not installed on the build host." >&2
    echo "         The AppImage will require it on the target system." >&2
fi
copy_xcb "$XCB_DIR/libxcb.so.*"
copy_xcb "$XCB_DIR/libxcb-*.so.*"
copy_xcb "$XCB_DIR/libxkbcommon.so.*"
copy_xcb "$XCB_DIR/libxkbcommon-x11.so.*"
copy_xcb "$XCB_DIR/libX11-xcb.so.*"

# PyInstaller pulls libglib in for the optional GTK3 platform theme. That
# older copy conflicts with the host's libatspi (undefined symbol
# g_once_init_leave_pointer), so let QtCore use the host's GLib instead.
rm -f "$APPDIR/usr/bin/libglib-2.0.so.0" \
      "$APPDIR/usr/bin/libgobject-2.0.so.0" \
      "$APPDIR/usr/bin/libgmodule-2.0.so.0" \
      "$APPDIR/usr/bin/libgthread-2.0.so.0"

# PyInstaller bundles the build host's libstdc++/libgcc, and its bootloader
# puts usr/bin on LD_LIBRARY_PATH. Host libraries loaded later into the same
# process (Mesa/EGL, the NVIDIA driver, GTK) then resolve the older bundled
# libstdc++ instead of their own; EGL initialization fails and Qt never loads
# the Wayland client-side decoration plugin. Use the host's C++ runtime, as
# recommended by the AppImage excludelist. Keep the copies inside
# Resources/Tools/Linux/lib: they belong to the isolated MKVToolNix
# subprocesses and do not load the host graphics stack.
find "$APPDIR/usr/bin" -maxdepth 3 \
    \( -name 'libstdc++.so.6*' -o -name 'libgcc_s.so.1*' \) -delete

# The GTK3 platform theme is optional and depends on the host's GTK/GLib
# stack. The app uses Fusion + the XDG desktop portal theme, which is enough
# for the system color scheme. Removing it avoids noisy ABI mismatches.
rm -f "$APPDIR/usr/bin/PySide6/Qt/plugins/platformthemes/libqgtk3.so"

# 7. Build the AppImage with uruntime + DwarFS
if [ ! -x "$APPIMAGETOOL" ]; then
    echo "Downloading appimagetool..."
    curl -fL --retry 3 --retry-delay 2 -o "$APPIMAGETOOL" "$APPIMAGETOOL_URL"
    chmod +x "$APPIMAGETOOL"
fi
echo "$APPIMAGETOOL_SHA256  $APPIMAGETOOL" | sha256sum -c -

VERSION=$(sed -n 's/^Version = "\(.*\)"/\1/p' "$ROOT/packages/Startup/Version.py" | tr -d '\r')
if [ -z "$VERSION" ]; then
    echo "ERROR: could not read the application version" >&2
    exit 1
fi
OUTPUT_NAME="mkv-muxing-batch-gui-${VERSION}-x86_64.AppImage"

# Keep AppImageUpdate tied to the repository that actually publishes the
# release. GitHub Actions sets GITHUB_REPOSITORY; local builds default to the
# fork that owns this working tree.
if [ -n "${APPIMAGE_UPDATE_INFO:-}" ]; then
    UPDATE_INFO="$APPIMAGE_UPDATE_INFO"
else
    UPDATE_REPOSITORY="${GITHUB_REPOSITORY:-Alarez777/mkv-muxing-batch-gui}"
    UPDATE_OWNER=${UPDATE_REPOSITORY%%/*}
    UPDATE_REPO=${UPDATE_REPOSITORY#*/}
    UPDATE_INFO="gh-releases-zsync|${UPDATE_OWNER}|${UPDATE_REPO}|latest|*x86_64.AppImage.zsync"
fi

echo "Building $OUTPUT_NAME..."
SQUASHFS_METADATA_SIDECAR=1 VERSION="$VERSION" "$APPIMAGETOOL" "$APPDIR" \
    --output "$DIST" \
    --name "$OUTPUT_NAME" \
    --update-info "$UPDATE_INFO"

test -x "$DIST/$OUTPUT_NAME"
echo
echo "AppImage: $DIST/$OUTPUT_NAME"
ls -lh "$DIST/$OUTPUT_NAME"
if [ -f "$DIST/$OUTPUT_NAME.zsync" ]; then
    ls -lh "$DIST/$OUTPUT_NAME.zsync"
fi
