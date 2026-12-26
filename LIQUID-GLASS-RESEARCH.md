# Liquid Glass Research — «باغ زنده» (Living Garden) redesign v3

- **Purpose:** translate Apple iOS 26 Liquid Glass into implementable decisions for
  Personal Life OS (Persian, RTL, Flutter/Android-first), without copying Apple
  assets and without pretending our garden cards are something Apple endorses.
- **Scope of this note:** research + decision list only. No code was changed.
  The design-system worker implements §10; page workers consume the tokens.
- **Internal prior research:** `research-redesign/RESEARCH-LIQUID-GLASS.md`
  (2026-11-15, untracked) already covered much of this ground secondhand.
  This note verifies its Apple claims against primary sources read directly
  (§1), extends it with the v2 reality check (§11), and converts it into a
  v3 token/recipe list (§10). Where the prior note and a primary source
  disagree, the primary source wins. Also read: `DESIGN_SYSTEM.md`
  (incl. §13, design system v2) and `DESIGN-RESEARCH.md`.

> **Number honesty rule used throughout:** Apple publishes almost no numeric
> material values. The one Apple-published number found is the **35% opacity
> dimming layer** for clear glass over bright content (HIG Materials).
> Every other number below is either (a) a community/CSS heuristic from a
> named secondary source, or (b) **our own v3 token decision**, labelled
> "ours". No blur sigma, duration, spring, or opacity below is an Apple value.

---

## 1. Sources actually read, and access level

| # | Source | URL | Access |
|---|---|---|---|
| S1 | Apple HIG — Materials (Liquid Glass, Regular/Clear, two-layer law, 35% dimming) | https://developer.apple.com/design/human-interface-guidelines/materials | **Full text** (page text fetched; change log shows Liquid Glass guidance added 2025-06-09, updated 2025-09-09) |
| S2 | Apple Newsroom — "Apple introduces a delightful and elegant new software design" (2025-06-09) | https://www.apple.com/newsroom/2025/06/apple-introduces-a-delightful-and-elegant-new-software-design/ | **Full text** |
| S3 | WWDC25 session 219 — "Meet Liquid Glass" (Chan Karunamuni, Shubham Kedia, Bruno Canales) | https://nonstrict.eu/wwdcindex/wwdc2025/219/ | **Full transcript** via WWDC Index (unofficial transcript mirror of Apple's session; the Apple Developer video page itself was not opened) |
| S4 | WWDC25 session 356 — "Get to know the new design system" | https://nonstrict.eu/wwdcindex/wwdc2025/356/ | **Full transcript** via WWDC Index (same caveat as S3) |
| S5 | HIG Color — Liquid Glass colour rules (tint sparingly, colour the background of the primary action, monochrome labels) | via search snippets of HIG distillations, e.g. https://github.com/dickwu/apple-design-skill/blob/HEAD/references/hig/liquid-glass.md | **Snippet / secondary only** — the HIG Color page itself was not fetched in full; rules below are corroborated by S3's tint section, which was read in full |
| S6 | Behance — "Chat AI App Concept – iOS Liquid Glass style" (2025-09-10) | https://www.behance.net/gallery/234322281/Chat-AI-App-Concept-iOS-Liquid-Glass-style | **Description text only** — project images were not visible in text fetch; no visual pattern is claimed from it beyond its own stated "transparency, depth, blurred layers, component-based Figma system" |
| S7 | Behance search results (EGBANK Liquid Glass system EN/AR RTL; Neulium; Skynet glassmorphism) | https://www.behance.net/gallery/259325729/EGBANK-Banking-App-Redesign-UIUX-Case-Study and siblings | **Snippet only** |
| S8 | Dribbble — liquid-glass tab bar / glassmorphism shots | search results only | **Snippet only / effectively blocked** — no shot image was viewed; no pattern below is sourced to a specific Dribbble shot |
| S9 | Pinterest — "Glossy interface elements" idea page | https://www.pinterest.com/ideas/glossy-interface-elements/902205669277/ | **Snippet only** — pin titles/related interests only; pins not viewed |
| S10 | Mobbin — iOS tab-bar patterns (Airbnb/Slack/Perplexity as reported by a secondary write-up that viewed Mobbin screens) | https://maniruzzamanjubayer.com/blog/mobile-app-ui-design | **Secondary only** — Mobbin library itself not opened (paywall/login); treated as a report, not observation |
| S11 | CSS glassmorphism recipes (fill/blur/saturate/edge/shadow values) | https://dev.to/devlyo/glassmorphism-in-css-how-it-works-a-free-live-generator-48m9 ; https://dev.to/agstudio/glassmorphism-done-right-8-css-rules-for-glass-ui-people-can-actually-read-cdi ; https://github.com/manavarya09/lookbook/blob/HEAD/research/languages/glassmorphism.md | **Snippet only** (search-result excerpts with concrete values) |
| S12 | Flutter `BackdropFilter` performance write-ups (Impeller blur cost, never animate sigma, `RepaintBoundary` discipline) | https://medium.com/@ehabborae00/handling-heavy-animations-in-flutter-with-impeller-95ff8fdd6f41 ; https://dev.to/jazzp/flutter-app-feels-janky-7-fixes-to-check-before-you-blame-the-framework-25k | **Snippet only** |
| S13 | 4/8pt spacing-grid references | https://skillmd.com/skills/jpoindexter/grid-and-spacing ; https://llos.ai/design/layout_grids/layout_spacing_system_gold.html | **Snippet only** |
| S14 | Internal: `research-redesign/RESEARCH-LIQUID-GLASS.md`, `DESIGN_SYSTEM.md`, `DESIGN-RESEARCH.md`, v2 tokens in `app/lib/core/theme/garden_tokens.dart` + `garden_glass.dart` (read, not edited) | repo | **Full text** |

