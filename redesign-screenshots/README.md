# Living Garden redesign screenshots — Steps 2–3

Captured 2026-12-12 from the integrated `redesign-garden` web build
(`flutter build web --release --no-web-resources-cdn`, served by
`tools/serve-web.py` on 127.0.0.1:8765, driven by
`verification/phase2/cdp-shot.mjs`, mobile 390×844, fresh Chrome
profile per shot, `--wait 25000`, onboarding skipped via «رد کردن»).

| File | Screen |
| --- | --- |
| `today-mobile-light.png` | امروز (Today), light |
| `today-mobile-dark.png` | امروز (Today), dark (`--dark` CDP `prefers-color-scheme` emulation) |
| `gallery-mobile-light.png` | Internal component Gallery (من → تنظیمات → گالری کامپوننت‌ها), light |

Notes:

- The living header reads the browser's local clock; the capture VM
  runs on UTC, so the header shows the night phase («شب بخیر») even
  though Tehran was in the morning. On a real device it follows the
  device timezone (dawn 5–9, day 9–17, dusk 17–20, night otherwise).
- Data is the real empty first-run state (no seeded/mock rows):
  streak and day score honestly show «—».
- Only console issue during capture: the sandbox proxy cannot fetch
  Google Fonts' Roboto (`ERR_TUNNEL_CONNECTION_FAILED`); the app
  itself uses bundled Vazirmatn/Noto Naskh Arabic and rendered with
  real glyphs. No app exceptions.
- Fresh profile per shot is mandatory: a reused profile serves the
  stale build from the service-worker cache.

## Steps 4–5 additions (2026-12-12, same method)

| File | Screen |
| --- | --- |
| `onboarding-mobile-light.png` | Onboarding first screen (fresh profile, not skipped), light |
| `garden-mobile-light.png` | باغ empty state (empty pot + plant-first-habit CTA), light |
| `garden-mobile-dark.png` | باغ empty state, dark |
| `health-mobile-light.png` | سلامت → ورزش (fitness hero, honest PAR-Q disabled CTA), light |
| `coach-mobile-light.png` | مربی header (hero_coach, قانون‌محور pill), light |
| `coach-report-golden-dark.png` | Weekly report — GOLDEN test render (seeded real DB), dark; the web click on the گزارش segment did not register headless, so this is the golden, not a web shot |
| `quit-detail-mobile-light.png` | Quit detail (BreakoutHero hero_quit, seeded template «عادت ۱»), light |

Notes: fonts are now the owner-supplied Pinar (body), Leila
(display), Kaghaz (decorative headlines) with Vazirmatn fallback —
see FONTS.md. Garden/coach headers are intentionally dark-forest
in both brightness modes. Data is the real empty first-run state
except the golden (seeded habits/task, pinned clock) and the quit
templates the app itself seeds.

## Next-round additions (2026-12-12, branch `next-round`)

Same method as above (`flutter build web --release
--no-web-resources-cdn`, `tools/serve-web.py` on 127.0.0.1:8765,
headless Chrome CDP, mobile 390×844, fresh Chrome profile per
shot). **All nine are real web captures — no golden renders.**
Navigation was driven by Flutter semantics labels (text clicks),
not fixed coordinates, so layout shifts (e.g. the one-time
personalization prompt popping into settings) could not misdirect
taps. Data is the real empty first-run state plus only what each
flow itself created in that fresh profile (noted per shot).

| File | Screen | Capture |
| --- | --- | --- |
| `next-round-dock-overlay.png` | امروز scrolled: coach-suggestion card continues under the floating glass dock | real web |
| `next-round-lock.png` | Garden lock screen («باغت قفله», PIN pad) | real web: app lock is premium-gated, so the local 7-day free trial was started in settings first (no payment), a 4-digit PIN set with «فوراً» timeout, then the page reloaded in the same profile and the lock gate appeared |
| `next-round-milestone-editor.png` | Goal detail («خواندن کتاب», created in-flow) with milestone editor sheet open | real web |
| `next-round-onboarding-personalization.png` | Onboarding personalization step: name + wake/sleep (۰۷:۰۰/۲۳:۰۰ defaults), step 4 of 6 | real web, fresh profile first run, «بعدی» ×3 |
| `next-round-quit-detail.png` | Quit detail, neutral seeded template «عادت ۱», care-tile grid (روز پاک / طولانی‌ترین رکورد / وسوسه‌های ردشده) + live record counter | real web, scrolled |
| `next-round-paywall-light.png` | Paywall, light, scrolled: monthly/lifetime plans, honest «خرید در این نسخه هنوز فعال نشده» note, disabled «خرید سالانه با فروشگاه» button (no store config in web build), trial timeline | real web via settings premium row |
| `next-round-paywall-dark.png` | Paywall, dark (`--dark` CDP `prefers-color-scheme` emulation), same framing | real web via settings premium row |
| `next-round-free-cap.png` | Free-cap moment: 2nd active goal attempt («یادگیری زبان» after «خواندن کتاب») opens the goal-cap paywall «یه قلهٔ دیگه هم می‌خوای؟» | real web |
| `next-round-premium-settings.png` | Settings premium section complete in frame (status, free-trial row, restore, extra themes, home widget) over پوسته | real web; the lock section («قفل باغ» / «فعال‌کردن قفل باغ») is further down the same settings page and does not fit the same 390×844 frame — see `next-round-lock.png` for the lock flow itself |

