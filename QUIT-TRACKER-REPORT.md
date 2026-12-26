# Quit Tracker — «ترک عادت» — REPORT (verification in progress — code + tests + build DONE, screenshots PARTIAL)

**Status: CODE COMPLETE + ANALYZE CLEAN + FULL TEST SUITE 322/322 PASS
(quit scope 82/82) + WEB BUILD OK — all verified this run
(2026-11-12 ~13:31–14:05 Tehran), after the VM shell-write EPERM
lifted. Visual verification is PARTIAL on the NEW build (built
2026-11-12 ~13:36, includes the nav combo + nutrition polish):
personally reviewed PASS — quit list (01, new build), quit detail
with live timer (02, new build), urge page with live 60s breathing
timer (new build). The earlier session's 8 mobile shots (11:53–12:29,
old 12:01 build) still stand for the picker catalog, replacement
card + check-in and urge wins — NOT retaken yet against the new
build because the picker button did not respond to CDP taps in this
run (see §4 — 4 failed attempts, cause undetermined) and Chrome
then stopped starting (SIGTRAP 133 back ~14:05). Still owed:
replacement picker + card + check-in + urge «به‌جاش…» on the new
build, slip sheet open, rewards defined, settings privacy
(PIN/discreet), screen-time log tab, stats trigger summary, coach
suggestion, custom-quit editor, ALL desktop shots. This module is
NOT fully verified until the retry cron completes. Do NOT treat it
as tested. Latest retry 2026-11-12 ~14:12–14:47: `dart analyze`
clean (SDK `dart` directly); `flutter test` still blocked — 8/8
spaced attempts failed on EPERM writing
`build/native_assets/linux/native_assets.json`; Chrome still SIGTRAP
133, no screenshots. This run also repaired a self-inflicted
`.dart_tool/package_graph.json` truncation (my snapshot-analyze
call zeroed it) by regenerating it with REAL dependency edges
(see §4) — the graph now parses and the test failure is back to
the known EPERM point only. Last known-good full suite remains
322/322 (~13:35). Latest retry 2026-11-12 ~15:12–15:20: `dart
analyze` clean again; `flutter test` still blocked — direct attempt
+ 8/8 spaced attempts failed on the same `native_assets.json` EPERM,
shell-write probe 0 bytes, no open window all run; Chrome still
SIGTRAP 133 (direct launch, exit 133); server 8765 down. No NEW
blocker. Cron stays; next run ~15:42. Latest retry 2026-11-12
~16:12–16:35: **MAJOR PROGRESS — EPERM window opened ~16:13–16:30:**
`dart analyze` clean; `flutter test` RAN twice — full suite
**401/404** (quit scope **82/82 PASS** isolated; the 3 failures are
all non-quit: fitness + nutrition stale schema-version assertions
and a Phase A super_core Drift `num` bug — see §4, NOT quit code,
NOT fixed here); `flutter build web` ✓ Built build/web (NEW build,
`main.dart.js` 4,380,906 bytes, incl. fitness + Phase A). Chrome
worked ~16:22–16:26 then SIGTRAP 133 came back ~16:30. New-build
screenshots personally reviewed PASS: quit list + quit detail with
LIVE timer (۲۴→۲۷ ثانیه). **Picker isolation test DONE: bottom
sheets don't open from CDP mouse taps in this build** — slip sheet
tap also no effect, so it is sheet-wide, not picker-specific;
touch taps untested (Chrome died). **Self-inflicted ~16:32:** a
`cp` during the returned EPERM truncated the existing
`01-quit-list-mobile.png` + `02-quit-detail-mobile.png` (13:44/13:47
shots) to 0 bytes; 0-byte files removed; equivalent new-build shots
from this run survive in /tmp (see §4) — copy them next run only
after a successful write probe. EPERM returned ~16:31. Cron stays;
next run ~16:42.** Latest retry 2026-11-12 ~16:42–16:50: `dart analyze`
clean again; `flutter test` still blocked — direct + 8/8 spaced
attempts (~16:43–16:49) all failed on the same `native_assets.json`
EPERM, no open window all run; Chrome still SIGTRAP 133
(remote-debugging launch traps instantly); build NOT re-run (no code
changed since the 16:20 build; build/web current, 4,380,906-byte
`main.dart.js`, server 8765 UP serving it, PID 69202). No NEW blocker.
The /tmp new-build shots from the 16:12 run still survive (qt-b2/b3/
b4b/b5) but were NOT copied into the verification dir — copy requires
a successful write probe first; /tmp/qt-a6-urge.png (the ~14:0x
new-build urge shot) is GONE from /tmp, so the only new-build urge
shot is lost — retake when Chrome works. Cron stays; next run ~17:12.
Latest retry 2026-11-12 ~17:12–17:19: `dart analyze` clean again;
`flutter test` still blocked — direct + 8/8 spaced attempts
(~17:13–17:19) all failed on the same `native_assets.json` EPERM,
shell-write probe 0 bytes, no open window all run; Chrome still
SIGTRAP 133 (direct remote-debugging launch, exit 133, "Trace/
breakpoint trap"); build NOT re-run (no code changed since the 16:20
build; build/web current, 4,380,906-byte `main.dart.js`); server 8765
DOWN, not restarted (no CDP work possible while Chrome traps). The
/tmp new-build shots (qt-b2/b3/b4b/b5) still survive, sizes verified
this run, but were NOT copied (EPERM). No NEW blocker. Cron stays;
next run ~17:42.

> RECONSTRUCTION NOTE (2026-11-12 ~14:03 Tehran): this file was
> truncated to 0 bytes by a failed Python write during this run
> (the VM shell-write EPERM returned mid-run: `open(..., 'w')`
> truncated, the content write raised EPERM — the same failure mode
> that destroyed `home_page.dart` at 13:07). It was rebuilt by the
> same run from its own full read of the file at ~13:31 plus the new
> results below. No other copy existed. If any pre-13:31 wording
> differs from the original, it is this reconstruction, not a silent
> edit — the substance (sections, numbers, findings) is preserved.