**What this means:** every Apple claim in §2–§5 traces to S1–S4 (full text).
Showcase-site material (S6–S10) is used only for one honest observation —
concept work puts glass on cards everywhere, shipping apps put it on chrome —
which is also what the prior internal research found. No Pinterest/Dribbble/
Mobbin visual detail is claimed.

---

## 2. Liquid Glass principles (Apple, verified)

From S1–S4:

1. **A digital meta-material, not a physical imitation.** It "dynamically
   bends and shapes light" and moves "like a lightweight liquid" (S3).
   Lineage: Aqua → iOS 7 real-time blur → iPhone X fluidity → Dynamic
   Island → visionOS (S3).
2. **Lensing is the defining property.** Earlier materials scattered light;
   Liquid Glass bends, shapes and concentrates it in real time, so controls
   can be near-transparent yet distinguishable — separation comes from the
   edge behaviour, not from opacity (S3). This is the single most important
   idea to fake well in Flutter (§6): the rim must do the work.
3. **Layered and adaptive.** Highlights, shadow, tint, refraction/lensing
   and scroll-edge effects are separate layers, each continuously adapting
   to what is behind: shadow opacity rises over text and falls over solid
   light backgrounds; tint/dynamic range shift for legibility; small
   elements flip light↔dark with glyphs flipping to match, large elements
   (menus, sidebars) do not flip — their area is too big, flipping would
   distract; instead they render more opaque (S3).
4. **Size changes the material.** Morphing larger simulates thicker glass:
   deeper/richer shadows, more pronounced lensing/refraction, softer light
   scattering (S3). A sheet is not a scaled-up chip; it is a thicker slab.
5. **Visuals and motion are one design.** Glass flexes and "energizes with
   light" on touch, has gel-like flexibility, and elements can temporarily
   lift into glass during interaction so the resting state stays quiet
   (S3). Transitions **materialize/dematerialize** by modulating light
   bending — they do not fade (S3). Controls morph on "a singular floating
   plane"; a menu "pops open" from the tapped button, keeping the
   source relationship visible (S3, S4: action sheets spring from the
   action itself).
6. **Content-aware colour.** The material has no inherent colour; its
   colour is informed by surrounding content and it adapts between light
   and dark environments; light from nearby colourful content can spill
   onto its surface and bleed into its shadow (S2, S3).
7. **Concentric geometry.** Controls fit concentric with hardware/window
   corners (S2, S4 — §7 below).
8. **Restraint is part of the language.** "Use Liquid Glass effects
   sparingly… Limit these effects to the most important functional
   elements" (S1). Overuse distracts from the content the material exists
   to frame.

## 3. Regular vs Clear

| | Regular (default) | Clear |
|---|---|---|
| Behaviour | Blurs **and adjusts luminosity** of background for legibility; fully adaptive; scroll-edge effects assist (S1) | Highly translucent, **no adaptive behaviour**; permanently more transparent (S1, S3) |
| Use | Most system components; anything text-heavy (alerts, sidebars, popovers) or over legibility-risky backgrounds (S1) | **Only** components floating over visually rich media (photos/video) (S1) |
| Legibility contract | Works "in any size, over any content" (S3) | Needs a dimming layer: **dark dimming at 35% opacity** if underlying content is bright; none if already dark or AVKit controls provide their own (S1 — Apple's one published number) |
| Conditions (S3) | — | All three: over media-rich content; dimming won't harm the content layer; foreground content is bold and bright |
| Mixing | **Never mix the two variants** — different characteristics, different use cases (S3) | |

**v3 reading:** our chrome (dock «داک», top bar, sheets, floating actions)
is **Regular** — it must stay legible over arbitrary scrolling garden
content. **Clear is not used in the main app at all** (decision D-03, §10):
the only candidate surfaces (hero/diorama overlays) share the screen with
the Regular dock, and Apple says never mix variants. Clear may be revisited
only on a dock-free media surface (onboarding, focus player) with the 35%
dimming rule and bold foreground only. This is stricter than the prior
internal note, which entertained clear-style decorative glass; S3's
three-conditions test does not pass for text-bearing garden cards.

## 4. The two-layer law — and honest reconciliation with garden glass cards

Apple's model has exactly two layers (S1, S4):

- **Functional layer** — controls and navigation (tab bars, sidebars,
  toolbars) made of Liquid Glass, floating above content; content scrolls
  and peeks through beneath.
- **Content layer** — text, lists, media, backgrounds; structured with
  **standard materials** (ultra-thin/thin/regular/thick + vibrancy on iOS),
  blur and blending — **not** Liquid Glass.

> "**Don't use Liquid Glass in the content layer.** … including it in the
> content layer can result in unnecessary complexity and a confusing visual
> hierarchy." (S1, bold in original)
> Sole exception: transient interactive elements in content (sliders,
> toggles) take on glass appearance **while being activated** (S1).
> Companion rules: avoid glass-on-glass — upper elements use fills,
> transparency and vibrancy as a thin overlay *within* the material (S3);
> in steady states avoid content/glass intersections — reposition or scale
> content to maintain separation (S3).

### Where «باغ زنده» stands

Our identity is built on glass cards over a living garden background
(`DESIGN_SYSTEM.md` §3, §6–§7). That is, by Apple's definition, glass in
the content layer. Pretending otherwise would be dishonest; abandoning the
garden identity to obey a platform we don't ship on (Android-first,
Cafe Bazaar/Myket) would be wrong too. The reconciliation v3 adopts:

