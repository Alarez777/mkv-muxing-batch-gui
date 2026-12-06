#!/bin/sh
# Build the Linux x86_64 portable tarball from the AppDir produced by
# packaging/AppImage/build-appimage.sh. The archive mirrors the official
# releases: one top-level "MKV Muxing Batch GUI" directory, with the bundled
# MKVToolNix binaries and their library closure.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
APPDIR="${APPDIR:-$ROOT/build/appimage/AppDir}"
DIST="$ROOT/dist"
STAGE="$ROOT/build/linux-portable"
APP_NAME="MKV Muxing Batch GUI"

VERSION=$(sed -n 's/^Version = "\(.*\)"/\1/p' "$ROOT/packages/Startup/Version.py" | tr -d '\r')
if [ -z "$VERSION" ]; then
    echo "ERROR: could not read the application version" >&2
    exit 1
fi

SRC="$APPDIR/usr/bin"
if [ ! -x "$SRC/mkv-muxing-batch-gui" ]; then
    echo "ERROR: $SRC/mkv-muxing-batch-gui not found" >&2
    echo "       Run packaging/AppImage/build-appimage.sh first." >&2
    exit 1
fi
if [ ! -d "$SRC/Resources/Tools/Linux/lib" ]; then
    echo "ERROR: bundled MKVToolNix libraries not found in $SRC/Resources/Tools/Linux/lib" >&2
    echo "       Run packaging/AppImage/build-appimage.sh first." >&2
    exit 1
fi

OUTPUT_NAME="$APP_NAME.x64.v${VERSION}.Qt6.Linux.Portable.tar.xz"
OUTPUT="$DIST/$OUTPUT_NAME"

rm -rf "$STAGE"
mkdir -p "$STAGE/$APP_NAME"
cp -a "$SRC/." "$STAGE/$APP_NAME/"

cat > "$STAGE/$APP_NAME/run.sh" <<'RUN_SH'
#!/bin/sh
# Portable launcher: use native Wayland by default and the same desktop
# integration settings as the AppImage entrypoint.
set -eu
APPDIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if [ -n "${WAYLAND_DISPLAY:-}" ] \
   && { [ -z "${QT_QPA_PLATFORM:-}" ] || [ "${QT_QPA_PLATFORM}" = "wayland" ]; }; then
    case "${XDG_CURRENT_DESKTOP:-}" in
        *GNOME*|*Ubuntu*|*Unity*)
            if [ -z "${QT_WAYLAND_DECORATION:-}" ]; then
                export QT_WAYLAND_DECORATION=adwaita
            fi
            ;;
    esac
fi

if [ -z "${QT_QPA_PLATFORMTHEME:-}" ] || [ "${QT_QPA_PLATFORMTHEME}" = "qt5ct" ]; then
    export QT_QPA_PLATFORMTHEME=xdgdesktopportal
fi

exec "$APPDIR/mkv-muxing-batch-gui" "$@"
RUN_SH
chmod +x "$STAGE/$APP_NAME/run.sh"

cat > "$STAGE/$APP_NAME/README.txt" <<README
MKV Muxing Batch GUI ${VERSION} - Linux x86_64 portable
============================================================

Run the application with:

    ./run.sh

You can also execute ./mkv-muxing-batch-gui directly. The app stores its
settings and logs in ~/.local/share/MKV Muxing Batch GUI.

Requirements:
  - x86_64 Linux with glibc 2.35 or newer (Ubuntu 22.04, Debian 12, etc.)
  - A working OpenGL/EGL stack and a desktop session (Wayland or X11)

The MKVToolNix binaries and their libraries are bundled in
Resources/Tools/Linux and do not need to be installed on the host.

Wayland is used natively when available. To force XWayland:

    QT_QPA_PLATFORM=xcb ./run.sh
README

mkdir -p "$DIST"
rm -f "$OUTPUT"
echo "Creating $OUTPUT_NAME..."
XZ_OPT="-9e" tar -C "$STAGE" -cJf "$OUTPUT" "$APP_NAME"

test -s "$OUTPUT"
tar -tf "$OUTPUT" | grep -q "^$APP_NAME/run.sh$"
tar -tf "$OUTPUT" | grep -q "^$APP_NAME/Resources/Tools/Linux/mkvmerge$"

# Verify that the bundled MKVToolNix can run without host libraries.
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT HUP INT TERM
tar -C "$TMP_DIR" -xf "$OUTPUT"
env -i LD_LIBRARY_PATH="$TMP_DIR/$APP_NAME/Resources/Tools/Linux/lib" \
    "$TMP_DIR/$APP_NAME/Resources/Tools/Linux/mkvmerge" -V | sed -n '1p'

echo
echo "Linux portable tarball: $OUTPUT"
ls -lh "$OUTPUT"
