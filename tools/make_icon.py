"""Original app icon for «سفر واژه‌ها»: teal rounded square, gold compass
ring, terracotta needle, cream letter «س». Drawn with PIL, no stock art."""
import math
import os

from PIL import Image, ImageDraw, ImageFont

S = 1024
img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(img)
TEAL = (10, 94, 89, 255)
TEAL_D = (7, 66, 63, 255)
GOLD = (217, 164, 65, 255)
TERRA = (201, 106, 62, 255)
CREAM = (255, 247, 234, 255)

d.rounded_rectangle([0, 0, S, S], radius=220, fill=TEAL)
d.rounded_rectangle([0, S * 0.55, S, S], radius=220, fill=TEAL_D)
d.rectangle([0, S * 0.55, S, S * 0.72], fill=TEAL_D)

cx = cy = S / 2
r = S * 0.34
d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=GOLD, width=34)
d.ellipse(
    [cx - r * 0.82, cy - r * 0.82, cx + r * 0.82, cy + r * 0.82],
    fill=CREAM,
)
# Compass ticks
for i in range(8):
    a = i * math.pi / 4
    x1, y1 = cx + r * 0.88 * math.cos(a), cy + r * 0.88 * math.sin(a)
    x2, y2 = cx + r * 0.98 * math.cos(a), cy + r * 0.98 * math.sin(a)
    d.line([x1, y1, x2, y2], fill=GOLD, width=20)
# Needle (NE terracotta, SW teal)
for ang, col in [(-math.pi / 4, TERRA), (3 * math.pi / 4, TEAL)]:
    tip = (cx + r * 0.72 * math.cos(ang), cy + r * 0.72 * math.sin(ang))
    left = (
        cx + r * 0.20 * math.cos(ang + math.pi / 2),
        cy + r * 0.20 * math.sin(ang + math.pi / 2),
    )
    right = (
        cx + r * 0.20 * math.cos(ang - math.pi / 2),
        cy + r * 0.20 * math.sin(ang - math.pi / 2),
    )
    d.polygon([tip, left, right], fill=col)
d.ellipse([cx - 42, cy - 42, cx + 42, cy + 42], fill=GOLD)
# Letter س under the compass
font = ImageFont.truetype(
    "assets/fonts/NotoNaskhArabic-Bold.ttf", int(S * 0.20)
)
d.text((cx, S * 0.90), "س", font=font, fill=CREAM, anchor="mm")

os.makedirs("assets/icon", exist_ok=True)
img.save("assets/icon/icon-1024.png")
for size, path in [
    (48, "android/app/src/main/res/mipmap-mdpi/ic_launcher.png"),
    (72, "android/app/src/main/res/mipmap-hdpi/ic_launcher.png"),
    (96, "android/app/src/main/res/mipmap-xhdpi/ic_launcher.png"),
    (144, "android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png"),
    (192, "android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png"),
    (192, "web/icons/Icon-192.png"),
    (512, "web/icons/Icon-512.png"),
    (192, "web/icons/Icon-maskable-192.png"),
    (512, "web/icons/Icon-maskable-512.png"),
    (32, "web/favicon.png"),
]:
    img.resize((size, size), Image.LANCZOS).save(path)
    print("wrote", path)
