# شخصیت زنده در Personal Life OS — تحقیق انیمیشن حرفه‌ای

## خلاصه برای تو (فارسی)

تو گفتی شخصیت فقط «یکم تکون می‌خوره» و باید مثل یک موجود زنده باشه: حرف بزنه و دهنش تکون بخوره، راه بره، گوشی دستش بگیره، مثل مربی آموزش بده و گوش بده، خیلی حرفه‌ای و خیلی نرم. حق با توئه؛ مشکل نسخه قبلی این نبود که حرکت کم بود، مشکل این بود که اصلاً **مفصل** نداشت: یک عکس ثابت بود که کلش با هم جابه‌جا/کشیده می‌شد. برای همین می‌لرزید، دست و پاش جدا تکون نمی‌خورد، راه نمی‌رفت و دهنش یک لایه چسبیده روی صورت بود.

اپ‌های حرفه‌ای این کار رو با عکس ثابت انجام نمی‌دن:

- **Duolingo** شخصیت‌هاش رو تکه‌تکه می‌سازه (سر، بدن، چشم، ابرو، دهن جدا) و با **Rive State Machine** زنده نگه می‌داره؛ مثلاً Lily از ۸ حرکت سر × ۸ حرکت بدن، بیش از ۶۴ حالت خنثی می‌سازه تا حلقه‌اش تکراری و رباتی نشه، و کل فایلش زیر ۱ مگابایته.
- **Bitmoji / Replika** سه‌بعدیِ واقعی‌ان: اسکلت (rig) دارن، هر مفصل جدا می‌چرخه، برای همین راه رفتن و اشاره‌کردنشون طبیعیه؛ ولی ساخت و اجرای سه‌بعدی توی Flutter سنگین و پرریسکه.
- **Finch و Headspace** ساده‌ترن: rig تخت دوبعدی (paper-doll) + squash-and-stretch؛ چون شخصیتشون ساده و گرده، با حرکت کم هم زنده به نظر می‌رسن. شخصیت تو سه‌بعدی و پرجزئیاته، پس این ترفند به‌تنهایی برات کافی نیست.

**انتخاب این دور:** برای هر حرکت، فریم‌های واقعیِ جدا تولید می‌کنیم — راه‌رفتن ۸ فریم، حرف‌زدن/اشاره ۸ فریم، و ۱۲ پوز — بعد بین فریم‌ها نرم interpolate می‌کنیم، شخصیت واقعاً روی صفحه **traverse** می‌کنه (از یک نقطه به نقطه دیگه راه می‌ره، نه اینکه سر جاش بلغزه)، و شکل دهن (viseme) داخل خود فریم‌هاست، نه لایه چسبیده. این دقیقاً همون چیزیه که توی فریم‌ها دست و پا و دهن واقعاً جابه‌جا می‌شن.

**حد صادقانه‌اش:** این روش به نرمیِ rig واقعی (Rive) نمی‌رسه؛ بین دو فریم، مفصل «ساخته» نمی‌شه، فقط محو/جابه‌جا می‌شه. اگر بعد از دیدنش باز گفتی نرم‌تر می‌خوای، مسیر بعدی مشخصه: همون شخصیت رو به‌صورت rig برداری در Rive بازسازی کنیم (مثل Duolingo) — ولی اون یک پروژه جدا با ریسک و زمان خودش است و ظاهر سه‌بعدی فعلی رو به دوبعدیِ تخت تبدیل می‌کنه. اول این دور رو ببین، بعد تو تصمیم بگیر.

---

## 1. How the pros actually do it — per app

Evidence labels: **[READ]** = page opened and read in this research.
**[SNIPPET-ONLY]** = only search-result snippets seen; treat claims as
unverified leads, not facts.

### 1.1 Duolingo (Duo + World Characters + Lily) — rigged vector + Rive state machine

- **[READ]** Duolingo's own blog, "Building character" (2020, updated 2026):
  the cast was designed over 18 months around Duo's simple geometric
  construction (body + wings, big eyes, detached feet); characters "speak"
  exercise sentences, each has a unique correct-answer animation, and
  mid-lesson interstitials reward streaks (e.g. Duo and Lily walking across
  the screen). Lesson: characters are placed where attention already is,
  and reactions are event-driven one-shots, not ambient decoration.
  https://blog.duolingo.com/building-character/