1. **Name the deviation.** Garden content cards are a deliberate brand
   choice in the concept-showcase tradition (S6–S9 snippets show the same
   choice everywhere in concept work), **not** Apple HIG compliance.
   Marketing/store copy must never claim "iOS 26 Liquid Glass" as if
   certified; "liquid-glass-inspired" is the honest phrase.
2. **Borrow the law's intent, which is hierarchy.** The reason for the law
   is that glass must read as "interactive, floating, above". So in v3 the
   two layers must be *visually distinguishable at a glance*:
   - **Chrome glass** (functional layer): live blur, stronger edge light,
     deeper shadow, capsule/floating geometry, morphing behaviour. It
     *moves* (lens, shrink, sheet morph). Nothing in the content layer
     may use this recipe.
   - **Content glass** (our garden cards): fake glass (no live blur),
     quieter edge, flatter shadow, card geometry, no morphing. It is
     "standard material" in Apple terms, dressed in garden colours.
   - **Solid**: dense lists, forms, long text, settings rows — opaque,
     per `DESIGN_SYSTEM.md` §3 already.
   If a user cannot tell dock from card by material alone, v3 has failed
   this section even if every token matches §10.
3. **Keep the exception, use it.** Sliders/toggles/segmented thumbs may
   lift into chrome-glass treatment **while dragged/pressed** (lens
   magnification fake, §6), then settle back quiet. This is Apple-sanctioned
   and gives the "liquid" feel exactly where fingers are.
4. **Glass-on-glass stays banned** (already our rule): a chip inside a
   glass card is a tinted fill + hairline, never a second blurred surface;
   a sheet over the dock replaces/dims the dock, never stacks glass on it.
5. **Steady-state separation:** first viewport of every tab must not have
   text or plant artwork intersecting the dock/top-bar glass at rest;
   content padding clears the chrome (S3). Scrolling under glass is fine;
   *resting* under glass is not.

## 5. Tint discipline — one accent, on the primary action

Verified from S3 (full) and S5 (snippet, consistent):

- Tint selectively, only to emphasise **primary elements and actions**;
  "avoid tinting all your elements — when every element is tinted, nothing
  stands out"; put brand colour in the **content layer** instead, where
  glass picks it up from behind (S3).
- Colour the **background** of the prominent action, not its symbol/text;
  a solid opaque fill "breaks the visual character" — tint must stay
  translucent and content-aware (S3). Refrain from colouring the
  backgrounds of multiple controls (S5).
- Symbols/text on glass default to **monochrome** (dark over light, light
  over dark); with a colourful background prefer monochrome bars or one
  clearly differentiated accent (S5). Our garden background *is*
  colourful, so this applies at full strength.
- Never rely on colour alone to convey state (prior research §1-6; keep
  label + shape change alongside colour).

**v3 reading (ours):** per screen, at most **one tinted chrome element**:
the primary action (Pine `#2F6B4A` background tint, cream label) *or* the
dock's active-tab status (lens + Pine icon/label — a status indicator,
which S5 allows). Module colours (Amber streak, River focus, Berry error,
Terracotta) live in the content layer — plant art, chart series, content
chips — never as dock/top-bar tint, never as a row of tinted buttons.
Inactive chrome glyphs are monochrome: Forest 950 on light glass, Cream
on dark glass, muted variants only where measured ≥4.5:1 (v2 tokens
already enforce this; see §11).


## 6. Specular edge + refraction feel in Flutter (the approximation)

Flutter has no lensing material. What reads as "liquid glass" to the eye,
in order of contribution, and how v3 fakes each:

### 6.1 The six-layer recipe (per surface)

Community consensus (S11 snippets + prior research §4-1/§4-4) and Apple's
layer description (S3: highlights / shadow / illumination) agree on the
stack. v3 implements all six; dropping any one is what makes glass look
like grey plastic:

1. **Backdrop** — blurred + saturation-boosted content behind. CSS recipes
   pair `blur(12–24px)` with `saturate(140–180%)` because blur alone
   averages colours toward grey (S11). Flutter: `BackdropFilter` with
   `ImageFilter.blur` for chrome; saturation via composed
   `ImageFilter.matrix` colour filter is an *experiment* for chrome only
   (measure raster cost first, §6.3). For fake content glass, saturation
   is **baked into the pre-blurred background asset** — zero runtime cost.
   ⚠️ CSS px ≠ Flutter sigma; no source gives a conversion (prior research
   §"روش"). Sigma values in §10 are starting points to calibrate visually
   on device, not translations.
2. **Body tint** — translucent fill, as an **alpha gradient** (lighter
   top-start, settling to base fill by ~35% height), never flat alpha.
   v2 already does this (`glassHighlight → glassFill`, stops 0/0.35);
   v3 keeps it and adds the rim (layer 3).
3. **Rim / specular edge** — the lensing fake, and the layer v2 is missing
   as a distinct element. A 1px gradient border: bright where light hits
   (top edge, fading toward the ends — light source top-left per
   `DESIGN_SYSTEM.md` asset style; in RTL the *light* does not mirror,
   only layout does), near-invisible at the bottom. Plus a 1px inner top
   highlight inset from both ends. Implementation: `CustomPainter` stroke
   with a `LinearGradient` shader over the rounded-rect path (BoxDecoration
   borders are solid-colour only). Values in §10 (ours, from S11 ranges:
   border white 0.14–0.30 dark context; inset highlight up to 0.4–0.7 in
   light CSS recipes — we run lower, Persian text sits close to edges).
   A faint **darkened bottom rim** (forest alpha ~0.06–0.10) completes the
   thickness illusion — S3's iOS-27 direction (darkened edge + brighter
   specular) noted in prior research points the same way.
4. **Inner depth** — soft inner shadow at the bottom edge (gradient strip,
   forest alpha ≤0.08), so the pane has thickness.
5. **Elevation shadow** — two-layer, garden-tinted, never pure black
   (§10 recipe; v2 `shadowsFor` already two-layer). Chrome shadow is
   stronger than content shadow at rest, faking Apple's "shadow rises
   over text" (S3) without per-frame content sampling.
6. **Grain (optional, fake glass only)** — 2–6% tiled noise kills the
   "CSS demo" flatness (S11, prior §4-1). v2 background already has
   code-generated grain; cards may reuse a static noise tile at ≤4%.
   Never animated, never on chrome (it fights the lens read).

**Refraction, honestly:** true edge refraction (background bending at the
rim) needs a fragment shader sampling the backdrop with displacement.
That is **out of v3 default scope**: cost on mid-range Android, RTL/text
distortion risk, and golden-test fragility. The v3 fake is rim light +
squash/magnify motion (§8) + saturation. A shader lens for the dock
active-tab only may be prototyped behind the performance flag later;
it must degrade to the §10 recipe, and text under it must never distort
(S4: keep text/controls above background-extension distortion).

### 6.2 Blur budget — max 2 live layers per screen (hard cap)

Unchanged from `DESIGN_SYSTEM.md` §3/§12, now with the chrome/content
split making it enforceable:

- **Live `BackdropFilter` is a chrome-only privilege.** Budget: **≤2 per
  screen** — typically dock (1) + sheet/top-bar (1). A screen with dock +
  top bar + sheet must drop one (sheet dims/replaces dock, §4.4).
- **Content cards are always fake glass** (translucent token fill over the
  pre-blurred, brightness-capped background). The v2 `liveBlur` opt-in on
  `GardenGlassCard` must not be used by page workers in v3; design-system
  worker should consider removing/deprecating it (§11, conflict C-4).
- Every live-blur surface inside `RepaintBoundary`; sigma **constant** —
  never animate blur radius (S12; animating sigma forces a full blur pass
  per frame). Animate opacity/transform/scale of the already-blurred
  surface instead (materialize fake, §8).
- Blur area matters more than blur count: a full-width top bar costs more
  than the dock capsule. Keep chrome surfaces as small as their function
  allows (capsule dock, not full-bleed bar).

### 6.3 Fake-glass performance mode

Existing v2 `GardenEffects` (performance mode + reduce motion) is the
spine; v3 extends it (§9):

- Performance mode ON (auto on weak devices + manual setting): **zero**
  live `BackdropFilter` — chrome falls back to the opaque-ish chrome fill
  (§10 fallback column), particles off, morphs become cross-fades.
  Layout, radii, labels and targets are identical; only material changes.
- The fallback must be designed, not accidental: same silhouette, same
  rim (rim is cheap paint), fill alpha raised to the §10 fallback values,
  shadow kept. If performance mode looks broken, users will disable it
  and eat the jank instead.
- Profile on a mid-range Android (Galaxy A52 class, per DESIGN_SYSTEM §12)
  in profile mode, raster thread first (S12): dock scroll-under test is
  the gate — 60fps while content scrolls beneath dock + top bar.

## 7. Concentric radii

Apple (S4): three shape types — **fixed** (constant radius), **capsule**
(radius = half container height), **concentric** (radius = parent radius
− padding, shared corner centre). Nested corners that are not concentric
look "pinched" (inner too large) or "flared" (too small). Components that
live both nested and standalone use concentric with a fallback radius.
Phone: capsule + extra margin near screen edge; larger canvases:
concentric to the window edge.

