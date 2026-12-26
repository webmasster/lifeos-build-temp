# Phase 4 — Learning & Growth (آموزش و رشد) — REPORT

**Status: CODE + TESTS + BUILD VERIFIED. Visual verification PARTIAL —
2 of 10 screenshots reviewed and passing; the remaining 8 are blocked by
the VM environment (headless Chrome + loopback HTTP both died at ~06:36
Tehran, unrelated to the app). Auto-retry cron `phase4-verification-retry`
(every 30m, goal-owned) retries the screenshots and removes itself on
success. Do NOT treat this phase as visually verified until that cron
completes. Handoff: `verification/phase4/RESUME.md`.**

- App version: **0.4.0+4** (pubspec). Schema: **v4** (migration v3→v4,
  non-destructive, idempotent `ensureReady`).
- `flutter analyze`: **No issues found.**
- `flutter test`: **171/171 PASS** (125 Phase 1–3 + 46 new Phase 4).
- `flutter build web --release --no-web-resources-cdn`: **succeeded**
  (`✓ Built build/web`).
- Design: cobalt blue #2563EB + forest green #15803D, solid colours,
  **zero `Gradient` in lib**, Flat/Bento, RTL Persian, Vazirmatn.
  No network calls in the app.

## 1. What was built

### Eight rule-based specialist coaches
- `app/lib/core/coach/specialists.dart` — pure-Dart rule engine, same
  pattern as the Phase 3 central coach. All 8 coaches
  (time / learning / fitness / calm / business / technical / language /
  music), 2 rules each, every suggestion with an evidence line traceable
  to real data. A coach with no data in its domain reports `hasData:
  false` and the UI says so honestly instead of inventing advice.
- `app/lib/features/coach/specialists_controller.dart` +
  `specialists_section.dart` — the «مربیان تخصصی» section, wired as the
  4th segment of the Coach tab. Accept navigates (tasks / habits /
  overdue tasks / learning / goals); dismiss is stored per-day in the
  Phase 3 `suggestion_feedback` table.
- Rules (real data only): time — >5 undated tasks, today load >80% of
  capacity; learning — stalled path (≥3 days idle), ≥3 reviews due;
  fitness — fitness habit with no check-in in 7 days; calm — 3
  consecutive overdue days with no recent calm habit, plus a nudge when
  no calm habit exists at all; business — stalled project (>7 days,
  ≥2 open tasks), ≥2 overdue tasks in a project; technical — stalled
  tech path (≥7 days), reviews due; language — idle language path
  (≥3 days), reviews due; music — music habit gap (7 days), stalled
  music path. Fitness/calm advice is general only, never medical;
  the business coach gives no finance/budget advice (no finance module).

### Manual learning paths + spaced repetition + quiz + report card
- `app/lib/core/learning/spaced_repetition.dart` — intervals
  1, 3, 7, 14, 30 days, stored per step; `nextReviewDay`,
  `advanceReviewLevel` (capped at level 4), `isReviewDue`,
  `learningStreakDays`.
- `app/lib/core/learning/quiz_logic.dart` — `buildQuiz` (MCQ: correct
  answer + up to 3 distractors from the path's other questions, shuffled,
  seeded for tests; null when <2 questions), `scoreQuiz`.
- `app/lib/features/learning/learning_repository.dart` — path/step/
  question/attempt/study-log CRUD, `setStepCompleted` (schedules first
  review +1 day), `dueReviews`, `markReviewDone` (advances interval,
  writes `review_logs`), `logStudy` (upsert, adds minutes per day),
  `reportCard` (steps, reviews, quiz attempts + best/last score,
  learning-day streak, total study minutes), `lastActivityDay`,
  `ensureJapanesePilotPath` (seeds once via a settings-table flag).
