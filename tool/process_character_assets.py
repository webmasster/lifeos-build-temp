#!/usr/bin/env python3
"""Build premium 3D character assets for every builder look (v3).

v3 (owner verdict 2026-12-15): the v2 characters were
chibi/toddler (~3 heads), the walk cycle was a running
leap, identity drifted between frames and the phone was a
detached drawn overlay. All sheets were regenerated as
ADULT characters (stylised ~5.5-6 heads, long legs,
mature face — the generator's sheet format caps head
smallness; single portraits reach ~7 heads but cannot
hold 28-frame identity)
at the reference render quality (expressive eyes, strand
hair, knit texture, soft skin/blush): sheet 1/2 = 12 poses,
sheet 3 = calm adult walk (upright, small steps, one foot
always grounded), sheet 4 = talk/teach frames holding a
smartphone IN the left hand, baked into the render. Each
kind's sheets 2-4 were generated referencing its own
sheet 1 so identity/outfit stay locked across all 28
frames.

Sources (NOT bundled): app/assets/images/character/raw/
  <kind>_sheet_1.png / <kind>_sheet_2.png — 3x2 pose sheets
  (640x640 native cells) for six own clay-3D characters;
  <kind>_sheet_3.png / <kind>_sheet_4.png — 4x2 walk/talk
  frame sheets (560x560 native cells);
  overrides/<kind>_<pose>.png — regenerated single poses
  replacing a flawed sheet cell, when present;
  accessories_sheet*.webp — 3x2 isolated 3D accessory pieces.

Outputs (bundled), per character kind:
  assets/images/character/<kind>/pose_<pose>.webp
      768x768 transparent pose render. The adult figure
      fills the canvas height (hair top ~8.5% with sprout
      headroom, feet on the 93% baseline; celebrate
      airborne, baseline raised). One scale per sheet
      group, derived from the group's median eye
      separation (walk anchored by silhouette height to
      the talk frames, since the turned head compresses
      eye separation) — no scale popping between frames.
  assets/images/character/<kind>/tint_<pose>_<region>.webp
      640x640 grayscale shading layer for skin/hair/outfit,
      colourised by the app with BlendMode.modulate.
  assets/images/character/accessory_<name>.webp
      Tight-trimmed transparent 3D accessory, max dim 512.
  lib/features/character/character_anchors.dart
      TRUE head anchor per kind+pose: cx/cy = midpoint of
      the two EYE centres, sep = eye separation, tilt =
      eye-line angle (rad), top = hair/scarf top, w =
      skull width, as fractions of the 768 canvas.
      cx/cy/sep/tilt are re-measured on the PLACED canvas
      (detect_eye_pair + EYE_OVERRIDES), never derived
      from the native-cell detection that positioned the
      figure — that derivation forced cx = 0.5 and, when
      native detection had picked brows/mouth or fallen
      back, put the anchor tens of px off the eyes
      (owner verdict 2026-12-15: glasses not on eyes).
      Range-asserted.

v2 pipeline (audit-driven):
  * Segment at native cell resolution BEFORE placement.
  * Background + baked floor shadow removal by border-
    connected neutral flood fill only — interior whites
    (eye whites, collar, cream shirt/shoes) are preserved,
    no semi-transparent interiors from a global white key.
  * Edge decontamination: alpha ramp inside the silhouette
    + white unmultiply on the edge band kills the white
    fringe on dark backgrounds.
  * Segmentation: seed-touch REQUIRED for every region (no
    big-component bypass); hair/scarf components must touch
    the head zone and stay inside a head/drape zone (raised
    arms/hands can never become hair); outfit hole-fill
    never swallows skin or cream cloth; no dilation cutback
    ring around skin; eyes/brows/lips/blush recut from skin.
  * Tint layers: per-kind mean luminance (pose-consistent),
    highlight rolloff with headroom (no flat clipping under
    modulate), eroded edge-aware feather.
  * QA contact sheets (light/dark, tint extremes, accessory
    overlay simulation with the anchor semantics above,
    anchor overlay) written to /tmp/character_qa/.
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = Path(__file__).resolve().parent.parent
CHAR = ROOT / "assets" / "images" / "character"
RAW = CHAR / "raw"
OVERRIDES = RAW / "overrides"
QA = Path("/tmp/character_qa")

KINDS = ["wavy", "curly", "long", "bun", "spiky", "scarf"]
SHEETS = {
    1: ["wave", "point", "waiting", "celebrate", "thinking", "pull"],
    2: ["listening", "hologram", "present", "idle", "sigh", "thumbs_up"],
}
POSES = SHEETS[1] + SHEETS[2]
# TRUE animation frame sequences (owner verdict: pose morphs
# only trembled). Sheet 3 = 8-frame walk cycle, sheet 4 =
# 8-frame talk/teach gesture cycle, both 4x2 grids. Limbs,
# mouth and head genuinely change every frame.
FRAMES = [f"walk_{i}" for i in range(8)] + \
    [f"talk_{i}" for i in range(8)]
ALL_POSES = POSES + FRAMES
# Sheet-cell order. None slots are the removed glasses,
# headphones and cap cells: keeping them preserves every
# other accessory's cell.
ACCESSORIES = [None, None, None, "flower", "sprout", "star"]

CANVAS = 768
TINT = 640
ACC_MAX = 512
BASELINE = 732          # feet line: adult figure fills the stage
CELEBRATE_BASELINE = 714  # airborne: raised baseline
FACE_CX = CANVAS // 2   # head centre aligned across poses
# Adult figure on the canvas: eye-to-feet 595px puts the
# eye line at ~137px (17.8%) and the hair top near 63px,
# so the ~669px figure fills the stage height with sprout
# headroom, feet on one shared baseline for every pose.
TARGET_EYE_FEET = 595.0

# Canonical colour specs per kind. `hair` for scarf is the
# scarf itself; None means black hair.
SPECS = {
    "wavy": {"hair": (5, 50), "outfit": [(55, 160)]},          # sage overalls
    "curly": {"hair": None, "outfit": [(295, 360), (0, 15)]},  # mauve hoodie
    "long": {"hair": (5, 50), "outfit": [(325, 360), (0, 14)]},  # rose dress
    "bun": {"hair": None, "outfit": [(140, 210), (55, 145)]},  # teal + sage
    "spiky": {"hair": (5, 50), "outfit": [(30, 60), (55, 150)]},  # mustard+sage
    "scarf": {"hair": (300, 360), "outfit": [(55, 160)]},      # rose scarf, sage
}


# ---------------------------------------------------------------- colour
def hsv(rgb: np.ndarray):
    rgb = rgb.astype(np.float32)
    mx, mn = rgb.max(2), rgb.min(2)
    diff = mx - mn
    hue = np.zeros_like(mx)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    m = diff > 0
    i = m & (mx == r)
    hue[i] = (60 * ((g - b)[i] / diff[i]) + 360) % 360
    i = m & (mx == g)
    hue[i] = 60 * ((b - r)[i] / diff[i]) + 120
    i = m & (mx == b)
    hue[i] = 60 * ((r - g)[i] / diff[i]) + 240
    sat = np.where(mx > 0, diff / np.maximum(mx, 1), 0)
    return hue, sat, mx / 255.0


def hue_in(hue, windows):
    out = np.zeros(hue.shape, bool)
    for lo, hi in windows:
        out |= (hue >= lo) & (hue <= hi)
    return out


def components(mask):
    lab, n = ndimage.label(mask)
    if n == 0:
        return lab, []
    sizes = ndimage.sum(mask, lab, range(1, n + 1))
    return lab, [(i + 1, int(s)) for i, s in enumerate(sizes)]


def keep_touching(mask, seed, min_size=0):
    """Seed-touch REQUIRED: keep only candidate components
    that touch the seed. No size bypass — that was the leak
    that turned raised arms into hair."""
    lab, comps = components(mask)
    if not comps:
        return mask
    seeded = set(np.unique(lab[seed & mask])) - {0}
    keep = [i for i, s in comps if i in seeded and s >= min_size]
    return np.isin(lab, keep) if keep else np.zeros_like(mask)


def drop_small(mask, min_size):
    lab, comps = components(mask)
    keep = [i for i, s in comps if s >= min_size]
    return np.isin(lab, keep) if keep else np.zeros_like(mask)


# ------------------------------------------------------- background removal
def remove_background(img: Image.Image, accessory=False) -> np.ndarray:
    """Border-connected neutral flood: white background and
    the baked neutral floor shadow are removed; enclosed
    interior whites (eye whites, collar, cream cloth) are
    untouched because they never connect to the border.

    Returns float RGBA array (h, w, 4), alpha 0..255 with a
    defringed edge ramp and white-unmultiplied edge colours.
    """
    rgb = np.asarray(img.convert("RGB")).astype(np.float32)
    h, w = rgb.shape[:2]
    s = w / 640.0
    mx, mn = rgb.max(2), rgb.min(2)
    diff = mx - mn
    neutral = ((diff <= 26) & (mn >= 158)) | ((diff <= 14) & (mn >= 118))
    lab, comps = components(neutral)
    border = set(np.unique(np.concatenate(
        [lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    bg = np.isin(lab, list(border)) if border else np.zeros_like(neutral)

    if accessory:
        # Enclosed near-pure-white interiors must become
        # transparent too.
        lens = (diff <= 16) & (mn >= 242)
        lab2, comps2 = components(lens)
        keep = [i for i, sz in comps2 if sz > 0.004 * h * w]
        if keep:
            bg |= np.isin(lab2, keep)
    else:
        # Contact shadow enclosed between the feet: large,
        # neutral, not near-white, in the bottom strip.
        bottom = np.zeros_like(bg)
        bottom[int(h * 0.86):] = True
        cand = neutral & bottom & ~bg
        lab3, comps3 = components(cand)
        for i, sz in comps3:
            if sz > 700 * s * s:
                comp = lab3 == i
                if np.median(mn[comp]) < 243:
                    bg |= comp

    fg = ~bg
    # Drop specks (dust/shadow islands) far from the subject:
    # keep components >= 0.05% of frame or touching the main.
    fg = drop_small(fg, max(40, int(0.0005 * h * w)))

    # Defringe: alpha ramps 0 -> 255 over ~1.6 native px
    # INSIDE the silhouette, shaving the white-contaminated
    # edge pixels instead of showing them as a halo on dark.
    dist = ndimage.distance_transform_edt(fg)
    alpha = np.clip((dist - 0.35) / 1.6, 0, 1) * 255.0

    # White-unmultiply the semi-transparent edge band so the
    # remaining colour is the subject's, not subject+white.
    af = np.maximum(alpha / 255.0, 1e-3)[..., None]
    edge = (alpha > 0) & (alpha < 255)
    unmult = np.clip((rgb - (1 - af) * 255.0) / af, 0, 255)
    out_rgb = np.where(edge[..., None], unmult, rgb)
    out = np.dstack([out_rgb, alpha]).astype(np.float32)
    out[alpha <= 0] = 0
    return out


# ------------------------------------------------------------ face / eyes
def detect_eyes(rgba: np.ndarray):
    """Eye pair from dark iris/lash components. Returns
    (cx, eye_y, sep) in native px, or None. Closed-eye
    (sigh) lash curves count too."""
    rgb = rgba[..., :3]
    h, w = rgb.shape[:2]
    s = w / 640.0
    solid = rgba[..., 3] > 128
    dark = (rgb.max(2) < 100) & solid
    hue, sat, val = hsv(rgb)
    skin_like = (hue > 10) & (hue < 48) & (sat > 0.16) & (val > 0.20)
    lab, comps = components(dark)
    cands = []
    for i, sz in comps:
        # Adult head: eye components are small (sep ~30px in
        # a 640 cell, eye line ~13% down the cell).
        if sz < 18 * s * s or sz > 2600 * s * s:
            continue
        ys, xs = np.where(lab == i)
        bw, bh = xs.max() - xs.min() + 1, ys.max() - ys.min() + 1
        if bw < 6 * s or bw > 58 * s or bh < 5 * s or bh > 54 * s:
            continue
        if bw > 34 * s and bh < 20 * s:
            continue  # wide+thin = mouth / cheek shadow, not an eye
        cy = ys.mean()
        if cy < 0.05 * h or cy > 0.30 * h:
            continue
        # Eyes sit in skin: require a skin-like ring around
        # the component (hair-shadow blobs fail this).
        pad = max(4, round(10 * s))
        y0, y1 = max(0, ys.min() - pad), min(h, ys.max() + pad)
        x0, x1 = max(0, xs.min() - pad), min(w, xs.max() + pad)
        ring = skin_like[y0:y1, x0:x1] & solid[y0:y1, x0:x1]
        if ring.mean() < 0.30:
            continue
        cands.append((float(xs.mean()), float(cy), sz))
    best = None
    for a in range(len(cands)):
        for b in range(a + 1, len(cands)):
            (x1, y1, s1), (x2, y2, s2) = cands[a], cands[b]
            sep = abs(x2 - x1)
            if sep < 17 * s or sep > 72 * s or abs(y2 - y1) > 13 * s:
                continue
            if max(s1, s2) / max(min(s1, s2), 1) > 3.4:
                continue
            score = (min(s1, s2) / (s * s)
                     - 2.2 * abs(sep / s - 31)
                     - 6.0 * abs(y2 - y1) / s
                     - 1.6 * abs((y1 + y2) / 2 / s - 0.145 * h / s))
            if best is None or score > best[0]:
                best = (score, (x1 + x2) / 2, (y1 + y2) / 2, sep)
    if best is None:
        return None
    return best[1], best[2], best[3]


def fallback_eye(rgba: np.ndarray, med_sep_norm: float):
    """One eye merged into dark hair: anchor on the strongest
    single eye candidate + the kind's median separation."""
    rgb = rgba[..., :3]
    h, w = rgb.shape[:2]
    s = w / 640.0
    sep = med_sep_norm * s
    solid = rgba[..., 3] > 128
    hue, sat, val = hsv(rgb)
    skin_like = (hue > 10) & (hue < 48) & (sat > 0.16) & (val > 0.20)
    # Face centre from the largest upper skin blob.
    upper = skin_like.copy()
    upper[int(h * 0.32):] = False
    lab, comps = components(upper & solid)
    face_cx = w / 2
    if comps:
        big = max(comps, key=lambda t: t[1])[0]
        face_cx = float(np.where(lab == big)[1].mean())
    dark = (rgb.max(2) < 100) & solid
    lab, comps = components(dark)
    best = None
    for i, sz in comps:
        if sz < 55 * s * s or sz > 2200 * s * s:
            continue
        ys, xs = np.where(lab == i)
        bw, bh = xs.max() - xs.min() + 1, ys.max() - ys.min() + 1
        if bw < 7 * s or bw > 52 * s or bh < 7 * s or bh > 50 * s:
            continue
        cy = ys.mean()
        if cy < 0.06 * h or cy > 0.28 * h:
            continue
        pad = max(4, round(10 * s))
        y0, y1 = max(0, ys.min() - pad), min(h, ys.max() + pad)
        x0, x1 = max(0, xs.min() - pad), min(w, xs.max() + pad)
        ring = (skin_like[y0:y1, x0:x1] & solid[y0:y1, x0:x1]).mean()
        if ring < 0.45:
            continue
        score = sz / (s * s) - 1.6 * abs(cy / s - 0.145 * h / s)
        if best is None or score > best[0]:
            best = (score, float(xs.mean()), float(cy))
    if best is None:
        ys, xs = np.where(solid)
        return face_cx, float(ys.min()) + 1.55 * sep, sep
    _, ex, ey = best
    cx = ex - (sep / 2 if ex > face_cx else -sep / 2)
    return cx, ey, sep


