#!/usr/bin/env python3
"""Generate the launcher icon set for the Space Shooter APK."""
import math
import os
import random

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.abspath(__file__))
S = 1024


def make_icon():
    img = Image.new("RGBA", (S, S), (10, 10, 18, 255))
    d = ImageDraw.Draw(img)

    # Starfield
    random.seed(7)
    for _ in range(140):
        x = random.uniform(0, S)
        y = random.uniform(0, S)
        r = random.uniform(1, 3.2)
        a = random.randint(60, 190)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 255, 255, a))

    # Cyan glow behind the ship
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([S * 0.28, S * 0.22, S * 0.72, S * 0.78], fill=(0, 212, 170, 120))
    glow = glow.filter(ImageFilter.GaussianBlur(70))
    img = Image.alpha_composite(img, glow)

    # Ship silhouette
    ship = [
        (S * 0.50, S * 0.14),   # nose
        (S * 0.66, S * 0.76),   # right wing tip
        (S * 0.50, S * 0.64),   # tail notch
        (S * 0.34, S * 0.76),   # left wing tip
    ]
    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.polygon(ship, fill=(0, 212, 170, 220))
    shadow = shadow.filter(ImageFilter.GaussianBlur(26))
    img = Image.alpha_composite(img, shadow)

    d = ImageDraw.Draw(img)
    d.polygon(ship, fill=(0, 212, 170, 255))
    d.line(ship + [ship[0]], fill=(190, 255, 245, 255), width=int(S * 0.008))

    # Cockpit
    d.ellipse([S * 0.455, S * 0.33, S * 0.545, S * 0.45], fill=(10, 10, 18, 255))
    d.ellipse([S * 0.470, S * 0.35, S * 0.530, S * 0.41], fill=(190, 255, 245, 255))

    # Engine flame
    flame = [
        (S * 0.445, S * 0.66),
        (S * 0.555, S * 0.66),
        (S * 0.500, S * 0.86),
    ]
    d.polygon(flame, fill=(255, 165, 2, 235))
    d.polygon([(S * 0.470, S * 0.66), (S * 0.530, S * 0.66), (S * 0.500, S * 0.79)],
              fill=(255, 255, 255, 235))

    return img


def main():
    icon = make_icon()
    sizes = {
        "mdpi": 48,
        "hdpi": 72,
        "xhdpi": 96,
        "xxhdpi": 144,
        "xxxhdpi": 192,
    }
    for name, px in sizes.items():
        out_dir = os.path.join(ROOT, "res", "mipmap-" + name)
        os.makedirs(out_dir, exist_ok=True)
        icon.resize((px, px), Image.LANCZOS).save(
            os.path.join(out_dir, "ic_launcher.png"), "PNG", optimize=True
        )
        print(f"wrote {out_dir}/ic_launcher.png ({px}x{px})")

    # Storefront / README preview
    preview = os.path.join(ROOT, "icon-preview.png")
    icon.resize((512, 512), Image.LANCZOS).save(preview, "PNG", optimize=True)
    print(f"wrote {preview} (512x512)")


if __name__ == "__main__":
    main()
