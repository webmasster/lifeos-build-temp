#!/usr/bin/env python3
"""Post-process Living Garden background sources into bundled assets.

Input : generated source WebP files (any name) passed as dawn/day/dusk/night
        arguments, e.g.
        python3 tool/process_garden_backgrounds.py \
            --dawn /tmp/src-dawn.webp --day /tmp/src-day.webp \
            --dusk /tmp/src-dusk.webp --night /tmp/src-night.webp
Output: assets/images/garden/bg_{dawn,day,dusk,night}.webp
        1080x1920 (or smaller if the source crop is smaller), pre-blurred
        (Gaussian sigma ~40 at 1080 wide, DESIGN_SYSTEM.md section 6/10),
        luminance-capped (dark variants) / luminance-floored (day) so the
        section 2.1 glass contrast ratios hold on the WORST pixel, each
        file < 150 KB.

Contrast model (worst pixel, scanned after processing):
  dark variants: Cream #F4EEE3 and Sage 200 #C9DCC4 text on dark glass
                 (white 10% fill, the strongest fill in the 6-10% range)
                 over the brightest background pixel must stay >= 4.5:1.
                 A relative-luminance cap of ~0.055 guarantees this with
                 margin (grey-equivalent ~66 -> Sage ~5.1:1, Cream ~6.4:1).
  day variant  : Forest 950 #0B1F16 and Pine 600 #2F6B4A text on light
                 glass (white 55% fill, the weakest fill in the 55-70%
                 range) over the darkest background pixel must stay
                 >= 4.5:1, which needs a bright, mist-washed floor.
"""
import argparse
import io
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

TARGET_W, TARGET_H = 1080, 1920
MAX_BYTES = 150_000

# Per-variant grading. tint multiplies RGB; blend mixes toward a token
# colour; lum_cap / lum_floor bound relative luminance (linear light).
VARIANTS = {
    # Golden dawn glow, kept dark enough for Cream/Sage on dark glass.
    # Brightness < 1 pulls the mean well under the cap so the cap only
    # tames peaks instead of flattening the whole sky to one tone.
    "dawn": dict(tint=(1.14, 0.99, 0.78), blend=((11, 31, 22), 0.10),
                 brightness=0.66, saturation=1.35,
                 lum_cap=0.060, lum_floor=None),
    # Bright sage/mist day: washed toward Mist 50 with a high floor so
    # Pine 600 on 55% white glass stays >= 4.5:1 on the darkest pixel.
    "day": dict(tint=(0.94, 1.05, 0.93), blend=((238, 243, 236), 0.16),
                brightness=1.0, saturation=1.30,
                lum_cap=None, lum_floor=0.40),
    # Terracotta-amber dusk over deep forest shadow.
    "dusk": dict(tint=(1.18, 0.92, 0.74), blend=((11, 31, 22), 0.12),
                 brightness=0.62, saturation=1.40,
                 lum_cap=0.055, lum_floor=None),
    # Deep green-black night, faint river-teal moonlight.
    "night": dict(tint=(0.82, 1.00, 1.10), blend=((11, 31, 22), 0.16),
                  brightness=0.78, saturation=1.25,
                  lum_cap=0.045, lum_floor=None),
}


def srgb_to_linear(a):
    a = a / 255.0
    return np.where(a <= 0.04045, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)


def relative_luminance(rgb):
    lin = srgb_to_linear(rgb.astype(np.float64))
    return 0.2126 * lin[..., 0] + 0.7152 * lin[..., 1] + 0.0722 * lin[..., 2]


def luminance_of(colour):
    return float(relative_luminance(np.array([[colour]], dtype=np.float64))[0, 0])


def contrast(lum_a, lum_b):
    hi, lo = max(lum_a, lum_b), min(lum_a, lum_b)
    return (hi + 0.05) / (lo + 0.05)


def crop_portrait(img):
    """Centre-crop to 9:16, resize to 1080x1920 unless source is smaller."""
    w, h = img.size
    crop_w = min(w, int(h * 9 / 16))
    crop_h = int(crop_w * 16 / 9)
    if crop_h > h:
        crop_h = h
        crop_w = int(crop_h * 9 / 16)
    left, top = (w - crop_w) // 2, (h - crop_h) // 2
    img = img.crop((left, top, left + crop_w, top + crop_h))
    if crop_w >= TARGET_W:
        img = img.resize((TARGET_W, TARGET_H), Image.LANCZOS)
    return img