- App version: **0.5.1+6** (pubspec). Schema: **v5** (migration v4→v5,
  non-destructive, idempotent `ensureReady`). No schema change for
  the replacement feature (§8) — it reuses `habits` +
  `replacement_habit_id`.
- `dart analyze`: **No issues found** (2026-11-12 ~11:00 Tehran; 15 issues
  found at ~10:30 and fixed — see §3; re-run clean after the
  replacement feature, ~11:40; re-run clean again this run ~13:31).
- Pure-logic scratch check (plain `dart`, no flutter_test): **42/42 PASS**
  (`/tmp/quit_check.dart` — streaks, money/time, milestones, triggers,
  screen totals, PIN). This is evidence for the logic functions only,
  NOT a substitute for the flutter test suite.
- `flutter test`: **322/322 PASS this run** (2026-11-12 ~13:35 Tehran,
  full suite incl. quit scope 82/82 — see §2). First attempt ran but
  93 Drift-dependent tests failed on missing `libsqlite3.so` (the dev
  symlink was gone); restored with `ln -sf libsqlite3.so.0
  /usr/lib/x86_64-linux-gnu/libsqlite3.so` and re-ran: 321/322, then
  322/322 on the next full run (the one failure was a FLAKY
  `app_smoke_test` RenderFlex overflow that passed in isolation and
  on re-run — see §2). Previous runs were blocked by EPERM (see §4);
  the block lifted this run.
- `flutter build web --release --no-web-resources-cdn`: **✓ Built
  build/web this run** (2026-11-12 ~13:36 Tehran, 128.1s, exit 0;
  `main.dart.js` 4,086,912 bytes). This build includes the nav combo
  (13:05) and the nutrition polish (12:48, 10sp nav labels). Previous
  runs were blocked by EPERM (see §4).
- Screenshots: **PARTIAL — new-build shots reviewed PASS this run:**
  `01-quit-list-mobile` (3 template quits, discreet names, segments,
  new build — retaken ~13:44), `02-quit-detail-mobile` (live timer,
  milestones, replacement section, new build — retaken ~13:47),
  urge page (live 60s breathing timer: «نگه دار» ۵۵ → «بازدم» ۵۱,
  new build — ~13:55). No overflow/contrast defects in the reviewed
  shots. The bottom-nav «تنظیمات» label now renders on ONE line
  (the 12:48 10sp polish is in this build — the old split is gone).
  The earlier session's 8 mobile shots (11:53–12:29, old 12:01
  build) still stand for the picker catalog (`03-picker-mobile`,
  12-item catalog), replacement card + check-in (`04`, `05`,
  `06b`), relink (`10`) and urge wins (`15-slip-rapid`, ۴ urge
  wins) — NOT retaken on the new build yet. Gaps (no usable shot
  yet): replacement picker + card + check-in + urge «به‌جاش…» on
  the NEW build, slip sheet open, rewards defined, settings privacy
  card, screen-time log tab, stats trigger summary, coach
  suggestion, custom-quit editor, ALL desktop 1280×800 shots. No
  slip has ever been logged and no reward defined in any shot so
  far — both still need real taps. This run stopped at ~14:05 when
  Chrome stopped starting (SIGTRAP 133, §4).
- Design: cobalt blue #2563EB + forest green #15803D, solid colours,
  **zero `Gradient` in lib**, Flat/Bento, RTL Persian, Vazirmatn.
  No network calls in the app. No habit names logged anywhere.

## 1. What was built (all 3 sub-phases + polish, per REVIEW.md §9–§10)

### 4-الف — Quit Core
- `app/lib/core/quit/quit_logic.dart` (396 lines) — pure functions:
  `currentStreak` / `bestStreak` (slips before start ignored),
  `streakStart` (slip resets current streak only), `moneySaved` /
  `timeSavedMinutes` (fractional days; zero cost/time → 0, never
  invented), 13 milestones 1h→2y with `reachedMilestones` /
  `nextMilestone` / `milestoneProgress`, `formatStreakFull` /
  `formatStreakShort` / `formatTomanFa` / `formatSavedTimeFa`,
  `analyzeTriggers` (null when <3 slips), `screenTotals` /
  `overCapDays`, PIN salted iterated FNV-1a hash (10,000 rounds, BigInt)
  + `verifyPin` / `isValidPin` (4 digits).
- `app/lib/data/database/app_database.dart` — schema **v5**:
  `quit_habits` (id, title, display_name, type, icon_key, start_at,
  cost_per_day, minutes_per_day, daily_cap_minutes, reasons,
  replacement_habit_id, replacement_path_id, is_template, created_at,
  updated_at, deleted_at), `quit_events` (slip/urge/note, happened_at,
  trigger, trigger_note, mood_before 1–5, lesson, money_spent,
  minutes_spent), `quit_rewards`, `quit_screen_logs`
  (UNIQUE quit_id+day_epoch). `applyV5Schema`, `hasV5Schema`,
  `deleteAllLocalData` extended.
- `app/lib/features/quit/quit_repository.dart` (1,023 lines) — models
  (QuitHabit/QuitEvent/QuitReward/ScreenLog/QuitStats), CRUD with
  cascade soft-delete, events, stats, trigger summary, rewards,
  screen logs (same-day re-log replaces), `quitCoachInputs`,
  `weeklyQuitCounts`, `ensureQuitTemplates` (3 templates, once:
  «پورن»، «خودارضایی»، «موبایل و سوشیال‌مدیا» — screen cap 60,
  zero cost/time, neutral display names «عادت ۱/۲/۳»), PIN
  (set/clear/verify, 5 wrong → 5-min lock), discreet (default ON),
  `deleteAllQuitData` (hard delete + clears PIN/seed flag).