def head_geometry(rgba: np.ndarray, eye):
    """Skull width (foreground run through the eye line,
    robust across a band) and hair top (foreground top in
    the head column band, raised arms excluded)."""
    cx, eye_y, sep = eye
    solid = rgba[..., 3] > 128
    h, w = solid.shape
    widths = []
    for dy in (-0.9, -0.6, -0.35, -0.18, 0.0, 0.18, 0.35):
        y = int(round(eye_y + dy * sep))
        if not (0 <= y < h):
            continue
        row = solid[y]
        x = int(round(cx))
        if not row[x]:
            # nearest solid run to centre
            xs = np.where(row)[0]
            if len(xs) == 0:
                continue
            x = int(xs[np.argmin(np.abs(xs - cx))])
        x0 = x
        while x0 > 0 and row[x0 - 1]:
            x0 -= 1
        x1 = x
        while x1 < w - 1 and row[x1 + 1]:
            x1 += 1
        widths.append(x1 - x0 + 1)
    skull = float(np.percentile(widths, 70)) if widths else sep * 2.25
    # Clamp to a sane adult skull/eye-sep ratio: the run at
    # the eye line measures HAIR mass (shoulder hair is far
    # wider than the skull), so the cap does the real work;
    # 3/4 turns shrink the run below the floor.
    skull = float(np.clip(skull, sep * 1.95, sep * 2.40))
    x0 = max(0, int(cx - 0.85 * sep))
    x1 = min(w, int(cx + 0.85 * sep))
    band = solid[:, x0:x1]
    rows = np.where(band.sum(1) > max(3, 0.06 * (x1 - x0)))[0]
    top = float(rows.min()) if len(rows) else eye_y - 1.6 * sep
    return skull, top


