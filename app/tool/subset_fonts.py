#!/usr/bin/env python3
"""Subset the bundled fonts for APK size (Track C, 2026-12-12).

Why: the 9 bundled TTFs were 834,688 B raw / ~431,906 B inside the
arm64 APK. Much of that is coverage this Persian-first app never
renders: Pinar's PUA stylistic-alternate cmap entries, Vazirmatn's
full Latin Extended in every weight, Syriac, etc.

Kept coverage (every font, intersected with what the font has):
  U+0020-007E  Basic Latin printable (user-typed Latin, URLs, code)
  U+00A0-00FF  Latin-1 supplement (« » · × § ° © ® NBSP, accented)
  U+0300-036F  Combining diacritics (whatever the font ships)
  U+0600-06FF  Arabic block, FULL: Persian/Arabic letters incl.
               پ چ گ ژ ی ک, harakat, Arabic-Indic ٠-٩ and Persian
               ۰-۹ digits, ٫ U+066B, ٬ U+066C, ٪, ؟ ، ؛, ﷼ is
               U+060B here; user-typed Arabic/Persian must not break
  U+0750-077F  Arabic Supplement (Kaghaz/Vazirmatn ship a few)
  U+2000-206F  General punctuation: ZWNJ U+200C, ZWJ U+200D, bidi
               controls, – — ‘ ’ “ ” • … ‰
  U+2190-21FF  Arrows (UI strings use ← →; fonts ship few/none,
               system fallback covers the rest, as before)
  U+2200-22FF  Math operators (UI uses − ≈ ≥; intersected)
  U+FB00-FDFF  Alphabetic + Arabic Presentation Forms-A (incl.
               U+FDF2 ﷲ, U+FDFC ﷼): kept so text pasted from PDFs /
               legacy sources still renders; cost measured ~13 KB
               compressed across all 9 fonts
  U+FE70-FEFF  Arabic Presentation Forms-B + BOM/ZWNBSP U+FEFF

Vazirmatn only (it is the glyph fallback for every family, see
GardenTokens.*FontFamilyFallback) additionally keeps:
  U+0100-024F  Latin Extended-A/B (Turkish/European names: ş ğ İ ı ā)
  U+1E00-1EFF  Latin Extended Additional
  U+2070-209F  Super/subscripts
  U+20A0-20BF  Currency signs (incl. U+20BC)
  U+FF00-FF65  Fullwidth forms

Layout features kept (GSUB/GPOS closure retains every glyph they
reference, incl. init/medi/fina forms and Pinar's calt alternates):
  ccmp locl init medi fina isol rlig liga clig calt kern mark mkmk
  tnum mset dist abvm blwm
Dropped: opt-in stylistic features the app never enables (grep
evidence 2026-12-12: lib/ uses only FontFeature.tabularFigures() =
tnum) — Pinar ss01-ss12/cv01-cv06, Vazirmatn ss01/salt/smcp/c2sc/
dlig/frac/lnum/onum/numr/dnom/unic/cpsp. If a future design wants
them, re-run from the original font packages (owner zips / git
history before this change) with the feature added back.
Hinting tables are NOT stripped.

Usage:
  python3 tool/subset_fonts.py           # subset in place + verify
  python3 tool/subset_fonts.py --check   # verify current files only

Verification (both modes): core Persian set present wherever the
original had it (Kaghaz has no Persian/Arabic digits by design —
fallback chain covers them; Pinar/Leila lack — • ← → and Vazirmatn
lacks ← → in the ORIGINALS too, system/Vazirmatn fallback as
before), sample UI strings covered by Pinar+Vazirmatn, and in
subset mode: kept-range cmap is byte-for-byte the same set before
and after (no kept codepoint lost).
"""

import glob
import os
import sys

from fontTools import subset
from fontTools.ttLib import TTFont

APP_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_GLOB = os.path.join(APP_DIR, "assets", "fonts", "*.ttf")

BASE_RANGES = [
    (0x0020, 0x007E),
    (0x00A0, 0x00FF),
    (0x0300, 0x036F),
    (0x0600, 0x06FF),
    (0x0750, 0x077F),
    (0x2000, 0x206F),
    (0x2190, 0x21FF),
    (0x2200, 0x22FF),
    (0xFB00, 0xFDFF),
    (0xFE70, 0xFEFF),
]
VAZIR_EXTRA_RANGES = [
    (0x0100, 0x024F),
    (0x1E00, 0x1EFF),
    (0x2070, 0x209F),
    (0x20A0, 0x20BF),
    (0xFF00, 0xFF65),
]
LAYOUT_FEATURES = [
    "ccmp", "locl", "init", "medi", "fina", "isol", "rlig", "liga",
    "clig", "calt", "kern", "mark", "mkmk", "tnum", "mset", "dist",
    "abvm", "blwm",
]

