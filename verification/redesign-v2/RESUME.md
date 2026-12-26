# Redesign v2 «شیشهٔ باغ» — RESUME (builder state, 2026-11-13 ~19:35)

## What is DONE (code complete, analyze clean)
- `02-design-system.md` replaced with v2 (hybrid spec); v1 preserved at
  `research-redesign/DESIGN-SYSTEM-V1.md` + `research-redesign/theme-v1/`
  (both theme files, byte copies via file tools).
- `app/lib/core/theme/app_tokens.dart` — v2 tokens (moss #4A7C59,
  terracotta #C4703F, warm cream #F6F1E7, glass 0xB8FFFDF8 blur 20,
  radii 12/20/28, spring motion, full dark set).
- `app/lib/core/theme/app_theme.dart` — v2 theme (transparent app bar,
  transparent nav bar, capsule buttons/segmented, glass bottom sheets,
  card = warm surface + hairline + one soft shadow).
- `app/lib/core/theme/glass.dart` (NEW) — GlassBackground, GlassBar,
  glassAppBar().
- `app/lib/core/theme/nature_motif.dart` (NEW) — SproutMotif + EmptyState.
- `app/lib/app_shell.dart` — glass app bar (mobile + desktop) + GlassBar
  around the bottom NavigationBar. Desktop sidebar stays solid.
- 7 detail pages converted to glassAppBar: goal_detail, path_detail,
  quiz, quit_detail, urge, exercise_detail, session_runner.
- `focus_page.dart` — today-progress bar accent→primary (moss); stats
  + history empty states → EmptyState (sprout). (One fix applied:
  trailing comma before `else` in collection-if removed.)
- `fitness_page.dart` — history empty state → EmptyState.
- `flutter analyze --no-pub` (snapshot bypass): **No issues found.**

## What is BLOCKED by the EPERM shell-write fault (window closed ~19:25)
The fault hit 3 different mechanisms in this window, so this is the
environment, not the code:
1. `git tag design-v1-cobalt` — `fatal: unable to write loose object
   file: Operation not permitted`. Tag NOT created. (Old theme is still
   recoverable: git HEAD `2eddf7c` + the file copies above.)
2. `flutter test` via wrapper — `update_engine_version.sh: echo: write
   error: Operation not permitted` (engine.stamp). The failed echo
   TRUNCATED `tools/flutter/bin/cache/engine.stamp` to 0 bytes.
   **Repaired by builder:** restored via file tools to
   `035316565ad77281a75305515e4682e6c4c6f7ca` (verified = content of
   `bin/internal/engine.version`, which is tracked in git). Verified
   present and correct.
3. `flutter test` via snapshot bypass — got past the wrapper, ran pub
   get, then `writeFrom failed, path = '.dart_tool/package_graph.json'
   (OS Error: Operation not permitted, errno = 1)`. The failed write
   TRUNCATED `app/.dart_tool/package_graph.json` to **0 bytes** (19:26).
   `package_config.json` untouched (Nov 11, 20533 B). Consequence:
   even `flutter test --no-pub` now fails — the native-assets planner
   parses package_graph.json and throws `FormatException: Unexpected
   end of input (at character 1)` (PackageGraph.fromPackageGraphJsonString).
   Web build + CDP are blocked on the same file.

## DO NOT hand-write package_graph.json
House rule (AGENTS.md 2026-11-12): a hand-written copy with empty
dependency edges makes the tool generate an EMPTY
web_plugin_registrant.dart → white screen (MissingPluginException for
shared_preferences). Restore ONLY via pub get when the window reopens.

## Retry sequence (when the window reopens)
1. `cd ~/workspace/personal-life-os/app`
2. `flutter pub get --offline` (regenerates package_graph.json).
   Verify: file non-empty + `grep -c shared_preferences
   .dart_tool/package_graph.json` ≥ 1.
3. `flutter analyze --no-pub` (expect: No issues found).
4. `flutter test` (expect 447/447; recreate the libsqlite3.so symlink
   first if DB tests fail with "Failed to load dynamic library" —
   symlink is currently present, verified 2026-11-13).
5. `flutter build web --release` + HTTP 200 + CDP screenshots
   (verification/phase2/cdp-shot.mjs): home, focus + running timer,
   fitness, nutrition, tasks, settings — mobile 390×844 AND desktop
   1280×800. Eyeball every shot. Acceptance: "at first glance looks
   like a product-design team made it, not a template."
   Also check `grep -o "plugins.flutter.io/shared_preferences"
   build/web/main.dart.js` ≥ 1 (release minifies the class name, so
   grep the channel string, not `SharedPreferencesPlugin`).
   Delete `.dart_tool/flutter_build` + `build/` before a clean rebuild
   if the registrant looks stale.
