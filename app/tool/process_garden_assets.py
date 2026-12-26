#!/usr/bin/env python3
"""Slice Living Garden asset sheets into final WebP assets.

Sources (generated 2026-12-12 with the DESIGN_SYSTEM.md unified STYLE
prompt, one sheet per family so style/pot/light stay consistent):
  assets/images/garden/raw/media-generation-plant-sheet-*.png      4x2, magenta bg
  assets/images/garden/raw/media-generation-hero-sheet-*.png       4x2, opaque
  assets/images/garden/raw/media-generation-onboarding-sheet-*.png 3x2, magenta bg

Magenta cells are chroma-keyed to alpha (despill included). Plant cells
keep their original framing (no trim) so the pot stays registered
across growth stages for cross-fade animation. Hero cells are cropped
16:10 with per-scene vertical offsets. Every output is WebP and is
re-encoded at lower quality until it is under the 150 KB budget.

Native sheet cells are 560px (plants/heroes) and 640px (onboarding),
below the DESIGN_SYSTEM nominal 900/1600/1200 targets; outputs keep
native resolution rather than upscaling blur. Revisit if higher-res
sources are generated later.
"""

import glob
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GARDEN = os.path.join(ROOT, "assets", "images", "garden")
RAW = os.path.join(GARDEN, "raw")
BUDGET = 150 * 1024


def find_sheet(kind):
    hits = sorted(glob.glob(os.path.join(RAW, f"media-generation-{kind}-sheet-*.png")))
    if not hits:
        sys.exit(f"missing {kind} sheet in {RAW}")
    return hits[-1]


def chroma_key(img):
    """Magenta -> alpha with despill. Pink/berry petals survive because
    their green channel is high; pure magenta has green near zero."""
    img = img.convert("RGBA")
    px = img.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            r, g, b, _ = px[x, y]
            d = min(r, b) - g
            if d <= 30:
                continue
            alpha = max(0, 255 - (d - 30) * 4)
            if alpha < 255:
                cap = g + 40
                r, b = min(r, cap), min(b, cap)
            px[x, y] = (r, g, b, alpha)
    return img


def save_webp(img, name):
    path = os.path.join(GARDEN, name)
    for quality in (82, 76, 70, 64, 58):
        img.save(path, "WEBP", quality=quality, method=6)
        if os.path.getsize(path) <= BUDGET:
            break
    size = os.path.getsize(path)
    print(f"{name:34s} {img.size[0]}x{img.size[1]}  {size:7d} B  q={quality}")
    if size > BUDGET:
        print(f"  WARNING over budget: {name}")
    return path


def cells(img, cols, rows):
    w, h = img.size
    cw, ch = w // cols, h // rows
    return [
        img.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
        for r in range(rows)
        for c in range(cols)
    ]


def main():
    plant_names = [
        "plant_stage_1.webp", "plant_stage_2.webp", "plant_stage_3.webp",
        "plant_stage_4.webp", "plant_stage_5.webp", "plant_thirsty.webp",
        "empty_pot.webp", "icon_foreground_source.webp",
    ]
    sheet = Image.open(find_sheet("plant"))
    for name, cell in zip(plant_names, cells(sheet, 4, 2)):
        save_webp(chroma_key(cell), name)

    # App-icon derivatives from the sprout cell (generated source,
    # hand-processed): foreground, monochrome silhouette, background.
    sprout = chroma_key(cells(sheet, 4, 2)[7]).resize((432, 432), Image.LANCZOS)
    sprout.save(os.path.join(GARDEN, "app_icon_foreground.png"))
    mono = Image.new("RGBA", sprout.size, (255, 255, 255, 0))
    mono.putalpha(sprout.getchannel("A"))
    mono.save(os.path.join(GARDEN, "app_icon_monochrome.png"))
    bg = Image.new("RGB", (432, 432), (11, 31, 22))  # Forest 950
    px = bg.load()
    for y in range(432):
        for x in range(432):
            glow = max(0.0, 1.0 - ((x - 110) ** 2 + (y - 90) ** 2) ** 0.5 / 380)
            px[x, y] = (
                int(11 + 36 * glow), int(31 + 76 * glow), int(22 + 52 * glow)
            )
    bg.save(os.path.join(GARDEN, "app_icon_background.png"))
    print("app_icon_foreground/monochrome/background.png  432x432")

    hero_specs = [
        ("hero_goal.webp", 40), ("hero_quit.webp", 80),
        ("hero_learning.webp", 120), ("hero_fitness.webp", 70),
        ("hero_focus.webp", 140), ("hero_coach.webp", 60),
        ("hero_tasks.webp", 110), ("hero_calendar.webp", 120),
    ]
    sheet = Image.open(find_sheet("hero"))
    for (name, y0), cell in zip(hero_specs, cells(sheet, 4, 2)):
        crop = cell.crop((0, y0, cell.size[0], y0 + int(cell.size[0] * 10 / 16)))
        save_webp(crop.convert("RGB"), name)

    onb_names = [
        "onboarding_1_garden.webp", "onboarding_2_habits.webp",
        "onboarding_3_focus.webp", "onboarding_4_growth.webp",
        "celebration_bloom.webp", "watering_can.webp",
    ]
    sheet = Image.open(find_sheet("onboarding"))
    onb_cells = cells(sheet, 3, 2)
    for name, cell in zip(onb_names, onb_cells):
        save_webp(chroma_key(cell), name)
    save_webp(chroma_key(onb_cells[0]), "diorama_island.webp")


if __name__ == "__main__":
    main()
