#!/usr/bin/env python3
"""Re-measure eye anchors from the bundled pose renders.

Lane A pixel audit (owner verdict 2026-12-15). The
shipped anchors derived cx/cy from the native-cell
detection that positioned each figure, which forced
cx = 0.5 and, where that detection had picked
brows/mouth or fallen back, put cy tens of px off the
eyes. This script
measures both eye centres on every final 768 render
(detect_eye_pair + EYE_OVERRIDES in
process_character_assets.py), rewrites
lib/features/character/character_anchors.dart with
cx/cy/sep/tilt from those measurements (top/w preserved:
skull-worn pieces keep their seating), and prints the
per-pose delta against the previous anchor.

With --sheets it also writes zoomed face contact sheets
with red crosses at the measured eye centres, light and
dark, to redesign-screenshots/character-eye-anchors-*.png
— the visual proof for all 6 characters x 28 poses/frames.
(Glasses were removed by owner order 2026-12-16.)
"""
import math
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from process_character_assets import (  # noqa: E402
    ALL_POSES,
    CHAR,
    EYE_OVERRIDES,
    KINDS,
    ROOT,
    detect_eye_pair,
    eye_anchor,
    format_anchors,
)

ANCHORS_DART = ROOT / "lib" / "features" / "character" / "character_anchors.dart"
SHOTS = ROOT.parent / "redesign-screenshots"


def read_existing():
    """{(kind, pose): (cx, cy, top, w)} from the current
    anchors file (either the 4- or 6-field format)."""
    text = ANCHORS_DART.read_text()
    out = {}
    for m in re.finditer(
            r"'(\w+)/(\w+)': \(\s*cx: ([\d.]+),\s*cy: ([\d.]+),\s*"
            r"top: ([\d.]+),\s*w: ([\d.]+)", text):
        out[(m.group(1), m.group(2))] = tuple(map(float, m.groups()[2:]))
    return out


def measure():
    existing = read_existing()
    anchors, eyes, rows = {}, {}, []
    for kind in KINDS:
        for pose in ALL_POSES:
            img = Image.open(CHAR / kind / f"pose_{pose}.webp").convert("RGBA")
            override = EYE_OVERRIDES.get(f"{kind}/{pose}")
            if override is not None:
                lx, ly, rx, ry = override
                pair = ((float(lx), float(ly)), (float(rx), float(ry)))
                source = "override"
            else:
                pair = detect_eye_pair(np.asarray(img).astype(np.float32))
                source = "detected"
            assert pair is not None, f"no eye pair {kind}/{pose}"
            cx, cy, sep, tilt = eye_anchor(pair)
            old = existing[(kind, pose)]
            anchors[(kind, pose)] = (cx, cy, old[2], old[3], sep, tilt)
            eyes[(kind, pose)] = pair
            rows.append((kind, pose, pair, cx, cy, sep, tilt, source, old))
    return anchors, eyes, rows


def sheets(eyes):
    SHOTS.mkdir(exist_ok=True)
    tile_w, tile_h, label_h, cols = 264, 198, 18, 4
    rows = (len(ALL_POSES) + cols - 1) // cols
    for bg, name in [((245, 245, 247), "light"), ((18, 18, 24), "dark")]:
        ink = (0, 0, 0) if name == "light" else (255, 255, 255)
        for kind in KINDS:
            sheet = Image.new(
                "RGB", (cols * tile_w, rows * (tile_h + label_h)), bg)
            draw = ImageDraw.Draw(sheet)
            for i, pose in enumerate(ALL_POSES):
                pair = eyes[(kind, pose)]
                (lx, ly), (rx, ry) = pair
                cx, cy = (lx + rx) / 2, (ly + ry) / 2
                sep = math.hypot(rx - lx, ry - ly)
                tilt = math.degrees(math.atan2(ry - ly, rx - lx))
                img = Image.open(
                    CHAR / kind / f"pose_{pose}.webp").convert("RGBA")
                # Zoomed face crop: 176x132 around the eyes.
                x0, y0 = int(cx - 88), int(cy - 60)
                crop = Image.new("RGBA", (176, 132), (0, 0, 0, 0))
                crop.alpha_composite(img, (-x0, -y0))
                crop = crop.resize((tile_w, tile_h), Image.LANCZOS)
                x = (i % cols) * tile_w
                y = (i // cols) * (tile_h + label_h)
                sheet.paste(crop, (x, y), crop)
                for ex, ey in pair:  # eye-centre crosses
                    tx, ty = x + (ex - x0) * 1.5, y + (ey - y0) * 1.5
                    draw.line([(tx - 6, ty), (tx + 6, ty)],
                              fill=(255, 0, 0), width=2)
                    draw.line([(tx, ty - 6), (tx, ty + 6)],
                              fill=(255, 0, 0), width=2)
                draw.text((x + 4, y + tile_h + 3),
                          f"{kind}/{pose} sep={sep:.0f} tilt={tilt:+.0f}",
                          fill=ink)
            path = SHOTS / f"character-eye-anchors-{kind}-{name}.png"
            sheet.save(path, optimize=True)
            print("sheet ->", path)


def main():
    anchors, eyes, rows = measure()
    worst = []
    for kind, pose, pair, cx, cy, sep, tilt, source, old in rows:
        dx, dy = (cx - old[0]) * 768, (cy - old[1]) * 768
        worst.append((abs(dx) + abs(dy), kind, pose, dx, dy))
        print(f"{kind:6} {pose:10} L=({pair[0][0]:.0f},{pair[0][1]:.0f}) "
              f"R=({pair[1][0]:.0f},{pair[1][1]:.0f}) cx={cx * 768:.0f} "
              f"cy={cy * 768:.0f} sep={sep * 768:.0f} "
              f"tilt={math.degrees(tilt):+.1f} {source:8} "
              f"old-anchor delta=({dx:+.0f},{dy:+.0f})px")
    ANCHORS_DART.write_text(format_anchors(anchors))
    print("anchors ->", ANCHORS_DART)
    print("largest old-anchor errors (px):")
    for total, kind, pose, dx, dy in sorted(worst, reverse=True)[:12]:
        print(f"  {kind}/{pose}: dx={dx:+.0f} dy={dy:+.0f}")
    if "--sheets" in sys.argv:
        sheets(eyes)


if __name__ == "__main__":
    main()