- `app/lib/features/quit/quit_controller.dart` (258 lines) —
  `QuitState` (stats, discreet, hasPin, unlocked, lockRemaining,
  triggerSummaries, screenTotals), `quitControllerProvider`,
  `selectedQuitSectionProvider`, neutral `dashboardLine` (count only).
- `app/lib/features/quit/quit_page.dart` (572 lines) — 3 segments
  (ترک‌ها / مصرف صفحه / آمار), PIN lock screen, quit cards with
  milestone progress, screen-log forms, stats with trigger summary.
- `app/lib/features/quit/quit_detail_page.dart` (517 lines) — live 1s
  timer, current/best streak, money/time saved (hidden when zero or
  discreet), milestone chips, reasons, rewards with progress + «خریدم»,
  events list.
- `app/lib/features/quit/quit_editor_sheet.dart` (316 lines) — title,
  type, start-date picker, cost/minutes/cap, reasons, replacement
  habit/path dropdowns.
- `app/lib/features/quit/slip_sheet.dart` (214 lines) — date/time,
  trigger dropdown (fixed 8-item list), mood 1–5, lesson,
  money/minutes spent.

### 4-ب — Journal, triggers, rewards, privacy (polish included)
- Slip resets the current streak counter but KEEPS history, lessons,
  total progress and personal best (non-shaming; «progress, not
  perfection»).
- Trigger-pattern summary from real slips only (≥3 slips, else honest
  «داده کافی نیست»); night-slip count (22:00–06:00) + average mood.
- Rewards funded by real savings with progress %; «خریدم» marks bought.
- PIN lock: off by default, set/change/remove in Settings; salted
  iterated hash, never the PIN itself; 5 wrong attempts → 5-min lock.
- Discreet mode: ON by default — neutral display names, no habit name
  at a glance, dashboard shows a neutral counter only.
- Full «delete all quit data» path in Settings (two-step confirm,
  hard delete).

### 4-ج — Screen time, urge tools, coach
- Manual screen-time logging per day (phone/social minutes, opens);
  per-day cap per habit; over-cap day count.
- `app/lib/features/quit/urge_page.dart` (140 lines) — 60s breathing
  4-4-4 + «به‌جاش…» → replacement habit (tab 3) or learning path
  (tab 5) + «وسوسه گذشت — ثبت پیروزی».
- 4 new central-coach rules (`core/coach/rules.dart`,
  `evaluateQuitCoachRules`, each with an evidence line, neutral names):
  slip <48h → gentle recovery; milestone reached <24h → celebration;
  urge today → breathing win / 3 consecutive urge days → replacement
  habit/path or ask for one; screen minutes over cap.
  `core/coach/coach_models.dart` (`CoachAction.openQuit`,
  `CoachQuitInput`, `CoachData.quits`), `core/coach/weekly_report.dart`
  (optional quit params), `features/coach/coach_controller.dart`
  (loads quit inputs + weekly counts), `coach_page.dart` +
  `specialists_section.dart` (openQuit → tab 6), weekly report shows
  quit rows only when >0.

### Wiring
- `app_shell.dart` — 8th tab «ترک عادت» at index 6 (shield icon);
  Settings moves to index 7.
- `features/settings/settings_page.dart` — quit privacy card (discreet
  toggle, PIN set/change/remove, delete-all quit data).
- `features/home/home_page.dart` — `_QuitSummaryCard` (neutral only:
  «N عادت در حال ترک — طولانی‌ترین رکورد: X روز», no names, hidden
  when no quits, tap → tab 6).
- `fa_strings.dart` — all quit strings + version
  «۰٫۵٫۰ — ماژول ترک عادت»; `pubspec.yaml` version `0.5.0+5`.

## 2. Tests
- `test/quit_logic_test.dart` (283 lines, 30 tests) — streaks (incl.
  slip reset + personal best), money/time formulas (incl. zero-cost
  edge), milestone schedule, formatting, triggers, screen totals, PIN.
- `test/quit_repository_test.dart` (434 lines, 21 tests) — v5 schema,
  CRUD + cascade, stats, rewards, screen logs, templates-once, PIN
  lockout, delete-all, weekly counts, coach inputs.
- `test/quit_rules_test.dart` (279 lines, 16 tests) — 4 coach rules:
  trigger / non-trigger / boundary.
- **Quit scope: 82/82 PASS this run** (2026-11-12 ~13:35 Tehran:
  30 + 21 + 16 + 15 replacement tests, run as one command, exit 0).
  Full suite: **322/322 PASS** (same run; total is 322, not the
  312 in earlier notes — the nav combo added 10 `nav_model_test`
  cases after the 312 count). The `quit_rules_test` failure from the
  12:35 run (305/307) is GONE — the test now checks the title and
  the title matches, as predicted. The `learning_test` bestScore
  flake also passed this time.