- **[READ]** Rive's case study of Duolingo Video Call (Lily): the character
  is a **modular actor**, not pre-baked clips. Nested artboards separate
  head and body; the State Machine blends animations in real time from
  inputs; **8 head animations × 8 body animations = 64+ neutral
  variations** so idle never visibly loops; the state machine drives mouth
  positions, expressions, even camera moves; **final .riv file < 1 MB**.
  Listening/thinking/confused/impressed states make processing delay read
  as pondering. This is a vendor case study (Rive about its customer) —
  credible on architecture, promotional on impact.
  https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life
- **[SNIPPET-ONLY]** Lip-sync detail (20+ mouth shapes, phoneme→viseme
  pipeline, 40+ languages) comes from third-party dev.to/Charmotion
  summaries of a Duolingo engineering post I could not open directly in
  this pass. Directionally consistent with the Lily case study (mouth
  driven by state machine), but exact counts are **unverified**.
  https://dev.to/uianimation/how-duolingo-uses-rive-for-their-character-animation-and-how-you-can-build-a-similar-rive-mascot-5d19

**Technique:** flat vector shapes, separated layers (head/body/eyes/brows/
mouth shapes), bones/transforms per part, layered state machines
(mouth layer + body layer + emotion layer), inputs = booleans/triggers/
numbers from app code. Frame rate = display rate (state machine advances
~16.67 ms/frame at 60 fps — see §1.7). Size <1 MB per character.
Runtime cost: one vector artboard, GPU/CPU-light, settles when idle.

### 1.2 Snapchat Bitmoji — real-time rigged 3D (GLB) + 2D sticker renders

- **[READ]** Snap developer docs: `get3DAvatar()` returns a **rigged GLB
  with no animations** (~2.5 MB public default; friends' avatars 1–3 MB
  each); every Bitmoji shares Snap's own skeleton (joints like
  `L_armUpper0001_bind_JNT`); you author clips on that rig and play them
  on any avatar; mesh/texture quality tiers trade detail for size
  (meshopt-compressed simplified mesh). `get2DAvatar()` returns rendered
  head-and-shoulders images / sticker poses — i.e. pre-rendered frames
  for cheap surfaces.
  https://developers.snap.com/web-lenses/bitmoji
- **[SNIPPET-ONLY]** 3D Bitmoji World Lenses (2017, TechCrunch/Pocket-lint
  snippets): animated avatar anchored in AR, walk-around viewing.
  Snapmoji research snippet: generated avatars animated 30–40 FPS on
  mobile. Not opened; do not cite as measured fact.

**Technique:** skinned 3D mesh + bone hierarchy + authored clips
(walk/dance/idle) + blendshapes for face. Customisation is parametric
(same rig, swapped meshes/textures) — that is why one clip fits every
user. Cost: MBs per avatar, a 3D engine, skinning per frame.

### 1.3 Finch (self-care pet) — flat paper-doll rig, squash & stretch