# ------------------------------------------------- eye pair (placed canvas)
# Pixel-measured eye centres (lx, ly, rx, ry) on the final
# 768 renders for poses where detect_eye_pair cannot be
# trusted: closed eyes (sigh), thinking head-cock (brow
# wins), pull/point (ear or hair edge wins), an eye merged
# into dark hair/scarf. Measured 2026-12-15 on 2x grid
# crops; every other pose is detector-measured and the
# whole set is proofed on the accessory contact sheets.
EYE_OVERRIDES = {
    "wavy/thinking": (348, 148, 398, 136),
    "curly/sigh": (362, 140, 412, 136),
    "curly/thinking": (358, 146, 404, 134),
    "curly/talk_1": (362, 136, 410, 138),
    "curly/talk_2": (364, 130, 414, 128),
    "long/thinking": (372, 142, 420, 132),
    "long/present": (312, 124, 358, 128),
    "bun/point": (356, 148, 404, 152),
    "bun/pull": (338, 190, 386, 180),
    "bun/thinking": (352, 128, 398, 116),
    "bun/waiting": (366, 150, 408, 146),
    "spiky/pull": (352, 190, 394, 186),
    "spiky/sigh": (368, 140, 406, 134),
    "scarf/thinking": (346, 148, 396, 136),
    "scarf/pull": (362, 182, 412, 172),
    "scarf/sigh": (356, 140, 402, 132),
    "scarf/talk_7": (354, 182, 412, 176),
    "scarf/walk_2": (360, 140, 406, 142),
    "scarf/walk_6": (362, 150, 406, 146),
    "scarf/hologram": (366, 118, 410, 112),
}


