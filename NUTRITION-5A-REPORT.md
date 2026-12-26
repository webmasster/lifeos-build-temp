# Nutrition Core — sub-phase 5-الف — Report

**Date:** 2026-11-12 (Asia/Tehran) · **App version:** 0.6.1+8 (polish) — verified build is 0.7.0+9 (includes the nav-combo change, see §2 note) · **DB schema:** v6
**Status:** FULLY VERIFIED — 2026-11-12 ~13:55 Tehran (see §2/§3). All 19 screenshots
personally checked; analyze clean; nutrition 59/59; full suite 322/322. Nothing owed
except the real-device typing check (§5).

## 1. What was built (5-الف only, per REVIEW.md §7)

### Food database (seeded, local-only)
- `app/lib/core/nutrition/seed_foods.dart` — **329 foods**, unique after fix (§4.4),
  Iranian + international staples, per-100g kcal/protein/carbs/fat (+ optional fiber,
  sodium, piece grams). Source labelled per food: `USDA` where measured, `تخمینی`
  where estimated — never presented as measured fact.
- `app/lib/core/nutrition/nutrition_logic.dart` — true API: `portionMacros`,
  `aggregatePortions`, `DailyTotals`, `weightMovingAverage`,
  `weeklyWeightChange`, `waterProgress`, `normalizePersian` (ZWNJ/space-insensitive,
  ي/ك → ی/ک), `foodMatchesQuery`, validators (`validateFoodName`,
  `validatePer100g`, `validateAmountGrams`, `validateWeightKg`,
  `validateWaterMl`), `parseFaDouble`/`parseFaInt` (Persian digits + ٬),
  `foodCategories` (13), `mealNames` (صبحانه/ناهار/شام/میان‌وعده/نوشیدنی),
  `iranianUnits` (قاشق غذاخوری 15g, قاشق چای‌خوری 5g, کفگیر 120g, بشقاب 250g,
  لیوان 240g, عدد = piece grams; labelled «تقریبی» in UI).

### Repository + migration
- `app/lib/features/nutrition/nutrition_repository.dart` — `Food`, `FoodLog`
  (snapshot name kept when a custom food is deleted), `WeightLog`, `WaterLog`,
  `NutritionTargets`; `ensureSeedFoods()` (idempotent, flag
  `nutrition_foods_seeded`), `searchFoods`, `addCustomFood`, `deleteFood`
  (custom only), `logFood`, `dailyTotals`, `deleteLog`, `logWeight`
  (same-day re-log replaces), `weightTrend`, `addWater`, `waterToday`,
  `targets()` / `setTargets` (null deletes a target), `deleteAllNutritionData`.
  `defaultWaterTargetMl = 2000` — shown in UI as a labelled adjustable suggestion.
- `app/lib/data/database/app_database.dart` — schema **v5→v6**: `applyV6Schema()`
  (foods with `name_fa`/`name_en`, food_logs WITHOUT `updated_at`, weight_logs
  with UNIQUE(day_epoch), water_logs), `onUpgrade from < 6`, `ensureReady`,
  `hasV6Schema()`, `deleteAllLocalData` clears the 4 new tables. Non-destructive,
  idempotent, never wipes user data.

### UI (9th tab «تغذیه», index 7, before Settings)
- `app/lib/features/nutrition/nutrition_controller.dart` — `NutritionController`
  (StateNotifier), `NutritionState` (+ progress helpers),
  `selectedNutritionSectionProvider` (0 = today, 1 = weight & water).
- `app/lib/features/nutrition/nutrition_page.dart` — safety-note card (§0, always
  visible), SegmentedButton (امروز / وزن و آب), totals card (kcal + progress vs
  manual target, or honest "no target" note; macro rows), meals grouped in
  `mealNames` order with per-meal kcal, log rows with «تخمینی»/«سفارشی» chips +
  delete confirm, weight card (latest, 7-day trend average, weekly change),
  water card (today ml + progress vs target + labelled 2,000 ml default note),
  manual targets editor (5 fields, empty = clear).
- `app/lib/features/nutrition/food_log_sheet.dart` — Persian search → select →
  grams field + Iranian-unit chips (incl. «عدد» when food has pieceGrams;
  conversions labelled «تقریبی» with count stepper) → meal ChoiceChips →
  Jalali date + time pickers (default now) → save. Amount REQUIRED.
