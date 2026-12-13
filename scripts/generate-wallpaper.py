#!/usr/bin/env python3
"""Generate the glyph-arch Lucent fluted-glass wallpaper.

The composition is intentionally procedural and dependency-light: Pillow
only.  Vertical flutes give the surface its ribbed-glass character, a pair
of very soft radial highlights keeps it from looking flat, and a light
grain/vignette pass matches the noise used by Hyprland's Lucent blur.

Usage:
    python3 scripts/generate-wallpaper.py
    python3 scripts/generate-wallpaper.py --force --width 3840 --height 2160
"""

from __future__ import annotations

import argparse
import math
import random
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter


def radial_mask(
    size: tuple[int, int],
    center: tuple[float, float],
    radius: float,
    strength: float,
) -> Image.Image:
    """A soft radial falloff, built from coarse concentric ellipses."""
    width, height = size
    mask = Image.new("L", size, 0)
    draw = ImageDraw.Draw(mask)
    cx, cy = center

    # Fewer, larger steps are enough after the Gaussian blur below and keep
    # generation fast on machines without numpy.
    steps = 96
    for step in range(steps, 0, -1):
        progress = step / steps
        r = radius * progress
        alpha = int(255 * strength * (1.0 - progress) ** 2.4)
        if alpha <= 0:
            continue
        draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=alpha)

    return mask.filter(ImageFilter.GaussianBlur(radius * 0.08))


def fluted_base(width: int, height: int) -> Image.Image:
    """Vertical ribs with a smooth, glass-like highlight per flute."""
    image = Image.new("RGB", (width, height), (8, 8, 8))
    draw = ImageDraw.Draw(image)

    # A 24 px period at 2560 px wide reads as fine architectural fluting.
    period = max(14.0, width / 106.0)
    baseline = 10.0
    amplitude = 13.0

    for x in range(width):
        phase = (x % period) / period
        # Narrow highlight, wide shadow: the profile of a pressed glass rib.
        profile = 0.5 + 0.5 * math.cos(phase * math.tau)
        profile = profile ** 2.1
        edge = 0.5 + 0.5 * math.cos(phase * math.tau + math.pi)
        value = baseline + amplitude * profile + 3.0 * edge ** 3.0

        # A barely-visible cool cast keeps pure grey from feeling dead.
        draw.line(
            (x, 0, x, height),
            fill=(int(value * 0.98), int(value), int(value * 1.03)),
        )

    return image


def add_glow(
    image: Image.Image,
    center: tuple[float, float],
    radius: float,
    strength: float,
    tint: tuple[int, int, int],
) -> Image.Image:
    mask = radial_mask(image.size, center, radius, strength)
    layer = Image.new("RGB", image.size, tint)
    return Image.composite(layer, image, mask)


def add_vignette(image: Image.Image, strength: float = 0.55) -> Image.Image:
    width, height = image.size
    mask = radial_mask(
        image.size,
        (width / 2.0, height * 0.46),
        max(width, height) * 0.78,
        1.0,
    )
    # Invert the falloff: bright in the middle, dark at the borders.
    shade = mask.point(lambda value: int(255 - value * strength))
    shade = shade.convert("RGB")
    return ImageChops.multiply(image, shade)


def add_grain(image: Image.Image, amount: float = 0.045) -> Image.Image:
    noise = Image.effect_noise(image.size, 9).convert("RGB")
    noisy = ImageChops.add(image, noise, 1.0, -128)
    return Image.blend(image, noisy, amount)


def build(width: int, height: int) -> Image.Image:
    random.seed(5)

    image = fluted_base(width, height)

    # Top-left cool window light, plus a very faint red Lucent ember low on
    # the right.  Both are intentionally below conscious notice.
    image = add_glow(image, (width * 0.17, height * 0.12), width * 0.72, 0.50, (34, 36, 40))
    image = add_glow(image, (width * 0.88, height * 0.86), width * 0.52, 0.22, (34, 14, 15))
    image = add_glow(image, (width * 0.52, height * 0.48), width * 0.95, 0.12, (20, 20, 22))

    image = add_vignette(image, 0.62)
    image = add_grain(image, 0.035)

    # Downsample from a 1.5x working canvas?  The caller already renders at
    # the requested size; a gentle unsharp pass keeps the flutes crisp.
    return image.filter(ImageFilter.UnsharpMask(radius=1.1, percent=42, threshold=2))


def write_svg(path: Path, width: int, height: int) -> None:
    """A tiny vector companion for documentation / regeneration hints."""
    period = max(14.0, width / 106.0)
    svg = f"""<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">
  <defs>
    <linearGradient id="base" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#101114"/>
      <stop offset="0.55" stop-color="#080808"/>
      <stop offset="1" stop-color="#050505"/>
    </linearGradient>
    <radialGradient id="cool" cx="17%" cy="12%" r="72%">
      <stop offset="0" stop-color="#2c2f35" stop-opacity="0.55"/>
      <stop offset="1" stop-color="#2c2f35" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="ember" cx="88%" cy="86%" r="55%">
      <stop offset="0" stop-color="#2a1012" stop-opacity="0.35"/>
      <stop offset="1" stop-color="#2a1012" stop-opacity="0"/>
    </radialGradient>
    <pattern id="flutes" width="{period:.3f}" height="8" patternUnits="userSpaceOnUse">
      <rect width="{period:.3f}" height="8" fill="#080808"/>
      <rect width="{period * 0.18:.3f}" height="8" fill="#17181b" opacity="0.9"/>
      <rect x="{period * 0.42:.3f}" width="{period * 0.06:.3f}" height="8" fill="#1d1e22" opacity="0.55"/>
    </pattern>
    <radialGradient id="vignette" cx="50%" cy="46%" r="78%">
      <stop offset="0.45" stop-color="#000000" stop-opacity="0"/>
      <stop offset="1" stop-color="#000000" stop-opacity="0.62"/>
    </radialGradient>
  </defs>
  <rect width="{width}" height="{height}" fill="url(#base)"/>
  <rect width="{width}" height="{height}" fill="url(#flutes)" opacity="0.9"/>
  <rect width="{width}" height="{height}" fill="url(#cool)"/>
  <rect width="{width}" height="{height}" fill="url(#ember)"/>
  <rect width="{width}" height="{height}" fill="url(#vignette)"/>
</svg>
"""
    path.write_text(svg, encoding="utf-8")


def main() -> None:
    repo = Path(__file__).resolve().parent.parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--output",
        type=Path,
        default=repo / "assets" / "wallpapers" / "lucent-fluted-dark.png",
    )
    parser.add_argument("--width", type=int, default=2560)
    parser.add_argument("--height", type=int, default=1440)
    parser.add_argument("--force", action="store_true", help="overwrite existing files")
    args = parser.parse_args()

    output = args.output.expanduser().resolve()
    if output.exists() and not args.force:
        print(f"wallpaper already exists: {output}")
        return

    output.parent.mkdir(parents=True, exist_ok=True)
    image = build(args.width, args.height)
    image.save(output, "PNG", optimize=True)

    svg_path = output.with_suffix(".svg")
    write_svg(svg_path, args.width, args.height)

    print(f"wrote {output} ({args.width}x{args.height})")
    print(f"wrote {svg_path}")


if __name__ == "__main__":
    main()