# Core set that must survive in every font that originally had it.
CORE = (
    "پچگژیک"          # Persian-specific letters
    "ابپتثجچحخدذرزژسشصضطظعغفقکگلمنوهی"  # full Persian alphabet
    "۰۱۲۳۴۵۶۷۸۹"      # Persian digits
    "٠١٢٣٤٥٦٧٨٩"      # Arabic-Indic digits
    "0123456789"
    "‌‍"  # ZWNJ U+200C, ZWJ U+200D (invisible, keep as-is)
    "٫٬٪؟،؛«»"       # decimal/thousands separators, percent, punct
)
# Known-missing in the ORIGINALS (pre-existing, fallback covers):
#   Kaghaz: all Persian/Arabic digits, ZWJ
#   (— • ← → missing in Pinar/Leila originals; ← → in Vazirmatn too;
#    they are not in CORE, sample-string check handles them via union)
SAMPLE_STRINGS = [
    "باغ زنده — عادت‌های امروز",
    "۱۲۳۴۵۶۷۸۹۰ تومان ٬ ٫ ٪",
    "می‌خواهم کتاب‌هایم را بخوانم؛ چطور؟",
    "گفت‌وگو با مربی «باغ» …",
    "Focus ۲۵ دقیقه • استراحت ۵ دقیقه",
    "قیمت: ۱٬۲۵۰٬۰۰۰ تومان (٪۲۰ تخفیف)",
]


def ranges_for(path):
    rs = list(BASE_RANGES)
    if "Vazirmatn" in os.path.basename(path):
        rs += VAZIR_EXTRA_RANGES
    return rs


def codepoints(ranges):
    out = set()
    for a, b in ranges:
        out.update(range(a, b + 1))
    return out


def check_font(path, original_cmap=None):
    """Return list of problems (empty = pass)."""
    problems = []
    cmap = TTFont(path).getBestCmap()
    for ch in dict.fromkeys(CORE):
        if ord(ch) not in cmap:
            if original_cmap is not None and ord(ch) not in original_cmap:
                continue  # never had it (Kaghaz digits) — not a regression
            if "Kaghaz" in os.path.basename(path) and (
                "۰" <= ch <= "۹" or "٠" <= ch <= "٩" or ch == "‍"
            ):
                continue  # documented original gap, fallback covers
            problems.append(f"missing core U+{ord(ch):04X} {ch!r}")
    if original_cmap is not None:
        kept = codepoints(ranges_for(path))
        lost = sorted(cp for cp in original_cmap if cp in kept and cp not in cmap)
        if lost:
            problems.append(
                "lost kept-range codepoints: "
                + ", ".join(f"U+{cp:04X}" for cp in lost[:20])
            )
    return problems


def check_samples(paths):
    """Sample UI strings must be coverable by Pinar ∪ Vazirmatn
    (body font + its fallback), arrows excluded (system font)."""
    union = set()
    for p in paths:
        if "Pinar-Regular" in p or "Vazirmatn-Regular" in p:
            union |= set(TTFont(p).getBestCmap())
    problems = []
    for s in SAMPLE_STRINGS:
        for ch in s:
            if ord(ch) not in union and ch not in "←→":
                problems.append(f"sample {s!r}: U+{ord(ch):04X} {ch!r} uncovered")
    return problems


def main():
    check_only = "--check" in sys.argv
    paths = sorted(glob.glob(FONT_GLOB))
    if not paths:
        print("no fonts found", file=sys.stderr)
        return 1
    failures = 0
    total_before = total_after = 0
    for path in paths:
        name = os.path.basename(path)
        before = os.path.getsize(path)
        total_before += before
        if check_only:
            problems = check_font(path)
            total_after += before
            print(f"{name:24} {before:7} B  cmap={len(TTFont(path).getBestCmap())}"
                  f"  {'OK' if not problems else 'FAIL ' + '; '.join(problems)}")
            failures += bool(problems)
            continue
        original_cmap = TTFont(path).getBestCmap()
        options = subset.Options(
            layout_features=LAYOUT_FEATURES,
            name_IDs="*",
            notdef_outline=True,
        )
        font = subset.load_font(path, options)
        ss = subset.Subsetter(options=options)
        ss.populate(unicodes=codepoints(ranges_for(path)))
        ss.subset(font)
        tmp = path + ".subset-tmp"
        font.save(tmp)
        problems = check_font(tmp, original_cmap=original_cmap)
        if problems:
            os.remove(tmp)
            print(f"{name:24} FAIL {'; '.join(problems)} — original kept")
            failures += 1
            total_after += before
            continue
        os.replace(tmp, path)
        after = os.path.getsize(path)
        total_after += after
        print(f"{name:24} {before:7} -> {after:7} B  "
              f"cmap {len(original_cmap)} -> {len(TTFont(path).getBestCmap())}  OK")
    problems = check_samples(paths)
    for p in problems:
        print("SAMPLE FAIL:", p)
    failures += bool(problems)
    print(f"TOTAL {total_before} -> {total_after} B "
          f"(saved {total_before - total_after} B raw)")
    print("RESULT:", "FAIL" if failures else "PASS")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
