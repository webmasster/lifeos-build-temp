#!/usr/bin/env python3
"""Process generated original art into game assets.

- Character sheet (magenta bg) -> chroma-keyed transparent pose sprites.
- Portrait sheet (magenta bg) -> transparent bust portraits for lip-sync.
- City sheet -> 6 city scene panels.
- Hero key art + pattern -> resized/compressed.
Outputs WebP into assets/art/. Source art stays in assets/art-src/.
"""
import os
import numpy as np
from PIL import Image, ImageFilter

ROOT = os.path.join(os.path.dirname(__file__), "..")
SRC = os.path.join(ROOT, "assets", "art-src")
OUT = os.path.join(ROOT, "assets", "art")
os.makedirs(OUT, exist_ok=True)

CHAR_SHEET = "media-generation-premium-illustrated-2d-mobile-0-46032c9f-1367-4cc4-b85d-4f92522e8a33.webp"
CITY_SHEET = "media-generation-premium-illustrated-2d-mobile-0-ed54d0d1-61e2-4221-8301-6eeabeb071e9.webp"
HERO = "media-generation-premium-illustrated-2d-mobile-0-e42bb898-334a-461c-9a36-a9025a3f53d3.webp"
PATTERN = "media-generation-seamless-decorative-pattern-te-0-be5d4c33-d4e0-4b92-b3e2-771bf2f2aaef.webp"
PORTRAITS = "media-generation-premium-illustrated-2d-mobile-0-751ea293-9796-4c92-a243-2421e87a2c57.webp"
HOSTS = "media-generation-premium-illustrated-2d-mobile-0-418a8a4e-dfbd-4974-998c-7888851aa0de.webp"
HOST_PORTRAITS = "media-generation-premium-illustrated-2d-mobile-0-6c24af90-ab2a-4851-b618-d86d038cd153.webp"


def chroma_key(img: Image.Image) -> Image.Image:
    """Remove magenta background with soft edge + despill."""
    a = np.asarray(img.convert("RGB")).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    # Magenta dominance: high r & b, low g.
    magenta = np.minimum(r, b) - g
    alpha = np.clip((90.0 - magenta) / 70.0, 0.0, 1.0)
    # Despill: pull r/b toward g where semi-transparent.
    spill = (1.0 - alpha) * np.clip(magenta, 0, None)
    a[..., 0] = np.clip(r - spill * 0.85, 0, 255)
    a[..., 2] = np.clip(b - spill * 0.85, 0, 255)
    out = np.dstack([a, alpha * 255.0]).astype(np.uint8)
    im = Image.fromarray(out, "RGBA")
    # Slight alpha blur for clean edges.
    alpha_im = im.getchannel("A").filter(ImageFilter.GaussianBlur(0.7))
    im.putalpha(alpha_im)
    return im


def save(img: Image.Image, name: str, quality: int = 86):
    path = os.path.join(OUT, name)
    img.save(path, "WEBP", quality=quality, method=6)
    print(f"{name}: {img.width}x{img.height} {os.path.getsize(path)//1024}KB")


def trim(img: Image.Image, pad: int = 10) -> Image.Image:
    bbox = img.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
    if not bbox:
        return img
    x0 = max(0, bbox[0] - pad)
    y0 = max(0, bbox[1] - pad)
    x1 = min(img.width, bbox[2] + pad)
    y1 = min(img.height, bbox[3] + pad)
    return img.crop((x0, y0, x1, y1))


def resize_h(img: Image.Image, h: int) -> Image.Image:
    if img.height <= h:
        return img
    w = round(img.width * h / img.height)
    return img.resize((w, h), Image.LANCZOS)


def resize_w(img: Image.Image, w: int) -> Image.Image:
    if img.width <= w:
        return img
    h = round(img.height * w / img.width)
    return img.resize((w, h), Image.LANCZOS)


