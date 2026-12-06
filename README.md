# MKV Muxing Batch GUI

A robust application for muxing(merging) videos with subtitles, audios, chapters, attachments alongside many customization options.

[![Github All Releases](https://img.shields.io/github/downloads/yaser01/mkv-muxing-batch-gui/total.svg?color=4DC71F&label=Downloads&logo=github")](https://github.com/yaser01/mkv-muxing-batch-gui/releases/latest)
[![Donate](https://img.shields.io/badge/Donate-Buy_Me_A_Coffe-blueviolet.svg)](https://www.buymeacoffee.com/yaser01)

- [App Preview](#app-preview)
- [Features](#features)
    - [Video Options](#video-options)
    - [Subtitle Options](#subtitle-options)
    - [Audio Options](#audio-options)
    - [Chapter Options](#chapter-options)
    - [Attachment Options](#attachment-options)
    - [Source Files Options](#source-files-options)
    - [Muxing Options](#muxing-options)
- [Notes](#notes)
- [Supported Extensions](#supported-extensions)
- [Downloads](#downloads)
    - [For Linux Users](#for-linux-users)
    - [Using Python Code](#using-python-code-version)
    - [Updating the MKVmerge version](#updating-the-mkvmerge-version)
- [Attribution](#attribution)
- [Report a Bug](#report-a-bug)




- [License](#license)

## ✨App Preview
_A preview of the application in action:_


https://github.com/yaser01/mkv-muxing-batch-gui/assets/52576632/33f8bf3e-600c-4e0d-8ee2-ca51abdf79dc



## 📖Features

### Video Options
- View media info of each file to monitor the video tracks
- Change default video duration/FPS [use this feature cautiously]
### Subtitle Options
- Add new subtitles to each video file
- Subtitles names **don't have to match** videos names
- Reorder the subtitles to match the right video
- Remove files from the subtitle tab
- Set subtitles to be default/forced
- Set subtitle delay, track name, language
- Mux the new subtitle at any desired position in the output video
- Add multiple subtitles to each video file with individual settings for each subtitle

### Audio Options
- Add new audios to each video file
- Audios names **don't have to match** videos names
- Reorder the audios to match the right video
- Remove files from the audio tab
- Set audios to be default/forced
- Set audio delay, track name, language
- Mux the new audio at any desired position in the output video
- Add multiple audios to each video file with individual settings for each audio

### Chapter Options
- Add new chapters to each video file
- Chapters names **don't have to match** videos names
- Reorder the chapters to match the right video
- Remove files from the chapter tab

### Attachment Options
- Add new attachments to all video files
- Discard old attachments files from all videos
- Ability to attach file/folder for each video separately [expert mode]
- Option to prevent adding duplicate existing attachments [any existing attachment in source video will be skipped]

### Source Files Options
- Discard old subtitles
- Keep subtitles with specific language(s) and/or track id(s) while discarding any other subtitle
- Discard old audios
- Keep audios with specific language(s) or track id(s) while discarding any other audio
- Set an old subtitle track to be default/forced
- Set an old audio track to be default/forced
- Modify existing tracks **(each track separately)** like: track name,delete,set default,set forced and language, even you can change their order with shortcuts `Ctrl + Up Arrow / Ctrl + Down Arrow`
### Muxing Options
- Override global settings by changing subtitle/audio settings (delay, track name, language) for each subtitle/audio file
- Save a log file
- Set your default directories, languages, and file extensions to be remembered for future runs
- Optimize your muxing by modifying the source file when feasible. A prompt will appear when this option is available
## 📝Notes

> [!NOTE]
>1. Leaving destination folder empty will lead to overwrite source videos a popup will shown to confirm this action.
>2. When the option [make this subtitle/audio default] is activated with language/track that does not exist in the source, then the option will be ignored.
>3. When the option [keep this subtitle/audio only] is activated with language/track that does not exist in the source video, then the option will lead to output video with only chosen language/track (even if it means to discard all subtitle/audio from the source).
>4. When using `Modify Old Tracks` in video tab, the following options: (make this subtitle/audio default, keep this subtitle/audio only, mux new subtitle/audio in desired position) will be **disabled/limited**.
>5. When using `mux subtitle/audio` at same position for the same track type, they will be added respecting to the order of all other new subtitles/audio.
>6. In every tab/dialog you can reorder tracks using shortcuts `Ctrl + Up Arrow / Ctrl + Down Arrow` except for: (Attachment/Muxing Tab).
## 📁Supported Extensions
|     Type    |                                        Extensions                                       |
|:-----------:|:---------------------------------------------------------------------------------------:|
|   Video     | AVI, MKV, MP4, M4V, MOV, MPEG, TS, OGG, OGM, H264, H265, WEBM, WMV                       |
|  Subtitle   | ASS, SRT, SSA, SUP, PGS, MKS, VTT                                                       |
|   Audio     | AAC, AC3, FLAC, EAC3, MKA, M4A, MP3, DTS, DTSMA, THD, WAV, OGG, OPUS                      |
|   Chapter   | XML                                                                                     |

## ⬇Downloads

The MKV Muxing Batch GUI is compatible with Windows 10/11 x64 and most Linux distributions. Windows 7/8/8.1 and 32-bit builds are handled by the legacy `develop-PySide2` branch.
You can download it from the project's [releases&nbsp;page](https://github.com/yaser01/mkv-muxing-batch-gui/releases).

### Release assets

Each tagged release publishes:

| Asset | Platform |
| --- | --- |
| `MKV.Muxing.Batch.GUI.x64.v<version>.Qt6.Windows.Installer.exe` | Windows 10/11 x64 installer |
| `MKV.Muxing.Batch.GUI.x64.v<version>.Qt6.Windows.Portable.zip` | Windows 10/11 x64 portable |
| `mkv-muxing-batch-gui-<version>-x86_64.AppImage` | Linux x86_64 AppImage |
| `mkv-muxing-batch-gui-<version>-x86_64.AppImage.zsync` | AppImageUpdate delta |
| `MKV.Muxing.Batch.GUI.x64.v<version>.Qt6.Linux.Portable.tar.xz` | Linux x86_64 portable |

The installer is built with NSIS and installs per machine under
`Program Files`. The GitHub Actions release workflow builds all assets from a
`v*` tag; the same workflows build and validate them on pushes and pull
requests without publishing.


### AppImage (x86_64)

A single-file AppImage is built with [uruntime](https://github.com/VHSgunzo/uruntime)
and bundles Python 3.14, PySide6 6.12/Qt 6.12 LTS, MKVToolNix and the XCB
helper libraries. On GNOME Wayland it uses Qt's Adwaita client-side decoration
plugin (rounded window corners) while keeping the application's own theme for
the widgets. It uses the host's glibc, libstdc++/libgcc and graphics stack, as
is standard on glibc 2.35+ desktops. It targets glibc 2.35+ (Ubuntu 22.04) and
can be built from source with:

```bash
docker build -t mkv-muxing-appimage packaging/AppImage
docker run --rm -v "$PWD:/work" -w /work -e HOME=/tmp -u "$(id -u):$(id -g)" \
  mkv-muxing-appimage ./packaging/AppImage/build-appimage.sh
```

The result is written to `dist/`. See
[`packaging/AppImage/README.md`](packaging/AppImage/README.md) for details.
The GitHub Actions workflow
[`.github/workflows/appimage.yml`](.github/workflows/appimage.yml) builds the
AppImage and the Linux portable tarball on pushes/PRs. The release workflow
[`.github/workflows/release.yml`](.github/workflows/release.yml) publishes all
release assets on version tags.

### For Linux Users
The deployed app available in downloads only support glibc 2.35 and above like: Ubuntu 22.04/up , Mint 21.2/up, Fedora 38/up and others [i can't test them all]
Before starting the app, install the following libraries [not always needed as most of them included in the app]:
```bash
sudo apt-get install -y libpugixml-dev
sudo apt-get install -y libmatroska-dev
sudo apt install libxcb-cursor0
```

> [!NOTE]
> The AppImage already bundles MKVToolNix and the XCB helper libraries. The
> packages above are only needed when using the portable tarball or running
> the Python source version. A normal desktop with OpenGL/EGL is still
> required, as for any Qt application.

### Using Python Code Version

1. Clone the repository :`git clone https://github.com/yaser01/mkv-muxing-batch-gui.git`.
2. The main branch uses **PySide6-Essentials 6.12.0** (Qt 6.12 LTS) and is tested with `Python 3.14.10` on x64 systems.
3. If you want to use on x32 systems you should switch to branch `develop-PySide2`: `git checkout develop-pyside2` which uses `PySide2 v5.14.0` and tested in `python 3.8.10`.
4. After selecting the branch just make sure to use the mentioned python version as it's guaranteed to work perfect.
5. Just run `pip install -r requirements.txt`.
6. Then run `python main.py` and you are all good :D.
7. You may use `python3/pip3` instead of `python/pip` depending on your system.
8. For linux users if you want to use another python version from the one that is already on your system it's recommended to use `pyenv`,if you didn't hear about it, you may read [this](https://askubuntu.com/a/1195153).
9. Also, for linux users: as this app depends on mkvtoolnix it's very recommended to install it on your system before run the app from [here](https://mkvtoolnix.download/downloads.html).

### Building on Windows

The Qt6 x64 build targets **Windows 10/11 x64**, Python **3.14.10**, PySide6-Essentials
**6.12.0** (Qt 6.12 LTS) and PyInstaller **6.22.3**:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
pip install pyinstaller==6.22.3
pyinstaller packaging\Windows\mkv-muxing-batch-gui.spec
```

The output is written to `dist\MKV Muxing Batch GUI\`. See
[`packaging/Windows/README.md`](packaging/Windows/README.md) for the test
checklist and the NSIS installer/portable packaging steps. Windows 7/8/8.1
and 32-bit builds remain on the legacy `develop-PySide2` branch (PySide2/Qt5).
The GitHub Actions workflow
[`.github/workflows/windows.yml`](.github/workflows/windows.yml) installs and
validates the Windows dependencies, builds the onedir, creates the portable zip
and installer, and validates a silent install/uninstall.

### Updating The MKVmerge version
You can manually update the mkvmerge version the app uses, but do this only if you're sure of what you're doing, as it may require a reinstallation:
```bash
# Navigate to the app's installation directory, e.g. on Windows:
"C:\\Program Files (x86)\\MKV Muxing Batch GUI"
# Go to Resources\\Tools\\ [your operating system], and replace mkvmerge.exe and mkvpropedit.exe with the newer version you have
```

> For linux users it's recommended to just clear `Resources\\Tools\\ [your operating system]` folder and then install mkvtoolnix on your system from [here](https://mkvtoolnix.download/downloads.html) and the app will automatically detect it.

## 🙏Attribution
- The application relies heavily on [MKVToolNix](https://gitlab.com/mbunkus/mkvtoolnix), so a big thanks to them.
- Thanks to my friends who helped test the app and offered numerous ideas.

## 🦟Report a Bug
Any software bugs can be reported on the project's [issues page](https://github.com/yaser01/mkv-muxing-batch-gui/issues). Suggestions for future updates are also welcome.

## 🏷License

[![GitHub](https://img.shields.io/github/license/yaser01/mkv-muxing-batch-gui?style=for-the-badge)](https://github.com/yaser01/mkv-muxing-batch-gui/blob/main/LICENSE)

<div align="right">
<table><td>
<a href="#start-of-content">👆 Scroll to top</a>
</td></table>
</div>