Notes:

- The capture VM clock is UTC, so time-of-day surfaces read the
  UTC phase (e.g. the living header said «ظهر بخیر» / day phase at
  capture, ~14:40 UTC, while Tehran was ~18:10). On a real device
  they follow the device timezone.
- Paywall purchase is honestly disabled in this build: the note
  says the store is still being prepared and the buy button is
  greyed out; the free-trial CTA is the working path. Prices
  shown are the approved ones (ماهانه ۱۴۹٬۰۰۰ / سالانه ۹۹۰٬۰۰۰ /
  مادام‌العمر ۲٬۴۹۰٬۰۰۰ تومان).
- Only console issue during capture: the sandbox proxy cannot
  fetch Google Fonts' Roboto (`ERR_TUNNEL_CONNECTION_FAILED`);
  the app uses bundled Pinar/Leila/Kaghaz and rendered with real
  glyphs. No app exceptions.
- Fresh profile per shot remains mandatory (stale service-worker
  cache trap); each profile was deleted after its shot.

## v2 additions (2026-12-12, branch `competitor-round`)

Same method as above (`flutter build web --release
--no-web-resources-cdn`, `tools/serve-web.py` on 127.0.0.1:8765,
headless Chrome CDP, mobile 390×844, `--wait 25000`, fresh Chrome
profile per shot, deleted after; navigation by Flutter semantics
labels; dark via `--dark` CDP `prefers-color-scheme` emulation).
**All twenty are real web captures — no golden renders, no seeded
data.** Data is the real empty first-run state; onboarding skipped
via «رد کردن» except the two onboarding shots (fresh profile, first
screen, not skipped).

| File | Screen |
| --- | --- |
| `v2-today-light.png` | امروز (living dusk header «عصر بخیر» / غروب, mood check-in, honest «—» cards), light |
| `v2-today-dark.png` | امروز, dark |
| `v2-plan-light.png` | برنامه hub (segmented pills, روز تو day timeline ۰۷:۰۰–۱۲:۰۰ in frame), light |
| `v2-plan-dark.png` | برنامه hub, dark |
| `v2-garden-light.png` | باغ empty state (empty pot, کاشتن اولین عادت), light |
| `v2-garden-dark.png` | باغ empty state, dark |
| `v2-health-light.png` | سلامت hub (ورزش/تغذیه honest empty cards), light |
| `v2-health-dark.png` | سلامت hub, dark |
| `v2-me-light.png` | من hub (نمایه/یادگیری/مربی/تنظیمات), light |
| `v2-me-dark.png` | من hub, dark |
| `v2-paywall-light.png` | Paywall via من → تنظیمات → وضعیت پریمیوم; hero + سالانه/ماهانه plans in frame (مادام‌العمر below the fold), light |
| `v2-paywall-dark.png` | Paywall, same framing, dark |
| `v2-onboarding-light.png` | Onboarding first screen (مرحلهٔ ۱ از ۶, not skipped), light |
| `v2-onboarding-dark.png` | Onboarding first screen, dark |
| `v2-quickadd-light.png` | برنامه → وظایف quick-add with «فردا ساعت ۵ جلسه با تیم» typed via CDP; parse chips «فردا، ۲۲ آذر» + «ساعت ۱۷:۰۰» and title preview «جلسه با تیم» visible, light |
| `v2-timeline-light.png` | برنامه day timeline scrolled (۱۰:۰۰–۲۰:۰۰, calm-space quick-add chip, «الان ۱۷:۲۱» now-line), light — distinct from `v2-plan-light.png`, whose frame only reaches ~۱۲:۰۰ |
| `v2-focus-light.png` | برنامه → تمرکز scrolled to timer (۲۵:۰۰) + seed-stage growth plant + شروع تمرکز, light |
| `v2-challenges-light.png` | چالش‌ها via باغ → چالش‌های باغ (صبح زود ۷ روزه free, مطالعه روزانه ۲۱ روزه, بدون قند افزوده), light |
| `v2-mood-insights-light.png` | من → مربی scrolled to حال‌وهوای تو honest empty state (no check-ins yet) + مربی عمیق‌تر باغ premium gate below, light |
| `v2-level-badges-light.png` | من → نمایه scrolled to سطح باغ تو: دانه (سطح ۱، ۰ امتیاز رشد) + نشان‌های باغ (۰ از ۹), light |

Notes / limitations:

