#!/usr/bin/env python3
"""
Generate an opaque 1024x1024 24-bit RGB AppIcon.png for Dutamovie21.
Uses the exact Cinema Charcoal, Duta Crimson, and Screen Chalk tokens from DESIGN.md.
"""

import os
import struct
import zlib

WIDTH = 1024
HEIGHT = 1024

BG_CHARCOAL = (0x14, 0x16, 0x1A)
FRAME_SLATE = (0x26, 0x2A, 0x34)
CRIMSON = (0xC9, 0x09, 0x41)
CHALK = (0xF4, 0xF4, 0xF6)


def fill_rect(buf, x0, y0, x1, y1, color):
    r, g, b = color
    x0 = max(0, x0)
    y0 = max(0, y0)
    x1 = min(WIDTH, x1)
    y1 = min(HEIGHT, y1)
    if x1 <= x0 or y1 <= y0:
        return
    row_bytes = bytes((r, g, b)) * (x1 - x0)
    for y in range(y0, y1):
        start = (y * WIDTH + x0) * 3
        buf[start:start + len(row_bytes)] = row_bytes


def fill_rounded_rect(buf, x0, y0, x1, y1, radius, color):
    r, g, b = color
    x0_i, y0_i = max(0, x0), max(0, y0)
    x1_i, y1_i = min(WIDTH, x1), min(HEIGHT, y1)
    rad = max(0, radius)
    r2 = rad * rad

    fill_rect(buf, x0_i + rad, y0_i, x1_i - rad, y1_i, color)
    fill_rect(buf, x0_i, y0_i + rad, x0_i + rad, y1_i - rad, color)
    fill_rect(buf, x1_i - rad, y0_i + rad, x1_i, y1_i - rad, color)

    corners = [
        (x0_i + rad, y0_i + rad, -1, -1),
        (x1_i - rad - 1, y0_i + rad, 1, -1),
        (x0_i + rad, y1_i - rad - 1, -1, 1),
        (x1_i - rad - 1, y1_i - rad - 1, 1, 1),
    ]
    for cx, cy, sx, sy in corners:
        for dy in range(0, rad + 1):
            y = cy + sy * dy
            if y < 0 or y >= HEIGHT:
                continue
            for dx in range(0, rad + 1):
                if dx * dx + dy * dy <= r2:
                    x = cx + sx * dx
                    if 0 <= x < WIDTH:
                        idx = (y * WIDTH + x) * 3
                        buf[idx] = r
                        buf[idx + 1] = g
                        buf[idx + 2] = b


def write_png_rgb(path, width, height, rgb_bytes):
    def chunk(tag, data):
        return (
            struct.pack("!I", len(data))
            + tag
            + data
            + struct.pack("!I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    raw = bytearray()
    stride = width * 3
    for y in range(height):
        raw.append(0)
        row_start = y * stride
        raw.extend(rgb_bytes[row_start:row_start + stride])

    ihdr = struct.pack("!IIBBBBB", width, height, 8, 2, 0, 0, 0)
    idat = zlib.compress(bytes(raw), level=9)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", idat) + chunk(b"IEND", b"")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(png)


def main():
    buf = bytearray(bytes(BG_CHARCOAL) * (WIDTH * HEIGHT))

    # Cinema poster slate frame with crimson accent header strip
    fill_rounded_rect(buf, 148, 128, 876, 896, 56, FRAME_SLATE)
    fill_rounded_rect(buf, 168, 148, 856, 876, 44, BG_CHARCOAL)

    # Top crimson clapper/header bar inside poster card
    fill_rounded_rect(buf, 224, 212, 800, 304, 20, CRIMSON)

    # Bold geometric "D21" / cinema frame monogram in Screen Chalk
    # Stylized "2": top bar, right down, mid bar, left down, bottom bar
    fill_rounded_rect(buf, 256, 396, 496, 456, 12, CHALK)
    fill_rounded_rect(buf, 436, 396, 496, 592, 12, CHALK)
    fill_rounded_rect(buf, 256, 532, 496, 592, 12, CHALK)
    fill_rounded_rect(buf, 256, 532, 316, 756, 12, CHALK)
    fill_rounded_rect(buf, 256, 696, 496, 756, 12, CHALK)

    # Digit "1": serif-free geometric bar + base + flag
    fill_rounded_rect(buf, 572, 436, 668, 496, 10, CRIMSON)
    fill_rounded_rect(buf, 628, 396, 696, 756, 12, CHALK)
    fill_rounded_rect(buf, 568, 696, 756, 756, 12, CHALK)

    out_path = os.path.join(
        os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
        "App",
        "Assets.xcassets",
        "AppIcon.appiconset",
        "AppIcon.png",
    )
    write_png_rgb(out_path, WIDTH, HEIGHT, buf)
    print(f"Generated 24-bit RGB icon at {out_path} ({os.path.getsize(out_path)} bytes)")


if __name__ == "__main__":
    main()