- `app/lib/features/learning/learning_controller.dart`,
  `learning_page.dart` (segments مسیرها / مرور امروز / کارنامه),
  `path_editor_sheet.dart` (create/edit path),
  `path_detail_page.dart` (steps with checkboxes, add step, questions,
  quiz button, study-log dialog, edit/delete path),
  `quiz_page.dart` (MCQ flow + stored result).
- Navigation: 7th tab «یادگیری» added to `AppShell`
  (home / tasks / calendar / habits / coach / learning / settings);
  `CoachAction.openLearning` added to `coach_models.dart` and handled
  in `coach_page.dart` (navigates to tab 5).
- `app/lib/features/coach/specialists_section.dart` imports
  `core/logic/task_logic.dart` for `TaskFilter` (overdue navigation).

### Pilot path — Japanese (Duolingo)
- `ensureJapanesePilotPath` seeds ONE editable starter path
  «ژاپنی (دولینگو)» with 8 starter steps (هیراگانا، کاتاکانا، سلام و
  معرفی خود، اعداد ۱ تا ۱۰۰، واژگان پایه N5، ذرات پایه، افعال پایه
  ます形، کانجی پایه N5) and 3 starter quiz questions, clearly labelled
  as an editable starter template, not a curriculum. Fully
  editable/deletable like any path (verified by test). Study is a manual
  «جلسه مطالعه دولینگو» log entry — NOT an import (import is Phase 5).

### Database
- `app/lib/data/database/app_database.dart` — schemaVersion 4,
  `onUpgrade` from<4 → `applyV4Schema`, `ensureReady` applies v4,
  `hasV4Schema`; tables `learning_paths`, `path_steps`,
  `quiz_questions`, `quiz_attempts`, `study_logs`, `review_logs`;
  `deleteAllLocalData` extended.
- **Bug fixed during testing:** `deletePath` only soft-deleted the path
  row, leaving its steps/questions visible via `listSteps` /
  `listQuestions`. It now cascades the soft-delete to the path's steps
  and questions (attempts/study/review logs are history reachable only
  through the path and are left as-is). Test
  «deleting a path removes its steps and questions» now passes.

## 2. Tests (all run, exact numbers)

- `flutter analyze` — **No issues found** (0 errors, 0 warnings).
- `flutter test` — **171/171 passed** (125 Phase 1–3 + 46 new):
  - `test/spaced_repetition_test.dart` — 8 (intervals incl. clamp at
    level 4, due today/overdue/never-early, streak incl. gap break).
  - `test/quiz_logic_test.dart` — 7 (buildQuiz null <2 questions,
    distractors from other questions only, deterministic seed, scoring
    incl. unanswered = wrong).
  - `test/specialists_test.dart` — 16 (all 8 coaches present with
    Persian titles; empty data → no data + no suggestions for every
    coach; every suggestion carries non-empty evidence; each rule's
    trigger + non-trigger + boundary: time >5 undated, load >80%,
    learning reviews at exactly 3, calm at 3 consecutive overdue days).
  - `test/learning_test.dart` — 15 (v4 schema + idempotent ensureReady;
    path CRUD + validation; progress from real steps; completing a step
    schedules review +1 day; un-completing clears it; markReviewDone
    advances 1→3 days and records the review; dueReviews only today
    or earlier; attempts best/last; honest empty report card; study
    log adds minutes; pilot seeds once with 8 steps + 3 questions;
    pilot editable/deletable).
- `flutter build web --release --no-web-resources-cdn` — **succeeded**.
- Test fixes made honestly during the run: my first test draft assumed
  wrong APIs from the (compacted) summary — corrected against the real
  files (`dueReviews(DateTime)`, `updatePath(LearningPath)`,
  `SpecialistData(now/allTasks/…/wakeTime/sleepTime)`,
  `CoachHabitInput(title/streak/checkedDays)`); the `deletePath`
  cascade above was a real bug, not a test artifact.

## 3. Visual verification — PARTIAL (2/10)

Screenshots in `verification/phase4/` (mobile 390×844, real taps,
shared profile `verification/phase4/.cdp-p4-profile`):

