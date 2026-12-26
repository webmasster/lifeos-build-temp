# Clay Icons — Life OS redesign v6 «Iconly style»

24 soft 3D clay-render icons, generated 2026-12-13 from the owner's Iconly
references (clay food icons: broccoli / carrot / burger / bread / egg pan)
and matched to the existing garden plants (`../garden/plant_stage_*.webp`:
matte sage + terracotta, warm light).

**Spec (all files):** 512×512 WebP, RGBA, transparent background (alpha
corners verified = 0), subject trimmed and normalized so its longer side is
384 px = 75% of frame, centered horizontally and vertically, no baked-in
cast/contact shadow (add shadow in UI if wanted), quality 86.
Every file < 26 KB (budget was < 60 KB, target < 40 KB). **Total 356.0 KB.**

## Files

| File | Size | Canvas | Subject | Suggested usage |
|---|---|---|---|---|
| `clay_broccoli.webp` | 10.6 KB | 512×512 | 360×384 | nutrition / healthy food |
| `clay_carrot.webp` | 13.8 KB | 512×512 | 302×384 | nutrition / vegetables |
| `clay_apple.webp` | 14.8 KB | 512×512 | 348×384 | food / fruit / health |
| `clay_water_bottle.webp` | 11.3 KB | 512×512 | 220×384 | hydration |
| `clay_dumbbell.webp` | 14.7 KB | 512×512 | 384×348 | workout / strength |
| `clay_running_shoe.webp` | 13.3 KB | 512×512 | 384×224 | running / steps / cardio |
| `clay_heart.webp` | 12.3 KB | 512×512 | 384×329 | health / favorites / care |
| `clay_sleep_moon.webp` | 14.3 KB | 512×512 | 384×271 | sleep (moon + pillow/blanket) |
| `clay_sprout_pot.webp` | 17.4 KB | 512×512 | 285×384 | habits / new habit (matches garden plants) |
| `clay_sun.webp` | 25.1 KB | 512×512 | 384×380 | morning / today / energy |
| `clay_leaf.webp` | 15.1 KB | 512×512 | 362×384 | garden / nature / calm |
| `clay_flame_streak.webp` | 16.1 KB | 512×512 | 317×384 | streak |
| `clay_water_drop.webp` | 11.5 KB | 512×512 | 289×384 | water reserve / watering |
| `clay_flower.webp` | 14.8 KB | 512×512 | 273×384 | bloom / celebration / milestone |
| `clay_tree.webp` | 12.1 KB | 512×512 | 297×384 | growth / garden level |
| `clay_rain_cloud.webp` | 18.2 KB | 512×512 | 384×370 | rest day / watering reserve / weather |
| `clay_calendar.webp` | 11.9 KB | 512×512 | 384×383 | plan / calendar |
| `clay_clock.webp` | 21.6 KB | 512×512 | 348×384 | focus timer / reminder |
| `clay_goal_mountain.webp` | 12.8 KB | 512×512 | 384×373 | goal / target |
| `clay_book.webp` | 10.1 KB | 512×512 | 384×281 | learning / reading |
| `clay_lotus.webp` | 15.6 KB | 512×512 | 384×286 | meditation / mindfulness |
| `clay_trophy.webp` | 21.1 KB | 512×512 | 380×384 | achievement / badge |
| `clay_chat_bubble.webp` | 12.7 KB | 512×512 | 384×338 | coach / chat |
| `clay_quit_shield.webp` | 14.8 KB | 512×512 | 343×384 | quitting / protection |

Watering can intentionally **not** regenerated: existing
`../garden/watering_can.webp` (matte sage clay) already sits consistently
beside this set.

## pubspec lines needed (coordinator)

Add under `flutter: assets:` in `app/pubspec.yaml` (listed individually,
same convention as the garden assets):

```yaml
    - assets/images/clay/clay_broccoli.webp
    - assets/images/clay/clay_carrot.webp
    - assets/images/clay/clay_apple.webp
    - assets/images/clay/clay_water_bottle.webp
    - assets/images/clay/clay_dumbbell.webp
    - assets/images/clay/clay_running_shoe.webp
    - assets/images/clay/clay_heart.webp
    - assets/images/clay/clay_sleep_moon.webp
    - assets/images/clay/clay_sprout_pot.webp
    - assets/images/clay/clay_sun.webp
    - assets/images/clay/clay_leaf.webp
    - assets/images/clay/clay_flame_streak.webp
    - assets/images/clay/clay_water_drop.webp
    - assets/images/clay/clay_flower.webp
    - assets/images/clay/clay_tree.webp
    - assets/images/clay/clay_rain_cloud.webp
    - assets/images/clay/clay_calendar.webp
    - assets/images/clay/clay_clock.webp
    - assets/images/clay/clay_goal_mountain.webp
    - assets/images/clay/clay_book.webp
    - assets/images/clay/clay_lotus.webp
    - assets/images/clay/clay_trophy.webp
    - assets/images/clay/clay_chat_bubble.webp
    - assets/images/clay/clay_quit_shield.webp
```

