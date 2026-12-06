# Linux AppImage

The AppImage is built from a PyInstaller onedir bundle and packaged with
[uruntime](https://github.com/VHSgunzo/uruntime) through the pkgforge
[appimagetool](https://github.com/pkgforge-dev/appimagetool). The payload is a
DwarFS image and the runtime can fall back to extraction when FUSE is not
available.

## What is bundled

- Python 3.14 + PySide6 6.12/Qt 6.12 LTS (PyInstaller)
- The application sources and `Resources`
- MKVToolNix `mkvmerge` and `mkvpropedit` plus their complete library closure
  (taken from the official MKVToolNix AppImage)
- The XCB/XKB libraries Qt needs but PySide6 does not ship
- Qt's Adwaita Wayland decoration plugin (`libadwaita.so`) from the PySide6
  6.12 wheel; `AppRun` selects it on GNOME-like desktops

Not bundled on purpose (provided by the host): glibc, `libstdc++`,
`libgcc_s`, OpenGL/EGL and the vendor driver, Wayland/X11 libraries, and
fontconfig. Bundling `libstdc++`/`libgcc_s` would shadow the C++ runtime used
by the host's graphics driver and can break EGL/Wayland initialization; this
is also how the AppImage excludelist recommends handling them. The XCB helper
libraries are bundled, so `libxcb-cursor0` is not required on the host.

Wayland is used natively by default. If a specific graphics driver has
problems with Wayland, XWayland can still be forced with:

```bash
QT_QPA_PLATFORM=xcb ./mkv-muxing-batch-gui-<version>-x86_64.AppImage
```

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

The same AppDir is also packaged as a portable tarball; see
[`packaging/Linux/README.md`](../Linux/README.md):

```bash
./packaging/Linux/build-portable.sh
```

```text
dist/MKV.Muxing.Batch.GUI.x64.v<version>.Qt6.Linux.Portable.tar.xz
```

## Build locally

On Ubuntu 22.04 (or an equivalent glibc 2.35 environment):

```bash
./packaging/AppImage/build-appimage.sh
```

The script uses [`uv`](https://docs.astral.sh/uv/) to download CPython
3.14.10 into `build/appimage/python` and creates the isolated
`build/appimage/venv`; it does not modify the system Python. Install `uv`
first if it is not already available.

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
| Python | 3.14.10 |
| PySide6-Essentials / Qt | 6.12.0 / Qt 6.12 LTS |
| psutil | 7.2.2 |
| PyInstaller | 6.22.3 |
| MKVToolNix | 104.0 |
| appimagetool | 0.7.1 |

The MKVToolNix AppImage and appimagetool downloads are verified with SHA-256
inside the build scripts.

## CI

The GitHub Actions workflow
[`.github/workflows/appimage.yml`](../../.github/workflows/appimage.yml) runs
the Docker build above on pushes and pull requests, then builds the portable
tarball and uploads the `.AppImage`, `.zsync` and `.tar.xz` as artifacts.
[`.github/workflows/release.yml`](../../.github/workflows/release.yml) builds
both Linux and Windows assets on `v*` tags and publishes them to the GitHub
release.