**v3 rules (ours, applying S4 to v2 tokens radiusCard 24 / radiusSheet 28 /
radiusInput 20 / radiusSmall 12 / capsule 999):**

- `radiusInner = max(8, radiusOuter − padding)` for anything nested in a
  rounded container. Worked examples (implement as a token helper, not
  per-widget arithmetic):
  - Card 24, padding 12 → inner tile/image radius **12** (= radiusSmall ✓)
  - Card 24, padding 16 → inner radius **8** (floor)
  - Sheet 28, padding 16 → inner radius **12**; sheet primary button at
    padding 20 → capsule (capsule beats concentric for touch controls, S4)
  - Dock capsule height 64 → r32; lens height 52 → r26; inset 6 →
    32 − 6 = 26 ✓ **already concentric** — keep these numbers locked
    together; changing dock height without lens height breaks it.
  - Bento tile inside card, artwork in hero card, segmented thumb inside
    its track: same formula, no exceptions by eye.
- Capsule for: dock, lens, chips, buttons, segmented track+thumb, search
  field, FAB. Fixed for: standalone cards (24), sheets (28), inputs (20).
- Fallback radius for dual-life components (e.g. `GardenChip` inside a
  card vs standalone): concentric when a parent radius is provided,
  else capsule/small token.

## 8. Scroll-edge effect, morphing dock and sheets

### Scroll-edge effect (S1, S3, S4)

- Purpose: separation + legibility where scrolling content meets floating
  glass; it "gently dissolves content into the background" (S3). It is
  **not decoration and not a darkening overlay**; don't use it where no
  floating UI overlaps scroll (S4).
- Two styles: **soft** (gradual blur/fade; iOS default) and **hard**
  (uniform, more opaque; pinned headers/dense text). Never mix or stack
  them; **one effect per view edge** (S4).
- **v3 (ours): soft only.** Top edge under the floating top bar and
  bottom edge above the dock: a 24–32dp gradient strip fading content
  into the background colour (fake progressive blur — no extra live
  `BackdropFilter`; v2's `ProgressiveBlurEdge` approach of stacked strips
  must be audited against the §6.2 budget, §11 C-5). Hard style is
  reserved for pinned section headers in dense lists (برنامه timeline)
  and then replaces, never stacks with, the soft strip on that edge.
- Content bottom padding clears dock + scroll-edge strip so the last row
  can rest fully above the glass (§4.5).

### Morphing dock (داک شناور)

Apple behaviour to echo: tab bar floats, shrinks on scroll-down to give
focus to content, fluidly expands on scroll-up (S2); controls morph on one
floating plane; press flexes/energizes (S3). Community tab-bar recipes
add the sliding lens with squash (prior research §2-5/§4-3; S8/S10
snippet-level only).

**v3 decisions (ours):**

- Keep 5 labelled tabs (امروز، برنامه، باغ، سلامت، من) — icon + Persian
  label always; icon-only is an anti-pattern for our users and labels are
  part of the v2 identity. Target height ≥64dp capsule, inset 16dp sides.
- Active state = **sliding lens** (concentric capsule, §7) + filled icon
  + Pine label; inactive = monochrome muted. Lens travels on a spring
  (§10) with a subtle squash (scaleX up to ~1.12, scaleY ~0.94 at
  mid-travel — ours, toned down from concept recipes) and the active icon
  lifts ~1dp / scales ~1.06. RTL: lens travel mirrors; squash does not
  need mirroring.
- Press-and-hold on a tab: lens brightens (rim alpha up) — the
  "energize with light" fake; release settles with the same spring.
- **Scroll-shrink: not in v3 first pass.** Shrinking to icon-only fights
  Persian label legibility and discoverability for our audience; Apple
  shrink keeps navigation "instantly accessible" (S2) but our labels are
  the accessibility. Revisit only with owner phone verdict data. The
  morph budget is spent on lens + sheets + quick-add instead.
- Search/quick-add: a separate circular glass island beside the dock
  (trailing side; in RTL that is the left) that **morphs** into the
  search field / quick-add sheet from its own bounds (source-anchored,
  S4), rather than a fifth/sixth tab. If scope forces a choice, quick-add
  morph ships first (it is our primary creation action).

### Sheets (شیت)

- Half-height sheet: **inset** from screen edges, chrome-glass (Regular),
  radiusSheet 28, grabber 40×4 (v2). Dragging up: material becomes
  **more opaque** and grows slightly — deeper engagement (S4) — faked by
  interpolating fill alpha + shadow between the §10 sheet values; sigma
  stays constant (§6.2). Full-height: opaque solid, anchored, radius
  only on top corners.
- Sheet appears **from its source** (button/dock island bounds) with a
  spring, not always from screen bottom (S4 action-sheet behaviour).
  Reduce-motion: cross-fade in place (§9).
- Modal sheet pairs glass with a **dimming layer** (task interrupts flow);
  parallel/non-modal sheet gets glass separation without dimming (S4).
  Dimming colour: Forest 950, alpha ours (§10) — not Apple's 35%, which
  is specifically the clear-glass rule (§3).
