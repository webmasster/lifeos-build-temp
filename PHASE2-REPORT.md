# Phase 2 Report — Personal Life OS (Daily Core)

**Date:** 2026-11-12 (Tehran). **Version:** 0.2.0+2.
**Status: VERIFIED — 2026-11-12 ~02:00 Tehran (cron `phase2-verification-retry`).**
`flutter analyze` clean, `flutter test` 73/73, web build OK, 13 screenshots
looked at by eye — all PASS (details below). Two real defects were found
and fixed during this verification run; the cron that retried this
verification has been removed.

## What was built

Scope only (per Phase 2 of `01-audit-architecture-plan.md` §4): Bento dashboard,
Jalali calendar, tasks + projects, habits + streaks, real local-notification
scheduling layer, and the two Phase 1 minor-note fixes. No coach, no learning
paths, no AI, no sync — none of that was started.

### UI (new / rewritten)
- `app/lib/features/home/home_page.dart` — rewritten as the Bento dashboard:
  greeting by time of day, Jalali + Gregorian dates, today's progress
  (completed/total from the real DB), next upcoming task, today's tasks with
  inline complete checkboxes, today's habits with check-in, goals count with
  an honest "goals arrive in Phase 3" note, honest empty states.
- `app/lib/features/tasks/tasks_page.dart` — filters (all / today / overdue /
  completed), project chips, project management dialog (create/delete),
  task list with real complete toggles; overdue shown distinctly.
- `app/lib/features/tasks/task_editor_sheet.dart` — create/edit bottom sheet:
  title (required, validated), notes, due date (Jalali display, Gregorian
  picker), optional time, priority segmented control, project dropdown,
  reminder choices (0/10/30/60 min), delete with confirmation.
- `app/lib/features/calendar/calendar_page.dart` — Jalali month grid
  (Saturday-first, correct month lengths/leap years via `shamsi_date`),
  today highlighted, days with tasks marked with a dot, tap a day to see
  and add its tasks.
- `app/lib/features/habits/habits_page.dart` — streak chip, weekly progress
  bar, today check-in/uncheck, add/edit/delete dialogs.
- `app/lib/app_shell.dart` — 5 tabs (home, tasks, calendar, habits,
  settings) with bottom nav on narrow screens and a navigation rail on
  wide screens (≥800px, kept from Phase 1). Profile moved out of the tabs;
  it is reached from Settings.
- `app/lib/features/settings/settings_page.dart` — notification toggle now
  really enables/disables reminder scheduling (calls
  `tasksController.applyNotificationSetting`), profile tile added.
- `app/lib/main.dart` — initialises `LocalNotificationService` best-effort
  (never throws, never blocks startup) and overrides
  `notificationServiceProvider`.

### Logic / data (written earlier in this phase, reviewed in this pass)
- `core/logic/dates.dart`, `task_logic.dart`, `habit_logic.dart`,
  `calendar_logic.dart`, `notification_logic.dart` — pure, unit-testable.
- `core/notifications/notification_service.dart` — `NotificationService`
  abstraction, `NoOpNotificationService` (web), `LocalNotificationService`
  (flutter_local_notifications + timezone, kIsWeb guard, try/catch → never
  throws). Notification ids use hand-rolled FNV-1a, not `String.hashCode`.
- `core/notifications/notification_scheduler.dart` — `NotificationStore`
  (persists intended reminders in `scheduled_notifications`) +
  `NotificationScheduler` (pure orchestration, testable with a fake service).
- `data/database/app_database.dart` — schema v2, non-destructive migration
  (`onUpgrade` from v1 + idempotent `applyV2Schema()` via
  `CREATE TABLE IF NOT EXISTS` / PRAGMA-checked column adds); new tables
  `projects`, `habit_logs` (UNIQUE habit+day), `scheduled_notifications`;
  new columns on `tasks`/`habits`; `counts()` excludes soft-deleted rows.
- `features/tasks/task_models.dart`, `task_repository.dart`,
  `tasks_controller.dart`; `features/habits/habit_repository.dart`,
  `habits_controller.dart` — repositories use raw SQL + manual row mapping
  (no Drift codegen regeneration needed); NULL due dates bind as SQL NULL.
- `core/l10n/fa_strings.dart` — all Phase 2 strings (Persian-only);
  version string `۰٫۲٫۰ — فاز ۲ (هسته روزانه)`; notifications subtitle is
  honest about the web limitation.
- `pubspec.yaml` — version `0.2.0+2`; added `flutter_local_notifications:
  ^18.0.1` and `timezone: ^0.10.1` (Dart 3.9-compatible).

### Tests (written, not yet runnable — see the block below)
- `test/streak_test.dart` — streaks (incl. broken streak, today-unchecked),
  Jalali week start, weekly progress (incl. target 0 = 7).