def grade(img, cfg):
    a = np.asarray(img).astype(np.float64)
    a *= np.array(cfg["tint"]) * cfg["brightness"]
    grey = (0.2126 * a[..., 0] + 0.7152 * a[..., 1]
            + 0.0722 * a[..., 2])[..., None]
    a = grey + (a - grey) * cfg["saturation"]
    colour, alpha = cfg["blend"]
    a = a * (1 - alpha) + np.array(colour, dtype=np.float64) * alpha
    a = np.clip(a, 0, 255)

    if cfg["lum_cap"] is not None:
        lum = relative_luminance(a)
        over = lum > cfg["lum_cap"]
        if over.any():
            # Scale in linear light so hue is preserved exactly.
            lin = srgb_to_linear(a)
            factor = np.ones_like(lum)
            factor[over] = cfg["lum_cap"] / lum[over]
            lin *= factor[..., None]
            a = np.where(lin <= 0.0031308, lin * 12.92,
                         1.055 * lin ** (1 / 2.4) - 0.055) * 255.0
    if cfg["lum_floor"] is not None:
        # Soft affine lift toward white: compresses the range upward so
        # the darkest pixel reaches the floor without hard clipping.
        # Solve lift L (0..255) with luminance(L grey) == floor, then
        # out = L + in * (255 - L) / 255.
        lo, hi = 0.0, 255.0
        for _ in range(40):
            mid = (lo + hi) / 2
            if luminance_of((mid, mid, mid)) < cfg["lum_floor"]:
                lo = mid
            else:
                hi = mid
        lift = hi
        a = lift + a * (255.0 - lift) / 255.0
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGB")


def worst_case_contrast(img, variant):
    """True worst-pixel glass contrast, scanned over every pixel."""
    a = np.asarray(img).astype(np.float64)
    if variant == "day":
        eff = 0.55 * 255.0 + 0.45 * a          # weakest light glass
        lum = relative_luminance(eff)
        darkest = float(lum.min())
        return {
            "Forest950 on 55% glass (darkest px)":
                contrast(luminance_of((11, 31, 22)), darkest),
            "Pine600 on 55% glass (darkest px)":
                contrast(luminance_of((47, 107, 74)), darkest),
        }
    eff = 0.10 * 255.0 + 0.90 * a              # strongest dark glass
    lum = relative_luminance(eff)
    brightest = float(lum.max())
    return {
        "Cream on 10% glass (brightest px)":
            contrast(luminance_of((244, 238, 227)), brightest),
        "Sage200 on 10% glass (brightest px)":
            contrast(luminance_of((201, 220, 196)), brightest),
    }


def save_under_budget(img, path):
    for quality in (82, 78, 74, 70, 64, 58, 50):
        buf = io.BytesIO()
        img.save(buf, "WEBP", quality=quality, method=6)
        if buf.tell() < MAX_BYTES:
            with open(path, "wb") as fh:
                fh.write(buf.getvalue())
            return quality, buf.tell()
    raise SystemExit(f"{path}: cannot fit under {MAX_BYTES} bytes")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in VARIANTS:
        parser.add_argument(f"--{name}", required=True,
                            help=f"generated source image for bg_{name}")
    parser.add_argument(
        "--out-dir",
        default=os.path.join(os.path.dirname(os.path.abspath(__file__)),
                             "..", "assets", "images", "garden"))
    args = parser.parse_args()
    os.makedirs(args.out_dir, exist_ok=True)

    for name, cfg in VARIANTS.items():
        src = getattr(args, name)
        img = Image.open(src).convert("RGB")
        src_size = img.size
        img = crop_portrait(img)
        sigma = 40.0 * img.size[0] / TARGET_W
        img = img.filter(ImageFilter.GaussianBlur(radius=sigma))
        img = grade(img, cfg)
        # Tiny re-blur smooths any grading banding; negligible vs sigma 40.
        img = img.filter(ImageFilter.GaussianBlur(radius=2))
        out = os.path.join(args.out_dir, f"bg_{name}.webp")
        quality, size = save_under_budget(img, out)
        lum = relative_luminance(np.asarray(img).astype(np.float64))
        checks = worst_case_contrast(Image.open(out).convert("RGB"), name)
        print(f"bg_{name}.webp src={src_size} out={img.size} "
              f"bytes={size} q={quality} sigma={sigma:.1f} "
              f"lum mean={lum.mean():.4f} min={lum.min():.4f} "
              f"max={lum.max():.4f}")
        for label, ratio in checks.items():
            flag = "OK " if ratio >= 4.5 else "FAIL"
            print(f"    [{flag}] {label}: {ratio:.2f}:1")
            if ratio < 4.5:
                sys.exit(f"contrast failure in bg_{name}.webp")


if __name__ == "__main__":
    main()