- **Re-verified 2026-11-12 ~16:12–16:35 (retry cron): quit scope
  still 82/82 PASS** (isolated run of the 4 quit test files, "All
  tests passed!"). Full suite is now 404 tests: **401/404** — the 3
  failures are all NON-quit (fitness + nutrition stale
  schema-version assertions after Phase A moved the schema to v8,
  and a super_core Drift `num` bug in `goal_repository.dart:119`);
  see §4. The old 322/322 number above is superseded as a full-suite
  figure by the 401/404 run (the suite grew: fitness 54 + super-core
  32 tests added since).
- History: first full run this session failed 93 Drift-dependent
  tests on `Failed to load dynamic library 'libsqlite3.so'` — the
  `libsqlite3.so` dev symlink was missing (only `libsqlite3.so.0`
  existed in `/usr/lib/x86_64-linux-gnu/`; the RESUME's "symlink
  EXISTS" note was stale). Fixed with
  `ln -sf libsqlite3.so.0 /usr/lib/x86_64-linux-gnu/libsqlite3.so`
  (a symlink — a metadata operation, not a content write — so it
  worked even during the EPERM window). Second run: 321/322 — the
  single failure was `app_smoke_test.dart: mobile shell shows five
  groups + subgroup bar`, a RenderFlex overflow of 49px in
  `home_page.dart:333` (the `_todayHabitsCard` header Row). That
  code ALREADY has `Expanded` + `TextOverflow.ellipsis` on the
  title, and the test PASSED in isolation twice and on the next
  full re-run — so the overflow is FLAKY (timing/layout-pass
  dependent, most likely the wide Ahem test font + a transient
  frame), not a persistent defect. NOT a quit-module failure; it
  belongs to the nav-combo verification (`nav-verification-retry`,
  which expects 320/322). Third full run: **322/322, exit 0**.
- The 42/42 plain-dart scratch check (see header) re-exercised the
  same logic functions directly and passed — now superseded by the
  real suite result above.

## 3. Analyzer fixes applied this session
`dart analyze` at ~10:30 found 15 issues; all fixed, re-run clean:
- 10 errors — `Variable.withString/withInt/withReal` reject nullable
  values (`quit_repository.dart` lines 525–526, 556–557, 654–659).
  Fix: `Variable<String>(value)` / `Variable<int>(value)` /
  `Variable<double>(value)` — Drift 2.31.0 `Variable`'s field is `T?`
  even though `T extends Object`, so the generative constructor
  accepts nulls; the `withX` factories do not.
- 1 warning — unused local `longest` in `quit_controller.dart`
  `dashboardLine` — removed.
- 4 infos — `use_build_context_synchronously` in
  `quit_detail_page.dart:412` (guard changed to `context.mounted`);
  deprecated `DropdownButtonFormField value:` → `initialValue:` in
  `quit_editor_sheet.dart` (×2) and `slip_sheet.dart` (×1).
- Re-run clean this run (~13:31, whole app): **No issues found**.

## 4. Environment blockers (NOT the app, NOT the user)
- **Shell-write EPERM** (intermittent VM sandbox failure, same as
  Phases 2–4): shell-spawned processes cannot write files.
  - `flutter` wrapper dies in `update_engine_version.sh` writing
    `engine.stamp`. Worked around by invoking the tool snapshot
    directly: `dart bin/cache/flutter_tools.snapshot …` with
    `FLUTTER_ROOT` set.
  - The tool then failed on missing/empty artifact stamps. Fixed by
    pre-creating stamps via the file tool from `bin/internal/*.version`
    (libimobiledevice, libimobiledeviceglue, libplist, libusbmuxd,
    openssl, ios-deploy, gradle_wrapper, material_fonts, libzip,
    canvaskit) + placeholder executables `idevicescreenshot` /
    `idevicesyslog` / `iproxy` in the (empty-on-Linux) iOS-USB artifact
    dirs so `isUpToDateInner` passes. These are SDK-cache workarounds
    only; no app code touched. NOTE: a failed flutter run TRUNCATES
    the stamp it tried to write — stamps must be re-checked after
    every failed run.
  - A failed `pub get` left `.dart_tool/package_graph.json` EMPTY
    (0 bytes), which then crashed the tool's JSON parse. Reconstructed
    from `pubspec.lock` + `pubspec.yaml` (108 packages, `configVersion`
    1, `roots` `personal_life_os`) via the file tool. No package has a
    native build hook (verified), so the graph's empty dependency edges
    are functionally equivalent.
  - `flutter test --no-pub`: 8/8 retry attempts failed writing
    `build/native_assets/linux/native_assets.json` (the tool writes it
    unconditionally, even with zero native assets).
  - Retry 2026-11-12 ~11:12–11:20 (10 more test attempts + 1 build
    attempt, all failed): NEW DIAGNOSTIC — the block is NOT only the
    Dart process and NOT only time-windowed for the shell. A probe
    script (`/tmp/wtest.dart`, run with the SDK `dart`) failed
    `writeFrom` with EPERM (errno 1) writing to BOTH `/tmp` and the
    project dir, while file *creation* (O_CREAT, 0-byte files)
    succeeds. `node` fails the same way; `cp` of a 574MB SDK copy
    produced all 0-byte files. `python3` *appeared* to write but the
    file stayed 0 bytes (buffered write, flush failed silently at
    exit). Bash's own redirect flipped open/closed second-to-second
    (one probe wrote 6 bytes, the next redirect failed). Crucially,
    in the one attempt where the bash probe succeeded, the
    immediately-following `flutter test` STILL failed on
    `native_assets.json` — so even when the shell's write window is
    open, the Dart VM process cannot write (or the window is shorter
    than the ~200ms tool startup). Root is the user (`whoami` =
    root) and the directories are root-owned and writable — this is
    a sandbox write filter on exec-spawned processes, not a Unix
    permission problem. `dart analyze` still passes (read-only).
    Stamps re-checked after this run: intact
    (`libimobiledevice.stamp`, `engine.stamp` correct).
  - `flutter build web --release --no-web-resources-cdn --no-pub`:
    compiles, then fails writing
    `.dart_tool/flutter_build/<hash>/.filecache`. Retry loop running
    (10 attempts). Retry 2026-11-12 ~11:20: compiled
    `lib/main.dart` in 154ms, then failed on `.filecache` — same
    EPERM.
  - Retry 2026-11-12 ~12:42–12:57: `dart analyze` clean
    again. `flutter test --no-pub`: 9 attempts (1 direct + 8 spaced
    45s apart), ALL failed on `native_assets.json` EPERM; shell-write
    probe 0 bytes every time — no open window at all this run.
    `flutter build web`: 2 attempts — (1) failed first on a
    TRUNCATED `engine.stamp` (a test run had zeroed it at 09:19 UTC;
    the tool then tried to download `engine_stamp.json` with an empty
    version → 404; stamp restored to
    `03531656…` via the file tool, verified 40 bytes); (2) compiled
    `lib/main.dart` in 195ms, then failed on `.filecache` EPERM.
    **NEW — Chrome cannot start:** `chrome-headless-shell` 6/6
    spaced attempts SIGTRAP (exit 133, "Trace/breakpoint trap"),
    `google-chrome` 1/1 SIGTRAP, full `chromium-1248` 1/1 SIGTRAP —
    even with a fresh profile, before any page load. Same failure
    the Phase 4 report saw at 10:10 ("Chrome won't start") and the
    nutrition session saw mid-session ("Chrome died"). Screenshots
    are impossible until Chrome starts again. Server on 8765 had
    also gone stale (process alive, listening, but "Empty reply from
    server" — the same loopback failure Phase 4 saw); killed by exact
    PID 63144 and restarted (new PID 81459), now serving 200 with the
    full 4,098,562-byte `main.dart.js`.
  - Chrome headless shell does NOT start right now: `--version`
    prints 156.0.8078.4, but launching traps (SIGTRAP 133) — see the
    NEW note above. Screenshots are unblocked only when Chrome starts
    again; the web build to serve already exists.
  - **Retry 2026-11-12 ~13:31–14:05 (THIS RUN): the EPERM window
    OPENED.** `dart analyze` clean; `flutter test --no-pub` RAN
    (322/322 — see §2; the first run's 93 failures were the missing
    `libsqlite3.so` symlink, fixed as described in §2);
    `flutter build web` ✓ Built build/web in 128.1s. Stamps
    re-checked after the build: `engine.stamp` intact
    (`03531656…`, 40 bytes), `libimobiledevice.stamp` intact.
    Server on 8765 restarted (PID 35621, HTTP 200,
    `main.dart.js` 4,086,912 bytes). Chrome headless-shell WORKED
    for 8 driver runs (~13:35–14:00 Tehran) then SIGTRAP'd again:
    the 9th launch failed ("CDP: chrome did not start"), and two
    direct launches with a fresh profile trapped immediately
    (exit 133), even with `--disable-dev-shm-usage` (`/dev/shm`
    is 0% used; memory 1,180 MB available — neither is the cause).
    `/opt/meta-chromium/chrome` cannot be used as a substitute
    (refuses headless startup: "Hatch WebGL domain policy is
    required"). The parallel v391 Misan session's Chrome (port
    9222, profile `~/.chrome-profile-v391`) is still running and
    was NOT touched. **EPERM returned ~14:03:** a Python write to
    this report file truncated it to 0 bytes (rebuilt by the same
    run — see the reconstruction note at the top). The filter
    flaps minute-to-minute; treat any shell write as unreliable
    and verify every result by reading back.
  - **NEW — app state does NOT persist across CDP driver runs.**
    Each driver run starts with a FRESH seed: quit-list streak
    «۱ دقیقه» (run A1) → «۰ دقیقه» (run A4, ~15 min later);
    detail timer ۲۱s → ۲۰s → ۲۳s → ۲۵s across runs minutes apart
    (a persisted start would only grow). IndexedDB LevelDB files
    DO exist in `/tmp/cdp-profile-9333` (26 MB profile) and Chrome
    writes them — but the app re-seeds on every launch, so the
    seed flag / DB state is not being restored (suspect the Drift
    sqlite3.wasm + File System/OPFS store, or the seed flag living
    in a non-restored store; NOT proven). Consequence: every
    multi-step flow (log a slip, set a reward, link a replacement)
    must be completed INSIDE ONE driver run; retries start clean.
    Within a run, state works (timer advances live, navigation
    works). The earlier session's 30+ shots show the same pattern
    (their state also showed no slip ever logged).
  - **NEW — replacement-picker button does not respond to CDP taps
    (UNRESOLVED, needs isolation).** 4 attempts, all with no
    visible effect and no console error: detail page mouse click
    (195,617) ×1, touch (195,617) ×1, urge page mouse click
    (195,402) ×1, detail page mouse click with immediate +2.5s
    screenshots ×1. Other taps in the SAME runs work fine: bottom
    nav (سلامتی), quit card → detail, «وسوسه دارم» → urge page.
    The earlier session HAS a working picker screenshot
    (`03-picker-mobile`, old build), so the sheet CAN open via CDP
    taps. The picker button code is straightforward
    (`OutlinedButton.icon` → `showReplacementPicker` →
    `showModalBottomSheet`, `isScrollControlled: true`). NOT yet
    known whether this is a regression in the new build, a CDP
    timing quirk, or a tap-coordinate subtlety. ISOLATION TEST
    OWED (next run, while Chrome is up): tap «لغزش را ثبت کن»
    (also `showModalBottomSheet`, detail page, ~(295,348)) — if the
    slip sheet opens, bottom sheets work and the picker is
    specifically broken; if it does not, bottom sheets are broken
    in this build. Do NOT call it an app bug until that test runs.
    The picker flow is also covered by the 15 replacement tests
    (82/82 PASS), so the logic is verified — only the live tap
    path is unverified.
  - **Retry 2026-11-12 ~14:12–14:47 (THIS RUN): still blocked on both
    fronts, no open window all run.** `dart analyze` clean — BUT only
    via the SDK `dart` binary directly; the first attempt used the
    `flutter_tools.snapshot analyze` path, which runs `pub get` first
    and **truncated `.dart_tool/package_graph.json` to 0 bytes**
    (EPERM) — self-inflicted, ~14:12. `flutter pub get --offline`
    then failed 8/8 spaced attempts to regenerate it (same EPERM).
    Recovery (no pub needed): generator `/tmp/gen-graph.py` reads
    `pubspec.lock` + `.dart_tool/package_config.json` + each
    package's `pubspec.yaml` and prints the graph JSON to stdout
    (read-only); the JSON was written with the FILE tool (14,525
    bytes, compact). Validated: 108 packages, all dependencies and
    devDependencies resolve, root deps correct, `shared_preferences`
    → `shared_preferences_web` → `flutter_web_plugins` chain intact.
    Parser check in hooks_runner 0.21.0
    (`PackageGraph.fromPackageGraphJson`): only `dependencies` per
    package are used (+ root devDeps when included), no resolution
    validation — so this graph is safe for `flutter test` and for a
    future web build's plugin registrant. This is NOT the empty-edge
    hand-write the AGENTS.md lesson forbids (that one broke plugin
    discovery); when the EPERM window opens, re-run
    `flutter pub get --offline` to let pub regenerate the canonical
    graph. With the graph restored, `flutter test --no-pub` got past
    the parse error and failed at the known point — 8/8 spaced
    attempts on `build/native_assets/linux/native_assets.json`
    EPERM. Source check: `testCompilerBuildNativeAssets` skips the
    native-assets step only if `buildInfo.buildNativeAssets` is
    false, and that flag has NO CLI switch on `flutter test`
    (defaults true); `installCodeAssets` then writes
    `native_assets.json` UNCONDITIONALLY (no content-equality
    check), so pre-creating the file cannot help — only an open
    EPERM window lets tests run. `native_assets.json` is 0 bytes
    again (truncated by failed runs). Stamps intact;
    `libsqlite3.so` symlink exists. Server: stale PID 38824 killed
    by exact PID, restarted (background exec session) — HTTP 200,
    main.dart.js 4,086,912 bytes; `nohup ... &` inside an exec call
    dies when the call ends, use a background exec session instead.
    Chrome: direct launches ~14:15/~14:40/~14:47 + driver probe ALL
    SIGTRAP 133 — screenshots still blocked. Urge screenshot
    `/tmp/qt-a6-urge.png` re-verified personally (breathing timer
    «نگه دار» ۵۵, no defects; shows NO linked replacement — the
    «به‌جاش…» state still unverified); `cp` to the verification dir
    failed (EPERM; 0-byte file removed). Shell-write probe still
    EPERM at ~14:47. Cron stays; next run ~15:12.
  - **Retry 2026-11-12 ~15:12–15:20 (THIS RUN): still blocked on both
    fronts, no open window all run.** `dart analyze` clean (SDK `dart`
    directly, whole app). `flutter test --no-pub`: direct attempt +
    8/8 spaced attempts (~15:12–15:19, 45s apart), ALL failed at the
    known point — `build/native_assets/linux/native_assets.json` EPERM.
    Shell-write probe 0 bytes at ~15:19. `native_assets.json` 0 bytes
    again (truncated by failed runs). Stamps intact after the loop
    (`engine.stamp` 03531656…, `libimobiledevice.stamp` intact);
    `package_graph.json` still parses (108 packages); `libsqlite3.so`
    symlink exists. `flutter build web` NOT re-run — no code changed
    since the 13:36 build; build/web current (4,086,912-byte
    `main.dart.js`). Chrome: direct `google-chrome --headless=new`
    launch with a fresh profile trapped instantly (exit 133, ~15:13)
    — screenshots still blocked. Server 8765 DOWN (curl 000); not
    restarted — no CDP work possible while Chrome traps; restart
    before any CDP work next run. No NEW blocker. Cron stays; next
    run ~15:42.
  - **Retry 2026-11-12 ~16:12–16:35 (THIS RUN): EPERM window OPENED
    ~16:13–16:30 — tests + build RAN, then Chrome died and EPERM
    returned.** `dart analyze` clean (SDK `dart` directly, whole
    app). `flutter test --no-pub` (snapshot direct): full suite
    **401/404** on the second run (first run 399/404 — 2 flaky
    super_core milestone tests differ between runs). The 3 failures
    are ALL outside the quit scope and identical to the fitness
    cron's 15:39 finding: (1) `fitness_repository_test.dart`
    schema-v7 migration assertion (expects 7, actual 8); (2)
    `nutrition_test.dart` v6 migration assertion (expects 6,
    actual 8) — both stale version assertions since Phase A moved
    the schema to v8; (3) `super_core_test.dart` UserContextBuilder
    (Drift "Could not find a matching SQL type for num" in
    `goal_repository.dart:119` `_milestoneFromRow`). Quit scope
    isolated: **82/82 PASS** ("All tests passed!"). These 3 are NOT
    fixed by this cron — they belong to the super-app Phase 0/A
    verification and the fitness cron; MEMORY records the user
    decision on who fixes them as pending. `flutter build web
    --release --no-web-resources-cdn --no-pub`: **✓ Built build/web**
    (~16:20, 160.2s, `main.dart.js` 4,380,906 bytes — includes
    fitness 6-الف + Phase A super core). Stamps intact after the
    build. Server: stale PID 63653 (listening, "Empty reply") killed
    by exact PID; restarted, HTTP 200 serving the NEW build. NOTE:
    a background-exec server start failed once (exit 1, empty log —
    EPERM on the stdout write); the running instance was started
    with `(python3 ... &)` and may die when this run ends — restart
    before any CDP work next run. Chrome headless-shell WORKED for
    5 driver runs (~16:22–16:26) then SIGTRAP 133 came back ~16:30:
    direct headless-shell + google-chrome remote-debugging launches
    trap instantly; `--single-process` gives "Illegal instruction".
    A parallel super-app verification chrome (PID 63819, port 9333,
    profile `verification/super-app/.cdp-sa-profile`, since 12:54)
    is still alive and was NOT touched — use a different port
    (9340+) for quit runs. Screenshots on the NEW build, personally
    reviewed PASS: quit list (3 template quits, discreet names,
    segments) + quit detail with LIVE timer (۲۴ ثانیه → ۲۷ ثانیه
    ~3s later). **Picker isolation test DONE: bottom sheets do NOT
    open from CDP mouse taps in this build.** Tap «لغزش را ثبت کن»
    (295,418, also `showModalBottomSheet`) — no effect, detail
    unchanged; picker tap (195,617) also no effect (5th failed
    attempt across runs). Since BOTH sheet buttons fail while
    nav/quit-card taps work in the same runs, it is sheet-wide, not
    picker-specific — but NOT yet proven whether a build regression
    or a CDP dispatch quirk (the old build HAS working picker/slip
    shots, and one run this session showed even a nav tap silently
    missing). Touch taps (`--do touch:`) NOT tested — Chrome died
    before that run; try them first next run while Chrome is up.
    **SELF-INFLICTED ~16:32:** `cp` of the two new-build shots into
    the verification dir hit the returned EPERM and truncated the
    existing `01-quit-list-mobile.png` and
    `02-quit-detail-mobile.png` (13:44/13:47 shots) to 0 bytes; the
    0-byte files were removed immediately. Equivalent new-build
    shots from THIS run survive in /tmp: `qt-b2-health.png`
    (40,218 B, quit list), `qt-b3-detail-a.png` (54,227 B, detail
    ۲۴s), `qt-b3-detail-b.png` (54,256 B, detail ۲۷s),
    `qt-b4b-picker.png` (55,541 B, picker-button no-op state),
    `qt-b5-slip.png` (55,652 B, slip-button no-op state). NEXT RUN:
    copy them to `verification/quit-tracker/` ONLY after a
    shell-write probe succeeds, verifying sizes after — NEVER `cp`
    blind during EPERM. **EPERM returned ~16:31** (probe: `date:
    write error: Operation not permitted`). Cron stays; next run
    ~16:42.
  - **Retry 2026-11-12 ~16:42–16:50 (THIS RUN): still blocked on both
    fronts, no open window all run.** `dart analyze` clean (SDK `dart`
    directly, whole app). `flutter test --no-pub`: direct attempt +
    8/8 spaced attempts (~16:43–16:49, 45s apart), ALL failed at the
    known point — `build/native_assets/linux/native_assets.json` EPERM.
    Shell-write probe 0 bytes at run start. `native_assets.json` 0
    bytes again (truncated by failed runs). Stamps intact after the
    loop (`engine.stamp` 03531656…, `libimobiledevice.stamp` intact);
    `package_graph.json` still parses (108 packages); `libsqlite3.so`
    symlink exists. `flutter build web` NOT re-run — no code changed
    since the 16:20 build; build/web current (4,380,906-byte
    `main.dart.js`). Server 8765 UP and serving the NEW build (PID
    69202, HTTP 200, verified this run). Chrome: remote-debugging
    launch with a fresh profile trapped instantly (SIGTRAP 133) —
    screenshots still blocked. (A `--dump-dom` probe printed nothing;
    its exit 0 was `head`'s, not Chrome's — not a working launch.)
    The /tmp new-build shots from the 16:12 run still survive
    (qt-b2/b3/b4b/b5) but were NOT copied into the verification dir
    (EPERM active — copy only after a successful write probe).
    **`/tmp/qt-a6-urge.png` is GONE** (the ~14:0x new-build urge shot
    with the live breathing timer) — /tmp cleanup removed it, so the
    only new-build urge shot is lost; retake when Chrome works. No
    NEW blocker. Cron stays; next run ~17:12.
  - **Retry 2026-11-12 ~17:12–17:19 (THIS RUN): still blocked on both
    fronts, no open window all run.** `dart analyze` clean (SDK `dart`
    directly, whole app). `flutter test --no-pub`: direct attempt +
    8/8 spaced attempts (~17:13–17:19, 45s apart), ALL failed at the
    known point — `build/native_assets/linux/native_assets.json` EPERM.
    Shell-write probe 0 bytes at run start and at run end.
    `native_assets.json` 0 bytes again (truncated by failed runs).
    Stamps intact after the loop (`engine.stamp` 03531656…,
    `libimobiledevice.stamp` intact); `package_graph.json` still
    parses (14,525 bytes, 108 packages); `libsqlite3.so` symlink
    exists. `flutter build web` NOT re-run — no code changed since
    the 16:20 build; build/web current (4,380,906-byte `main.dart.js`).
    Server 8765 DOWN (curl 000, ~17:12); not restarted — no CDP work
    possible while Chrome traps; restart before any CDP work next
    run. Chrome: direct `google-chrome --headless=new`
    remote-debugging launch with a fresh profile trapped instantly
    (exit 133, "Trace/breakpoint trap", ~17:13) — screenshots still
    blocked. (A `--dump-dom` probe printed nothing; its exit 0 was
    `head`'s, not Chrome's — not a working launch.) The /tmp
    new-build shots from the 16:12 run still survive (qt-b2/b3/b4b/b5,
    sizes verified this run) but were NOT copied into the verification
    dir (EPERM active — copy only after a successful write probe).
    No NEW blocker. Cron stays; next run ~17:42.

## 5. What was NOT built (per plan)
- Automatic UsageStats screen-time tracking (manual logging only).
- Content blocking, community features, cloud backup (backup stays
  Phase 5).
- No migration from Quitzilla (no start dates were given); fresh
  start dates, editable per habit.
- No cost/time numbers invented: money/time saved stay hidden/zero
  until the user enters real per-day numbers.

## 6. Known limits
- Real notification firing on a device still untested (needs his
  A52s/Windows) — same as Phases 2–3.
- The `flutter test` + web build in §2 are now VERIFIED this run;
  the screenshots in §4 are the only unverified parts; everything
  else in this report is code-complete, analyze-clean, tested and
  built.
- SDK-cache workarounds in §4 (stamps, placeholder iOS binaries,
  reconstructed package_graph.json) live outside the app; a fresh
  Flutter SDK or a VM swap may require re-applying them. The
  reconstructed `package_graph.json` will be overwritten by the next
  successful `flutter pub get` — that is expected and harmless.
- The `libsqlite3.so` symlink fix (§2) lives in the system lib dir;
  a VM replacement wipes it — re-apply with
  `ln -sf libsqlite3.so.0 /usr/lib/x86_64-linux-gnu/libsqlite3.so`
  if Drift tests fail to load the library again.

## 7. Next steps (in order)
1. Auto-retry cron **`quit-tracker-verification-retry`** (every 30m,
   goal-owned by Personal Life OS) retries the pipeline and removes
   itself on full success; handoff: `verification/quit-tracker/RESUME.md`.
   What is DONE and must NOT be redone: `dart analyze` clean,
   `flutter test` 322/322 (quit 82/82), `flutter build web` ✓
   (build/web current, 4,086,912-byte `main.dart.js`, includes nav
   combo + nutrition polish). What is OWED — screenshots only
   (mobile 390×844 + desktop 1280×800), all seeded with REAL taps
   INSIDE ONE driver run each (state does not persist across runs,
   §4): replacement picker (catalog) + quit detail with replacement
   card + streak + quick check-in + urge page with «به‌جاش…» (pick
   «کتاب خواندن» for عادت ۱, check it in once) — RETAKE on the new
   build (the old-build shots 03/04/05/06b stand but are stale);
   slip sheet OPEN + a logged slip (need ≥3 slips for the trigger
   summary); rewards defined; settings privacy (PIN/discreet);
   screen-time log tab; stats trigger summary; coach suggestion
   using quit data; custom-quit editor (add a custom quit via the
   picker); ALL desktop shots. FIRST run the picker-isolation test
   (§4: tap «لغزش را ثبت کن» ~(295,348)) — its result decides
   whether the picker tap failure is sheet-wide or picker-specific.
   Already verified on the new build (do NOT retake unless the build
   changes): 01 quit list, 02 detail + live timer, urge page with
   live 60s timer. Save to `verification/quit-tracker/`.
   NOTE: Chrome SIGTRAP 133 is back (~14:05); if it persists,
   screenshots stay blocked even though tests + build are done.
   Server on 8765 (PID 35621) may die when this run ends — restart
   with `python3 -u tools/serve-web.py 8765` before any CDP work.
2. Update this report's status header + §2/§4 with the real numbers
   and screenshot verdicts; remove the retry cron on full success.
3. Only after visual verification: Phase 5/6 need his go-ahead; the
   7 audit questions are still unanswered.

## 8. Replacement good habits — «عادت بد را با عادت خوب جایگزین کن» (added 2026-11-12 ~11:40)

User requirement (10:46): (1) add his own quit habits himself,
unlimited; (2) every bad habit must be replaceable with a GOOD
habit, so quitting becomes building the good habit instead.

### What was built
- **Custom quit habits, unlimited (requirement 1 — verified in
  code, not assumed):** no count cap anywhere — `createQuit` has no
  limit and the editor accepts any title/type/start date/cost/time.
  Test creates 5 arbitrary quits («قهوه»، «شب‌بیداری»، …) and lists
  all 5. (Quitzilla's free cap of 2 does not exist here.)
- **Good-habit catalog (12 presets, Persian):** کتاب خواندن،
  مدیتیشن، ورزش، پیاده‌روی، نوشتن ژورنال، یادگیری ژاپنی با دولینگو،
  دوش آب سرد، خواب منظم، نوشیدن آب، حرکات کششی، آشپزی سالم، تماس
  با دوست — each with a neutral Material icon key and a sensible
  suggested weekly target (2–7 days). The catalog is a picker, not
  a claim: every item is editable after picking. Plus «عادت خوب
  خودم» (custom name + target 1–7).
- **Linking flow:** `replacement_picker_sheet.dart` (catalog / my
  habits / custom) is reachable from the quit editor AND the quit
  detail page. `ReplacementLinker.link()` resolves the choice:
  existing → links as-is; catalog/custom → creates a REAL positive
  habit in the existing habits system (daily check-in + streak)
  and links it via `replacement_habit_id`. The quit detail page
  shows the replacement card (title, current streak, this-week
  progress, quick «انجامش دادم» check-in, change/unlink). The urge
  page's «به‌جاش…» checks in the linked good habit (or opens the
  picker when none is linked); a linked learning path still opens
  the learning tab as before.
- **Safety:** unlinking never deletes the positive habit; deleting
  a quit never deletes its replacement habit (deleteQuit touches
  quit tables only); deleting a positive habit never deletes its
  quit (the link dangles and the detail/urge pages offer to pick
  again). All covered by tests.
- **Discreet mode:** the replacement card shows only the good
  habit (title + streak) — never the quit's real name.

### Files
- `app/lib/core/quit/replacement_catalog.dart` — 12 presets +
  `ReplacementChoice` (existing/catalog/custom) + validation.
  Pure Dart, no Flutter import.
- `app/lib/features/quit/replacement_linker.dart` — resolve + link
  + unlink, with the safety rules above.
- `app/lib/features/quit/replacement_picker_sheet.dart` — picker UI
  (catalog + my habits + custom).
- `app/lib/features/quit/quit_controller.dart` — `setReplacement`,
  `createQuitWithReplacement`, `checkInReplacement`.
- `app/lib/features/quit/quit_detail_page.dart` — replacement card.
- `app/lib/features/quit/quit_editor_sheet.dart` — picker button
  replaces the old replacement-habit dropdown.
- `app/lib/features/quit/urge_page.dart` — «به‌جاش…» checks in the
  linked good habit.
- `app/test/replacement_habits_test.dart` — 15 new tests.

### Database decision (documented)
No migration and no new table: the catalog is static code, custom
good habits are normal rows in `habits`, and the link uses the
existing `replacement_habit_id` column. Schema stays v5; app
version bumped to 0.5.1+6.

### Verification (this feature)
- Full `dart analyze`: **No issues found** (whole app, ~11:40;
  re-run clean this run ~13:31).
- Plain-dart catalog check (`/tmp/replacement_check.dart`,
  12 presets + lookups + choices + validation): **ALL PASSED**.
- `flutter test` (15 new tests): **PASS this run** — part of the
  322/322 full suite (quit scope 82/82, §2).
- Web build + screenshots: build **OK this run** (✓ Built build/web).
  Screenshots of the picker/card/check-in/urge «به‌جاش…» on the NEW
  build are still OWED — the old-build shots (03/04/05/06b) stand
  but are stale, and the picker button did not respond to CDP taps
  this run (§4 — isolation test owed). Left to the retry cron.