- One prominent (tinted) action per sheet, background-tinted (§5);
  destructive action is Berry text/fill in content style, never a second
  tinted glass button competing with primary.

## 9. Accessibility modifiers

Apple (S3): modifiers change material layers without removing the
material — **Reduce Transparency** makes glass frostier/more obscuring;
**Increase Contrast** makes elements predominantly black/white with a
contrasting border; **Reduce Motion** decreases effect intensity and
disables elastic properties. Variant appearance also responds to the
user's preferred Liquid Glass look in Settings (S1). Test with all three
on (prior research §1-9).

**v3 mapping (ours) — all three must exist as app settings AND honour
platform flags where Flutter exposes them:**

| Modifier | Material change | Motion change | Text/contrast |
|---|---|---|---|
| Reduce transparency «کاهش شفافیت» | Chrome + content glass → fallback opaque fills (§10); live blur off (also a performance win) | unchanged | unchanged (already AA) |
| Increase contrast «کنتراست بالا» | Fills → near-solid black/white equivalents (Forest 950 / white), rim → 1.5px contrasting border (Cream on dark, Forest 950 on light), grain off | unchanged | Secondary/muted text promoted one step; focus ring 2px minimum |
| Reduce motion «کاهش حرکت» | unchanged | No squash, no lens travel overshoot, no sheet source-morph travel, no particles/parallax; cross-fade ≤180ms; press scale off (border glow remains, as v2) | unchanged |

Plus the standing v2 laws: body text ≥4.5:1 measured at the **worst
pixel** behind the surface (not the average — glass has no fixed
background; prior research §5-2/§5-4), large text/UI ≥3:1, touch targets
≥48dp, text scaling to 200% without clipping dock labels (label may
ellipsize only at extreme scale; icon + semantics carry meaning),
`semanticLabel` on all pictorial elements. Dock label at 10–11sp is
below body size — acceptable only because it is a redundant label beside
icon + selected state, never the sole carrier; do not shrink further.

### Spacing & typography standards (summary)

**Spacing — 4/8pt grid (S13 + v2 tokens, keep):** base unit 8, half-step 4
for icon↔label and dense internals; tokens 4/8/12/16/20/24/32
(`spacingXs…Xxxl`). Page margin 20, card gap 12, section gap 28 (4pt
multiple, deliberate), section-header gap 12. No off-grid values in new
code; hairlines 1px and focus-ring 2px are the only sub-4 exceptions.
Internal padding is owned by the component; sibling spacing by the parent
layout — never both.

**Typography — keep v2 `GardenType`, apply Apple structure lessons:**
Display 34 (Leila, one per screen) / Headline 26 (Leila) / Title 20 /
Subtitle 17 / Body 15 (line-height 1.65–1.7) / BodySmall 13 / Caption 12;
Stat 28 / Timer 44 tabular Persian numerals. Apple 356: typography
**bolder** and start-aligned (left in LTR → right/start in our RTL) for
key moments like alerts/onboarding (S4) — our headings already lead with
weight; do not centre body or sheet titles. Max ~4 type sizes per screen
(DESIGN-RESEARCH pattern 16). On glass specifically: body weight ≥500,
headings 600–700, no hairline weights, no accent-coloured small text on
glass (prior §5-5) — Pinar medium is our floor on any glass surface.

## 10. v3 decision list — implementable by the design-system worker

All values **ours** unless marked Apple. Ranges are the allowed tuning
band on device; ship the bold default, tune inside the band only with a
screenshot + contrast re-measure.

### D-01 Material levels (three, no more)

| Level | Where | Live blur | Fill (light) | Fill (dark) | Edge | Shadow |
|---|---|---|---|---|---|---|
| **Chrome glass** (Regular) | Dock, top bar, half sheet, search/quick-add island, floating primary | Yes (budget §6.2) | White **74%** (70–80) | Forest 950 **65%** (58–72) + top sheen | Gradient rim (§10 D-04) | Floating recipe |
| **Content glass** (fake) | Hero, bento, quote, plant/habit cards, coach card | **Never** | White **62%** (58–66) — v2 value | White **8%** (6–10) — v2 value, only over pre-blurred capped bg or 35–45% Forest scrim beneath | Quiet rim (half chrome alpha) | Base/raised recipe |
| **Solid** | Dense lists, forms, long text, settings, full-height sheet | No | `surface` opaque | `darkSurface`/Forest 800 opaque | Hairline token border | Base recipe or none |

Rationale for chrome dark fill: v2 content glass (white 8%) is only safe
over a brightness-capped background (DESIGN_SYSTEM §2.1 warning). Chrome
floats over *arbitrary scrolling content*, including bright cards, so it
needs the luminosity control Apple builds into Regular (S1) — we fake it
with a forest-tinted translucent fill + sheen, keeping Cream text ≥4.5:1
over the brightest card that can scroll beneath. Verify by worst-pixel
screenshot test, not by token math alone.

### D-02 Blur sigmas (starting points, calibrate visually)

