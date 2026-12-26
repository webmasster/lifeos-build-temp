#!/usr/bin/env python3
"""APK asset slimming (Track C, 2026-12-12). Idempotent-ish: re-running
re-encodes again (lossy WebP), so run once per asset generation.

1. Garden WebPs (bundled + referenced only): re-encode quality 80,
   method 6, native dimensions kept (bg 1080x1920 pre-blurred,
   hero 560x350, plant/onboarding 560-640px squares). Originals were
   ~q85-90; q80 on AI illustrations at display size is visually
   safe, alpha quality stays 100. Measured on the 24 used files:
   see SIZE-REPORT.md. q72 would save ~2x more but risks visible
   banding on the smooth garden gradients — not applied.
   NOT touched: celebration_bloom/watering_can/v4-diorama-* (no
   lib/ reference, unbundled in pubspec instead) and
   icon_foreground_source.webp (not bundled).

2. Launcher icons PNG -> lossless WebP (pixel-identical, verified
   by decode-compare in this script). Resource names unchanged, so
   manifest/adaptive-icon XML need no edits. Lossless WebP needs
   API 18+; minSdk is 24. NOTE: tool/make_garden_icon.py still
   emits PNGs — re-run this script after regenerating icons.

3. Alarm chime WAV -> OGG Vorbis is done with ffmpeg, not here:
     ffmpeg -i android/app/src/main/res/raw/alarm_chime.wav \
       -c:a libvorbis -q:a 5 android/app/src/main/res/raw/alarm_chime.ogg
   (30 s mono 44.1 kHz PCM 2,646,044 B -> ~128 KB; resource name
   `alarm_chime` unchanged, so R.raw.alarm_chime and
   RawResourceAndroidNotificationSound('alarm_chime') keep working;
   MediaPlayer + notification sounds decode Vorbis on all Android.)
"""

import glob
import io
import os
import sys

from PIL import Image

APP_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

USED_WEBPS = [
    "assets/images/garden/bg_dawn.webp",
    "assets/images/garden/bg_day.webp",
    "assets/images/garden/bg_dusk.webp",
    "assets/images/garden/bg_night.webp",
    "assets/images/garden/plant_stage_1.webp",
    "assets/images/garden/plant_stage_2.webp",
    "assets/images/garden/plant_stage_3.webp",
    "assets/images/garden/plant_stage_4.webp",
    "assets/images/garden/plant_stage_5.webp",
    "assets/images/garden/plant_thirsty.webp",
    "assets/images/garden/empty_pot.webp",
    "assets/images/garden/diorama_island.webp",
    "assets/images/garden/hero_goal.webp",
    "assets/images/garden/hero_quit.webp",
    "assets/images/garden/hero_learning.webp",
    "assets/images/garden/hero_fitness.webp",
    "assets/images/garden/hero_focus.webp",
    "assets/images/garden/hero_coach.webp",
    "assets/images/garden/hero_tasks.webp",
    "assets/images/garden/hero_calendar.webp",
    "assets/images/garden/onboarding_1_garden.webp",
    "assets/images/garden/onboarding_2_habits.webp",
    "assets/images/garden/onboarding_3_focus.webp",
    "assets/images/garden/onboarding_4_growth.webp",
]


def recompress_webps():
    total_before = total_after = 0
    for rel in USED_WEBPS:
        path = os.path.join(APP_DIR, rel)
        before = os.path.getsize(path)
        im = Image.open(path)
        im.load()
        buf = io.BytesIO()
        im.save(buf, "WEBP", quality=80, method=6, alpha_quality=100)
        data = buf.getvalue()
        if len(data) < before:
            with open(path, "wb") as fh:
                fh.write(data)
            after = len(data)
        else:
            after = before
        total_before += before
        total_after += after
        print(f"{rel:52} {before:6} -> {after:6}")
    print(f"WEBP TOTAL {total_before} -> {total_after} "
          f"(saved {total_before - total_after})")
    return total_before - total_after


def icons_to_lossless_webp():
    total_before = total_after = 0
    pattern = os.path.join(
        APP_DIR, "android/app/src/main/res/**/ic_launcher*.png")
    for path in sorted(glob.glob(pattern, recursive=True)):
        before = os.path.getsize(path)
        im = Image.open(path)
        im.load()
        buf = io.BytesIO()
        # exact=True: keep RGB under fully transparent pixels too.
        im.save(buf, "WEBP", lossless=True, method=6, exact=True)
        data = buf.getvalue()
        # Pixel-identity proof before replacing anything.
        back = Image.open(io.BytesIO(data))
        back.load()
        if back.size != im.size or back.convert("RGBA").tobytes() != \
                im.convert("RGBA").tobytes():
            print(f"SKIP {path}: lossless round-trip mismatch")
            continue
        out = path[:-len(".png")] + ".webp"
        with open(out, "wb") as fh:
            fh.write(data)
        os.remove(path)
        total_before += before
        total_after += len(data)
        print(f"{os.path.relpath(path, APP_DIR):64} {before:6} -> {len(data):6}")
    print(f"ICON TOTAL {total_before} -> {total_after} "
          f"(saved {total_before - total_after})")
    return total_before - total_after


if __name__ == "__main__":
    which = sys.argv[1] if len(sys.argv) > 1 else "all"
    if which in ("all", "webp"):
        recompress_webps()
    if which in ("all", "icons"):
        icons_to_lossless_webp()