- `test/calendar_test.dart` — Esfand 1403 (30d) / 1404 (29d), Farvardin 1405
  Saturday start, weekday alignment for 4 months, month rollover.
- `test/tasks_test.dart` — overdue detection, repo CRUD, NULL due-date
  round-trip, toggleComplete/completedAt, tasksDueOn/daysWithTasks,
  overdue-first sorting, project CRUD.
- `test/notifications_test.dart` — trigger computation (incl. past/zero/no
  due), reminder choices/labels, stable notification ids, scheduler with a
  fake service (schedule / disable-cancel / cancel-all + store rows).
- `test/habits_test.dart` — idempotent check-in, uncheck, streak from real
  check-ins, broken streak, update/delete.
- `test/jalali_test.dart` — Gregorian expectation updated to the fixed
  fully-Latin format.
- `test/database_test.dart` — v2 schema presence, `ensureReady()`
  idempotency + data preservation, safe defaults for legacy rows.
- `test/app_smoke_test.dart` — updated for the 5-tab shell and empty-state
  dashboard; now calls `ensureReady()` before pumping.

## Verification actually performed

| Check | Result |
|---|---|
| `flutter pub get` | **OK** — `flutter_local_notifications` + `timezone` fetched (8 deps changed). |
| `flutter analyze` | **No issues found!** — after fixing the 4 v18 API errors below (first run: 4 errors, all in `notification_service.dart`). |
| `flutter test` | **73/73 — All tests passed!** (23 Phase 1 + 50 Phase 2). First run: 47 passed / 26 failed, all `libsqlite3.so` load failures (stale loader cache — fixed with `ldconfig`; see below). Second run: 72/73 — one real failure (`deleteAllLocalData`), fixed; third run: 73/73. |
| `flutter build web --release --no-web-resources-cdn` | **OK** — exit 0, ~64s, `build/web`. Only the known benign CupertinoIcons font warning. |
| Screenshots (headless Chrome via CDP, fresh profile, served on 127.0.0.1:8765) | **13 files in `verification/phase2/` — all looked at, all PASS** (table below). No console exceptions in any run. |
| Gradient audit | **Zero `Gradient` in `lib/`** — the solid blue+green theme is preserved. |
| Standalone logic execution `verification/phase2/verify_phase2_logic.dart` | **30/30 checks PASSED** (from the build session; superseded by the real `flutter test` run above). |

### Defects found DURING this verification run and fixed
1. **`notification_service.dart` — flutter_local_notifications v18 API mismatch (4 analyze errors).** In v18 the main plugin dropped Windows support (`InitializationSettings` has no `windows` parameter, no `WindowsInitializationSettings` class) and `zonedSchedule` now requires `uiLocalNotificationDateInterpretation`. Fixed: removed the Windows init block (comment updated — Windows notifications need the separate `flutter_local_notifications_windows` package; the service now honestly reports unavailable on Windows) and added `UILocalNotificationDateInterpretation.absoluteTime`. Android path unchanged.
2. **`deleteAllLocalData` crashed on a fresh database** (`SqliteException: no such table: projects`). It deleted from the v2 tables without ensuring the v2 schema exists (onCreate only creates v1 tables). Fixed: `deleteAllLocalData` now calls `ensureReady()` first (idempotent).
3. **Environment, not code:** the first test run failed 26 tests with `Failed to load dynamic library 'libsqlite3.so'` even though the `/usr/lib/x86_64-linux-gnu/libsqlite3.so` symlink existed (created Nov 11). Cause: stale loader cache. Fixed with `ldconfig`; direct Dart `DynamicLibrary.open('libsqlite3.so')` then loaded fine. Note for the future: the symlink lives outside the workspace and disappears on VM replacement; `ldconfig` may be needed again after a restore.

### Screenshot verdicts (all seen with my own eyes)

