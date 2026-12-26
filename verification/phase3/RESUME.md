# Phase 3 visual verification — COMPLETE (2026-11-12 ~06:27 Tehran)

Chrome unblocked ~06:22 Tehran; all 4 owed shots captured and read pixel-by-pixel:
goals-list, goal-detail, coach-report, coach-desktop — all PASS. PHASE3-REPORT.md
section 3 updated to verified (8/8); cron `phase3-verification-retry` REMOVED.
Save-button root cause found: button spans y≈790–825; old tap (195,793) was on its
edge — (195,807) saves. Goal «یادگیری ژاپنی» now exists in the shared profile.
Two minor non-blocking notes in the report: 0/0-task goal shows a FULL green bar;
«گزارش هفتگی» wraps to two lines on mobile.

## Previous partial run (2026-11-12 ~00:30 UTC) — kept for history

Chrome worked 23:53–~00:26 UTC (10+ CDP runs), then DIED again with SIGTRAP
(Trace/breakpoint trap) at startup — fresh profile, direct test, 2 consecutive
failures + curl rc=7. Block returned ~00:28 UTC. Cron `phase3-verification-retry`
stays in place; next run retries from here. DO NOT remove the cron, DO NOT mark
PHASE3-REPORT.md verified.

## DONE this run (all read pixel-by-pixel, PASS)
- `coach-morning-mobile.png` — morning session «جلسه صبح — برنامه امروز», empty state, capacity «۱۱ ساعت و ۳۶ دقیقه».
- `coach-evening-mobile.png` — evening session «جلسه عصر — مرور روز», empty state. NOTE: default at capture time was morning (UTC 00:xx → hour<12), so evening was tapped via the عصر segment; content is the genuine evening session.
- `coach-suggestion-mobile.png` — suggestion card «چند روز است وظیفه عقب‌افتاده داری» WITH evidence line «بر اساس داده: ۳ روز پیاپی وظیفه عقب‌افتاده؛ الان ۱ وظیفه عقب‌افتاده است» + پذیرفتن/رد کردن.
- `task-overdue-mobile.png` — tapping پذیرفتن opened Tasks with the «عقب‌افتاده» filter selected and the overdue task listed.

## Seeded data (in shared profile — do NOT delete the profile)
Profile: `verification/phase3/.cdp-p3-profile` (in workspace, NOT /tmp — /tmp was wiped mid-run by a VM swap ~00:00 UTC, which also killed the old server + old /tmp profile).
- 1 task «تست» due دوشنبه ۱۸ آبان ۱۴۰۵ ۰۹:۰۰ (Nov 9), incomplete → 3 consecutive overdue days. Title is «تست» only: the `--do type:` arg split on spaces in the first seeding run (unquoted). Functionally fine for the rule.
- The 3-day-overdue suggestion was ACCEPTED today → it will NOT show again today. `coach-suggestion-mobile.png` is the only capture of it; do not re-seed to re-show it.

## STILL OWED
- `goals-list-mobile.png` — ON DISK NOW IS STALE/WRONG: it shows the goal-editor sheet, not the list. Must be re-captured. Goal creation did NOT confirm: editor was left open with title «یادگیری ژاپنی» typed; save tap at (195,793) did not close the sheet in run 1; run 2 ended in a CDP screenshot failure («Unable to capture screenshot») so its outcome is UNKNOWN. Next run: FIRST open coach → اهداف and check whether «یادگیری ژاپنی» is listed. If yes, screenshot it as goals-list + tap the card for goal-detail. If no, re-create it (and debug the save tap — try (195,800) or double-tap).
- `goal-detail-mobile.png` — tap the goal card from the goals list.
- `coach-report-mobile.png` — coach tab → گزارش هفتگی segment (75,87).
- `coach-desktop.png` — 1280x800, coach tab.

## Coordinates (PIL-measured from real screenshots — do NOT eyeball; my visual y-estimates were ~100px off)
- Bottom nav (mobile 390x844): coach tab (65,815); tasks tab (260,815).
- Coach sections row y≈87: جلسه (314,87); اهداف (195,87); گزارش هفتگی (75,87).
- Session row y≈135: عصر (176,135); ظهر (254,135); صبح (333,135).
- Tasks FAB (44,738). Task editor: title field AUTOFOCUSES — type with NO prior click (a click unfocuses it); `--do "type:..."` MUST be shell-quoted or spaces split the arg. Date row (300,385). Picker: day 9 (Nov 9) at (242,429); تأیید (51,678). Task save (195,811).
- Suggestion پذیرفتن button (blue FilledButton) center (285,635).
- «هدف جدید» button (309,135). Goal editor: title autofocuses (new goal); save button (195,793) — UNCONFIRMED, see above.
- App clock is UTC (browser TZ): «today» = Nov 12 = ۲۱ آبان ۱۴۰۵; default session follows UTC hour (00:xx → morning). 3 days ago = Nov 9 = ۱۸ آبان.

## Environment notes
- Server still running: `python3 -u tools/serve-web.py 8766`, PID 12267, HTTP 200. Next run: reuse it if alive; if port is taken by a stale server, kill by exact PID (never pkill -f).
- `google-chrome` is NOT on PATH; the driver uses `~/.cache/ms-playwright/chromium_headless_shell-1248/chrome-headless-shell-linux64/chrome-headless-shell`.
- Known non-fatal console error on every run: Roboto woff2 `ERR_TUNNEL_CONNECTION_FAILED` (fonts.gstatic.com unreachable from VM).
- Other agents are serving the same app on ports 8765/8767 — do not touch them.
- On full success: update PHASE3-REPORT.md section 3 (one verdict line per shot), mark verified, then `cron.remove` id `phase3-verification-retry`.
