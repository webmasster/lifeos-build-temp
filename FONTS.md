# Fonts — mapping and license status

Owner supplied three font packages on **2026-12-12**
(`Kaghaz_9_6ho1.zip`, `Pinar_Pro_11_llub.zip`,
`Leila___i_font__10_xn6k.zip`). **No license documents were included
in any of the zips.** Commercial store release (Cafe Bazaar / Myket /
Google Play) needs license verification for Pinar, Leila and Kaghaz
before publishing — do not ship commercially on assumption. No
license terms are claimed here because none were provided.

## Mapping (wired through `GardenTokens`, no hard-coded families)

| Role | Family | Files shipped | Notes |
|---|---|---|---|
| Body / UI primary | **Pinar** (DS1, FD = Farsi digits) | Regular 400, Medium 500, SemiBold 600, Bold 700 | 771 glyphs/weight, full Persian coverage incl. پ چ گ ژ ی ک, Persian digits, ZWNJ. Lean 4-weight set for APK size. |
| Display headlines / quotes / goal names | **Leila** | Light 300, Regular 400 | Display/naskh character; full needed Persian set incl. digits + ZWNJ. Replaces Noto Naskh Arabic (removed, −395 KB). Display styles stay w400 — no synthetic bold. |
| Decorative accents only | **Kaghaz** (Alef Bold) | Bold 700 | Garden headline, onboarding hero titles, seed-celebration headline. **No Persian digits** in this cut — token fallback chain (Pinar → Vazirmatn) renders digits/missing glyphs. Never body text. |
| Glyph fallback | Vazirmatn | Regular 400, Bold 700 | Kept bundled as fallback for all three families above. Medium dropped for size. |

Fallback chains live in `app/lib/core/theme/garden_tokens.dart`
(`bodyFontFamilyFallback`, `displayFontFamilyFallback`,
`decorativeFontFamilyFallback`); decorative style helper is
`GardenTokens.decorativeStyle()`.

## Shipped weight

- Added: Pinar 402,952 B + Leila 107,536 B + Kaghaz 78,412 B
  = **588,900 B (~575 KB)**
- Removed: Noto Naskh Arabic 395,384 B + Vazirmatn Medium 122,656 B
  = 518,040 B
- **Net: +70,860 B (~69 KB)** against the already-over-target APK.

## Not shipped

Other Pinar digit styles (DS2–DS4), Light/ExtraBold/Black weights,
variable fonts, and Kaghaz Bold (missing ZWNJ) stay in the owner's
zips only.
