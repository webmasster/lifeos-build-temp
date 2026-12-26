#!/usr/bin/env python3
"""Build Living Garden launcher-icon resources (Step 4b).

Sources (generated in parallel by the coordinator, DESIGN_SYSTEM.md
section 10): assets/images/garden/app_icon_foreground.png,
app_icon_background.png, app_icon_monochrome.png (432x432).
If those are absent, a hand-drawn sprout is rendered instead so the
build never blocks on artwork; the report must say which path ran.

Outputs (all under android/app/src/main/res/):
  drawable-nodpi/ic_launcher_{foreground,background,monochrome}.png
      copied verbatim; the adaptive-icon XML insets the foreground
      and monochrome by 13% so the subject (78% of canvas height)
      lands inside the 61% adaptive safe zone.
  mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png
      legacy icon: background + foreground composited, rounded
      corners (pre-adaptive launchers, API < 26).
  mipmap-*/ic_launcher_round.png — same, circle-masked.

Run from app/:  python3 tool/make_garden_icon.py
Requires Pillow.
"""

from pathlib import Path

from PIL import Image, ImageDraw

APP = Path(__file__).resolve().parent.parent
ASSETS = APP / "assets" / "images" / "garden"
RES = APP / "android" / "app" / "src" / "main" / "res"

FOREST_950 = (11, 31, 22)      # GardenTokens forest950 #0B1F16
PINE_600 = (47, 107, 74)       # #2F6B4A
MOSS_400 = (111, 160, 122)     # #6FA07A
SAGE_200 = (201, 220, 196)     # #C9DCC4
TERRACOTTA = (196, 122, 77)    # #C47A4D
AMBER = (227, 165, 60)         # #E3A53C

DENSITIES = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
# Foreground scale inside the legacy canvas / adaptive inset.
FG_SCALE = 0.74


def hand_drawn_foreground(size: int = 432) -> Image.Image:
    """Fallback sprout-in-pot, drawn only if generated art is absent."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    s = size / 432
    cx = size / 2
    # Stem
    d.line([(cx, 300 * s), (cx, 190 * s)], fill=MOSS_400 + (255,), width=int(16 * s))
    # Leaves (two ellipses angled by polygon approximation)
    d.ellipse([cx - 130 * s, 120 * s, cx - 6 * s, 215 * s], fill=MOSS_400 + (255,))
    d.ellipse([cx + 6 * s, 95 * s, cx + 130 * s, 190 * s], fill=SAGE_200 + (255,))
    # Amber bud
    d.ellipse([cx - 26 * s, 62 * s, cx + 26 * s, 150 * s], fill=AMBER + (255,))
    # Pot rim + body
    d.rounded_rectangle([cx - 105 * s, 292 * s, cx + 105 * s, 338 * s],
                        radius=18 * s, fill=TERRACOTTA + (255,))
    d.polygon([(cx - 88 * s, 338 * s), (cx + 88 * s, 338 * s),
               (cx + 66 * s, 408 * s), (cx - 66 * s, 408 * s)],
              fill=(165, 102, 65, 255))  # terracottaFillStrong #A56641
    return img


def hand_drawn_background(size: int = 432) -> Image.Image:
    img = Image.new("RGB", (size, size), FOREST_950)
    glow = Image.new("RGB", (size, size), FOREST_950)
    d = ImageDraw.Draw(glow)
    for r in range(size // 2, 0, -8):
        t = 1 - r / (size / 2)
        color = tuple(int(FOREST_950[i] + (PINE_600[i] - FOREST_950[i]) * t * 0.8)
                      for i in range(3))
        d.ellipse([size * 0.28 - r, size * 0.22 - r,
                   size * 0.28 + r, size * 0.22 + r], fill=color)
    return glow


def load_sources() -> tuple[Image.Image, Image.Image, Image.Image, str]:
    fg_p = ASSETS / "app_icon_foreground.png"
    bg_p = ASSETS / "app_icon_background.png"
    mono_p = ASSETS / "app_icon_monochrome.png"
    if fg_p.exists() and bg_p.exists() and mono_p.exists():
        return (Image.open(fg_p).convert("RGBA"),
                Image.open(bg_p).convert("RGB"),
                Image.open(mono_p).convert("RGBA"),
                "generated")
    fg = hand_drawn_foreground()
    mono = Image.new("RGBA", fg.size, (255, 255, 255, 0))
    mono.putalpha(fg.getchannel("A"))
    return fg, hand_drawn_background(), mono, "hand-drawn fallback"


def composite(fg: Image.Image, bg: Image.Image, size: int) -> Image.Image:
    canvas = bg.resize((size, size), Image.LANCZOS).convert("RGBA")
    fg_size = round(size * FG_SCALE)
    subject = fg.resize((fg_size, fg_size), Image.LANCZOS)
    offset = (size - fg_size) // 2
    canvas.alpha_composite(subject, (offset, offset))
    return canvas


def masked(img: Image.Image, round_icon: bool) -> Image.Image:
    size = img.width
    mask = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(mask)
    if round_icon:
        d.ellipse([0, 0, size - 1, size - 1], fill=255)
    else:
        d.rounded_rectangle([0, 0, size - 1, size - 1],
                            radius=round(size * 0.18), fill=255)
    out = img.copy()
    out.putalpha(mask)
    return out


def main() -> None:
    fg, bg, mono, origin = load_sources()
    print(f"icon source: {origin}")

    nodpi = RES / "drawable-nodpi"
    nodpi.mkdir(parents=True, exist_ok=True)
    fg.save(nodpi / "ic_launcher_foreground.png")
    bg.save(nodpi / "ic_launcher_background.png")
    mono.save(nodpi / "ic_launcher_monochrome.png")
    print("wrote drawable-nodpi/ic_launcher_{foreground,background,monochrome}.png")

    for density, size in DENSITIES.items():
        folder = RES / f"mipmap-{density}"
        folder.mkdir(parents=True, exist_ok=True)
        base = composite(fg, bg, size * 4).resize((size, size), Image.LANCZOS)
        masked(base, round_icon=False).save(folder / "ic_launcher.png")
        masked(base, round_icon=True).save(folder / "ic_launcher_round.png")
        print(f"wrote mipmap-{density}/ic_launcher{{,_round}}.png ({size}px)")


if __name__ == "__main__":
    main()