- `app/lib/features/nutrition/custom_food_sheet.dart` — custom food editor
  (name + category dropdown + per-100g kcal/protein/carbs/fat + optional
  fiber/piece grams), validated with `validateFoodName` + `validatePer100g`.
- `app/lib/features/home/home_page.dart` — `_NutritionSummaryCard` (today's real
  kcal + water ml, or honest «امروز هنوز غذایی ثبت نشده است.»; taps to tab 7).
- `app/lib/core/l10n/fa_strings.dart` — ~50 nutrition strings.
- `app/lib/app_shell.dart` — 9th tab; NavigationRail wrapped in
  `SingleChildScrollView` + `IntrinsicHeight` (9 destinations overflowed the
  rail by 40px at 800×600 — fixed, smoke test passes).
- `app/pubspec.yaml` — version `0.6.0+7`.

### Tests
- `app/test/nutrition_test.dart` — **54 tests**: portion math 7, daily totals 5,
  weight moving average 6, water 3, Persian search 6, validators 8, Iranian
  units 2, seed DB 5, repository + migration v6 12.
- `app/test/app_smoke_test.dart` — "nine tabs" + expectations for 'ترک عادت'
  and 'تغذیه'.

## 2. Verification numbers (all actually run)

| Check | Result | When |
|---|---|---|
| `flutter analyze --no-pub` | **No issues found!** | 2026-11-12 ~13:44 Tehran (fresh re-run) |
| `flutter test test/nutrition_test.dart` | **59/59 PASS** (54 + 5 polish `defaultMealForTime` tests) | 2026-11-12 ~13:45 Tehran |
| Full suite (`-j 1`, expanded) | **322/322 PASS** | 2026-11-12 ~13:46 Tehran |
| `flutter build web --release --no-web-resources-cdn --no-pub` | **✓ Built build/web** (4,086,912-byte main.dart.js; clean rebuild after polish + nav combo) | 2026-11-12 ~13:48 Tehran |
| `web_plugin_registrant.dart` | `SharedPreferencesPlugin.registerWith` present | 2026-11-12 ~13:48 Tehran |
| Zero `Gradient` in lib | holds | 2026-11-12 ~13:48 Tehran |

**Full-suite note (322 vs the earlier 305/307):** the suite grew by 17 tests since
the last run — 5 polish tests + 12 nav-combo tests (`nav_model_test.dart`) — so
322 = 305 + 17. The 2 previously-documented failures **both passed in this run**:
the learning `bestScore` flake passed (it is order-dependent, passed 1/3 runs
before), and `quit_slip (rule 1)` passes — the test checks the rule *title*,
which contains 'لغزش بخشی از مسیر است' (the report's earlier §2 wording said
"message"; the title is what the test asserts). No code was changed by this
verification run to make either pass. **Note on the verified build:** the web
build verified here is 0.7.0+9, which includes the 13:05 navigation-combo change
on top of the 0.6.1+8 polish — the nutrition code itself is unchanged since the
polish; the screenshots below show the new 5-group nav as a side effect.

**Full-suite failures (2, both pre-existing, both outside Nutrition, left unfixed
deliberately):**
1. `learning_test.dart` "quiz attempts and report card": `bestScore` expected 3,
   actual 2. Flaky — passed 1/3 identical single-test runs; fresh in-memory DB
   per test; `recordAttempt`/`reportCard` logic reads correct; no nutrition code
   involved.
2. `quit_rules_test.dart` "quit_slip (rule 1)": test expects the message to
   contain 'لغزش بخشی از مسیر است'; code message is 'برای «عادت ۱» لغزشی ثبت
   شده. ژورنال آن را کامل کن و یک قدم کوچک بردار — تایمر از نو شروع شده و
   رکوردت حفظ شده است.' Code-vs-test copy conflict — needs a user-facing copy
   decision, not a silent guess.

