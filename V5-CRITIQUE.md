# V5 Critique — screenshot-by-screenshot (v4 vs owner reference)

Reference grammar: one photographic hero, light elegant type, huge quiet
whitespace, frosted glass only where it earns it, cream pill CTA, delicate
line icons in glass chips, muted warm sage/olive/cream/stone, sparing gold.
v4 verdict: palette is right, composition is not. Every screen shouts its
name three times, cards are pale slabs with oversized glyphs, and the
saturated cartoon pot fights the photographic heroes.

## Global (every main page)
1. Triple title redundancy: app-bar title + segmented pill + Leila hero
   repeat the same word (برنامه/باغ/سلامت/من) three times in 200px.
   Reference has one quiet greeting. Fix: wordmark app bar, compact header.
2. Theme-mode button (devices glyph) sits in chrome on every page — owner
   ordered it into Settings, with a new garden glyph family.
3. Leila at hero size/w700 reads broken: letterforms collide, words look
   misspelled (باغ, سلامت, تنظیمات باغ تو). Fix: Pinar light headlines,
   Leila only for one short greeting word/line.
4. Light background is a flat yellow-green wash; cards barely separate
   (white-on-cream, weak shadow, no edge). Dark is muddy olive-grey slabs.
   Fix: warm cream→sage gradient + soft glow, defined glass edge/shadow.
5. Hub cards: 48px chip + 24px saturated brown/olive glyph + 40px chevron
   disc = three competing circles; chevron reads as a button, not a hint.
   Fix: 44px chip, 22px muted glyph, plain 18px chevron, 16px title.
6. Date pill on every hub is noise. Fix: small eyebrow text, no pill.
7. Dock active pill is oversized (icon+label in a fat capsule), dock tall.
   Fix: slimmer dock/pill, 22px icons, quieter glass, badge kept.
8. Segmented track is a heavy beige slab with a fat dark pill. Fix: slimmer,
   lighter track, smaller pill, 13px labels.
9. Plant/pot assets are saturated orange/pink cartoon against photographic
   magnolia/stone heroes — the single cheapest-looking clash. Fix: mute
   plant assets (desaturate/warm/soften), keep 3D identity.
10. Empty bottoms: سلامت/من end at 55% height, then void. Reference fills
    with one photo hero. Fix: photographic hero band on hubs.

## امروز (today)
- Hero is a black void: bg_night cropped to near-black, greeting floating
  bottom-right, «شب» chip + gold dash gimmicks. No magnolia visible.
- Mood card: gold vertical bar, oversized question, hairline artifacts over
  discs, privacy line as body text. Hierarchy inverted (question > greeting).
- Stat cards: giant empty slabs, lone dash, huge leaf/flame glyphs,
  brown «هنوز عادتی نیست» shouting. Empty state must whisper.
- Search tooltip artifact overlaps hero in shots (capture hygiene).

## برنامه (plan)
- Timeline card is a huge empty ruled notebook: 6 hour lines, nothing in
  them; empty copy buried at top. Collapse to a compact empty state.
- «روز تو» + date + subtitle + FAB row repeats hub header info again.
- FAB is a heavy dark disc competing with dock pill.

## باغ (garden)
- Saturated orange pot floats over a weird flat green disc/island; disc
  edge + shadow read as a UFO. Background near-black mud, gold dust specks.
- Leila empty headline illegible; CTA hidden behind dock in shot.
- Light mode is not light: garden page ignores light theme (dark scene in
  both) — jarring against cream chrome. Needs a light scene variant.

## سلامت / من (health / me)
- Two/four identical slab rows, then void. No hero, no summary, no warmth.
- Icon colors stray: brown dumbbell, gold fork, brown gear — saturated
  accents everywhere instead of one muted family.

## Paywall
- Card-in-card-in-card; plant sticker pasted on photo; title repeated
  (app bar, pill, hero); plan card text wall, price hierarchy weak;
  bottom actions (فعلاً نه/بازیابی) outrank the actual purchase CTA.
- Showcase screen must be: full-bleed photo, one headline, clean plan rows,
  one cream pill CTA.

## Onboarding
- Flat wash, sticker plant, illegible Leila sentence wrapping to a orphan
  word, 35% dead space, heavy dark CTA. Photo assets exist but unused.
- Needs photographic backdrop, Pinar headline, glass panel, cream pill.

## Settings
- Text-wall personalization card; premium card rows cramped, chevron
  direction inconsistent; theme control buried without icons.
- Theme segmented (روشن/تیره/سیستم) must be designed, icon-led, near top.

## Dock closeup
- Active pill too wide/tall, label+icon crowded, inactive icons optically
  small against it, glass edge weak on light.

## Motion / states (code audit)
- Entrances exist; watering celebration + page transitions need spring
  polish check; skeleton/empty states inherit slab look — same glass fix.

## APPBRAINY mapping (owner slides, «لوکس و مدرن ساده و تجاری» + «در عین حال مدرن»)
- Radical simplification: triple titles -> wordmark + one header; date/phase
  pills -> quiet eyebrow; accent bars deleted; chevron discs -> plain hint;
  timeline ruled canvas -> compact chips; paywall card-in-card -> photo + text.
- Soft light wells: photographic hero bands on hubs, plant in photo card on
  onboarding/paywall, borderless glass cards, muted plant assets.
- Pill chips: segmented slimmed, quick-add hour chips, theme segmented with
  garden glyph family.
- Search: single search icon in chrome, no SEARCH button anywhere.
- Floating glass dock: icon-only, active soft filled circle, tiny count badge
  kept; liquid-glass blur + spring morph kept (modern axis).
- One accent: olive family; stray brown/gold icon accents muted.
- Number boldest: paywall price 21sp w700; bento value quieter but largest
  in its tile.
- Modern axis: liquid glass material, spring press/morph, photographic
  heroes, contemporary Pinar hierarchy — simple, never flat-dated.
