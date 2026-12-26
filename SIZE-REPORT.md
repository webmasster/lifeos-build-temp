# APK size report — Track C slimming (2026-12-12, branch next-round)

Baseline: `personal-life-os-garden-arm64.apk` = **30,308,298 B**.
Target: < 25 MB arm64. Result of this pass: **estimated
27,423,959 B (27.42 MB)** — a 2,884,339 B cut, still 2,423,959 B
over target. The remaining weight is native code (see floor below);
no safe asset/font/resource cut closes that gap.

## 1. Baseline breakdown (zip entries, in-APK = compressed/stored bytes)

| Component | Files | Uncompressed | In APK | % of APK |
|---|---:|---:|---:|---:|
| libflutter.so (engine) | 1 | 11,037,032 | 11,037,032 | 36.42% |
| libapp.so (Dart AOT, obfuscated) | 1 | 8,520,624 | 8,520,624 | 28.11% |
| libsqlcipher.so | 1 | 5,187,544 | 5,187,544 | 17.12% |
| res/ (344 files: 1 wav, 234 png, 109 xml) | 344 | 3,079,847 | 3,010,175 | 9.93% |
| — of which res/raw/alarm_chime.wav | 1 | 2,646,044 | 2,646,044 | 8.73% |
| classes.dex + classes2.dex (R8) | 2 | 1,804,116 | 806,155 | 2.66% |
| Flutter image assets (garden + v4) | 28 | 694,122 | 694,122 | 2.29% |
| Bundled fonts (9 TTF) | 9 | 834,688 | 431,906 | 1.43% |
| resources.arsc | 1 | 185,588 | 185,588 | 0.61% |
| libdartjni.so | 1 | 131,240 | 131,240 | 0.43% |
| flutter_assets other (NOTICES.Z 88,237; MaterialIcons 14,589; ink_sparkle shader 5,137; manifests) | 7 | 146,359 | 109,156 | 0.36% |
| META-INF signing | 66 | 100,376 | 43,816 | 0.14% |
| Other (kotlin builtins, etc.) | 13 | 64,472 | 16,206 | 0.05% |
| libdatastore_shared_counter.so | 1 | 7,112 | 7,112 | 0.02% |
| Zip local-header/alignment overhead | — | — | 127,622 | 0.42% |

Native floor: engine + Dart AOT + SQLCipher = **24,745,200 B
(81.6%)** before dex, resources, fonts or images. That is why
< 25 MB is not reachable with asset-level cuts alone.

## 2. Cuts applied (each measured; in-APK basis unless noted)

| Cut | Before | After | Saved |
|---|---:|---:|---:|
| alarm_chime.wav (30 s mono PCM) → alarm_chime.ogg (Vorbis q5, same resource name) | 2,646,044 | 128,257 | **2,517,787** |
| Unbundle unreferenced assets (pubspec only, files kept on disk): v4-diorama-light 52,530 + v4-diorama-dark 57,292 + celebration_bloom 47,590 + watering_can 15,718 | 173,130 | 0 | **173,130** |
| Font subsetting, 9 TTFs (compressed basis; raw 834,688 → 636,016) | 431,906 | 354,325 | **77,581** |
| Garden WebPs re-encode q80/method 6, native sizes (24 used files) | 520,992 | 492,720 | **28,272** |
| Launcher icons PNG → lossless WebP, pixel-identical (13 files, source basis; AAPT crunch makes APK delta a few KB smaller) | 249,285 | 161,716 | **87,569** |
| **Total** | | | **2,884,339** |

Estimated final arm64: 30,308,298 − 2,884,339 = **27,423,959 B**.