Multi-file/parallel runs show additional order-dependent failures that pass alone
(quit "slip resets streak", "discreet mode ON by default", learning "report card
honest on empty path", tasks CRUD) — failure set varies run to run; none involve
nutrition code. Use `--reporter expanded` for failure lists (compact `\r`
attribution is unreliable).

**Earlier numbers (superseded by the fresh run above):** analyze clean ~09:05 UTC;
nutrition 54/54 ~12:00 Tehran; full suite 305/307 ~12:35 Tehran; first web build
4,098,562-byte main.dart.js ~08:31 UTC. The EPERM block that prevented the
12:48 re-run cleared by 13:43 (shell writes + Chrome both verified working at
run start); the retry cron re-ran everything above.

## 3. Screenshot verdicts (all personally looked at; 01–15 mobile 390×844, 16–17 desktop 1280×800)

Saved in `~/workspace/personal-life-os/verification/nutrition-5a/`
(profile `.cdp-profile` — seeded via real taps: 1 food log, 250 ml water).

| Shot | What it shows | Verdict |
|---|---|---|
| 01-home-mobile.png | Home: «صبح بخیر», «پنجشنبه، ۲۱ آبان ۱۴۰۵ / November 12, 2026», 9 tabs in nav | PASS. Note: with 9 tabs the nav labels wrap to 2 lines («تنظیمات» splits as «تنظیما/ت») — cosmetic, legible. |
| 02-nutrition-mobile.png | Nutrition tab: §0 safety note, امروز/وزن و آب segments, totals card «۰ کیلوکالری», «غذا در پایگاه: ۳۲۹», honest empty state + «ثبت غذا» | PASS |
| 03d-fab.png | Food-log sheet via FAB: search field, food list (آب ۰، آب سیب طبیعی ۴۶، آب لیمو ۲۲ • تخمینی، آب نارگیل ۱۹ kcal/100g), «غذای سفارشی» | PASS |
| 03f-log-button.png | Same sheet via «ثبت غذا» button | PASS (earlier misses were my aim, ~40px high — not an app bug) |
| 04 (shot) | Entry form for «آب»: per-100g detail + «منبع: USDA», مقدار field, unit chips, meal chips (ناهار default), date «۲۱ آبان ۱۴۰۵» + time pickers, «ذخیره» | PASS |
| 05-apple-juice-form.png | Form for «آب لیمو» (22 kcal, تخمینی): ۰٫۴ پروتئین، ۷ کربوهیدرات، ۰٫۲ چربی /100g | PASS |
| 06a-after-chip.png | «قاشق غذاخوری» chip → amount «۱۵», «تقریبی: ۱ قاشق غذاخوری ≈ ۱۵ گرم» + − ۱ + stepper | PASS — approximate label present |
| 06-today-logged.png | **End-to-end log, real taps:** «کالری امروز ۳٫۳ کیلوکالری» (22×0.15 exact), پروتئین ۰٫۱ / کربوهیدرات ۱٫۱ / چربی ۰٫۰ g, ناهار card with «آب لیمو، ۱۵ گرم • ۰۸:۴۶», «تخمینی» chip, delete icon | **PASS** |
| 07c-y215.png | Weight/water section: وزن «هنوز وزنی ثبت نشده است.» + «ثبت وزن»; آب «۰ از ۲۰۰۰ میلی‌لیتر», «هدف پیش‌فرض ۲٬۰۰۰ میلی‌لیتر است؛ می‌توانی آن را تغییر دهی.»; manual-targets card below | PASS |
| 08-water-dialog.png | Water dialog: «۱+ لیوان (۲۵۰ میلی‌لیتر)» quick button, مقدار field pre-filled ۲۵۰, لغو/ذخیره | PASS |
| 09-water-logged.png | «آب امروز: ۲۵۰ میلی‌لیتر», «۲۵۰ از ۲۰۰۰ میلی‌لیتر», progress bar ~12% | **PASS** (persisted across runs) |
| 10c-custom-food.png | Custom-food editor: «غذای سفارشی جدید», name, دسته dropdown («نان و برنج»), per-100g kcal/protein/carbs/fat, optional fiber + piece weight, «ذخیره» | PASS (render only — values not typed, see §5) |
| 11g-b.png | Weight dialog: «ثبت وزن», «وزن (کیلوگرم)» field, لغو/ذخیره | PASS (render only — kg not typed, see §5) |
| 12-delete-dialog.png | Delete confirm: «این ثبت حذف شود؟ / این ثبت غذا از امروز حذف می‌شود.» + حذف/لغو | PASS |
| 13b-after-delete.png | **Delete verified:** totals back to «۰ کیلوکالری», macros ۰, empty state restored | **PASS** |
| 14-targets-editor.png | Scrolled weight/water: water ۲۵۰ ml persisted; manual-targets editor — 5 empty fields (کالری/پروتئین/کربوهیدرات/چربی/آب روزانه) + «ذخیره» | PASS |
| 15-home-nutrition-card.png | Mobile home, scrolled: «تغذیه امروز» card — «امروز هنوز غذایی ثبت نشده است.» + «آب امروز: ۲۵۰ / ۲۰۰۰ میلی‌لیتر» (real seeded water). New 5-group nav (امروز/کارها/رشد/سلامتی/تنظیمات), every label on ONE line — the 10sp polish fix visible; subgroup bar «خانه/تقویم». | **PASS** |
| 16-nutrition-desktop.png | Desktop nutrition tab: §0 safety note, امروز/وزن و آب segments, totals «۰ کیلوکالری» + «غذا در پایگاه: ۳۲۹», honest empty state + «ثبت غذا» button, sidebar تغذیه selected. | **PASS** |
| 17-home-desktop.png | Desktop home scrolled to bottom: «تغذیه امروز» card with the same real water figure; grouped sidebar (سلامتی expanded: ترک عادت، تغذیه). | **PASS** |

**Stale service-worker catch (verification finding, 2026-11-12 ~13:50):** the first
attempt at shot 15 showed the OLD 9-tab nav with the split «تنظیما/ت» label — the
seeded `.cdp-profile`'s service worker was still serving the 10:13 build. Purged
the profile's SW registration + both Flutter caches
(`flutter-app-manifest`, `flutter-app-cache`) with
`verification/nutrition-5a/cdp-purge-sw.mjs`, reloaded bypassing cache, and
re-took the shot: the new build rendered (5-group nav, one-line labels). The
old-vs-new pair in the same profile is itself visual proof the polish landed.
The scroll driver used is `verification/nutrition-5a/cdp-scroll.mjs` (recreated
this run — `/tmp/cdp-scroll.mjs` had been wiped with /tmp).

Console on every run: only the known harmless Roboto fetch failure
(`ERR_TUNNEL_CONNECTION_FAILED` fonts.gstatic.com — Flutter engine requests
Roboto at runtime; non-fatal; Vazirmatn renders). No app exceptions in any
successful run.

Minor observations (not defects): default meal is ناهار regardless of time of
day (08:45 morning still defaults to lunch) — a time-of-day default would be
a nice polish item; bottom-nav labels wrap to 2 lines with 9 tabs on 390px;
a transient «مربی» tooltip can appear after a long-press tap near the nav.

## 4. Real bugs found + fixed this session

### 4.1 Blank white screen on web — empty plugin registrant (ENVIRONMENT, not app code)
- **Symptom:** first release build booted to a blank screen; CDP showed
  `MissingPluginException: No implementation found for method getAll on channel
  plugins.flutter.io/shared_preferences`, thrown in `main()` at
  `SharedPreferences.getInstance()` before the first frame.
- **Root cause:** my hand-written `.dart_tool/package_graph.json` (reconstructed
  during an EPERM episode, with empty dependency edges) made the flutter tool
  generate an EMPTY `web_plugin_registrant.dart` (`void registerPlugins() {}`).
  The Nov 11 registrants correctly had `SharedPreferencesPlugin.registerWith`;
  the Nov 12 08:15/08:19 ones had zero plugins.
- **Fix:** `flutter pub get --offline` (regenerated the real 19 KB
  `package_graph.json`, 108 packages, real edges) + deleted the stale cached
  registrant (`rm -rf .dart_tool/flutter_build build`) + clean release rebuild.
  The new registrant is correct; the app boots (title «سیستم زندگی شخصی»,
  home renders). Recorded in `~/AGENTS.md` (§ Flutter web).
- **Collateral found while fixing:** `serve-web.py` chdirs into `app/build/web`,
  so `rm -rf build` killed the running server (every request crashed with
  `FileNotFoundError: getcwd()`). Restarted the server by exact PID; it serves
  the new build (4,098,562-byte main.dart.js, HTTP 200).
- **Note:** `grep -c SharedPreferencesPlugin build/web/main.dart.js` = 0 is
  EXPECTED for release builds (dart2js minifies class names) — do not use it
  as a check; check the registrant file + a live boot instead.

### 4.2 Migration DDL mismatch (would have broken every food-log insert)
- First v6 DDL used `foods.name` (repository needs `name_fa`/`name_en`) and a
  NOT NULL `food_logs.updated_at` the repository never inserts. Fixed DDL to
  match repository SQL exactly.

### 4.3 Seed INSERT column-count bug (repository)
- `ensureSeedFoods` + `addCustomFood` had 18 values for 17 columns (one extra
  `?` before the `is_custom` literal) → `SqliteException(1)`. Fixed.

### 4.4 Duplicate seed name 'بامیه' (329 total, 328 unique)
- Sweet pastry (350 kcal, 'تنقلات و شیرینی') vs okra vegetable (33 kcal,
  'سبزی', USDA). Renamed the sweet to 'بامیه شیرینی' — 329 unique.

### 4.5 Deleted custom food still returned by `listLogsForDay`
- Join didn't exclude soft-deleted foods, contradicting `FoodLog.food`'s
  documented "null for deleted foods" semantics. Fixed join to
  `ON f.id = l.food_id AND f.deleted_at IS NULL`.

### 4.6 `custom_food_sheet.dart` wrong API
- Used non-existent `validateCustomFood` + imported `foodCategories` from the
  wrong file. Rewrote validation as `validateFoodName` + `validatePer100g`.

### 4.7 NavigationRail overflow (9 tabs)
- 9 rail destinations overflowed by 40px at 800×600. Bare
  `SingleChildScrollView` made it worse (unbounded height → 'RenderBox was
  not laid out'). Fixed with `SingleChildScrollView` + `IntrinsicHeight`.
  Smoke test passes.

### Pre-existing bugs in OTHER modules found + fixed (test-only or one-line)
- **Quit `_nextDisplayName()`** returned `'عادت $n'` with a LATIN digit while
  tests/UI expect Persian digits → fixed to
  `'عادت ${toPersianDigits(n.toString())}'` (+ import in `quit_repository.dart`).
- **`quit_logic_test.dart`** streak expectations arithmetically wrong: slip Nov 9
  18:00 → now Nov 11 10:00 is **40h, not 16h**. Fixed both expectations 16→40.
- **`quit_repository_test.dart`** "coach inputs": urge recorded at real
  `DateTime.now()` (2026-11-12) but queried fixed `now` = 2026-11-11 →
  `urgesToday` 0. Fixed test to pass `happenedAt: now`.

## 5. Known limits + what was NOT verified by taps (honest)

- **TextField typing is NOT drivable in this headless-shell environment.**
  Proven over 5 probe variants (mouse click, touch, keyDown/keyUp, `char`
  events, quick/double tap, with/without touch emulation): tapping a Flutter
  `TextField` never creates the hidden input element (shadow-DOM-piercing
  search finds NONE before/after tap), so `Input.insertText` has nowhere to go.
  This is an environment limitation, not an app bug — the fields are standard
  `TextField`s and button/row taps work fine. Consequence: these typed paths
  were verified by UNIT TESTS ONLY (all passing), not by taps: food-search
  query typing (search logic: 6 Persian-search tests), custom-food values
  (validators + repository tests), weight kg entry (validators + moving-average
  tests), manual-target values (repository `setTargets`/`clearTargets` tests).
  **A real-device check (his phone / Windows) is still owed for typing.**
- **3 screenshots owed — RESOLVED 2026-11-12 ~13:55** (see §3 rows 15/16/17, all
  PASS). No screenshots owed now. The earlier Chrome deaths (zygote `Broken
  pipe`, SIGTRAP 133) did not recur this run.
- **Weight trend / 7-day average** shown only when ≥2 weight logs exist — with
  0–1 logs the card honestly shows no trend (no fabricated trend). The moving
  average itself is unit-tested (6 tests).
- **No targets set by default** — kcal/macro targets are empty until he sets
  them; the totals card says so honestly. Smart planner / BMR-TDEE / diet
  templates / weekly plans / shopping list / fasting (5-ب) NOT built. Food-as-
  quit + coach rules + adaptive targets (5-ج) NOT built. Barcode, AI photo,
  medical diagnosis NOT built (never will be, per §0).

## 6. What was NOT built (5-ب / 5-ج, per plan)
Smart planner, BMR-TDEE, 15 diet templates, weekly meal plans, shopping list,
fasting timer (5-ب); food-as-quit linking, nutrition coach rules, adaptive
targets (5-ج); barcode scanning; AI photo recognition; medical diagnosis;
GLP-1 programs; community; home-screen widget; supplement doses.

## 7. Next steps (exact)
1. **Verification DONE 2026-11-12 ~13:55** — retry cron finished the tests + 3 owed
   screenshots, updated this report §2/§3/§5/§9, and removed itself.
   Handoff: `~/workspace/personal-life-os/verification/nutrition-5a/RESUME.md`.
2. **User go-ahead for 5-ب** (smart planner + 15 diet templates + weekly meal
   plans + shopping list + fasting timer). Blocked on his answers to REVIEW.md
   §8 open questions (height/weight/age/goal, diet templates first, seed DB
   size, health conditions, water/weight tracking, fasting interest, his bad
   food habits, allergies) — 5-الف works without any of them.
3. **Real-device check** (his A52s / Windows): type a search query, save a
   custom food, log a weight — the three typed paths headless Chrome cannot
   drive. Also real notification firing (still untested on device).
4. Eventually: GitHub Actions CI for the first real APK + EXE (never claim they
   exist until CI produces them).

## 8. Files changed/created this session
- Created: `app/lib/core/nutrition/nutrition_logic.dart`,
  `app/lib/core/nutrition/seed_foods.dart` (329 foods),
  `app/lib/features/nutrition/nutrition_repository.dart`,
  `app/lib/features/nutrition/nutrition_controller.dart`,
  `app/lib/features/nutrition/nutrition_page.dart`,
  `app/lib/features/nutrition/food_log_sheet.dart`,
  `app/lib/features/nutrition/custom_food_sheet.dart`,
  `app/test/nutrition_test.dart` (54 tests),
  `verification/nutrition-5a/` (13 screenshots + `.cdp-profile`),
  `verification/nutrition-5a/RESUME.md` (cron handoff).
- Edited: `app/lib/data/database/app_database.dart` (v6),
  `app/lib/app_shell.dart` (9th tab + rail fix),
  `app/lib/features/home/home_page.dart` (nutrition summary card),
  `app/lib/core/l10n/fa_strings.dart` (~50 strings),
  `app/pubspec.yaml` (0.6.0+7),
  `app/test/app_smoke_test.dart` (nine tabs),
  `app/lib/features/quit/quit_repository.dart` (Persian display name),
  `app/test/quit_logic_test.dart` + `app/test/quit_repository_test.dart`
  (test-only fixes), `~/AGENTS.md` (package_graph.json lesson).
- Environment notes: `tools/flutter/bin/cache/engine.stamp` =
  `035316565ad77281a75305515e4682e6c4c6f7ca` (intact);
  `/usr/lib/x86_64-linux-gnu/libsqlite3.so` symlink (temporary, wiped on VM
  replacement — recreate + `ldconfig` if DB tests fail with
  "Failed to load dynamic library 'libsqlite3.so'"); server on 8765 serves
  `app/build/web` (restart it by exact PID if `build/` is deleted, since it
  chdirs there); CDP driver `verification/phase2/cdp-shot.mjs`; scroll probe
  `/tmp/cdp-scroll.mjs` (mouseWheel).

## 9. Polish — 2026-11-12 12:48 (user tapped «پولیش رو شروع کن»)

Two minor observations from §3, fixed. Version **0.6.1+8**.

1. **Bottom-nav labels wrap (mobile 390px, 9 tabs):** «تنظیمات» split
   mid-word («تنظیما/ت») at the default 11sp label. Fix:
   `NavigationBarThemeData.labelTextStyle` 10sp in `app_theme.dart`
   (AppBar titles unchanged). Rail (desktop) untouched.
2. **Default meal always ناهار:** the log sheet hardcoded
   `mealNames[1]`, so 08:45 still defaulted to lunch. Fix: new pure
   `defaultMealForTime()` in `nutrition_logic.dart` — 05:00–10:59
   صبحانه, 11:00–15:59 ناهار, 16:00–18:59 میان‌وعده, 19:00–22:59 شام,
   23:00–04:59 میان‌وعده. The sheet uses it in `initState`, recomputes
   it when the date/time picker changes, and stops recomputing once
   the user picks a meal by hand (manual override wins).
3. **Tests:** 5 new `defaultMealForTime` boundary tests in
   `nutrition_test.dart` (morning/midday/afternoon-evening/late-night
   + every hour returns a real meal name). Nutrition suite is now
   59 tests; full suite expected 310/312 (same 2 pre-existing
   failures as §2).

**Verification status — VERIFIED 2026-11-12 ~13:55 Tehran:** the retry cron ran
`flutter analyze` (clean), nutrition suite **59/59**, full suite **322/322**,
rebuilt the web build (4,086,912-byte main.dart.js, correct plugin registrant,
zero Gradient in lib), and took + personally checked the 3 owed screenshots
(§3 rows 15/16/17, all PASS) — including the 10sp label fix, visible in shot
15 (all 5 nav labels on one line). The cron removed itself after this run.
