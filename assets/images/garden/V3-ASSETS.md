# Garden 3D Asset Set — v3 («باغ زنده» redesign)

Premium 3D clay-render plant/pot set replacing the flat 2D garden elements.
Same filenames as before — no Dart/pubspec change needed.

## Consistency method

1. One master render generated first (`raw/v3/media-generation-v3-master-stage3-*.webp`):
   neat matte terracotta pot (smooth, subtle rim band, slightly tapered), camera
   slightly above, soft studio light from upper left, pure white background, no shadow.
2. Every other pot asset generated as an **image edit of that master**, changing only
   the plant — so pot shape, color, angle and lighting are identical across the set.
   The watering can was generated with the master as style reference.
3. Post-processed by `raw/v3/process_v3.py`:
   - white background removed by border flood-fill (enclosed cream blossoms preserved;
     the can's handle hole cleared explicitly), 1px erosion + feather to kill halo;
   - pot detected as the largest terracotta component and **normalised**: every pot
     asset scaled so the pot rim is exactly **308px wide**, pot center at **x=320**,
     pot bottom baseline at **y=600**, on a **640×640** transparent canvas —
     growth reads as the plant growing, never the pot resizing;
   - watering can fitted to a 500×470 box, centered, same y=600 baseline;
   - exported WebP quality 82; corners verified alpha=0 from disk.

Stage 4 was regenerated once (first attempt: plant too tall, clipped at top and
leaves too realistic/thin; `v3_stage4b` is the shipped source).

## Assets

| File | Dimensions | Bytes | Description |
|---|---|---|---|
| plant_stage_1.webp | 640×640 RGBA | 16,072 | Seed stage: tiny sprout just emerging, seed visible on soil |
| plant_stage_2.webp | 640×640 RGBA | 16,238 | Sprout: short stem, exactly two plump leaves + bud tip |
| plant_stage_3.webp | 640×640 RGBA | 16,872 | Sapling (the master): rosette of plump glossy leaves |
| plant_stage_4.webp | 640×640 RGBA | 29,956 | Bushy growing plant, layered leaf tiers, no flowers |
| plant_stage_5.webp | 640×640 RGBA | 42,184 | Flowering plant, soft pink/peach blossoms, golden centers |
| plant_thirsty.webp | 640×640 RGBA | 22,578 | Drooping but fresh-green leaves, dry cracked soil, one blue water drop — thirsty, never dead |
| empty_pot.webp | 640×640 RGBA | 16,692 | Empty pot with soil + blank wooden marker sign |
| watering_can.webp | 640×640 RGBA | 21,316 | Matte sage-green can, shower rose, falling droplets |
| celebration_bloom.webp | 640×640 RGBA | 46,792 | Flowering burst: pink/peach/cream blossoms, petals + golden sparkles |

All files < 60KB (limit was 150KB). Total set ≈ 229KB.

## Canvas / baseline spec

- Canvas: 640×640, transparent background, corner alpha = 0 (verified).
- Pot assets: pot rim width 308px, pot center x=320, pot bottom y=600 in every file.
- Watering can: content box ≤500×470, centered x=320, bottom y=600.
- No baked ground shadow — UI can add its own soft shadow if desired.

## Sources

Raw generations + processing script + contact sheets (dark/light background
halo check) live in `raw/v3/`. Re-run `python3 raw/v3/process_v3.py` to rebuild
the shipped WebPs from the raw sources.
