#!/usr/bin/env python3
"""Character-sheet pipeline: owner-supplied sheets -> game-ready crops.

Each sheet (white background, turnaround + expression heads + mouth
visemes + action poses) drops in here: flood-fill removes the white
background (enclosed whites like shirts/teeth/map survive), edges are
feathered and de-spilled so no white halo remains, then named crops are
trimmed and saved as WebP under assets/characters/<name>/.

Add a new character by adding its crop boxes to SHEETS below (boxes are
generous; trimming finds the exact sprite). Layouts may differ per
sheet, so boxes are per character.
"""
import pathlib

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parent.parent
CHARS = ROOT / "assets" / "characters"

# Layout spec: rows of element names, left to right, as drawn on the
# sheet. Element boxes are detected automatically (connected
# components), so future sheets with the same layout drop straight in.
SHEETS = {
    "rahi": {
        "sheet": "rahi-sheet.jpg",
        "rows": [
            ["front", "three_quarter", "side", "back"],
            ["head_happy", "head_laugh", "head_think",
             "head_surprised", "head_smile", "head_joy"],
            ["mouth_closed", "mouth_slight", "mouth_open",
             "mouth_round", "mouth_teeth", "wave", "walk", "jump"],
        ],
    },
    "villain": {
        "sheet": "villain-sheet.jpg",
        "rows": [
            ["front", "three_quarter", "side", "back"],
            ["head_smile", "head_glow", "head_laugh",
             "head_surprised", "head_angry", "head_smirk"],
            ["mouth_closed", "mouth_slight", "mouth_open",
             "mouth_round", "mouth_teeth", "hourglass", "pointing",
             "magic"],
        ],
    },
    "camel": {
        "sheet": "camel-sheet.jpg",
        "rows": [
            ["front", "three_quarter", "side", "back"],
            ["head_smile", "head_laugh", "head_sleepy",
             "head_surprised", "head_smug", "head_love"],
            ["walk", "sit", "jump"],
        ],
    },
    "naneh": {
        "sheet": "naneh-ghesseh-sheet.jpg",
        "rows": [
            ["front", "three_quarter", "side", "back"],
            ["head_smile", "head_laugh", "head_story",
             "head_surprised", "head_scold", "head_wink"],
            ["mouth_closed", "mouth_slight", "mouth_open",
             "mouth_round", "mouth_teeth", "wave", "walk", "thumbs_up"],
        ],
    },
    "osta": {
        "sheet": "osta-sheet.jpg",
        "rows": [
            ["front", "three_quarter", "side", "back"],
            ["head_smile", "head_laugh", "head_think",
             "head_surprised", "head_angry", "head_joy"],
            ["mouth_closed", "mouth_slight", "mouth_open",
             "mouth_round", "mouth_teeth", "hammer", "working",
             "arms_crossed"],
        ],
    },
    "narrator": {
        "sheet": "narrator-sheet.jpg",
        "rows": [
            ["front", "three_quarter", "side", "back"],
            ["head_smile", "head_gentle", "head_laugh",
             "head_shush", "head_surprised", "head_think"],
            ["mouth_closed", "mouth_slight", "mouth_open",
             "mouth_round", "mouth_teeth", "reading", "pointing",
             "beads"],
        ],
    },
    "host_tehran": {
        "sheet": "host-tehran-sheet.jpg",
        "rows": [
            ["front", "three_quarter", "side", "back"],
            ["head_smile", "head_laugh", "head_wink",
             "head_surprised", "head_proud", "head_joy"],
            ["mouth_closed", "mouth_slight", "mouth_open",
             "mouth_round", "mouth_teeth", "tray", "wave", "coins"],
        ],
    },
    "host_isfahan": {
        "sheet": "host-isfahan-sheet.jpg",
        "rows": [
            ["front", "three_quarter", "side", "back"],
            ["head_smile", "head_laugh", "head_working",
             "head_surprised", "head_proud", "head_joy"],
            ["mouth_closed", "mouth_slight", "mouth_open",
             "mouth_round", "mouth_teeth", "painting", "tile", "bow"],
        ],
    },
    "host_shiraz": {
        "sheet": "host-shiraz-sheet.jpg",
        "rows": [
            ["front", "three_quarter", "side", "back"],
            ["head_smile", "head_laugh", "head_wave",
             "head_surprised", "head_gentle", "head_joy"],
            ["mouth_closed", "mouth_slight", "mouth_open",
             "mouth_round", "mouth_teeth", "rose", "watering",
             "nightingale"],
        ],
    },
    "host_tabriz": {
        "sheet": "host-tabriz-sheet.jpg",
        "rows": [
            ["front", "three_quarter", "side", "back"],
            ["head_smile", "head_laugh", "head_wink",
             "head_surprised", "head_proud", "head_joy"],
            ["mouth_closed", "mouth_slight", "mouth_open",
             "mouth_round", "mouth_teeth", "carpet", "scales",
             "welcome"],
        ],
    },
    "host_mashhad": {
        "sheet": "host-mashhad-sheet.jpg",
        "rows": [
            ["front", "three_quarter", "side", "back"],
            ["head_smile", "head_laugh", "head_talk",
             "head_surprised", "head_think", "head_joy"],
            ["mouth_closed", "mouth_slight", "mouth_open",
             "mouth_round", "mouth_teeth", "herbs", "reading",
             "welcome"],
        ],
    },
    "host_yazd": {
        "sheet": "host-yazd-sheet.jpg",
        "rows": [
            ["front", "three_quarter", "side", "back"],
            ["head_smile", "head_laugh", "head_measuring",
             "head_surprised", "head_think", "head_joy"],
            ["mouth_closed", "mouth_slight", "mouth_open",
             "mouth_round", "mouth_teeth", "pointing", "blueprint",
             "thumbs_up"],
        ],
    },
}