def detect_eye_pair(rgba: np.ndarray):
    """Both eye centres ((lx, ly), (rx, ry)) in px on a
    placed 768 pose canvas, or None.

    Candidates are dark components (iris+lash, or a closed
    lash arc) plus dark-disk score peaks (an eye merged
    into dark hair has no component of its own). Each
    candidate is scored on its annulus (skin / solid /
    sclera-white / lip-red), its dark run extents (iris
    vs brow), and the brow relation (a strong candidate
    13-30px below means this one is the brow; one above
    means this one is the eye). The best pair by eye
    score, separation and eye-line levelness wins; open
    eyes are refined to the dark-core (iris) centroid.
    Poses in EYE_OVERRIDES are known detector failures
    and must be overridden by the caller."""
    rgb = rgba[..., :3].astype(np.float32)
    solid = rgba[..., 3] > 128
    hue, sat, val = hsv(rgb)
    skin = (hue > 10) & (hue < 48) & (sat > 0.16) & (val > 0.20) & solid
    white = solid & (rgb.min(2) > 165) & (sat < 0.32)
    red = solid & ((hue > 330) | (hue < 14)) & (sat > 0.42) & (val > 0.25)
    dark = (rgb.max(2) < 110) & solid
    lum = 0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]

    def features(x, y):
        x, y = int(round(x)), int(round(y))
        ys, xs = np.mgrid[y - 18:y + 19, x - 18:x + 19]
        r = np.hypot(xs - x, ys - y)
        ann = (r >= 10) & (r <= 17)

        def frac(mask, m):
            return float(mask[y - 18:y + 19, x - 18:x + 19][m].mean())

        def run(arr, c=20):
            if not arr[c]:
                idx = [i for i in range(max(0, c - 3), min(len(arr), c + 4))
                       if arr[i]]
                if not idx:
                    return 0
                c = min(idx, key=lambda i: abs(i - c))
            i = c
            while i > 0 and arr[i - 1]:
                i -= 1
            j = c
            while j < len(arr) - 1 and arr[j + 1]:
                j += 1
            return j - i + 1

        return {
            "ann_skin": frac(skin, ann),
            "ann_solid": frac(solid, ann),
            "white_near": frac(white, (r >= 6) & (r <= 16)),
            "red_near": frac(red, ann),
            "hrun": run(dark[y, x - 20:x + 21]),
            "vrun": run(dark[y - 20:y + 21, x]),
            "centre_lum": float(lum[y - 4:y + 5, x - 4:x + 5].mean()),
        }

    def eye_score(c):
        f = c["f"]
        s = f["ann_skin"] * 55 + f["ann_solid"] * 25
        s += min(f["white_near"] * 220, 26) - f["red_near"] * 90
        s -= max(0, 0.72 - f["ann_solid"]) * 130  # hair/clothing edge
        s -= abs(f["vrun"] - 14) * 2.4 + abs(f["hrun"] - 19) * 1.1
        if c["src"] == "comp":
            s += (min(c["sz"], 260) * 0.16
                  - max(0, c["bw"] - 32) * 2.2
                  - max(0, c["bh"] - 21) * 3.0)
            if c["bh"] <= 7:
                s -= 16  # brow / closed lash arc
            s += c["ring"] * 18
        else:
            s += min(c.get("score", 0), 95) * 0.35 - 14
        s -= max(0, f["centre_lum"] - 95) * 0.5
        return s

    lab, comps = components(dark)
    out = []
    for i, sz in comps:
        if sz < 18 or sz > 750:
            continue
        ys, xs = np.where(lab == i)
        bw, bh = xs.max() - xs.min() + 1, ys.max() - ys.min() + 1
        cx, cy = xs.mean(), ys.mean()
        if not (260 < cx < 510 and 60 < cy < 270):
            continue
        if bw < 7 or bw > 48 or bh < 3 or bh > 34:
            continue
        pad = 12
        y0, y1 = max(0, ys.min() - pad), min(768, ys.max() + pad)
        x0, x1 = max(0, xs.min() - pad), min(768, xs.max() + pad)
        ring = (skin[y0:y1, x0:x1] & solid[y0:y1, x0:x1]).mean()
        if ring < 0.28:
            continue
        out.append({"x": float(cx), "y": float(cy), "sz": int(sz),
                    "bw": int(bw), "bh": int(bh), "ring": float(ring),
                    "src": "comp"})
    # Dark-disk peaks: dark centre, light surround.
    lum_solid = np.where(solid, lum, 255)
    centre = ndimage.uniform_filter(lum_solid, 9)
    wide = ndimage.uniform_filter(lum_solid, 25)
    score = (wide * 625 - centre * 81) / 544 - centre
    score = np.where(centre < 110, score, score - (centre - 110))
    mask = np.zeros_like(score, bool)
    mask[60:270, 260:510] = True
    ss = np.where(mask, score, -999)
    mx = ndimage.maximum_filter(ss, 13)
    ys, xs = np.where((ss == mx) & (ss > 46))
    for y, x in zip(ys, xs):
        out.append({"x": float(x), "y": float(y),
                    "sz": int(ss[y, x] * 2), "bw": 14, "bh": 12,
                    "ring": 0.5, "src": "peak", "score": float(ss[y, x])})
    out.sort(key=lambda c: (c["src"] != "comp", -c["sz"]))
    kept = []
    for c in out:
        if any(abs(c["x"] - k["x"]) < 7 and abs(c["y"] - k["y"]) < 7
               for k in kept):
            continue
        c["f"] = features(c["x"], c["y"])
        c["es"] = eye_score(c)
        kept.append(c)
    for c in kept:
        if any(o is not c and 13 <= o["y"] - c["y"] <= 30
               and abs(o["x"] - c["x"]) <= 13 and o["es"] > c["es"] - 25
               for o in kept):
            c["es"] -= 38  # strong candidate below: this is the brow
        if any(o is not c and 13 <= c["y"] - o["y"] <= 30
               and abs(o["x"] - c["x"]) <= 13 for o in kept):
            c["es"] += 10  # has a brow above: eye-like

    best = None
    for left in kept:
        for right in kept:
            sep = right["x"] - left["x"]
            dy = right["y"] - left["y"]
            cx = (left["x"] + right["x"]) / 2
            cy = (left["y"] + right["y"]) / 2
            if not (30 <= sep <= 74 and abs(dy) <= 14
                    and 315 <= cx <= 455 and 78 <= cy <= 248):
                continue
            s = (left["es"] + right["es"] - abs(sep - 47) * 1.15
                 - abs(dy) * 3.2 - abs(cx - 384) * 0.16)
            if left["bh"] <= 7 and right["bh"] <= 7:
                s += 18  # closed-eye pair
            if best is None or s > best[0]:
                best = (s, left, right)
    if best is None:
        return None

    def refine(x, y):
        x0, x1 = int(x - 12), int(x + 13)
        y0, y1 = int(y - 11), int(y + 12)
        sub = lum[y0:y1, x0:x1]
        ys, xs = np.mgrid[y0:y1, x0:x1]
        w = (np.clip(95 - sub, 0, None) ** 1.5
             * np.exp(-((xs - x) ** 2 + (ys - y) ** 2) / (2 * 8 ** 2)))
        if w.sum() < 1:
            return x, y
        return (float((w * xs).sum() / w.sum()),
                float((w * ys).sum() / w.sum()))

    _, left, right = best
    lx, ly = (refine(left["x"], left["y"]) if left["bh"] >= 8
              else (left["x"], left["y"]))
    rx, ry = (refine(right["x"], right["y"]) if right["bh"] >= 8
              else (right["x"], right["y"]))
    return (lx, ly), (rx, ry)


def eye_anchor(pair):
    """(cx, cy, sep, tilt) canvas fractions/rad from an
    eye pair in 768-canvas px."""
    (lx, ly), (rx, ry) = pair
    return ((lx + rx) / 2 / CANVAS, (ly + ry) / 2 / CANVAS,
            float(np.hypot(rx - lx, ry - ly)) / CANVAS,
            float(np.arctan2(ry - ly, rx - lx)))


def format_anchors(anchors):
    """character_anchors.dart text from
    {(kind, pose): (cx, cy, top, w, sep, tilt)}."""
    lines = [
        "// GENERATED by tool/process_character_assets.py — do not edit.",
        "// TRUE head anchor per character kind + pose, as fractions",
        "// of the square 768 pose canvas: cx/cy = midpoint of the",
        "// two eye centres, sep = eye separation, tilt = eye-line",
        "// angle in radians, top = hair/scarf top, w = skull width.",
        "// cx/cy/sep/tilt are measured on the placed renders",
        "// (detect_eye_pair + pixel-measured overrides);",
        "// sprout/clips seat from top/w in every pose/frame.",
        "",
        "typedef CharacterHeadAnchor = ({",
        "  double cx,",
        "  double cy,",
        "  double top,",
        "  double w,",
        "  double sep,",
        "  double tilt,",
        "});",
        "",
        "const characterHeadAnchors = <String, CharacterHeadAnchor>{",
    ]
    for (kind, pose), (cx, cy, top, w, sep, tilt) in sorted(anchors.items()):
        # Expanded record form, matching `dart format`.
        lines += [
            f"  '{kind}/{pose}': (",
            f"    cx: {cx:.4f},",
            f"    cy: {cy:.4f},",
            f"    top: {top:.3f},",
            f"    w: {w:.3f},",
            f"    sep: {sep:.4f},",
            f"    tilt: {tilt:.4f},",
            "  ),",
        ]
    lines += ["};", ""]
    return "\n".join(lines)