## How they were made

Three generated sprite sheets (health / garden / plan), each an exact
4×2 grid at 2240×1120 on flat pure magenta `#FF00FF`, with the owner ref
`1000047920_3_ubc6.jpg` and `garden/plant_stage_3.webp` passed as style
references. Cells (560×560) were chroma-keyed to alpha with despill (same
method as `app/tool/process_garden_assets.py`), trimmed to subject, scaled
to 384 px on the longer side, centered on a 512×512 transparent canvas,
saved as WebP q86. Verified by script: all 24 are 512×512 RGBA, all four
alpha corners = 0, all < 60 KB; contact sheets checked on cream and on
dark green — no magenta fringe on either ground.

### Master style prompt (reused verbatim on all three sheets)

> Create a sprite sheet of 8 separate 3D clay-render app icons in an exact
> 4 columns x 2 rows grid on a flat pure magenta #FF00FF background filling
> the whole canvas edge to edge. The two reference images are STYLE
> references only (soft clay food icons; matte sage-and-terracotta potted
> plant) — do not copy their layout, UI, text, or card.
>
> MASTER STYLE (identical for every icon): premium soft 3D clay render
> icon, smooth matte polymer-clay surface with very subtle soft sheen,
> rounded chunky simplified forms, no sharp edges, no outlines, no text,
> no letters, no numbers, no faces. Slight 3/4 view from front-above
> (about 20 degrees), same camera angle, same soft warm studio light from
> upper left, gentle ambient occlusion in crevices, NO cast shadow, NO
> contact shadow, NO ground, NO pedestal, NO background shape or circle
> behind the subject. Warm garden palette: sage and olive greens,
> terracotta, cream, warm gold, soft coral red, muted sky blue — saturated
> but soft, never neon, never purple, never pink, never magenta in any
> subject. Each icon is one single centered object occupying about 75% of
> its grid cell, generous magenta margin on all sides, nothing touching or
> crossing cell boundaries, all 8 objects at consistent visual scale and
> baseline.
>
> [per-sheet grid contents list] … Exactly 8 icons, exact 4x2 grid, flat
> pure magenta #FF00FF everywhere else, no grid lines, no labels, no
> watermark.

Per-sheet subjects, row-major: health = broccoli, carrot, apple, water
bottle / dumbbell, running shoe, heart, sleep moon+pillow; garden =
sprout pot, sun, leaf, flame / water drop, flower, tree, rain cloud;
plan = calendar, alarm clock, goal mountain, open book / lotus, trophy,
chat bubble, quit shield.

## Honest quality notes

- **Overall:** one coherent set — same clay material, light direction,
  warm sage/terracotta/cream/gold palette, no neon. Sits beside the
  existing garden plants; `clay_sprout_pot` deliberately echoes them.
- **Flatter / more front-on:** `clay_calendar`, `clay_book`,
  `clay_chat_bubble`, `clay_quit_shield` (plan sheet) and `clay_sun`,
  `clay_leaf`, `clay_flame_streak` read as thick clay plaques rather than
  fully 3D objects. Still on-style (Iconly clay sets mix both), flagged
  rather than regenerated — none reads as a different set.
- **More metallic:** `clay_trophy` cup and `clay_clock` bells are shinier
  gold than the matte clay elsewhere. Acceptable accent, noted.
- **`clay_sleep_moon`** is moon + pillow + blanket fold; there is no bed
  frame. Reads clearly as sleep.
- **Optical scale:** normalization is by longer side (75%), so wide-short
  icons (`clay_running_shoe`, `clay_sleep_moon`, `clay_book`,
  `clay_lotus`) look smaller in a row than tall ones, and narrow
  `clay_water_bottle` looks slimmer. If a row mixes them, scaling the
  wide ones ~1.1–1.15× in UI evens it out.
- No icon needed regeneration; no text/numbers/faces slipped in anywhere.
