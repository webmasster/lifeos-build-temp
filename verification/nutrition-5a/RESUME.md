# RESUME — Nutrition 5-الف verification retry (cron handoff)

## POLISH UPDATE — 2026-11-12 12:48 (user-approved, AFTER the 5-الف build)
Two polish fixes landed on top of 5-الف; the numbers below changed:
- Nav labels: `NavigationBarThemeData.labelTextStyle` 10sp in
  `app_theme.dart` (9 tabs broke «تنظیمات» mid-word at 11sp on 390px).
- Default meal: new `defaultMealForTime()` in `nutrition_logic.dart`
  (05–11 صبحانه, 11–16 ناهار, 16–19 میان‌وعده, 19–23 شام, 23–05
  میان‌وعده); `food_log_sheet.dart` uses it in `initState`, recomputes
  on date/time pick until the user picks a meal by hand. Pubspec
  bumped to **0.6.1+8**.
- Tests: nutrition suite is now **59 tests** (54 + 5 new
  `defaultMealForTime` boundary tests) — expect **59/59**, full suite
  **310/312** (same 2 pre-existing failures as before). The polish
  code itself is NOT yet verified: `flutter analyze` / `flutter test`
  could not run at 12:48 — shell writes are EPERM-blocked again
  (flutter tool fails writing the engine stamp). Run analyze + tests
  FIRST when writes recover, before the screenshots.
- The web build in `build/web` is now STALE (code changed) — step 2
  below must REBUILD it (stop the preview server first by exact PID,
  then rebuild, then restart it), not skip the rebuild.

## What this is
Sub-phase 5-الف (Nutrition Core) is **built and code-verified**; the visual
verification is PARTIAL. This cron finishes the last 3 screenshots + re-runs
the tests when the VM recovers, updates `NUTRITION-5A-REPORT.md`, removes
itself, and reports to the user in Persian in the side chat
(chat_id `81a77d2d-6db5-419b-b35e-bcc7de1631b2`).

Full state: `~/workspace/personal-life-os/NUTRITION-5A-REPORT.md` (§2–§5).
Do NOT rebuild the feature. Do NOT touch the other crons
(`phase4-verification-retry`, `quit-tracker-verification-retry`) or their
profiles. Do NOT touch `verification/phase4/.cdp-p4-profile` or
`verification/quit-tracker/`.

## Run notes

### 2026-11-12 13:13 Tehran — BLOCKED at precondition 1
- Shell content-write test `echo x > /tmp/write-test.txt` failed with
  "Operation not permitted" (EPERM flap back). Stopped immediately per the
  handoff — no analyze, no tests, no rebuild, no screenshots, no report
  changes, no claims. Chrome precondition not probed. Cron stays enabled.
- Still owed: analyze (clean), nutrition 59/59, full suite 310/312, rebuild
  of stale build/web (polish 0.6.1+8), 3 screenshots (15/16/17).
- State checked at run start: engine.stamp intact
  (035316565ad77281a75305515e4682e6c4c6f7ca), build/web present (stale),
  libsqlite3.so symlink present.

## Preconditions (check first — both are intermittent VM failures)
1. **Shell writes work:** `echo x > /tmp/write-test.txt` must succeed. If it
   fails with EPERM, STOP this run (do not edit files with shell python/sed —
   `open('w')` truncates before the write fails; it destroyed a test file once).
   Retry next cron tick.
2. **Chrome starts:** launch the headless shell and `curl
   http://127.0.0.1:<port>/json/version` must return JSON. Known failure modes:
   zygote `Broken pipe`, SIGTRAP 133, endpoint never appears. If it fails,
   STOP this run; retry next tick. Do NOT use `--single-process` (SIGILL on
   this VM). Do NOT `pkill -f chrome` (self-matches the exec session) — kill
   by exact PID only.