# ------------------------------------------------------------- segmentation
def segment(kind, rgba, eye, skull):
    """Region masks at native resolution. Priority-resolved,
    seed-touch required, head-zone confined hair/scarf."""
    rgb = rgba[..., :3]
    h, w = rgb.shape[:2]
    s = w / 640.0
    cx, eye_y, sep = eye
    hue, sat, val = hsv(rgb)
    solid = rgba[..., 3] > 200
    ys, xs = np.mgrid[0:h, 0:w]
    spec = SPECS[kind]

    def ellipse(ecx, ecy, rx, ry):
        return (((xs - ecx) / rx) ** 2 + ((ys - ecy) / ry) ** 2) <= 1

    # Adult head geometry in eye-separation units: skull
    # half-width ~1.1 sep, chin ~1.7 sep below the eye line.
    face = ellipse(cx, eye_y + 0.65 * sep, 1.02 * sep, 1.55 * sep)
    face_big = ellipse(cx, eye_y + 0.65 * sep, 1.15 * sep, 1.70 * sep)
    # Wide enough for profile/pull poses where the hair mass
    # sits behind the face; seed-touch + core touch still
    # keep raised arms/hands out.
    head_zone = ellipse(cx, eye_y - 0.20 * sep, 1.85 * sep, 2.00 * sep)
    if kind == "bun":
        head_zone |= ellipse(cx, eye_y - 0.85 * sep, 1.65 * sep, 1.85 * sep)
    if kind == "long":
        # Waist-length hair falls beside the dress.
        head_zone |= (np.abs(xs - cx) < 1.45 * sep) & (ys < eye_y + 6.2 * sep)
    if kind == "scarf":
        # Scarf drapes over the shoulders to the chest.
        head_zone |= (np.abs(xs - cx) < 1.50 * sep) & (ys < eye_y + 3.2 * sep)

    # Confident skin. Hue floor 13 keeps rose dress/scarf
    # (hue wraps to 0-12 on the lit side) out of skin.
    if kind == "curly":
        skin_conf = (solid & (hue > 12) & (hue < 42) & (sat > 0.30)
                     & (sat < 0.78) & (val > 0.24) & (val < 0.80))
    else:
        skin_conf = (solid & (hue > 13) & (hue < 44) & (sat > 0.27)
                     & (sat < 0.72) & (val > 0.45) & (val < 0.93))
    # Cream cloth/shoes/collar: warm hue only, so pale pink
    # or pale sage garment highlights are not "cream". The
    # adult outfits wear cream trousers/tights whose shaded
    # folds are skin-coloured, so the value floor is low
    # enough to catch the shading, not just the highlights
    # (skin tint leaking onto curly's trousers otherwise).
    cream = (hue > 20) & (hue < 68) & (val > 0.60) & (sat < 0.36)
    if kind == "spiky":
        cream[:] = False  # mustard highlights are cloth, not cream
    # Skin protection applies inside the face (below the
    # fringe/scarf band) — outside it, hair/outfit win over
    # skin-coloured hair highlights and garment shading.
    face_protect = face & skin_conf & (ys > eye_y - 0.30 * sep)

    # --- hair / scarf
    if kind == "scarf":
        hair_c = (solid & hue_in(hue, [(300, 360), (0, 20)])
                  & (sat > 0.13) & (val < 0.96))
        hair_seed = hair_c & (sat > 0.30) & (ys < eye_y)
    elif spec["hair"] is None:  # black hair incl. highlights
        hair_c = solid & (((val < 0.44) & (sat < 0.62))
                          | ((val < 0.30) & (sat < 0.92))
                          | ((val < 0.60) & (sat < 0.26)))
        hair_seed = hair_c & (val < 0.24) & (ys < eye_y + 0.4 * sep)
    else:
        lo, hi = spec["hair"]
        hair_c = (solid & (((hue >= lo) & (hue <= hi) & (sat > 0.16)
                            & (val < 0.82)) | (val < 0.36)))
        hair_seed = hair_c & (val < 0.42) & (ys < eye_y + 0.4 * sep)
    hair_c &= head_zone & ~face_protect
    # Components must touch the head core (seed + head zone),
    # so a raised arm/hand can never join the hair mask.
    core = ellipse(cx, eye_y - 0.35 * sep, 1.15 * sep, 1.50 * sep)
    hair = keep_touching(hair_c, hair_seed & core)
    hair = ndimage.binary_closing(hair, iterations=max(1, round(2 * s)))
    hair &= solid & head_zone & ~face_protect
    hair = drop_small(hair, int(150 * s * s))

    # --- outfit (seeded at the torso; sleeves join only by
    # connection to it, cream cloth and skin never join)
    # Face exclusion stops at the chin (a bigger ellipse ate
    # the dress bodice); raised sleeves beside the head are
    # allowed above the neck line, torso cloth is not.
    face_outfit = ellipse(cx, eye_y + 0.50 * sep, 1.10 * sep, 1.45 * sep)
    outfit_zone = ((ys > eye_y + 0.90 * sep)
                   | ((ys > eye_y - 0.50 * sep)
                      & (np.abs(xs - cx) > 1.15 * sep)))
    outfit_c = (solid & hue_in(hue, spec["outfit"]) & (sat > 0.11)
                & (val > 0.20) & (val < 0.99) & ~hair & ~face_outfit
                & ~cream & outfit_zone)
    if kind == "curly":  # near-neutral dark trousers stay out
        outfit_c &= (sat > 0.20) & (val > 0.20)
    if kind == "spiky":  # mustard is saturated; arms are not
        outfit_c &= ~((hue >= 30) & (hue < 38) & (sat < 0.34))
    outfit_seed = outfit_c & (sat > 0.16) & (ys > eye_y + 2.0 * sep)
    outfit = keep_touching(outfit_c, outfit_seed)
    outfit = ndimage.binary_closing(outfit, iterations=max(1, round(2 * s)))
    outfit &= solid & ~hair & ~cream & ~face_outfit
    outfit &= outfit_zone
    outfit = drop_small(outfit, int(250 * s * s))
    # Fill small enclosed shading holes only — never skin,
    # never cream (buttons/collar), never big enclosed areas
    # (that fill used to swallow arms and sleeves).
    holes = ndimage.binary_fill_holes(outfit) & ~outfit
    lab, comps = components(holes)
    fill = [i for i, sz in comps if sz < 0.05 * max(outfit.sum(), 1)]
    if fill:
        outfit |= (np.isin(lab, fill) & solid & ~hair
                   & ~skin_conf & ~cream & ~face_outfit)

    # --- skin last, yielding to hair/outfit by priority
    # (NO dilation cutback: no untinted ring around skin).
    if kind == "curly":
        skin_c = (solid & (hue > 12) & (hue < 44) & (sat > 0.20)
                  & (sat < 0.82) & (val > 0.18) & (val < 0.85))
    else:
        skin_c = (solid & (hue > 13) & (hue < 46) & (sat > 0.20)
                  & (sat < 0.78) & (val > 0.34) & (val < 0.94))
    skin_c &= ~hair & ~outfit & ~cream
    feet_y = np.where(solid.any(1))[0].max()
    skin_c &= ys < feet_y - 0.72 * sep  # shoes are not skin
    skin = keep_touching(skin_c, skin_conf & ~hair & ~outfit)
    skin = drop_small(skin, int(90 * s * s))
    skin = ndimage.binary_closing(skin, iterations=max(1, round(1.5 * s)))
    skin &= solid & ~hair & ~outfit & ~cream
    skin &= ys < feet_y - 0.60 * sep
    # No bare legs in the adult outfits: a large skin
    # component centred below the hip line is cream
    # trousers/tights shading, not skin. Hands hanging
    # beside the thigh are small and stay.
    lab, comps = components(skin)
    drop = []
    for i, sz in comps:
        if sz > 850 * s * s and np.where(lab == i)[0].mean() > eye_y + 5.0 * sep:
            drop.append(i)
    if drop:
        skin &= ~np.isin(lab, drop)
    # Recut facial features: eyes/brows/lashes (dark), eye
    # whites/teeth (near-white), lips + blush (red-pink).
    features = face_big & (
        (val < 0.34)
        | ((val > 0.87) & (sat < 0.26))
        | (((hue > 332) | (hue < 14)) & (sat > 0.42)))
    skin &= ~features
    # Face fill: forehead/cheek highlights (too pale for the
    # skin candidate) belong to skin, not to a pale patch
    # left behind when the skin tone is changed.
    face_fill = ellipse(cx, eye_y + 0.60 * sep, 0.98 * sep, 1.75 * sep)
    skin |= (face_fill & solid & ~hair & ~outfit & ~features
             & (ys > eye_y - 1.05 * sep))
    skin &= ~features
    return {"skin": skin, "hair": hair, "outfit": outfit}


