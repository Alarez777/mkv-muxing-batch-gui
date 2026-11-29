#!/usr/bin/env python3
"""Extract the largest image from a Windows .ico file as a PNG.

The AppImage metadata needs a PNG or SVG icon. App.ico's largest frame is
already a 256x256 PNG, so this avoids depending on ImageMagick at build time.
"""
import struct
import sys


def extract(src: str, dst: str) -> None:
    with open(src, "rb") as handle:
        data = handle.read()

    if len(data) < 6:
        raise SystemExit(f"{src}: file is too small to be an ICO file")

    reserved, image_type, count = struct.unpack_from("<HHH", data, 0)
    if reserved != 0 or image_type != 1 or count == 0:
        raise SystemExit(f"{src}: not a valid ICO file")

    best = None
    best_area = -1
    for index in range(count):
        entry_offset = 6 + index * 16
        if entry_offset + 16 > len(data):
            break
        width, height, _colors, _reserved, _planes, _bpp, size, offset = struct.unpack_from(
            "<BBBBHHII", data, entry_offset
        )
        width = width or 256
        height = height or 256
        if offset + size > len(data):
            continue
        area = width * height
        if area > best_area:
            best_area = area
            best = (offset, size, width, height)

    if best is None:
        raise SystemExit(f"{src}: no valid image found")

    offset, size, width, height = best
    payload = data[offset:offset + size]
    if not payload.startswith(b"\x89PNG\r\n\x1a\n"):
        raise SystemExit(
            f"{src}: the largest frame is {width}x{height} but it is not PNG; "
            "convert App.ico to PNG manually"
        )

    with open(dst, "wb") as handle:
        handle.write(payload)
    print(f"Extracted {width}x{height} PNG icon: {dst}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit(f"usage: {sys.argv[0]} APP.ICO OUT.png")
    extract(sys.argv[1], sys.argv[2])