- **[READ]** Animator case study (Contra, trial work for Finch — not
  Finch's own engineering doc): Finch's supplied examples were "mostly
  animated in a paper-doll style, flat rigging; head and body rarely
  rotate in 3D space." The animator rigged Joysticks in After Effects for
  head/body rotation+deform (subtle 2.5D), made it **Lottie-compatible**
  for mobile instead of heavy video/GIF, emphasised anticipation,
  secondary motion, squash-and-stretch; even avoided showing the walk
  cycle (legs out of frame) for composition.
  https://contra.com/p/seOAX3PZ-expressive-character-animation-for-finch-app
- **[SNIPPET-ONLY]** Product behaviour (hatch, dress up, adventures,
  energy from real tasks) from Engadget/review snippets — not opened.

**Technique:** simple round bird, few parts, flat rig, short one-shot
celebrations + idle bobbing. Works because the character is stubby and
simple; a detailed humanoid cannot hide behind this. Finch also
customises via layered outfits on the same body — cheap because flat.

### 1.4 Replika — real-time 3D companion (Unity-class), blendshape lip-sync

- **[SNIPPET-ONLY]** All Replika sources in this pass are third-party
  reviews/comparisons; no official engineering source was opened.
  Consistent snippet picture: stylised 3D avatar in a customisable room,
  deep wardrobe/appearance customisation, AR placement, voice calls with
  procedural/scripted blendshape lip movement described as rigid and not
  cadence-adaptive; one snippet claims a 2026 shift to 2D animated
  avatars on some builds. **Unverified** — do not build decisions on the
  2026 claims.
  https://prelulu.ai/blog/replika-video-call ·
  https://www.aicompanionpick.com/replika-pro-vs-candy-ai-2026

**Technique (inferred from snippets, labelled as such):** skinned 3D +
blendshapes, idle/gesture clips, environment rendering. Highest presence,
highest cost; lip-sync quality is the weak point even for them.

### 1.5 Headspace — illustration system, breathing motion, minimal faces

- **[SNIPPET-ONLY]** Design-analysis sites (not Headspace official):
  rounded limbless blob characters (Animade/Erica Williams), emotion via
  posture/weight/deformation, dot eyes + line mouth, slow elastic
  breathing inflate/deflate, gentle easing, nothing snapping.
  https://designbycurio.com/learn/headspace-meditation ·
  https://blakecrosley.com/guides/design/headspace

**Technique:** motion grammar over articulation — slow timing *is* the
product. Lesson for Life OS: idle must be slow and eased; fast jitter
reads as anxiety/bug, exactly the previous attempt's trembling.

### 1.6 Khan Academy Kids — cast of guides, authored animation + video

- **[SNIPPET-ONLY]** Store listings/support snippets only: five animal
  characters (Kodi bear, Ollo elephant, Reya red panda, Peck hummingbird,
  Sandy dingo), each owning a subject, appearing in games/books/videos;
  a Circle Time snippet shows an animator making Kodi hop (verbs lesson).
  No official tech source opened; runtime technique (sprite vs rig vs
  video) **not established** in this pass.
  https://apps.apple.com/us/app/khan-academy-kids/id1378467217?platform=ipad

**Lesson that is safe:** one character per role/subject, consistent
personality, teaching by pointing/leading — matches the coach role.

### 1.7 Rive (technology) — bones, meshes, state machines, Flutter runtime

- **[READ]** Rive docs, Flutter state-machine playback: a state machine
  is states + transitions, controlled indirectly via data-binding
  properties; it advances once per frame (16.67 ms at 60 fps), evaluating
  keyframes/transitions/bindings; it **settles** when nothing changes,
  stopping work (performance/energy).
  https://rive.app/docs/runtimes/flutter/state-machines
- **[READ]** Rive docs, Meshes: meshes deform raster images/components by
  moving vertices of a triangulated contour instead of transforming the
  image as a flat rectangle — skin flexing, fabric, faux-3D; vertices can
  be keyed or **controlled by bones** with weights; the same mesh can be
  re-applied when the image changes if structure matches.
  https://rive.app/docs/editor/manipulating-shapes/meshes

**Technique:** vector shapes or raster parts + bone hierarchy + mesh
weights + timelines + layered state machines with blend states; one
`.riv` binary; Flutter runtime exists (native C++ runtime in recent
versions per search snippets — **[SNIPPET-ONLY]** for version specifics).
This is the Duolingo architecture and the credible long-term target.

### 1.8 Lottie (Airbnb) — After Effects timelines as JSON

- **[READ]** Airbnb Tech: Lottie parses After Effects animations exported
  as JSON via Bodymovin and renders natively (Android/iOS/Web/Windows);
  JSON-backed so "extremely small in size but can be large in complexity";
  play/loop/speed/reverse/scrub, play a portion, change colour/position/
  keyframable values at runtime. Frame time is defined by the authored
  framerate (example: 24 fps).
  https://airbnb.tech/opensource/lottie/

**Technique:** linear timeline, not a state machine. Great for one-shot
celebrations/icons (Finch-style), weak for a conversational character:
no native blending between arbitrary states, lip-sync = scrubbing/
segment tricks, every reaction is another authored segment/file.
Flutter has a `lottie` package (not verified in this pass).

## 2. Diagnosis: why the previous Life OS attempt failed the verdict

Owner verdict (2026-12-15): character "only moved a little"; must talk
with mouth movement, walk, hold a phone, teach/listen like a coach, very
professional, very smooth.

Root causes, in technique terms:

1. **No articulation.** Static pose renders have no joints. Whole-image
   transform/morph (translate/scale/rotate/skew of one bitmap) moves
   every pixel together — head, arms, legs, phone all share one motion.
   The eye reads this instantly as a sticker being wiggled, not a body.
2. **Trembling.** Small high-frequency whole-image oscillation with no
   secondary motion (hair, clothes, weight shift) and no easing reads as
   vibration. Headspace/Duolingo idle is the opposite: slow, eased,
   layered (breath + blink + gaze + weight), randomised so it never
   visibly loops (Lily: 64+ neutral combos).
3. **No traversal.** Sliding a sprite across the screen without a walk
   cycle (leg swing, arm counter-swing, bob, foot contact) is ice-skating.
   Duolingo's mid-lesson walk and Bitmoji clips sell travel through legs.
4. **Mouth overlay.** A mouth shape pasted over a static face cannot
   match head angle, lighting, or jaw movement; visemes must be *in* the
   face (Duolingo: mouth layer inside the rig; Replika: blendshapes in
   the mesh). Overlay = ventriloquist dummy.
5. **One pose = one emotion.** Teaching/listening/celebrating/thinking
   need distinct body language (point, lean-in, nod, phone glance).
   A single render cannot act.

None of these are tuning problems; they are representation problems.
More transform polish on a static image cannot fix them.

## 3. Technique comparison for Life OS

| | Rigged vector / Rive state machine | Sprite frame sequences (generated) | Real-time 3D | Generated video frames/clips |
|---|---|---|---|---|
| Quality ceiling | Duolingo-grade: blended, reactive, alive | High per-frame (3D-look renders), motion stepped between frames | Highest presence, true traversal/turning | Cinematic per clip, zero reactivity |
| Smoothness | 60 fps continuous, blends any→any | Frame rate = authored fps; interpolation softens but cannot invent joints | 30–60 fps continuous | Fixed fps, fixed duration |
| Customisation (6 characters, colours, accessories) | One rig, swap shapes/colours/accessory layers — cheapest per variant *after* rig exists | Every variant × every action × every frame must be generated; accessories multiply work | Parametric (Bitmoji model): one rig, swapped meshes/textures | Regenerate everything per variant |
| Size | <1 MB/character (Lily, READ) | MBs: frames × characters; WebP/PNG, precache needed | 1–3 MB/avatar (Bitmoji, READ) + engine | Largest; streaming/bundling pain, alpha video is fragile |
| Lip-sync / visemes | Mouth layer driven by viseme input, blends | Viseme baked into talk frames; coarse sync to TTS timing | Blendshapes; Replika shows even pros look rigid | Baked; cannot sync to arbitrary Persian TTS |
| Interaction states | Native: triggers/bools/numbers, layered | App-level state machine switching sequences; hard cuts softened by crossfade | Native via animation graph | None — play/stop only |
| Walk / traverse | Walk cycle in rig + move artboard | Walk frames + translate; foot-slide must be tuned to stride | True locomotion | Baked path only |
| Flutter risk | Medium: add `rive` runtime, authoring skill is the bottleneck (editor, rigging, weights) | **Low**: `Image`/`CustomPainter`, precache, no new engine; main risk is asset consistency | **High**: no first-class 3D in Flutter; embed Unity/SceneKit-class engine, APK size, Bazaar/Myket build risk | Medium: video_player, alpha, looping seams, size |
| Keeps current 3D Pixar look? | No — becomes flat vector (style change owner must approve) | **Yes** — frames are renders of the same look | Yes, if models authored (they are not) | Yes |
| Time to first verdict | Longest (rig 6 characters) | **Shortest** | Longest + riskiest | Short but dead-end |

Frame-rate notes: Rive/Lottie render at display rate with authored
keyframes (Lottie example 24 fps timeline, READ); sprite walk cycles
classically read well at 8–12 fps *of distinct poses* if stride/bob are
right, and crossfade/interpolation between poses hides stepping at the
cost of slight ghosting. Runtime cost: Rive settles when idle (READ);
sprites cost decode+memory (precache, reuse `Paint`, repaint-only —
**[SNIPPET-ONLY]** pub.dev spritesheet package claims); 3D costs GPU
every frame.

## 4. Chosen architecture for this round (and its honest limits)

**Generated frame sequences per action + smooth interpolation +
traversal + visemes in-frame.**

- **Walk: 8 frames** — full cycle (contact → passing → contact, mirrored),
  arm counter-swing, bob; app translates the character at stride-matched
  speed so feet plant instead of skating; flip horizontally for direction.
- **Talk/gesture: 8 frames** — gesture arc (raise → point/open-hand →
  settle) with **mouth visemes baked into the frames** (open/round/closed/
  smile variants across the sequence), timed against TTS; head tilt and
  phone-in-hand included in the render, not composited.
- **12 poses** — idle, listen (lean/nod), think, point/teach, celebrate,
  phone-glance, wave, sit/stand variants etc. as held poses with slow
  eased breathing-scale *only as secondary* motion on top of real pose
  changes (never as the only motion — that was the failure).
- **Interpolation:** crossfade + slight positional ease between adjacent
  frames/poses; state changes go through a neutral pose to avoid pops.
- **Traversal:** character walks between UI anchors (tutorial steps,
  pointing at/pulling up buttons in sync), then settles into pose.
- **Customisation:** 6 characters × (8+8+12) frames is the asset matrix;
  colours/accessories are baked per character this round — new accessory
  = regenerate that character's set. This is the known cost of sprites.

**Why this, now:** it is the only option that (a) keeps the approved 3D
look, (b) puts real limb/mouth articulation on screen, (c) ships inside
Flutter with no new engine and no Bazaar/Myket build risk, and (d) lets
the owner judge *acting* (walk/talk/teach) before anyone invests in a rig.

**Honest limits:**
- Interpolation ghosts; it does not create in-between joint positions.
  Fast gestures will look softer than Rive/3D.
- Lip-sync is rhythmic, not phoneme-accurate Persian visemes. Duolingo-
  grade sync needs a mouth layer driven by viseme timings.
- No turning in depth, no arbitrary pointing angle — only authored poses.
- Asset weight and regeneration cost grow with every character/accessory.
- Generated-frame consistency (same face/outfit across 28 frames × 6
  characters) is a production risk; frames must be QA'd side by side.

**Future path if owner wants more:** rebuild one hero character as a
Rive rig (separated vector parts or raster-part meshes + bones + layered
state machine: body / head / mouth-viseme / emotion), prove it against
the sprite version, then decide: accept flat-vector style for Duolingo-
grade reactivity, or invest in real 3D (engine embed) to keep depth.
Do not start either before the sprite round gets a phone verdict.

## 5. Sources

Actually opened and read **[READ]**:
- https://blog.duolingo.com/building-character/
- https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life
- https://rive.app/docs/runtimes/flutter/state-machines
- https://rive.app/docs/editor/manipulating-shapes/meshes
- https://developers.snap.com/web-lenses/bitmoji
- https://airbnb.tech/opensource/lottie/ (first ~424 lines)
- https://contra.com/p/seOAX3PZ-expressive-character-animation-for-finch-app

Snippet-only **[SNIPPET-ONLY]** (search results, pages not opened):
Duolingo lip-sync counts (dev.to/Charmotion), Headspace design analyses
(designbycurio, blakecrosley), Khan Academy Kids store/support listings,
Replika reviews (prelulu, aicompanionpick, aeonchat), Bitmoji World
Lenses/Snapmoji, Rive Flutter version specifics, Flutter spritesheet
package performance claims. Claims resting on these are labelled inline.