# ------------------------------------------------------------------- tint
def tint_gray(lum, mean):
    """Shading with highlight rolloff: mean maps to 210,
    highlights asymptote to 252 instead of clipping flat
    at 255 under BlendMode.modulate."""
    r = lum / max(mean, 1.0)
    low = 210.0 * np.power(np.clip(r, 0, 1), 0.9)
    high = 210.0 + 42.0 * (1.0 - np.exp(-np.clip(r - 1, 0, None) / 0.35))
    return np.where(r <= 1, low, high)


def tint_layer(canvas_rgba, mask_canvas, mean):
    """640px tint layer from the placed 768 canvas + mask.
    Alpha: eroded edge-aware feather (full inside, ramp
    over the last ~2px, never spilling past the region)."""
    rgb = canvas_rgba[..., :3].astype(np.float32)
    lum = 0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]
    gray = tint_gray(lum, mean)
    dist = ndimage.distance_transform_edt(mask_canvas)
    alpha = np.clip((dist - 0.4) / 2.0, 0, 1) * 255.0
    alpha = np.minimum(alpha, canvas_rgba[..., 3])
    out = np.zeros((*mask_canvas.shape, 4), np.uint8)
    g = np.clip(gray, 0, 255).astype(np.uint8)
    out[..., 0] = out[..., 1] = out[..., 2] = g
    out[..., 3] = alpha.astype(np.uint8)
    img = Image.fromarray(out, "RGBA")
    return img.resize((TINT, TINT), Image.LANCZOS)