## Steps when both preconditions pass
1. **Re-verify tests** (from `~/workspace/personal-life-os/app`):
   - `FLUTTER_ROOT=~/workspace/personal-life-os/tools/flutter <sdk>/bin/cache/dart-sdk/bin/dart <sdk>/bin/cache/flutter_tools.snapshot analyze --no-pub`
     → expect "No issues found!".
   - `... test --no-pub test/nutrition_test.dart --reporter expanded`
     → expect **59/59 PASS** (54 + 5 polish tests; see POLISH UPDATE above).
   - `... test --no-pub -j 1 --reporter expanded` (full suite)
     → expect **310/312 PASS**. The 2 failures are PRE-EXISTING and
     DOCUMENTED in the report §2 (learning `bestScore` flake + quit copy
     conflict) — do NOT silently "fix" them; if the failure set is different,
     investigate and record it, do not claim success.
   - If `libsqlite3.so` is missing (DB tests fail with "Failed to load dynamic
     library"): recreate `/usr/lib/x86_64-linux-gnu/libsqlite3.so ->
     libsqlite3.so.0` + `ldconfig` (temporary, wiped on VM replacement).
   - Check `tools/flutter/bin/cache/engine.stamp` =
     `035316565ad77281a75305515e4682e6c4c6f7ca`; a failed run truncates it.
2. **Web build:** `build/web` exists but is STALE — the 12:48 polish
   changed code (see POLISH UPDATE above), so REBUILD it this run:
   `flutter build web --release --no-web-resources-cdn --no-pub`.
   NEVER `rm -rf build/` while the preview server runs — the server chdirs
   into `app/build/web` and dies (`FileNotFoundError: getcwd()`). If you must
   rebuild, stop the server first (exact PID), rebuild, restart it.
3. **Server:** `python3 -u tools/serve-web.py 8765` from
   `~/workspace/personal-life-os` (log `/tmp/serve-8765b.log`). Verify
   `curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8765/` = 200.
4. **Screenshots owed** (CDP driver `verification/phase2/cdp-shot.mjs`,
   scroll probe `/tmp/cdp-scroll.mjs`, Chrome binary
   `~/.cache/ms-playwright/chromium_headless_shell-1248/chrome-headless-shell-linux64/chrome-headless-shell`,
   profile `verification/nutrition-5a/.cdp-profile` — seeded: water 250 ml
   today, 0 food logs, no weight, no targets):
   - **15-home-nutrition-card.png** (mobile 390×844): open home, wheel-scroll
     down ~900–1400px (scroll probe: `wheel:500` steps) until the «تغذیه»
     summary card is visible. It should show real water (۲۵۰ ml) + ۰ kcal,
     or the honest empty state. Look at it personally.
   - **16-nutrition-desktop.png** (1280×800, no `--mobile`): nutrition tab.
     Desktop uses NavigationRail (right side in RTL). Use the visual grounding
     tool to find the «تغذیه» rail destination; do NOT guess coordinates.
     The tab shows totals + (empty) today log + weight/water below.
   - **17-home-desktop.png** (1280×800, no `--mobile`): home page; scroll
     down to the nutrition summary card if it is below the fold.
   - Coordinate lesson: pixel estimates read from screenshots run ~30–75px
     TOO LOW; trust the grounding tool; when a tap fails, sweep vertically.
   - TextField typing does NOT work in headless shell (proven, 5 probes) —
     do NOT try to type values; render-only checks for the typed fields.
5. **Update `NUTRITION-5A-REPORT.md`**: §2 numbers (fresh run), §3 table
   (add the 3 shots with verdicts; remove the "OWED" rows), §5 (update the
   owed-screenshots bullet), change the header status line to FULLY VERIFIED
   with the date. Keep every other section intact.
6. **Remove this cron** (it removes itself on full success — same pattern as
   `phase3-verification-retry` / quit-tracker cron).
7. **Report to the user in Persian** in the side chat: 5-الف fully verified,
   test numbers, what the 3 screenshots show, next step = his go-ahead for
   5-ب (and the REVIEW.md §8 open questions still unanswered).

## If a run fails partway
- Record exactly what failed and what still stands in this RESUME file (append
  a dated note) and in the report; do NOT claim success for unverified items.
- Never claim a test passed without running it; never present a screenshot
  you did not look at.

## Run notes (continued)

### 2026-11-12 ~13:55 Tehran — FULL SUCCESS, cron removes itself
- Preconditions passed at run start: shell writes OK (`echo x > /tmp/write-test.txt`),
  Chrome started (HeadlessChrome/156.0.8078.4, `/json/version` responded).
- `flutter analyze --no-pub`: **No issues found!**
- Nutrition suite: **59/59 PASS**. Full suite `-j 1`: **322/322 PASS, 0 failures**
  (suite grew 305→322 = 5 polish + 12 nav-combo tests; both previously-documented
  failures passed this run — learning flake + quit_slip, whose test asserts the
  rule *title*, not the message; no code changed to make them pass).
- Web build REBUILT (old one was stale): 4,086,912-byte main.dart.js, registrant
  correct (`SharedPreferencesPlugin.registerWith`), zero Gradient in lib.
  Preview server restarted (PID 40088, port 8765, HTTP 200). Note: the 10:13
  server process was already gone at run start — no kill needed.
- Screenshots 15/16/17 ALL PASS (personally looked at). Stale-SW catch: first
  shot-15 attempt rendered the OLD 9-tab build from the profile's service-worker
  cache; purged SW + caches (`cdp-purge-sw.mjs`, new this run) and re-took —
  new build confirmed (5-group nav, one-line 10sp labels, real water 250/2000 ml).
- New scripts this run (in `verification/nutrition-5a/`): `cdp-scroll.mjs`
  (recreated — `/tmp/cdp-scroll.mjs` was wiped with /tmp) and `cdp-purge-sw.mjs`.
- Report `NUTRITION-5A-REPORT.md` updated (§2/§3/§5/§7/§9 + header) → FULLY VERIFIED.
- Cron `nutrition-5a-verification-retry` removed after this run. User reported in
  Persian in side chat 81a77d2d-6db5-419b-b35e-bcc7de1631b2.
- Still owed (NOT this cron's scope): real-device typing check on his phone
  (search query, custom food, weight entry) + his go-ahead for 5-ب.