6. `git tag -a design-v1-cobalt -m "..."` (retry) + commit only the
   redesign files (12 modified + 2 new theme files + docs — do NOT
   touch other threads' dirty files: QUIT-TRACKER-REPORT.md,
   SUPER-APP-PHASE0-A-REPORT.md, verification/phase4/*, probe PNGs).

## Files changed (git status, app/lib + research-redesign only)
- M: app_shell.dart, core/theme/app_theme.dart, core/theme/app_tokens.dart,
  fitness/exercise_detail_page.dart, fitness/fitness_page.dart,
  fitness/session_runner_page.dart, focus/focus_page.dart,
  goals/goal_detail_page.dart, learning/path_detail_page.dart,
  learning/quiz_page.dart, quit/quit_detail_page.dart, quit/urge_page.dart
- NEW: core/theme/glass.dart, core/theme/nature_motif.dart
- NEW: 02-design-system.md (v2), research-redesign/DESIGN-SYSTEM-V1.md,
  research-redesign/theme-v1/app_tokens.dart,
  research-redesign/theme-v1/app_theme.dart, research-redesign/DIRECTIONS.md
  (prior step)

## VERIFICATION — 2026-11-14 ~03:20 +0330 (window reopened, run by verifier)
- package_graph.json: 13,394 bytes, `grep -c shared_preferences` = 1. engine.stamp
  intact (035316565ad77281a75305515e4682e6c4c6f7ca). libsqlite3.so symlink was
  MISSING — recreated (→ libsqlite3.so.0 + ldconfig).
- `flutter analyze --no-pub` (snapshot bypass): **No issues found!** (7.5s)
- `flutter test --no-pub`: **447/447 — All tests passed!**
- `flutter build web --release`: first build WITHOUT `--no-web-resources-cdn`
  rendered a BLANK white screen (CanvasKit from gstatic unreachable in this
  sandbox: ERR_TUNNEL_CONNECTION_FAILED) — build-flag issue, NOT redesign
  code. Rebuilt WITH `--no-web-resources-cdn` (canvaskit bundled locally):
  ✓ Built build/web, main.dart.js 4,450,760 bytes, channel-string
  `grep -o "plugins.flutter.io/shared_preferences"` = 1, HTTP 200 (preview
  server port 8765).
- CDP screenshots (`verification/phase2/cdp-shot.mjs`), ALL personally viewed
  by the verifier. Mobile 390×844:
  - 01-home-mobile.png PASS — warm cream, date card, Bento cards, moss
    «مشاهده همه», bottom nav امروز active (moss pill). No cobalt anywhere.
  - 02-tasks-mobile.png PASS — subgroup (وظایف/عادت‌ها/تمرکز), filter chips,
    honest empty state, terracotta FAB.
  - 03-settings-mobile.png PASS — پوسته segmented, moss toggle, نمایه,
    آستانه‌های مربی steppers.
  - 04-health-mobile.png PARTIAL — health group opens, quit title + subgroup
    render in v2 tokens, but content caught mid-load (spinner); quit loaded
    state not captured (not in the required list).
  - 05-focus-mobile.png PASS — timer ring 25:00, moss «شروع تمرکز», today
    card, honesty note. KNOWN NIT (pre-existing from Pomodoro, not v2):
    «تنظیمات» wraps to 2 lines in the section-tab row on mobile.
  - 08-focus-running-mobile.png PASS — timer RUNNING 24:53, «جلسه ۱ از ۴»,
    مکث/رد مرحله/پایان زودهنگام/۵+ دقیقه.
  - 06-nutrition-mobile.png PASS — disclaimer card, کالری امروز (۰ kcal,
    macros ۰, غذا در پایگاه: ۳۲۹), empty state + moss «ثبت غذا».
  - 07-fitness-mobile.png PASS — PAR-Q card + button, honesty paragraph,
    «هنوز روتینی انتخاب نکرده‌ای.» + «روتین جدید».
  Desktop 1280×800:
  - 11-home-desktop.png PASS — solid sidebar + Bento, glass app bar.
  - 12-tasks-desktop.png PASS, 13-focus-desktop.png PASS («تنظیمات» fits on
    one line on desktop), 17-focus-running-desktop.png PASS (24:54,
    «جلسه ۱ از ۴»), 14-fitness-desktop.png PASS,
    15-nutrition-desktop.png PASS, 16-settings-desktop.png PASS.
  - 18-dark-desktop.png PASS — dark mode works: warm dark bg, dark surfaces,
    moss accents, all readable; تیره segment active.
- Environment notes (honest, not app bugs): 3 CDP runs missed their clicks —
  variable Flutter boot time under CPU contention (load avg ~5 from other
  threads' chromes); fixed with --wait 25000–30000 + --do ordered clicks.
  2 CDP runs hung forever (driver send() has no timeout; chrome died under
  load) — killed by exact PID/session, retried, succeeded. 1 settings-desktop
  run hit ERR_EMPTY_RESPONSE from the single-threaded python preview server
  under parallel asset fetch; re-run succeeded. Only console issue in all
  runs: Roboto woff2 from fonts.gstatic.com fails (no egress) — non-fatal
  fallback; Vazirmatn renders. First-load fitness/nutrition content was
  slow on fresh profiles (DB seed) — verified via warm profiles
  (fitness-6a, nutrition-5a) after purging their stale SW caches.
- Git: tag `design-v1-cobalt` → 2eddf7c (v1 code, pre-redesign); redesign
  committed (see log). Cron `redesign-v2-verification-retry` DISABLED after
  this full success.