# --------------------------------------------------------------- placement
def load_cell(kind, pose):
    override = OVERRIDES / f"{kind}_{pose}.png"
    if override.exists():
        return Image.open(override).convert("RGB")
    if pose in FRAMES:
        sheet_no = 3 if pose.startswith("walk") else 4
        i = int(pose.split("_")[1])
        sheet = Image.open(RAW / f"{kind}_sheet_{sheet_no}.png")
        cw, ch = sheet.width // 4, sheet.height // 2
        return sheet.crop(((i % 4) * cw, (i // 4) * ch,
                           (i % 4 + 1) * cw, (i // 4 + 1) * ch))
    for sheet_no, poses in SHEETS.items():
        if pose in poses:
            sheet = Image.open(RAW / f"{kind}_sheet_{sheet_no}.png")
            i = poses.index(pose)
            cw, ch = sheet.width // 3, sheet.height // 2
            return sheet.crop(((i % 3) * cw, (i // 3) * ch,
                               (i % 3 + 1) * cw, (i // 3 + 1) * ch))
    raise KeyError(pose)


def place(rgba, masks, eye, skull, top, scale, pose):
    """Warp native RGBA + masks onto the 768 canvas: head
    centre aligned, feet on the shared baseline (celebrate
    raised), group scale fills the canvas height."""
    h, w = rgba.shape[:2]
    cx, eye_y, sep = eye
    solid = rgba[..., 3] > 128
    ys, xs = np.where(solid)
    feet_y, x_lo, x_hi = ys.max(), xs.min(), xs.max()
    baseline = CELEBRATE_BASELINE if pose == "celebrate" else BASELINE
    # Translation in canvas px for native point (x, y):
    #   X = tx + x*scale, Y = ty + y*scale
    tx = FACE_CX - cx * scale
    ty = baseline - feet_y * scale
    # No per-pose headroom shift: it moved the feet line
    # between sequences. The shared baseline + target span
    # already leave ~63px above the hair for the sprout;
    # only a pose whose hair would touch the canvas top
    # (celebrate hands) shifts down, and only to 36px.
    if ty + top * scale < 36:
        ty += 36 - (ty + top * scale)
    # Keep the whole silhouette inside the canvas.
    if tx + x_lo * scale < 6:
        tx = 6 - x_lo * scale
    if tx + x_hi * scale > CANVAS - 6:
        tx = CANVAS - 6 - x_hi * scale
    if ty + ys.min() * scale < 4:
        ty = 4 - ys.min() * scale

    nw, nh = max(1, round(w * scale)), max(1, round(h * scale))
    img = Image.fromarray(np.clip(rgba, 0, 255).astype(np.uint8), "RGBA")
    img = img.resize((nw, nh), Image.LANCZOS)
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    canvas.alpha_composite(img, (round(tx), round(ty)))

    mask_canvas = {}
    for region, mask in masks.items():
        m = Image.fromarray((mask * 255).astype(np.uint8))
        m = m.resize((nw, nh), Image.LANCZOS)
        mc = Image.new("L", (CANVAS, CANVAS), 0)
        mc.paste(m, (round(tx), round(ty)))
        mask_canvas[region] = np.asarray(mc) > 110

    anchor = (
        (tx + cx * scale) / CANVAS,
        (ty + eye_y * scale) / CANVAS,
        (ty + top * scale) / CANVAS,
        skull * scale / CANVAS,
    )
    return np.asarray(canvas).astype(np.float32), mask_canvas, anchor


# --------------------------------------------------------------------- QA
def modulate_sim(base: Image.Image, tint: Image.Image, colour):
    """Simulate Flutter: ColorFiltered(modulate) + composite."""
    b = np.asarray(base.resize((TINT, TINT))).astype(np.float32)
    t = np.asarray(tint).astype(np.float32)
    a = (t[..., 3:4] / 255.0)
    coloured = np.array(colour, np.float32) * (t[..., :3] / 255.0)
    out = b.copy()
    out[..., :3] = b[..., :3] * (1 - a) + coloured * a
    out[..., 3] = np.maximum(b[..., 3], t[..., 3])
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA")


SKULL_DX = {"point": -0.006, "listening": -0.005,
            "hologram": -0.004, "waiting": 0.004, "sigh": 0.004}


def accessory_sim(base, anchor, acc_imgs, which, kind="wavy", pose="idle"):
    """Overlay simulation, exact mirror of
    characterAccessoryRect in the stage: skull-worn pieces
    follow the skull shift in three-quarter poses."""
    cx, cy, top, w, sep, tilt = anchor
    S = base.width
    img = base.copy()
    piece = acc_imgs[which]
    aspect = piece.height / piece.width
    sx = cx + SKULL_DX.get(pose, 0.0)
    # Adult skull is ~0.10 of the canvas, so pieces are a
    # larger fraction of skull width than on the chibi
    # renders or they vanish at stage size.
    if which == "sprout":
        wf = 0.55
        base_y = min(max(top + 0.36 * w, cy - 0.40 * w), cy - 0.24 * w)
        acx, top_y, hf = sx, base_y - wf * w * aspect, wf * aspect
    else:  # flower / star hair clips, mirrored
        wf = 0.52
        side = 1 if which == "flower" else -1
        centre = min(max(top + 0.30 * w, cy - 0.38 * w), cy - 0.26 * w)
        acx = cx + side * 0.30 * w
        top_y, hf = centre - wf * w * aspect / 2, wf * aspect
    pw, ph = int(S * w * wf), int(S * w * hf)
    piece = piece.resize((pw, ph), Image.LANCZOS)
    x = int(S * acx - pw / 2)
    y = int(S * top_y)
    # Subtle contact shadow from the piece's own alpha.
    shadow = Image.new("RGBA", piece.size, (0, 0, 0, 0))
    alpha = piece.getchannel("A").point(lambda v: int(v * 0.16))
    shadow.putalpha(alpha.filter(ImageFilter.GaussianBlur(3)))
    img.alpha_composite(shadow, (x, y + 4))
    img.alpha_composite(piece, (x, y))
    return img


def contact_sheet(tiles, labels, cols, tile, bg, path):
    rows = (len(tiles) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * tile, rows * (tile + 16)), bg)
    d = ImageDraw.Draw(sheet)
    ink = (255, 255, 255) if sum(bg) < 380 else (0, 0, 0)
    for i, (img, label) in enumerate(zip(tiles, labels)):
        x, y = (i % cols) * tile, (i // cols) * (tile + 16)
        t = img.resize((tile, tile), Image.LANCZOS) \
            if img.size != (tile, tile) else img
        if t.mode == "RGBA":
            sheet.paste(t, (x, y), t)
        else:
            sheet.paste(t, (x, y))
        d.text((x + 4, y + tile + 2), label, fill=ink)
    sheet.save(path)
    print("QA ->", path)


# -------------------------------------------------------------------- main
def main() -> None:
    QA.mkdir(parents=True, exist_ok=True)
    # Pass 1: native segmentation + geometry for every pose.
    work = {}
    for kind in KINDS:
        eyes = {}
        for pose in ALL_POSES:
            rgba = remove_background(load_cell(kind, pose))
            if pose in FRAMES:
                # Walk strides/hair cross cell borders: keep only
                # the largest component (the character), dropping
                # neighbour fragments.
                solid = rgba[..., 3] > 128
                lab, comps = components(solid)
                if comps:
                    biggest = max(comps, key=lambda t: t[1])[0]
                    rgba = np.where((lab == biggest)[..., None],
                                    rgba, 0)
            eye = detect_eyes(rgba)
            eyes[pose] = eye
            work[(kind, pose)] = {"rgba": rgba, "eye": eye}
        def sep_norm(pose):
            e = eyes[pose]
            return e[2] * 640.0 / work[(kind, pose)]["rgba"].shape[1]

        norms = [sep_norm(p) for p in POSES if eyes[p]]
        med_sep = float(np.median(norms))
        eye_ys = [eyes[p][1] / work[(kind, p)]["rgba"].shape[0]
                  for p in POSES if eyes[p]]
        med_eye_y = float(np.median(eye_ys))
        for pose in ALL_POSES:
            e = eyes[pose]
            rgba = work[(kind, pose)]["rgba"]
            outlier = e is not None and (
                abs(sep_norm(pose) / med_sep - 1) > 0.32
                or e[1] / rgba.shape[0] > med_eye_y + 0.13)
            if e is None or outlier:
                work[(kind, pose)]["eye"] = fallback_eye(rgba, med_sep)
                print(f"WARN eye fallback {kind}/{pose} (was {e})")
        # One scale per sheet group from the group's median
        # eye-to-feet distance, so every frame of a sequence
        # is exactly the same body size (no popping) while
        # any sheet-to-sheet size drift is normalised out
        # and the figure fills the canvas height.
        def group_scale(poses):
            spans = []
            for p in poses:
                item = work[(kind, p)]
                solid = item["rgba"][..., 3] > 128
                feet = float(np.where(solid)[0].max())
                spans.append(feet - item["eye"][1])
            return TARGET_EYE_FEET / float(np.median(spans))

        scales = {}
        for sheet_no, poses in SHEETS.items():
            for p in poses:
                scales[p] = group_scale(poses)
        for prefix in ("talk", "walk"):
            frames = [f"{prefix}_{i}" for i in range(8)]
            scale = group_scale(frames)
            for p in frames:
                scales[p] = scale
        print(kind, "scales", {p: round(scales[p], 3)
                               for p in ("wave", "idle",
                                         "talk_0", "walk_0")})
        for pose in ALL_POSES:
            item = work[(kind, pose)]
            rgba, eye = item["rgba"], item["eye"]
            skull, top = head_geometry(rgba, eye)
            scale = scales[pose]
            if pose == "celebrate":
                scale *= 0.97  # raised hands stay in frame
            item.update(skull=skull, top=top,
                        masks=segment(kind, rgba, eye, skull),
                        scale=scale)
            print(kind, pose, f"sep={eye[2]:.0f} scale={item['scale']:.3f}",
                  {k: int(v.sum()) for k, v in item["masks"].items()})

    # Per-kind mean luminance per region (pose-consistent tint).
    means = {}
    for kind in KINDS:
        for region in ("skin", "hair", "outfit"):
            vals = []
            for pose in ALL_POSES:
                item = work[(kind, pose)]
                rgb = item["rgba"][..., :3]
                lum = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1]
                       + 0.114 * rgb[..., 2])
                mask = item["masks"][region]
                if mask.any():
                    vals.append(lum[mask].mean())
            means[(kind, region)] = float(np.median(vals)) if vals else 128.0
    print("tint means:", {f"{k}/{r}": round(v) for (k, r), v in means.items()})

    # Pass 2: placement, pose + tint export, anchors.
    anchors, total = {}, 0
    placed = {}
    for kind in KINDS:
        out_dir = CHAR / kind
        out_dir.mkdir(exist_ok=True)
        for pose in ALL_POSES:
            item = work[(kind, pose)]
            canvas, mask_canvas, placed_anchor = place(
                item["rgba"], item["masks"], item["eye"],
                item["skull"], item["top"], item["scale"], pose)
            _, _, top, w = placed_anchor
            # Eye anchor re-measured on the placed canvas:
            # the native detection that positioned the figure
            # may have picked brows/mouth or fallen back, in
            # which case its cx/cy are not the eyes at all.
            override = EYE_OVERRIDES.get(f"{kind}/{pose}")
            if override is not None:
                lx, ly, rx, ry = override
                pair = ((lx, ly), (rx, ry))
            else:
                pair = detect_eye_pair(canvas)
            if pair is not None:
                cx, cy, sep, tilt = eye_anchor(pair)
            else:
                print(f"WARN eye pair not found {kind}/{pose}")
                cx, cy = placed_anchor[0], placed_anchor[1]
                sep = item["eye"][2] * item["scale"] / CANVAS
                tilt = 0.0
            anchor = (cx, cy, top, w, sep, tilt)
            print(f"anchor {kind}/{pose} cx={cx:.3f} cy={cy:.3f} "
                  f"top={top:.3f} w={w:.3f} sep={sep:.3f} "
                  f"tilt={tilt:+.3f}")
            # Adult anchor ranges: skull ~0.12 of canvas,
            # eye line ~0.17, hair top ~0.07, eye
            # separation 35-70px, head-cock tilt < 17deg.
            assert 0.08 <= w <= 0.21, f"{kind}/{pose} w={w:.3f}"
            assert 0.09 <= cy <= 0.30, f"{kind}/{pose} cy={cy:.3f}"
            assert 0.38 <= cx <= 0.62, f"{kind}/{pose} cx={cx:.3f}"
            assert 0.0 <= top <= 0.20, f"{kind}/{pose} top={top:.3f}"
            assert 0.035 <= sep <= 0.095, f"{kind}/{pose} sep={sep:.3f}"
            assert abs(tilt) <= 0.30, f"{kind}/{pose} tilt={tilt:.3f}"
            anchors[(kind, pose)] = anchor
            img = Image.fromarray(
                np.clip(canvas, 0, 255).astype(np.uint8), "RGBA")
            dest = out_dir / f"pose_{pose}.webp"
            img.save(dest, "WEBP", quality=87, method=5)
            total += dest.stat().st_size
            tints = {}
            for region, mask in mask_canvas.items():
                layer = tint_layer(canvas, mask, means[(kind, region)])
                d = out_dir / f"tint_{pose}_{region}.webp"
                layer.save(d, "WEBP", quality=80, method=5)
                total += d.stat().st_size
                tints[region] = layer
            placed[(kind, pose)] = (img, tints, anchor)

    # Skull width does not change between poses; per-pose
    # measurement noise (hair mass in the run, sheet-to-sheet
    # head-size drift) would make accessories jump size
    # between sequences, so anchor w is the kind's median.
    for kind in KINDS:
        med_w = float(np.median(
            [anchors[(kind, p)][3] for p in ALL_POSES]))
        print(kind, "median skull w", round(med_w, 3))
        for pose in ALL_POSES:
            cx, cy, top, _, sep, tilt = anchors[(kind, pose)]
            anchors[(kind, pose)] = (cx, cy, top, med_w, sep, tilt)
            img, tints, _ = placed[(kind, pose)]
            placed[(kind, pose)] = (img, tints, anchors[(kind, pose)])

    # Accessories: shadow/fringe removed, tight trim, 512 max.
    acc_sheet = next(iter(sorted(RAW.glob("*accessories-correct-proportion*.webp"))))
    sheet = Image.open(acc_sheet).convert("RGB")
    cw, ch = sheet.width // 3, sheet.height // 2
    acc_imgs = {}
    for i, name in enumerate(ACCESSORIES):
        if name is None:  # removed accessory cell
            continue
        cell = sheet.crop(((i % 3) * cw, (i // 3) * ch,
                           (i % 3 + 1) * cw, (i // 3 + 1) * ch))
        rgba = remove_background(cell, accessory=True)
        # Keep ONLY the largest component: sheet neighbours bleed
        # across cell borders. Tight-trimming around a neighbour
        # tab shifted the whole piece off the face centre, so it
        # floated beside the head instead of sitting on it.
        solid = rgba[..., 3] > 128
        lab, comps = components(solid)
        if comps:
            biggest = max(comps, key=lambda t: t[1])[0]
            rgba = np.where((lab == biggest)[..., None], rgba, 0)
        img = Image.fromarray(np.clip(rgba, 0, 255).astype(np.uint8), "RGBA")
        bbox = img.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
        piece = img.crop(bbox)
        scale = ACC_MAX / max(piece.size)
        piece = piece.resize((round(piece.width * scale),
                              round(piece.height * scale)), Image.LANCZOS)
        piece = piece.filter(ImageFilter.UnsharpMask(1.2, 60, 2))
        padded = Image.new("RGBA", (piece.width + 4, piece.height + 4),
                           (0, 0, 0, 0))
        padded.alpha_composite(piece, (2, 2))
        dest = CHAR / f"accessory_{name}.webp"
        padded.save(dest, "WEBP", quality=90, method=5)
        total += dest.stat().st_size
        acc_imgs[name] = padded
        print("accessory", name, padded.size, dest.stat().st_size // 1024, "KB")

    # Anchors Dart file (semantics documented in the file).
    dest = ROOT / "lib" / "features" / "character" / "character_anchors.dart"
    dest.write_text(format_anchors(anchors))
    print("anchors ->", dest)
    print("total bundled character assets:", total, "bytes",
          f"({total / 1e6:.2f} MB)")

    # ---------------------------------------------------------- QA sheets
    for bg, name in [((245, 245, 247), "poses_light"),
                     ((16, 16, 22), "poses_dark")]:
        tiles, labels = [], []
        for kind in KINDS:
            for pose in ALL_POSES:
                tiles.append(placed[(kind, pose)][0])
                labels.append(f"{kind}/{pose}")
        contact_sheet(tiles, labels, 12, 128, bg, QA / f"{name}.png")

    # Tint extremes: darkest skin + red hair + blue outfit,
    # and lightest skin + blonde hair + cream outfit.
    for tag, colours in [
            ("tint_extreme_dark", {"skin": (92, 58, 33), "hair": (184, 74, 57),
                                   "outfit": (74, 111, 165)}),
            ("tint_extreme_light", {"skin": (255, 223, 196),
                                    "hair": (232, 216, 168),
                                    "outfit": (244, 238, 227)})]:
        tiles, labels = [], []
        for kind in KINDS:
            for pose in ("idle", "wave", "celebrate", "pull",
                         "listening", "hologram", "present", "thinking"):
                img, tints, _ = placed[(kind, pose)]
                out = img
                for region in ("skin", "hair", "outfit"):
                    out = modulate_sim(out, tints[region], colours[region])
                tiles.append(out)
                labels.append(f"{kind}/{pose}")
        contact_sheet(tiles, labels, 8, 160, (16, 16, 22), QA / f"{tag}.png")

    # Accessory overlay simulation on every kind's idle.
    tiles, labels = [], []
    for kind in KINDS:
        img, _, anchor = placed[(kind, "idle")]
        for acc in ACCESSORIES:
            if acc is None:
                continue
            tiles.append(accessory_sim(img, anchor, acc_imgs, acc, kind))
            labels.append(f"{kind}+{acc}")
    contact_sheet(tiles, labels, 5, 192, (16, 16, 22),
                  QA / "accessory_idle_dark.png")
    contact_sheet(tiles, labels, 5, 192, (245, 245, 247),
                  QA / "accessory_idle_light.png")

    # Sprout across all poses (anchor tracking).
    tiles, labels = [], []
    for kind in ("wavy", "scarf", "long"):
        for pose in ALL_POSES:
            img, _, anchor = placed[(kind, pose)]
            out = accessory_sim(img, anchor, acc_imgs, "sprout", kind, pose)
            tiles.append(out)
            labels.append(f"{kind}/{pose}")
    contact_sheet(tiles, labels, 12, 128, (16, 16, 22),
                  QA / "sprout_poses.png")

    # Anchor overlay: cross at (cx, cy), top line, width bar.
    tiles, labels = [], []
    for kind in KINDS:
        for pose in ALL_POSES:
            img, _, (cx, cy, top, w, _sep, _tilt) = placed[(kind, pose)]
            t = img.resize((256, 256), Image.LANCZOS)
            canvas = Image.new("RGB", (256, 256), (30, 30, 38))
            canvas.paste(t, (0, 0), t)
            d = ImageDraw.Draw(canvas)
            d.line([(cx * 256 - 12, cy * 256), (cx * 256 + 12, cy * 256)],
                   fill=(255, 60, 60), width=2)
            d.line([(cx * 256, cy * 256 - 12), (cx * 256, cy * 256 + 12)],
                   fill=(255, 60, 60), width=2)
            d.line([((cx - w / 2) * 256, top * 256),
                    ((cx + w / 2) * 256, top * 256)],
                   fill=(60, 255, 120), width=2)
            d.line([((cx - w / 2) * 256, cy * 256),
                    ((cx + w / 2) * 256, cy * 256)],
                   fill=(60, 180, 255), width=2)
            tiles.append(canvas)
            labels.append(f"{kind}/{pose}")
    contact_sheet(tiles, labels, 12, 128, (16, 16, 22),
                  QA / "anchor_overlay.png")

    # Owner-facing evidence sheets (committed): every walk
    # + talk frame on light and dark, every pose on light.
    shots = ROOT.parent / "redesign-screenshots"
    shots.mkdir(exist_ok=True)
    for bg, name in [((245, 245, 247), "character-adult-frames-light"),
                     ((16, 16, 22), "character-adult-frames-dark")]:
        tiles, labels = [], []
        for kind in KINDS:
            for pose in FRAMES:
                tiles.append(placed[(kind, pose)][0])
                labels.append(f"{kind}/{pose}")
        contact_sheet(tiles, labels, 16, 120, bg, shots / f"{name}.png")
    tiles, labels = [], []
    for kind in KINDS:
        for pose in POSES:
            tiles.append(placed[(kind, pose)][0])
            labels.append(f"{kind}/{pose}")
    contact_sheet(tiles, labels, 12, 140, (245, 245, 247),
                  shots / "character-adult-poses-light.png")


if __name__ == "__main__":
    main()