- Dock/top-bar chrome: sigma **14** (band 12–16). Sheet chrome: sigma
  **18** (band 16–20). Constant per surface; never animated.
- This deliberately lowers v2's 24/24 (see conflict C-3): community
  recipes put the premium band at CSS blur 12–24 with navigation at the
  top (S11), and cost grows with area × radius. If 14 reads weak on
  device, raise inside the band and re-profile; do not exceed 20 without
  a profile report.
- Saturation: bake into background assets (content); chrome saturation
  matrix is an experiment behind performance flag, default off.

### D-03 Variants

Regular everywhere in main app. **No Clear** in main app (§3). Clear only
on a future dock-free media surface, with Apple 35% dimming over bright
media and bold foreground only.

### D-04 Edge highlight recipe (rim)

- 1px gradient stroke, light from top-left (does not mirror in RTL):
  - Chrome light: white **70%** top → white 25% sides → Forest 950 8% bottom.
  - Chrome dark: white **42%** top → white 16% sides → black 18% bottom.
  - Content glass: same gradients at **half** alpha.
- Inner top highlight: 1px line, inset 16dp from each end (capsules:
  inset = radius), white 55% light / 32% dark, fading at ends.
- Inner bottom depth strip: gradient height 12dp, Forest 950 alpha
  0.06 light / black 0.14 dark → transparent.
- Body sheen gradient: highlight colour → fill, stops 0 / 0.35 (v2,
  keep). Pressed state: rim alpha +15 points and border lerps toward
  primary (v2 press glow, keep) — the "energize" fake.
- Increase-contrast mode: rim replaced by 1.5px solid contrasting border
  (§9); gradient rim off.

### D-05 Shadow recipe (two-layer, garden-tinted)

- Base (content card): contact `0 2 8` Forest 950 α0.08 light / α0.30
  dark; ambient `0 10 28` α0.10 / α0.34.
- Raised (hero/bento): contact `0 3 10` α0.10/0.34; ambient `0 16 40`
  α0.13/0.40.
- Floating (chrome): contact `0 4 12` α0.12/0.38; ambient `0 20 48`
  α0.16/0.46. Sheet at full height: shadow → base (it is anchored, not
  floating).
- Glow (active/primary only, decorative, never sole state carrier):
  primary α0.20, blur 24, spread 0 — v2 `glow()` direction, keep.
- Map these onto v2 `shadowsFor(0..3)`; do not add a second shadow system.

### D-06 Geometry

- Radii: card 24, sheet 28, input 20, small 12, capsule 999 (v2, keep).
- Concentric helper `radiusInner(outer, padding) = max(8, outer − padding)`
  (§7 examples are test cases).
- Dock: height 64, side inset 16, bottom inset = safe-area + 12 (band
  12–16; v2-era 44-from-bottom assumed a gesture bar — compute from
  `MediaQuery.padding`, do not hard-code 44). Lens height 52 / r26.
- Content bottom padding = dock height + bottom inset + 24 scroll-edge
  strip + 12 gap. Top bar height 56 capsule inset 16/12, or floating
  circular buttons 48 where a full bar is not needed.

### D-07 Motion (springs are ours; Apple publishes none)

| Intent | Spec |
|---|---|
| Press | Scale 0.98, 120ms easeOutCubic (v2) + rim brighten |
| Dock lens travel | Spring mass 1, stiffness **260**, damping **26** (≈0.81 damping ratio, slight overshoot) + squash §8; interruptible — retarget from current position/velocity |
| Sheet present/dismiss | Spring stiffness **210**, damping **28** (≈0.97, near-critical, no bounce) from source bounds; drag follows finger 1:1, release velocity feeds spring |
| Quick-add/search morph | Spring stiffness **240**, damping **27**; bounds + radius interpolate, content cross-fades after 40% travel |
| Component change (chip, segmented) | 180–240ms easeOutCubic (v2 GardenMotion) |
| Page transition | 320ms fade-through + RTL-aware shared-axis (v2) |
| Materialize (glass appears) | Opacity + scale 0.96→1 + rim alpha ramp, 240ms; **never** animate sigma; never plain fade alone |
| Celebration | 640ms one-shot (v2), reduce-motion → static badge |

No bounce/elastic on everyday functional motion; overshoot lives only in
the lens spring and celebration. Reduce-motion table §9 overrides all.

### D-08 Tint & colour budget

One tinted chrome element per screen (§5). Primary action: Pine
background tint at **88%** alpha over chrome fill (translucent, not solid
— S3) with Cream label (measured 5.47:1 on solid Pine; re-measure on the
composite). Dock active: lens fill white 78% light / white 16% dark
(ours) + Pine icon/label. All other chrome glyphs monochrome.

### D-09 Scroll-edge

Soft strip 28dp top (under top bar) and bottom (above dock), gradient
background-colour α0.85 → 0, no live blur, one per edge, only on screens
where chrome overlaps scroll. Hard style only for pinned timeline
headers, replacing soft on that edge.

### D-10 Accessibility & performance fallbacks (token values)

