# Linux portable tarball

The portable tarball is generated from the same PyInstaller AppDir used by the
AppImage. It is a single top-level `MKV Muxing Batch GUI` directory with:

- the PyInstaller onedir bundle;
- the application `Resources`;
- MKVToolNix `mkvmerge` and `mkvpropedit` from the official MKVToolNix
  AppImage, plus their complete library closure in `Resources/Tools/Linux/lib`;
- a `run.sh` launcher that selects the Adwaita Wayland decoration on GNOME and
  the XDG desktop portal theme, like the AppImage entrypoint.

## Build

Build the AppImage/AppDir first:

```bash
docker build -t mkv-muxing-appimage packaging/AppImage
docker run --rm -v "$PWD:/work" -w /work -e HOME=/tmp \
  -u "$(id -u):$(id -g)" mkv-muxing-appimage \
  ./packaging/AppImage/build-appimage.sh
```

Then package the portable tarball:

```bash
./packaging/Linux/build-portable.sh
```

The result is written to:

```text
dist/MKV.Muxing.Batch.GUI.x64.v<version>.Qt6.Linux.Portable.tar.xz
```

## Run

```bash
tar -xf dist/MKV.Muxing.Batch.GUI.x64.v*.Qt6.Linux.Portable.tar.xz
cd "MKV Muxing Batch GUI"
./run.sh
```

To force XWayland:

```bash
QT_QPA_PLATFORM=xcb ./run.sh
```

The tarball targets glibc 2.35+ (Ubuntu 22.04), the same baseline as the
AppImage. It uses the host's `libstdc++`, `libgcc`, OpenGL/EGL and graphics
driver, as recommended by the AppImage excludelist. MKVToolNix is isolated in
`Resources/Tools/Linux/lib` and does not use the host's copy.
