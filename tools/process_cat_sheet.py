#!/usr/bin/env python3
"""Cat sheet (panelled, decorative borders) -> clean alpha sprites.

Boxes are inside the panels so the ornamental borders are excluded;
white removal + trim come from process_character_sheet.
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from PIL import Image  # noqa: E402
from process_character_sheet import remove_white_background, trim  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parent.parent
SHEET = ROOT / "assets" / "characters" / "cat-sheet.jpg"
OUT = ROOT / "assets" / "characters" / "cat"

# name -> (left, upper, right, lower) generous boxes inside panels.
BOXES = {
    "sit": (95, 45, 345, 300),
    "three_quarter": (385, 45, 650, 300),
    "side": (680, 45, 995, 300),
    "back": (1055, 45, 1290, 300),
    "head_happy": (70, 360, 255, 545),
    "head_sleepy": (265, 360, 450, 545),
    "head_smug": (455, 360, 640, 545),
    "head_surprised": (70, 550, 255, 735),
    "head_laugh": (265, 550, 450, 735),
    "head_angry": (455, 550, 640, 735),
    "sleep": (685, 540, 875, 715),
    "stretch": (890, 510, 1085, 720),
    "wave": (1080, 505, 1280, 720),
}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    sheet = Image.open(SHEET).convert("RGB")
    for name, box in BOXES.items():
        crop = sheet.crop(box)
        cut = trim(remove_white_background(crop))
        if max(cut.size) > 640:
            cut.thumbnail((640, 640), Image.LANCZOS)
        cut.save(OUT / f"{name}.webp", quality=88, method=6)
        print(name, cut.size)
    # Square portrait from the happy head for medallions/share cards.
    head = Image.open(OUT / "head_happy.webp")
    side = max(head.size)
    canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    canvas.alpha_composite(head, ((side - head.width) // 2,
                                  (side - head.height) // 2))
    canvas.resize((320, 320), Image.LANCZOS).save(
        OUT / "portrait.webp", quality=88, method=6)
    print("portrait", (320, 320))


if __name__ == "__main__":
    main()
