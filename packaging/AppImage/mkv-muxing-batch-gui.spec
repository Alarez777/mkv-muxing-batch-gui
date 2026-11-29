# -*- mode: python ; coding: utf-8 -*-
import os

ROOT = os.path.abspath(os.path.join(SPECPATH, "..", ".."))

a = Analysis(
    [os.path.join(ROOT, "main.py")],
    pathex=[ROOT],
    binaries=[],
    datas=[(os.path.join(ROOT, "Resources"), "Resources")],
    hiddenimports=[],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    # Windows-only modules. They are not imported on Linux and comtypes is
    # not installed in the Linux build environment.
    excludes=[
        "tkinter",
        "comtypes",
        "packages.MainWindow",
        "packages.Widgets.TaskBarProgress",
        "packages.Widgets.WindowsTaskBar",
        "packages.Widgets.WindowsTaskBarLib",
    ],
    noarchive=False,
    optimize=0,
)
pyz = PYZ(a.pure)
exe = EXE(
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,
    name="mkv-muxing-batch-gui",
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=False,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
    # Keep Resources/ next to the executable. GlobalFiles.py resolves it from
    # sys.argv[0], so no code changes are required for the AppImage build.
    contents_directory=".",
)
coll = COLLECT(
    exe,
    a.binaries,
    a.datas,
    strip=False,
    upx=False,
    upx_exclude=[],
    name="mkv-muxing-batch-gui",
)