| Mode | Chrome fill light | Chrome fill dark | Content fill |
|---|---|---|---|
| Normal | White 74% + live blur | Forest 950 65% + live blur | §10 D-01 |
| Performance / reduce-transparency | White **92%**, no blur | Forest 950 **92%**, no blur | Light white 88% / dark Forest 800 solid |
| Increase contrast | White 100%, 1.5px Forest border | Forest 950 100%, 1.5px Cream border | Solid surface, 1.5px border |

Settings: add «کاهش شفافیت» and «کنتراست بالا» toggles beside existing
reduce-motion/performance settings; honour platform flags where exposed.
Golden tests: every glass component × {light, dark} × {normal,
reduce-transparency, increase-contrast} × RTL × large text.

### D-11 Verification gates (before calling v3 done)

1. Worst-pixel contrast screenshots: dock + top bar over brightest card,
   hero image, and paywall art, light + dark — text ≥4.5:1, glyphs ≥3:1.
2. Profile-mode scroll test, mid-range Android: content scrolling under
   dock + top bar at 60fps; raster thread reported with numbers.
3. Blur census: grep/audit proves ≤2 live `BackdropFilter` per screen and
   zero in list items.
4. Concentric audit on nested surfaces (card>tile, sheet>button,
   dock>lens) against §7 formula.
5. All three accessibility modifiers on, every tab screenshotted.
6. Owner phone verdict — absence of verdict is not approval (standing rule).

## 11. Conflicts with current v2 — flagged honestly

- **C-1 Content-layer glass (by design).** v2 garden cards violate
  Apple's two-layer law literally. §4 reconciliation is a brand decision,
  not compliance. If the owner ever wants true HIG behaviour, content
  cards become solid/standard-material and only chrome stays glass — a
  different product look, owner's call, not a silent drift.
- **C-2 One glass recipe for both layers.** v2 `GardenGlassCard` tiers
  (base/raised/floating) share one fill; floating is "reserved for dock
  and sheets" by comment, but material-wise dock ≈ card. v3 D-01 splits
  chrome vs content fills/edges/shadows so hierarchy reads instantly.
  Token/API change for the design-system worker; page workers should not
  need call-site changes if tiers map onto levels.
- **C-3 Blur sigma 24/24.** v2 tokens set `blurDock: 24, blurSheet: 24` —
  top of the community band, on the two largest chrome areas, against
  DESIGN_SYSTEM §11's own earlier measured direction (chrome sigma 8,
  card 12, hero/sheet 20 in the pre-v2 code). D-02 lowers and bands it;
  needs device calibration + profile, not blind acceptance either way.
- **C-4 `liveBlur` opt-in on content cards.** `GardenGlassCard(liveBlur:)`
  invites exactly the budget blow-up §6.2 bans. Deprecate/remove in v3;
  chrome surfaces get their own widget(s).
- **C-5 Progressive blur strips.** Pre-v2 `ProgressiveBlurEdge` used three
  stacked `BackdropFilter` strips; if any of that survives in v2 chrome,
  it silently eats the whole budget. Audit and replace with D-09 fake.
- **C-6 Missing accessibility modifiers.** v2 has reduce-motion +
  performance mode, but no reduce-transparency or increase-contrast
  material mode. Apple treats all three as automatic material modifiers
  (S3). D-10 adds both; settings UI + token plumbing required.
- **C-7 Tint spread.** Module colours + glow + tinted chips risk the
  "everything tinted, nothing stands out" failure (S3) on dense screens
  (امروز with streak Amber + focus River + primary Pine). D-08 budget
  needs a per-screen audit pass, especially Today and paywall.
- **C-8 Dock geometry constants.** Any hard-coded bottom offset (44dp
  era) breaks on devices with different gesture-bar insets; D-06 computes
  from safe area. Dock label 10sp is at the floor (§9) — do not shrink
  for a scroll-shrink feature (§8 decision).
- **C-9 Sheet material static.** v2 sheet does not become more opaque /
  anchored as it expands, and appears from bottom regardless of source.
  §8 morph + D-07 spring is new behaviour, needs gesture testing.
- **C-10 Rim missing as a layer.** v2 has border + top sheen gradient but
  no gradient specular rim or bottom depth strip; that is why v2 glass
  can read flat/plastic in screenshots. D-04 is the main visual upgrade —
  and the main golden-test churn. Budget for re-shooting all goldens.
- **C-11 Prior-note drift.** `RESEARCH-LIQUID-GLASS.md` was written
  against v4.1 teal identity (`#033236` glass base); v2 forest identity
  supersedes its colour-specific advice. Its structural findings
  (two-layer law, Regular/Clear, tint, budget) verified true against
  S1–S4 and are carried forward; its teal token suggestions are not.

## 12. Open questions for the owner (not blocking D-01…D-11)

1. Scroll-shrink dock later, or labels always (v3 default: always)?
2. Quick-add island morph vs search island morph first?
3. Shader refraction prototype for dock lens after v3, behind flag?
4. Clear glass on onboarding/focus media surface, or none anywhere?

---

*Research only — no code, tokens, or other docs were edited. Branch
`redesign-v3-liquid`; not committed, not pushed, per task.*
