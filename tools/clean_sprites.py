#!/usr/bin/env python3
"""v6 sprite root-clean: remove baked white ground discs, stray
fragments from neighbouring sheet figures, and white halo fringe.

Rules (conservative, character sprites only):
- Near-white, low-saturation pixels connected to the image border in
  the lower 35% (the painted ground disc / enclosed background) become
  transparent. Eyes/teeth/aprons are interior and untouched because
  they are not border-connected through near-white.
- Alpha components smaller than 1.2% of the largest component are
  stray fragments of adjacent figures -> removed.
- One-pixel alpha erosion + white despill on the edge ring kills the
  light halo against dark scenes.
Portrait/blink/mouth crops are skipped (framed/medallion use).
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = os.path.join(os.path.dirname(__file__), "..", "assets", "characters")
SKIP_PREFIX = ("portrait", "blink", "mouth_")


def clean(path):
    im = Image.open(path).convert("RGBA")
    a = np.array(im).astype(np.int16)
    h, w = a.shape[:2]
    rgb, alpha = a[:, :, :3], a[:, :, 3]
    mx, mn = rgb.max(2), rgb.min(2)
    near_white = (mn > 225) & ((mx - mn) < 18) & (alpha > 160)
    # Border-connected near-white in lower part = ground disc/background.
    lab, n = ndimage.label(near_white)
    border = set(np.unique(np.concatenate(
        [lab[0, :], lab[-1, :], lab[:, 0], lab[:, -1]]))) - {0}
    remove = np.zeros_like(near_white)
    for i in border:
        comp = lab == i
        ys = np.where(comp.any(1))[0]
        if len(ys) and ys.min() > h * 0.45:  # disc lives low
            remove |= comp
    # Painted ground disc: light-grey, low-saturation ellipse in the
    # bottom band, split into pieces by the feet. Components wholly
    # below 86% height with grey value are disc, never costume (aprons
    # and robes extend well above that line).
    grey = (mn > 145) & ((mx - mn) < 34) & (alpha > 160)
    lab, n = ndimage.label(grey)
    for i in range(1, n + 1):
        comp = lab == i
        ys = np.where(comp.any(1))[0]
        if len(ys) and ys.min() > h * 0.86 and comp.sum() > 30:
            remove |= comp
    # Disc often merges with cream costume into one component; the
    # bottom 9% band itself is disc/shadow for human figures (shoes
    # are saturated brown and survive). Animals keep white paws.
    if os.path.basename(os.path.dirname(path)) not in ("cat", "camel"):
        band = np.zeros_like(grey)
        band[int(h * 0.91):, :] = True
        remove |= grey & band
    alpha = np.where(remove, 0, alpha)
    # Stray fragments.
    solid = alpha > 40
    lab, n = ndimage.label(solid)
    if n > 1:
        sizes = ndimage.sum(solid, lab, range(1, n + 1))
        keep = np.zeros_like(solid)
        for i, s in enumerate(sizes, 1):
            if s >= max(24, sizes.max() * 0.025):
                keep |= lab == i
        alpha = np.where(keep, alpha, 0)
    # De-halo: erode alpha 1px, despill bright edge pixels.
    solid = alpha > 40
    eroded = ndimage.binary_erosion(solid)
    edge = solid & ~eroded
    alpha = np.where(edge, (alpha * 0.35).astype(np.int16), alpha)
    bright = edge & (mn > 200)
    rgb = rgb.copy()
    rgb[bright] = (rgb[bright] * 0.82).astype(np.int16)
    out = np.dstack([rgb, alpha]).clip(0, 255).astype(np.uint8)
    # Trim fully transparent border but keep 2px padding.
    ys, xs = np.where(out[:, :, 3] > 8)
    if len(ys):
        y0, y1 = max(0, ys.min() - 2), min(h, ys.max() + 3)
        x0, x1 = max(0, xs.min() - 2), min(w, xs.max() + 3)
        out = out[y0:y1, x0:x1]
    Image.fromarray(out).save(path, "WEBP", quality=92, method=6)
    return int(remove.sum())


def main():
    total = 0
    for d in sorted(os.listdir(ROOT)):
        full = os.path.join(ROOT, d)
        if not os.path.isdir(full):
            continue
        for f in sorted(os.listdir(full)):
            if not f.endswith(".webp") or f.startswith(SKIP_PREFIX):
                continue
            removed = clean(os.path.join(full, f))
            if removed:
                print(f"{d}/{f}: disc pixels removed {removed}")
                total += removed
    print("total disc pixels removed:", total)


if __name__ == "__main__":
    sys.exit(main())
