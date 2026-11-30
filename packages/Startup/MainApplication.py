import os
import subprocess
import sys

from PySide6 import QtCore
from PySide6.QtWidgets import QApplication, QToolTip, QStyleFactory

from packages.Startup.Options import Options, read_option_file
from packages.Startup.GlobalFiles import SettingJsonInfoFilePath
from packages.Startup.SetupThems import get_light_palette, get_dark_palette


def set_application_style():
    MainApplication.setStyle(QStyleFactory.create("Fusion"))
    if Options.Dark_Mode:
        apply_dark_mode()
    else:
        apply_light_mode()


def keep_screen_resolution_good():
    if hasattr(QtCore.Qt, 'AA_EnableHighDpiScaling'):
        QApplication.setAttribute(QtCore.Qt.AA_EnableHighDpiScaling, True)
    if hasattr(QtCore.Qt, 'AA_UseHighDpiPixmaps'):
        QApplication.setAttribute(QtCore.Qt.AA_UseHighDpiPixmaps, True)
    os.environ['QT_AUTO_SCREEN_SCALE_FACTOR'] = '2'


def apply_light_mode():
    palette = get_light_palette()
    MainApplication.setPalette(palette)
    QToolTip.setPalette(palette)


def apply_dark_mode():
    palette = get_dark_palette()
    MainApplication.setPalette(palette)
    QToolTip.setPalette(palette)


def _gnome_color_scheme_is_dark():
    desktop = (os.environ.get("XDG_CURRENT_DESKTOP", "") + " " +
               os.environ.get("DESKTOP_SESSION", "")).upper()
    if "GNOME" not in desktop and "UNITY" not in desktop and "UBUNTU" not in desktop:
        return None
    try:
        result = subprocess.run(
            ["gsettings", "get", "org.gnome.desktop.interface", "color-scheme"],
            capture_output=True,
            text=True,
            timeout=1,
            check=False,
        )
    except Exception:
        return None
    if result.returncode != 0:
        return None
    value = result.stdout.strip().lower()
    if "prefer-dark" in value:
        return True
    if "prefer-light" in value or "default" in value:
        return False
    return None


def system_prefers_dark():
    """Return True/False when the desktop color scheme is known, else None."""
    try:
        scheme = MainApplication.styleHints().colorScheme()
    except Exception:
        scheme = QtCore.Qt.ColorScheme.Unknown
    gnome_scheme = _gnome_color_scheme_is_dark()

    # GNOME under X11/XWayland can report Light even when the gsettings key
    # is prefer-dark, so a positive GNOME answer wins.
    if scheme == QtCore.Qt.ColorScheme.Dark:
        return True
    if gnome_scheme is True:
        return True
    if scheme == QtCore.Qt.ColorScheme.Light:
        return False
    if gnome_scheme is False:
        return False
    return None


def apply_system_theme():
    if not Options.Follow_System_Theme:
        return
    detected = system_prefers_dark()
    if detected is not None:
        Options.Dark_Mode = detected


def color_scheme_changed(scheme):
    if not Options.Follow_System_Theme or scheme == QtCore.Qt.ColorScheme.Unknown:
        return
    Options.Dark_Mode = (scheme == QtCore.Qt.ColorScheme.Dark)
    if Options.Dark_Mode:
        apply_dark_mode()
    else:
        apply_light_mode()


read_option_file(option_file=SettingJsonInfoFilePath)
keep_screen_resolution_good()
MainApplication = QApplication(sys.argv)
apply_system_theme()
set_application_style()
MainApplication.styleHints().colorSchemeChanged.connect(color_scheme_changed)
