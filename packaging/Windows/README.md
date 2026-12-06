# Windows build

Target: **Windows 10/11 x64**. Windows 7/8/8.1 and 32-bit builds belong to the
legacy `develop-PySide2` branch (PySide2/Qt5).

## Toolchain

| Component | Version |
| --- | --- |
| Python | 3.14.10 x64 |
| PySide6-Essentials | 6.12.0 (Qt 6.12 LTS) |
| psutil | 7.2.2 |
| comtypes | 1.5.0 |
| PyInstaller | 6.22.3 |
| NSIS | 3.x |
| 7-Zip | 24.x or newer |

## Build

From the repository root, in a Python 3.14 x64 environment:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
pip install pyinstaller==6.22.3
pyinstaller packaging\Windows\mkv-muxing-batch-gui.spec
```

The result is written to:

```text
dist\MKV Muxing Batch GUI\
```

The spec uses `contents_directory='.'` so `Resources` stays next to the
executable, matching `GlobalFiles.py`'s `sys.argv[0]` lookup.

## Release packaging

The release assets are built from the PyInstaller onedir. Before packaging,
remove the platform resources that are not used by the x64 build:

```powershell
$appDir = "dist\MKV Muxing Batch GUI"
foreach ($name in @("Linux", "Windows32", "Other Systems")) {
    Remove-Item -Recurse -Force "$appDir\Resources\Tools\$name"
}
```

Keep `Resources\Tools\Windows64`; it contains the bundled MKVToolNix binaries
used by the x64 application.

### Portable zip

From the `dist` directory, with 7-Zip installed:

```powershell
Push-Location dist
7z a -tzip -mx=9 "MKV.Muxing.Batch.GUI.x64.v2.5.0.Qt6.Windows.Portable.zip" "MKV Muxing Batch GUI"
Pop-Location
```

The zip contains a single top-level `MKV Muxing Batch GUI` directory.

### Installer

The NSIS script installs to `%ProgramFiles%\MKV Muxing Batch GUI`, requests
administrator privileges, creates Start Menu and desktop shortcuts, registers
the uninstaller and writes the standard Windows uninstall entry.

Build it from the repository root:

```powershell
makensis /DVERSION=2.5.0 packaging\Windows\installer.nsi
```

The script reads the application version from `packages\Startup\Version.py` in
CI and writes:

```text
dist\MKV.Muxing.Batch.GUI.x64.v<version>.Qt6.Windows.Installer.exe
```

Optional defines:

| Define | Default |
| --- | --- |
| `VERSION` | `2.5.0` |
| `APP_DIR` | `dist\MKV Muxing Batch GUI` relative to the script |
| `OUT_DIR` | `dist` relative to the script |
| `PUBLISHER` | `Alarez777` |
| `APP_URL` | `https://github.com/Alarez777/mkv-muxing-batch-gui` |

`VERSION` must have three numeric parts; the Windows resource version is
generated as `${VERSION}.0`.

## Test checklist

- Launch from `dist\MKV Muxing Batch GUI\MKV Muxing Batch GUI.exe`.
- Verify taskbar progress/comtypes (`Resources\DLL\TaskbarLib.tlb`).
- Add a video, load media info, and mux.
- Test dark/light theme and the Options dialog.
- Test the installer: Start Menu/desktop shortcuts, uninstall entry and silent
  install/uninstall (`/S`).
- Test the portable zip by extracting it to a different directory.
- Windows 10 and Windows 11 x64.

This spec is the PyInstaller 6 replacement for the old
`Prepare Exe.rar`/`SpecFile.spec`; it must be validated on a Windows build
machine before publishing.

## CI

The GitHub Actions workflow
[`.github/workflows/windows.yml`](../../.github/workflows/windows.yml) runs on
Windows 2022 x64. It installs Python 3.14 and the pinned dependencies, builds
the onedir, prunes the unused platform resources, creates the portable zip,
installs NSIS, builds the installer and validates a silent install/uninstall.
The zip and installer are uploaded as artifacts. Tags are published by
[`.github/workflows/release.yml`](../../.github/workflows/release.yml).
