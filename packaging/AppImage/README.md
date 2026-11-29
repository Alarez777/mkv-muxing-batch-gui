# Linux AppImage

The AppImage is built from a PyInstaller onedir bundle and packaged with
[uruntime](https://github.com/VHSgunzo/uruntime) through the pkgforge
[appimagetool](https://github.com/pkgforge-dev/appimagetool). The payload is a
DwarFS image and the runtime can fall back to extraction when FUSE is not
available.

## What is bundled

- Python + PySide6/Qt (PyInstaller)
- The application sources and `Resources`
- MKVToolNix `mkvmerge` and `mkvpropedit` plus their complete library closure
  (taken from the official MKVToolNix AppImage)
- The XCB/XKB libraries Qt needs but PySide6 does not ship

The AppImage still uses the host's graphics stack (libEGL/libGL and the
vendor driver), as any Qt application does. A normal Linux desktop provides
these libraries. The XCB helper libraries are bundled, so
`libxcb-cursor0` is not required on the host.

On Wayland sessions with XWayland available, `AppRun` launches the app through
XWayland (`QT_QPA_PLATFORM=xcb`) because some compositors do not draw window
decorations for Qt windows. Set `QT_QPA_PLATFORM=wayland` to force the native
Wayland backend.

The application follows the desktop color scheme by default. The theme button
switches to a manual light/dark choice; "Follow system theme" can be enabled
again in the Options dialog.

The glibc target is **2.35+** (Ubuntu 22.04). uruntime itself is static, but it
does not lower the glibc requirement of the PyInstaller/Python build.

## Build with Docker (recommended)

From the repository root:

```bash
docker build -t mkv-muxing-appimage packaging/AppImage

docker run --rm \
  -v "$PWD:/work" \
  -w /work \
  -e HOME=/tmp \
  -u "$(id -u):$(id -g)" \
  mkv-muxing-appimage \
  ./packaging/AppImage/build-appimage.sh
```

The AppImage and its zsync file are written to `dist/`:

```text
dist/mkv-muxing-batch-gui-<version>-x86_64.AppImage
dist/mkv-muxing-batch-gui-<version>-x86_64.AppImage.zsync
```

## Build locally

On Ubuntu 22.04 (or an equivalent glibc 2.35 environment):

```bash
./packaging/AppImage/build-appimage.sh
```

The script installs the Python build dependencies in
`build/appimage/venv`, so it does not modify the system Python.

## Test

```bash
chmod +x dist/*.AppImage
./dist/mkv-muxing-batch-gui-*.AppImage
```

If FUSE is unavailable (containers, some hardened systems):

```bash
./dist/mkv-muxing-batch-gui-*.AppImage --appimage-extract-and-run
```

The application stores its data in `~/.local/share/MKV Muxing Batch GUI`, as
when running from source. To keep the data next to the AppImage:

```bash
./dist/mkv-muxing-batch-gui-*.AppImage --appimage-portable-home
```

## Pinned inputs

| Component | Version |
| --- | --- |
| PySide6 | 6.6.1 |
| psutil | 5.9.6 |
| PyInstaller | 6.22.3 |
| MKVToolNix | 104.0 |
| appimagetool | 0.7.1 |

The MKVToolNix AppImage and appimagetool downloads are verified with SHA-256
inside the build scripts.