| Shot | Verdict |
| --- | --- |
| `01-home-mobile.png` | **PASS** — home renders, RTL, correct Jalali (پنجشنبه، ۲۱ آبان ۱۴۰۵), 7 nav tabs. |
| `02-learning-mobile.png` | **PASS** — Learning tab, 3 segments, pilot path «ژاپنی (دولینگو)» seeded, «۰ از ۸ مرحله». |
| `03-path-detail-mobile.png` | OWED — Chrome/loopback died before capture. |
| `04-step-completed-mobile.png` | OWED. |
| `05-quiz-mobile.png` | OWED. |
| `06-quiz-result-mobile.png` | OWED. |
| `07-review-queue-mobile.png` | OWED — expected honest empty state (completed step's next review is tomorrow); due logic proven by unit test. |
| `08-report-card-mobile.png` | OWED. |
| `09-specialists-mobile.png` | OWED. |
| `10-specialist-expanded-mobile.png` | OWED. |
| `11-learning-desktop.png` / `12-specialists-desktop.png` | OWED (1280×800). |

**Environment failure (not an app failure), ~06:36 Tehran:** headless
Chrome stopped starting (chrome-headless-shell, full Playwright
chromium, and /usr/bin/google-chrome all exit silently with no log)
and loopback HTTP broke simultaneously (servers LISTEN but every
connection gets an empty reply; external egress still returns 200).
This matches the documented intermittent VM failure from Phases 2–3
(SIGTRAP/SIGILL at Chrome startup, clears after a VM swap). Three
consecutive CDP failures, a fresh-profile launch failure, and a plain
`python3 -m http.server` on a fresh port all failing the same way
confirm it is environmental. The wedged server processes were killed
by exact PID; ports are free for the retry run.

**Known console note (harmless, pre-existing):** Roboto woff2
`ERR_TUNNEL_CONNECTION_FAILED` from fonts.gstatic.com on every run —
falls back to Vazirmatn.

**Pre-existing cosmetic note (Phase 2 home, not Phase 4):** the two
Bento cards in home row 2 have uneven heights («فعالیت بعدی» shorter
than «پیشرفت امروز»).

## 4. What was NOT built (out of scope for Phase 4)
- No LLM/AI content generation (content is user-defined only).
- No sync / cloud (local-only, as per user defaults).
- No finance module; business coach gives no finance/budget advice.
- No certificates.
- No EXE/APK (CI build untouched; web only, as in Phases 1–3).
- No import (Duolingo import is Phase 5); study logging is manual.

## 5. Known limits
- Real notification firing is still only testable on the user's phone /
  Windows (unchanged from Phases 2–3).
- A completed step's first review is due tomorrow, so the «مرور امروز»
  queue is empty on the day a step is completed — by design (interval
  schedule starts at 1 day).
- The specialist coaches' keyword matching (e.g. «پیاده‌روی»,
  «مدیتیشن», «گیتار», «ژاپنی») is by habit/path title; a habit with an
  unrelated title is not recognised as fitness/calm/music. The evidence
  line always names the matched habit/path so the user can see why a
  coach spoke up.

## 6. Exact next steps
1. Cron `phase4-verification-retry` (every 30m) retries the 10 owed
   screenshots per `verification/phase4/RESUME.md`; on full success it
   updates this report's section 3, marks the phase visually verified,
   and removes itself.
2. After visual verification: Phase 5 (LLM adapter + import/export with
   preview + approval, cost caps, coach memory) — needs the user's
   go-ahead, as do Phase 6 and the first CI EXE/APK.
3. The user's 7 audit questions remain unanswered (sync host, AI
   provider/budget, language scope, first module, finance module,
   distribution/signing, importing his current tasks + Duolingo
   Japanese) — Phase 4 used the same defaults as Phases 1–3
   (Persian-only, local-only, local account, no finance, tasks/calendar
   first).