def remove_white_background(img: Image.Image) -> Image.Image:
    """Flood-fill the connected near-white background to transparent,
    feather the edge, and un-blend white spill from edge pixels."""
    rgb = img.convert("RGB")
    w, h = rgb.size
    # Flood fill from every border seed with a tolerance; enclosed
    # whites (shirt, teeth, map, eye highlights) are not reachable.
    marker = (255, 0, 255)
    filled = rgb.copy()
    seeds = [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1),
             (w // 2, 0), (w // 2, h - 1), (0, h // 2), (w - 1, h // 2)]
    for seed in seeds:
        ImageDraw.floodfill(filled, seed, marker, thresh=42)
    arr = np.asarray(filled).astype(np.int16)
    bg = (arr[:, :, 0] > 200) & (arr[:, :, 1] < 90) & (arr[:, :, 2] > 200)
    alpha = np.where(bg, 0, 255).astype(np.uint8)
    # Feather: blur alpha slightly, then re-crisp the interior.
    alpha_img = Image.fromarray(alpha).filter(ImageFilter.GaussianBlur(1.1))
    a = np.asarray(alpha_img).astype(np.float32) / 255.0
    a = np.clip((a - 0.18) / 0.64, 0, 1)  # tighten the soft edge
    src = np.asarray(rgb).astype(np.float32)
    # De-spill: un-blend white from semi-transparent edge pixels.
    safe_a = np.maximum(a, 0.001)[..., None]
    unblended = (src - (1 - safe_a) * 255.0) / safe_a
    out_rgb = np.where(a[..., None] >= 0.999, src, np.clip(unblended, 0, 255))
    out = np.dstack([out_rgb, a * 255]).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def trim(img: Image.Image, pad: int = 4) -> Image.Image:
    bbox = img.getchannel("A").getbbox()
    if bbox is None:
        return img
    x0, y0, x1, y1 = bbox
    return img.crop((
        max(0, x0 - pad), max(0, y0 - pad),
        min(img.width, x1 + pad), min(img.height, y1 + pad),
    ))


def detect_elements(cut: Image.Image, rows: list[list[str]]):
    """Find each drawn element by connected components on the alpha
    mask; drop pale ground-shadow blobs; cluster into layout rows."""
    from scipy import ndimage

    arr = np.asarray(cut)
    mask = arr[:, :, 3] > 24
    labels, count = ndimage.label(mask)
    elements = []
    for i in range(1, count + 1):
        ys, xs = np.where(labels == i)
        if len(xs) < 900:
            continue
        x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
        # Pale, flat ground shadows are not part of the character.
        mean_rgb = arr[ys, xs, :3].mean()
        if mean_rgb > 205 and (y1 - y0) < 30:
            continue
        elements.append((x0, y0, x1 + 1, y1 + 1))
    # Cluster by vertical centre into the expected number of rows.
    elements.sort(key=lambda b: (b[1] + b[3]) / 2)
    bands: list[list] = []
    for box in elements:
        cy = (box[1] + box[3]) / 2
        for band in bands:
            band_cy = sum((b[1] + b[3]) / 2 for b in band) / len(band)
            if abs(cy - band_cy) < 90:
                band.append(box)
                break
        else:
            bands.append([box])
    bands.sort(key=lambda band: sum(b[1] for b in band) / len(band))
    named = {}
    for band, names in zip(bands, rows):
        band.sort(key=lambda b: b[0])
        if len(band) != len(names):
            raise SystemExit(
                f"layout mismatch: row has {len(band)} elements, "
                f"expected {len(names)} {names}; boxes={band}"
            )
        named.update(zip(names, band))
    return named


def feather_ellipse(img: Image.Image) -> Image.Image:
    """Multiply alpha by a soft elliptical falloff so a mouth crop
    blends into the face skin instead of reading as a pasted patch."""
    w, h = img.size
    yy, xx = np.mgrid[0:h, 0:w]
    dx = (xx - w / 2) / (w * 0.52)
    dy = (yy - h / 2) / (h * 0.54)
    d = np.sqrt(dx * dx + dy * dy)
    falloff = np.clip((1.0 - d) / 0.38, 0, 1)
    falloff = falloff * falloff * (3 - 2 * falloff)
    arr = np.asarray(img).astype(np.float32)
    arr[:, :, 3] *= falloff
    return Image.fromarray(arr.astype(np.uint8), "RGBA")


def process(name: str) -> list[str]:
    cfg = SHEETS[name]
    sheet = Image.open(CHARS / cfg["sheet"])
    cut = remove_white_background(sheet)
    boxes = detect_elements(cut, cfg["rows"])
    out_dir = CHARS / name
    out_dir.mkdir(exist_ok=True)
    written = []
    for crop_name, box in boxes.items():
        pad = 5
        piece = cut.crop((
            max(0, box[0] - pad), max(0, box[1] - pad),
            min(cut.width, box[2] + pad), min(cut.height, box[3] + pad),
        ))
        max_h = 640 if crop_name.startswith(("head", "mouth")) else 720
        if piece.height > max_h:
            scale = max_h / piece.height
            piece = piece.resize(
                (round(piece.width * scale), max_h), Image.LANCZOS
            )
        if crop_name.startswith("mouth"):
            piece = feather_ellipse(piece)
        path = out_dir / f"{crop_name}.webp"
        piece.save(path, "WEBP", quality=90, method=6)
        written.append(f"{name}/{crop_name}.webp {piece.size} "
                       f"{path.stat().st_size // 1024}KB")
    return written


if __name__ == "__main__":
    import sys
    names = sys.argv[1:] or list(SHEETS)
    for name in names:
        for line in process(name):
            print(line)
