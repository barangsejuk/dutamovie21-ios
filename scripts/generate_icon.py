#!/usr/bin/env python3
"""
Generate an opaque 1024x1024 24-bit RGB AppIcon.png for DutaMovie21.
Uses the crimson (#E50A4A) and dark cinema (#222222) palette from DESIGN.md.
"""

import os
from PIL import Image, ImageDraw

WIDTH = 1024
HEIGHT = 1024

BG_DARK = (0x22, 0x22, 0x22)
CRIMSON = (0xE5, 0x0A, 0x4A)
DEEP_CRIMSON = (0xA7, 0x08, 0x36)
WHITE = (0xFF, 0xFF, 0xFF)
GREEN_BADGE = (0x2E, 0x7D, 0x32)


def main():
    img = Image.new("RGB", (WIDTH, HEIGHT), BG_DARK)
    draw = ImageDraw.Draw(img)

    # Outer crimson cinema frame
    draw.rounded_rectangle([120, 180, 904, 844], radius=72, fill=CRIMSON)
    draw.rounded_rectangle([144, 204, 880, 820], radius=56, fill=BG_DARK)

    # Film perforation bars on left and right
    for y in range(256, 780, 108):
        draw.rounded_rectangle([176, y, 224, y + 60], radius=12, fill=DEEP_CRIMSON)
        draw.rounded_rectangle([800, y, 848, y + 60], radius=12, fill=DEEP_CRIMSON)

    # Central crimson play shield
    draw.rounded_rectangle([280, 290, 744, 734], radius=56, fill=CRIMSON)

    # Crisp white play triangle
    triangle = [
        (430, 396),
        (430, 628),
        (638, 512),
    ]
    draw.polygon(triangle, fill=WHITE)

    # Small green "21" quality indicator dot at top-right of inner frame
    draw.rounded_rectangle([676, 232, 744, 268], radius=14, fill=GREEN_BADGE)

    out_path = os.path.join(
        os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
        "App",
        "Assets.xcassets",
        "AppIcon.appiconset",
        "AppIcon.png",
    )
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    img.save(out_path, format="PNG")
    print(f"Generated icon at {out_path} ({os.path.getsize(out_path)} bytes)")


if __name__ == "__main__":
    main()