### Font subsetting detail (`app/tool/subset_fonts.py`, reproducible + `--check`)
Kept in every font (intersected with what it ships): Basic Latin,
Latin-1, combining marks, **full U+0600–06FF** (پ چ گ ژ ی ک, harakat,
٠-٩, ۰-۹, ٫ ٬ ٪ ؟ ، ؛), Arabic Supplement U+0750–077F, general
punctuation U+2000–206F (ZWNJ/ZWJ/bidi/dashes/quotes/…), arrows,
math operators, **presentation forms U+FB00–FDFF + U+FE70–FEFF**
(paste-from-PDF compat; measured cost only ~13 KB compressed).
Vazirmatn (the universal fallback) additionally keeps Latin
Extended-A/B + Additional, super/subscripts, currency, fullwidth.
GSUB/GPOS kept: ccmp locl init medi fina isol rlig liga clig calt
kern mark mkmk tnum mset dist abvm blwm (shaping closure retains
init/medi/fina + calt glyphs). Dropped only opt-in stylistic
features lib/ never enables (grep: only `FontFeature.tabularFigures`
= tnum) — Pinar ss01–ss12/cv01–cv06, Vazirmatn ss01/salt/smcp/etc.
Hinting not stripped. Checker PASS: core Persian set present
wherever the original had it, kept-range cmap identical before/
after, sample UI strings covered by Pinar ∪ Vazirmatn.
Pre-existing gaps unchanged: Kaghaz has no Persian/Arabic digits
(fallback covers), Pinar/Leila lack — • ← →, Vazirmatn lacks ← →
(system fallback, as before).
Per-font raw: Pinar ×4 ≈100.5–101.0 KB → 77.0–77.5 KB; Leila
46,460→42,640 / 61,076→48,824; Kaghaz 78,412→58,016; Vazirmatn
≈122.8–123.0 KB → 88.6–88.9 KB.
⚠️ Subsetting is font modification — license status already
unverified (FONTS.md); owner should confirm terms allow it.
Originals recoverable from owner zips / git history.

### Audit results (no cut)
- Dependencies: all 13 direct deps imported in lib/ (riverpod,
  drift, sqlite3, shared_preferences, shamsi_date,
  flutter_local_notifications, timezone, sqlcipher_flutter_libs,
  flutter_secure_storage, cryptography, file_picker, share_plus,
  path_provider). None provably unused.
- R8: `isMinifyEnabled` + `isShrinkResources` already true; **no
  proguard-rules.pro exists** and no custom proguardFiles — only
  default Flutter/AGP rules, nothing over-broad to tighten.
- Duplicate asset: `diorama_island.webp` ≡ `onboarding_1_garden.webp`
  (byte-identical, now 31,640 B each). Deduping needs a one-line
  asset-path change in lib/ (app_shell.dart:565 or
  onboarding_page.dart:62) — outside Track C ownership, flagged
  for coordinator. Not applied.
- Garden native sizes: bg 1080×1920, hero 560×350, plant 560²,
  onboarding/diorama 640². Already lean; q72 would save ~55 KB
  more than q80 but risks banding — not applied.

## 3. What remains / honest options for < 25 MB

Need another **2,423,959 B**. Asset-level leftovers total only
~0.25 MB (dedupe 31,640; WebP q72 ~+55 KB; bg downscale to
720×1280 ~17 KB; `resConfigs("fa","en")` for library locale
resources maybe 50–100 KB incl. arsc; dropping a Pinar weight or
Vazirmatn Bold ~43–50 KB compressed each — design decision).
Real options, all owner/coordinator decisions, none applied here:

1. **SQLCipher (5,187,544 B)** — the only single lever big enough.
   Plain `sqlite3_flutter_libs` would save roughly 4 MB but removes
   database encryption (security regression; the pubspec comment
   shows this was a deliberate Phase-1 choice). A custom SQLCipher
   build with omitted features could save part of it at high
   build/maintenance cost. Not a safe cut.
2. **libapp.so (8,520,624 B)** — already `--obfuscate
   --split-debug-info` in CI. Further cuts need
   `flutter build --analyze-size` + feature/dependency diet
   (e.g. timezone database, cryptography, drift codegen surface).
   Coordinator-level work, uncertain yield.
3. **libflutter.so (11,037,032 B)** — fixed engine cost; no
   realistic shrink.
4. AAB instead of APK splits density/locale resources — small
   download saving, does not change the arm64 payload materially;
   Bazaar flow may require APK anyway.

Conclusion: with SQLCipher + Flutter engine + current Dart code,
~27.4 MB is close to the floor. < 25 MB requires dropping
SQLCipher or a serious libapp diet.