- The capture VM clock is UTC (~17:10–17:33 UTC at capture), so
  time-of-day surfaces read the UTC dusk phase («عصر بخیر», غروب
  pill, timeline now-line «الان ۱۷:۲۱») while Tehran was ~20:40.
  On a real device they follow the device timezone.
- The weekly manual-backup reminder SnackBar («یه هفته‌ست پشتیبان
  دستی نگرفتی…», 10s) appears on fresh profiles at a variable
  delay and covered the bottom of several first attempts; affected
  shots were recaptured after it expired or was swipe-dismissed,
  so no final shot contains it. Its late/variable appearance on a
  first run is real app behaviour, noted here rather than hidden.
- One transient run (first `v2-today-light.png` attempt) landed on
  the app error boundary («اوه! یه چیزی درست پیش نرفت») with no
  console exception captured; the immediate fresh-profile retry
  rendered امروز normally and is the shipped shot.
- Hero/display titles use the decorative Kaghaz face; several
  (e.g. «من», «سلامت», «باغت منتظر اولین دانه‌ست») render as dense
  calligraphic glyphs that are hard to read at 390px in the web
  build. That is the app's real rendering, not a capture artifact.
- Paywall framing is the top of the page: the lifetime plan, the
  honest «خرید در این نسخه هنوز فعال نشده» note and the trial
  timeline are below the fold (see `next-round-paywall-*.png` for
  that scrolled framing from the previous round).
- Only console issue during capture: the sandbox proxy cannot
  fetch Google Fonts' Roboto (`ERR_TUNNEL_CONNECTION_FAILED`) on
  every run; the app uses bundled Pinar/Leila/Kaghaz and rendered
  with real glyphs. No app exceptions.

## v3 additions (2026-12-12, branch `redesign-v3-liquid`)

Same method (`flutter build web --release --no-web-resources-cdn`,
`tools/serve-web.py` on 127.0.0.1:8765, headless Chrome CDP via
`verification/redesign-v3/shots.mjs`, mobile 390×844 @2x, fresh
Chrome profile per shot, deleted after; navigation by Flutter
semantics labels with per-tab proof text; dark via `--dark` CDP
`prefers-color-scheme` emulation). **All fifteen are real web
captures — no golden renders.** Data is the real empty first-run
state except `v3-garden-closeup-light.png`, where one habit
(«ورزش صبحگاهی», seed stage) was created in-flow through the real
editor. Onboarding skipped via «رد کردن» except the two
onboarding shots.

| File | Screen |
| --- | --- |
| `v3-today-light.png` / `v3-today-dark.png` | امروز (living header, mood check-in, honest «—» bento), light/dark |
| `v3-plan-light.png` / `v3-plan-dark.png` | برنامه hub (segmented pills, روز تو timeline), light/dark |
| `v3-garden-light.png` / `v3-garden-dark.png` | باغ empty state (3D empty pot, کاشتن اولین عادت), light/dark |
| `v3-garden-closeup-light.png` | باغ with one real habit created in-flow: seed-stage 3D pot on the mound, watering stats (۰/۱), light |
| `v3-health-light.png` / `v3-health-dark.png` | سلامت hub (ورزش/تغذیه honest empty cards), light/dark |
| `v3-me-light.png` / `v3-me-dark.png` | من tab landing = تنظیمات باغ تو (premium card, پوسته segmented), light/dark |
| `v3-paywall-light.png` / `v3-paywall-dark.png` | Paywall via من → باغ زنده پریمیوم; flowering 3D hero, سالانه plan, sticky بازیابی خرید/فعلاً نه, light/dark |
| `v3-onboarding-light.png` / `v3-onboarding-dark.png` | Onboarding first screen (مرحلهٔ ۱ از ۶, flowering 3D plant), light/dark |

Notes / limitations:

- **Lock screen NOT captured this round.** The flow (trial →
  فعال‌کردن قفل باغ → PIN → reload) was attempted three times;
  the harness kept missing the PIN pad / من tab in the web build.
  No `v3-lock-*.png` exists; `next-round-lock.png` is the pre-v3
  capture. There is no lock golden to fall back on.
- The capture VM clock is UTC (~19:30–20:00 UTC), so time-of-day
  surfaces read the dusk/night phase («غروب» pill, «شب بخیر»)
  while Tehran was ~23:00–23:30. On a real device they follow the
  device timezone.
- The weekly manual-backup reminder SnackBar appears on fresh
  profiles at variable delay and does not auto-dismiss quickly;
  the harness swipe-dismisses it before each shot, so no final
  shot contains it.
- Coordinate taps at سلامت's semantics centre land on من in the
  web build (CDP hit-test offset); the health shots were reached
  via the DOM semantics click, which navigates correctly (the
  widget-test tap also passes). Flagged for a real-device check.
- The garden mound pill («ورزش صبحگاهی» • دانه) and the header
  phase pill («غروب» / date) render white-on-light-glass with low
  contrast in these web shots; the seeded golden of the same pill
  is readable. Worth a device check.
- No console errors or app exceptions during capture.