| File | Scene | Verdict | Observed |
|---|---|---|---|
| `dashboard-mobile.png` (390×844) | Home, mobile | **PASS** | RTL Persian, «شب بخیر», Jalali «چهارشنبه، ۲۰ آبان ۱۴۰۵», Gregorian «November 11, 2026» — fully Latin digits (Phase 1 note (a) confirmed fixed); Bento cards, honest empty states; bottom nav 5 tabs. |
| `dashboard-desktop.png` (1280×800) | Home, desktop | **PASS** | Same content; navigation rail on the right (RTL correct); goals card carries the honest «ساخت و مدیریت اهداف در فاز ۳ می‌آید» note. |
| `tasks-mobile.png` | Tasks list, empty | **PASS** | Filters (همه/امروز/عقب‌افتاده/تکمیل‌شده), project chips, «وظیفه‌ای نیست.», green FAB. |
| `task-editor-mobile.png` | New-task sheet | **PASS** | Title/notes/date/time/priority (متوسط selected)/project/reminder fields + blue ذخیره. |
| `task-created-mobile.png` | Task created (real tap flow) | **PASS** | «تست وریفیکیشن فاز ۲» in the list with an unchecked box. |
| `task-completed-mobile.png` | Task completed (real tap on the checkbox) | **PASS** | Blue checked box + strikethrough title; persisted across a fresh Chrome launch (same profile). |
| `calendar-mobile.png` | Jalali month, mobile | **PASS** | «آبان ۱۴۰۵», Saturday-first headers, ۱ under جمعه, ۲۰ highlighted blue in the چهارشنبه column — weekday alignment verified against the known date (20 Aban 1405 = Wed Nov 11, 2026). Day detail + «افزودن وظیفه برای این روز» button below. |
| `calendar-desktop.png` | Jalali month, desktop | **PASS** | Same correct grid; rail with تقویم selected. |
| `habits-mobile.png` | Habits, empty | **PASS** | «هنوز عادتی ثبت نشده است.», green FAB. |
| `habit-editor-mobile.png` | New-habit dialog | **PASS** | «نام عادت», «هدف در هفته» −/۷/+ stepper, لغو/ذخیره. |
| `habit-created-mobile.png` | Habit created (real tap flow) | **PASS** | «پیاده‌روی روزانه», «۰ روز پیاپی», «۰ از ۷ روز در هفته», blue «ثبت انجام». |
| `habit-checkedin-mobile.png` | Habit checked in (real tap) | **PASS** | Streak «۱ روز پیاپی», weekly «۱ از ۷ روز در هفته» with 1/7 bar filled, button now outlined «انجام شد». |
| `dashboard-desktop-data.png` | Home, desktop, with data | **PASS** | Habit shows on the dashboard («پیاده‌روی روزانه», «۱ روز پیاپی», «انجام شد»). |

**Tooling note:** CDP was driven by `verification/phase2/cdp.mjs` (Node, raw
WebSocket, chrome-headless-shell from the Playwright cache) and
`verification/phase2/probe.mjs` (DOM probe used once to pin down exact tap
coordinates — eyeballed coordinates were ~70px off inside the task sheet).
Screenshots were taken with real mouse taps, not synthetic clicks.

**Observations (not failures):**
- The test task («تست وریفیکیشن فاز ۲», completed, no due date) does **not**
  appear in the dashboard's «وظایف امروز» / «پیشرفت امروز» cards — correct
  behaviour: those cards count only tasks due today (`tasksDueOn`), and the
  test task had no due date. It does appear in the tasks list under «همه».
- **Roboto is still requested at runtime** (`fonts.gstatic.com/.../roboto/...`,
  `ERR_TUNNEL_CONNECTION_FAILED` in this VM) in every CDP run — the Flutter
  engine asks for it as a fallback even though no code references Roboto
  anymore. Non-fatal (falls back to a system font, Persian renders in
  Vazirmatn); same note as Phase 1. The Phase 2 «fixed by removal» claim
  covered code references only, not the engine's own request.
- **Test data lives only in the throwaway Chrome profile** (`/tmp/cdp-p2-*`):
  the completed test task and the checked-in test habit are NOT in the app
  itself — the shipped build starts empty, as it should.
- No console exceptions in any run; the only console issue in every run is
  the Roboto request above.

## What was NOT verified — the EPERM block (RESOLVED this run)

The shell-write EPERM block that stopped the build session is gone: the
probe write to `/tmp/verify-probe.txt` succeeded at the start of this run,
and `flutter pub get` / `analyze` / `test` / `build web` all ran normally.
Nothing in this section remains open from the verification side.

**Still not verified (out of scope for this VM, as before):** real
notification firing / Doze on a real device (needs the user's A52s /
Windows PC); EXE/APK (CI only); rendering in the user's real browser.

## What was NOT built (out of scope, untouched)
Coach / AI, learning paths, goals management (count shown only, with an
honest Phase 3 note), cloud sync, finance module, EXE/APK (CI only),
real-device notification firing.

## Exact next steps (DONE this run — kept for the record)
```bash
cd ~/workspace/personal-life-os/app
export PATH="$PWD/../tools/flutter/bin:$PATH"
flutter pub get            # OK
flutter analyze            # No issues found!
flutter test               # 73/73 — All tests passed!
flutter build web --release --no-web-resources-cdn   # OK, ~64s
# serve (tools/serve-web.py, port 8765) + CDP screenshots — done,
# 13 screenshots in verification/phase2/, all PASS (see table above)
```
Phase 2 verification is complete. Phase 3 is NOT started (user's call).