# --- Character poses: 4x2 grid on 2560x1600 ---
sheet = Image.open(os.path.join(SRC, CHAR_SHEET)).convert("RGB")
poses = [
    "rahi_wave", "rahi_think", "rahi_celebrate", "rahi_encourage",
    "nane_laugh", "nane_surprised", "osta_laugh", "osta_think",
]
cw, ch = sheet.width // 4, sheet.height // 2
for i, name in enumerate(poses):
    cell = sheet.crop(((i % 4) * cw, (i // 4) * ch, (i % 4 + 1) * cw, (i // 4 + 1) * ch))
    sprite = resize_h(trim(chroma_key(cell)), 620)
    save(sprite, f"{name}.webp", 88)

# --- Portraits: 2x2 grid on 2048x2048 (keep full cell; anchors measured) ---
sheet = Image.open(os.path.join(SRC, PORTRAITS)).convert("RGB")
names = ["portrait_narrator", "portrait_rahi", "portrait_nane", "portrait_osta"]
cw, ch = sheet.width // 2, sheet.height // 2
for i, name in enumerate(names):
    cell = sheet.crop(((i % 2) * cw, (i // 2) * ch, (i % 2 + 1) * cw, (i // 2 + 1) * ch))
    save(resize_w(chroma_key(cell), 640), f"{name}.webp", 88)

# --- Chapter hosts: 3x2 full-body sprites + 3x2 bust portraits ---
host_names = ["tehran", "isfahan", "shiraz", "tabriz", "mashhad", "yazd"]
sheet = Image.open(os.path.join(SRC, HOSTS)).convert("RGB")
# Erase a small floating windcatcher-icon artifact near the Yazd guide's
# head (top-right of his cell) by painting magenta over it before keying.
from PIL import ImageDraw
d = ImageDraw.Draw(sheet)
d.rectangle([sheet.width * 0.795, sheet.height * 0.495,
             sheet.width * 0.845, sheet.height * 0.565], fill=(255, 0, 255))
cw, ch = sheet.width // 3, sheet.height // 2
for i, name in enumerate(host_names):
    cell = sheet.crop(((i % 3) * cw, (i // 3) * ch, (i % 3 + 1) * cw, (i // 3 + 1) * ch))
    save(resize_h(trim(chroma_key(cell)), 620), f"host_{name}.webp", 88)

sheet = Image.open(os.path.join(SRC, HOST_PORTRAITS)).convert("RGB")
cw, ch = sheet.width // 3, sheet.height // 2
for i, name in enumerate(host_names):
    cell = sheet.crop(((i % 3) * cw, (i // 3) * ch, (i % 3 + 1) * cw, (i // 3 + 1) * ch))
    # Square center crop so mouth anchors map like the main portraits.
    side = min(cell.width, cell.height)
    x0 = (cell.width - side) // 2
    cell = cell.crop((x0, 0, x0 + side, side))
    save(resize_w(chroma_key(cell), 640), f"portrait_host_{name}.webp", 88)

# --- Cities: 2x3 panels on 1600x2560, inset to drop cream borders ---
sheet = Image.open(os.path.join(SRC, CITY_SHEET)).convert("RGB")
cities = ["tehran", "isfahan", "shiraz", "tabriz", "mashhad", "yazd"]
cw, ch = sheet.width // 2, sheet.height // 3
for i, name in enumerate(cities):
    x0, y0 = (i % 2) * cw, (i // 2) * ch
    inset = 16
    cell = sheet.crop((x0 + inset, y0 + inset, x0 + cw - inset, y0 + ch - inset))
    save(resize_w(cell, 760), f"city_{name}.webp", 84)

# --- Hero + pattern ---
save(resize_w(Image.open(os.path.join(SRC, HERO)).convert("RGB"), 1400), "hero.webp", 84)
save(resize_w(Image.open(os.path.join(SRC, PATTERN)).convert("RGB"), 1024), "pattern.webp", 86)

total = sum(os.path.getsize(os.path.join(OUT, f)) for f in os.listdir(OUT))
print(f"TOTAL assets/art: {total/1024/1024:.2f} MB")
