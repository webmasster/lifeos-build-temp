#!/usr/bin/env python3
"""Slice 8-frame walk sheets: white->alpha (unblend, no halo),
connected components sorted by x, common canvas with feet baseline
registered to the bottom, saved as walk_0..7.webp per character."""
import pathlib
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = pathlib.Path(__file__).resolve().parent.parent

for name in ["rahi", "cat", "camel"]:
    src = ROOT / f"assets/characters/{name}-walk-sheet.jpg"
    img = Image.open(src).convert("RGB")
    a = np.asarray(img).astype(np.float32)
    # alpha from distance to white; unblend foreground color
    d = 255.0 - a.min(axis=2)
    alpha = np.clip((d - 12) / 90.0, 0, 1)
    fg = np.where(alpha[..., None] > 0.01,
                  (a - (1 - alpha[..., None]) * 255) / np.maximum(alpha[..., None], 0.01),
                  0)
    fg = np.clip(fg, 0, 255)
    mask = alpha > 0.25
    lab, n = ndimage.label(mask)
    objs = ndimage.find_objects(lab)
    comps = []
    for i, sl in enumerate(objs, 1):
        area = (lab[sl] == i).sum()
        if area > 800:
            comps.append((sl[1].start, i, sl))
    comps.sort()
    print(name, "components", len(comps))
    assert len(comps) == 8, (name, len(comps))
    frames = []
    for _, i, sl in comps:
        m = lab[sl] == i
        al = np.where(m, alpha[sl], 0)
        rgba = np.dstack([fg[sl], al * 255]).astype(np.uint8)
        frames.append(Image.fromarray(rgba, "RGBA"))
    W = max(f.width for f in frames)
    H = max(f.height for f in frames)
    out = ROOT / f"assets/characters/{name}"
    for idx, f in enumerate(frames):
        canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        # feet baseline: bottom-aligned; horizontally centered
        canvas.alpha_composite(f, ((W - f.width) // 2, H - f.height))
        canvas.save(out / f"walk_{idx}.webp", quality=92)
    print(name, "canvas", W, H)
print("done")
