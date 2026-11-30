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

## Test checklist

- Launch from `dist\MKV Muxing Batch GUI\MKV Muxing Batch GUI.exe`.
- Verify taskbar progress/comtypes (`Resources\DLL\TaskbarLib.tlb`).
- Add a video, load media info, and mux.
- Test dark/light theme and the Options dialog.
- Test the installer/portable packaging used for releases.
- Windows 10 and Windows 11 x64.

This spec is the PyInstaller 6 replacement for the old
`Prepare Exe.rar`/`SpecFile.spec`; it must be validated on a Windows build
machine before publishing.

## CI

The GitHub Actions workflow
[`.github/workflows/windows.yml`](../../.github/workflows/windows.yml) runs on
Windows 2022 x64, installs Python 3.14 and the pinned dependencies, verifies
the imports and builds the onedir artifact. It does not package the installer;
that step remains release-specific.
