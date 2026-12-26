## RETRY 2026-11-12 17:10–17:12 Tehran — STOPPED: loopback OK, Chrome SIGTRAP AGAIN (environment check 2 failed)
- **Loopback HTTP OK**: no server was listening on 8765 at run start
  (curl 000 = connection refused, not a broken loopback); started a
  FRESH `tools/serve-web.py 8765` (pid 72811, started 13:41 UTC /
  17:11 Tehran) and `curl http://127.0.0.1:8765/` returns **200**
  (also /index.html 200). Server killed by exact PID after the stop;
  port 8765 is free.
- **Headless Chrome BLOCKED AGAIN**: chrome-headless-shell
  (`chromium_headless_shell-1248`) died at startup with
  **SIGTRAP (signal 5)** on a real launch with remote debugging
  (port 9354, throwaway profile in /tmp, since removed); no /json
  listener (curl exit 7). First attempt failed with the root
  `--no-sandbox` error, retried with `--no-sandbox` and still
  SIGTRAP (dbus errors only, same as prior runs). The 16:10
  recovery was temporary — the VM block is back.
- **Shell-write note:** the first backgrounded server attempt failed
  exit 1 because the shell redirect `> verification/phase4/server.log`
  could not write (log mtime still 13:40 — EPERM-style); restarted
  without a redirect and it served fine. File tools only for writes.
- Per the task body: STOPPED here. No screenshots taken, no report
  verdicts touched, cron `phase4-verification-retry` left in place.
- **Disk build STILL 0.8.0+10, not the Phase 4 build (0.4.0+4)** —
  `version.json` = 0.8.0+10, `main.dart.js` md5 1eb1d359… (unchanged
  since the sibling's 16:20 build). The 12:10 DECISION NEEDED still
  stands unresolved: (a) re-scope to the current build, (b) rebuild
  Phase 4 0.4.0+4 from source, or (c) fold into the quit-tracker /
  nutrition / fitness verification — PLUS the v4→v8 first-load crash
  found at 16:10 still needs triage regardless of the decision.
- Still owed: 04, 05, 06, 07, 08, 10, 11, 12 (8 shots); 03 + 09 PASS
  evidence still stands from the 11:40 run (0.4.0 build only).

## RETRY 2026-11-12 16:40–16:42 Tehran — STOPPED: loopback OK, Chrome SIGTRAP AGAIN (environment check 2 failed)
- **Loopback HTTP OK**: `curl http://127.0.0.1:8765/` returns **200**
  (also /index.html 200). Server is a sibling's fresh
  `tools/serve-web.py 8765` (pid 69202, started 13:01 UTC / 16:31
  Tehran) — did NOT touch it.
- **Headless Chrome BLOCKED AGAIN**: chrome-headless-shell
  (`chromium_headless_shell-1248`) died at startup with
  **SIGTRAP (Trace/breakpoint trap)** on a real launch with remote
  debugging (port 9353, throwaway profile in /tmp, since removed); no
  /json listener (curl 000). The 16:10 recovery was temporary — the VM
  block is back. No sibling Chrome processes visible this run.
- Per the task body: STOPPED here. No screenshots taken, no report
  verdicts touched, cron `phase4-verification-retry` left in place.
  Throwaway probe profile removed; no stray processes left.
- **Disk build STILL 0.8.0+10, not the Phase 4 build (0.4.0+4)** —
  `version.json` = 0.8.0+10, `main.dart.js` md5 1eb1d359… (same as the
  sibling's 16:20 build; unchanged since). No flutter build/test
  processes running right now. The 12:10 / 16:10 DECISION NEEDED still
  stands unresolved: (a) re-scope to the current build, (b) rebuild
  Phase 4 0.4.0+4 from source, or (c) fold into the quit-tracker /
  nutrition / fitness verification — PLUS the v4→v8 first-load crash
  found at 16:10 still needs triage regardless of the decision.
- Still owed: 04, 05, 06, 07, 08, 10, 11, 12 (8 shots); 03 + 09 PASS
  evidence still stands from the 11:40 run (0.4.0 build only).

## RETRY 2026-11-12 16:10–16:25 Tehran — ENVIRONMENT RECOVERED, but Phase 4 build gone AND a v4→v8 first-load crash found — DECISION STILL NEEDED, shots NOT taken
- **Environment RECOVERED (both checks PASS, first time since 12:10):**
  loopback `curl http://127.0.0.1:8765/` = **200** (fresh `tools/serve-web.py
  8765`, pid 37769, since killed by exact PID; port free); a fresh
  chrome-headless-shell launch answers on /json (probe port 9351, 200).
  The VM SIGTRAP/loopback block has cleared.
- **Disk build moved TWICE during this run — a sibling is actively building:**
  at run start `version.json` = **0.7.0+9**, `main.dart.js` md5
  7cff79eb… (unchanged since 10:12 UTC); at ~16:20 a sibling's
  `flutter build web` (pid 59010, dart2js/dart2wasm still running at
  16:25) rewrote it to **0.8.0+10** (md5 1eb1d359…, service-worker
  version flipped 840661709 → 4085484348 in my server log). Do NOT
  trust any shot taken after ~16:20 as 0.7.0 evidence.
- **NEW FINDING — the v4-seeded phase4 profile CRASHES 0.7.0 on FIRST load
  (reproducible 3/3):** three byte-identical copies of the pristine
  profile were loaded into 0.7.0+9 (probe copies, original NEVER touched
  — its IndexedDB mtimes are still 06:38/08:17–08:20 UTC). EVERY first
  load = blank white page + uncaught Dart `Error` at
  `main.dart.js:5810` (stack `bhg:5810 → akW:5916 → $0:45098 →
  bpw:4788 → bqa:4790 → $1:44178`) — the SAME stack shape as the 11:40
  0.6.0 failure. A SECOND load of the same (now migrated) copy BOOTS
  and renders (home with data, Coach page navigable). So: first load
  after a v4→v8 migration dies; second load works. This is a REAL
  migration-crash bug (or a first-load race) in the 0.7.0 build, not
  the VM and not the old package_graph.json failure — the plugin
  registrant is CORRECT (`SharedPreferencesPlugin.registerWith` present
  in `.dart_tool/flutter_build/*/web_plugin_registrant.dart`).
- **0.7.0+9 DOES boot with a FRESH profile:** `probe-070-fresh-mobile.png`
  (read with my own eyes) — home renders fully, correct Jalali
  «پنجشنبه، ۲۱ آبان ۱۴۰۵», Bento cards, new 5-group bottom nav
  (امروز/کارها/رشد/سلامتی/تنظیمات). Only console issue: the known
  harmless Roboto woff2 ERR_TUNNEL_CONNECTION_FAILED.
- **Re-scope evidence (migrated copy #1, 0.7.0):** nav tap رشد (195,810)
  WORKS — Coach page renders (`probe-070-growth-mobile.png`): مربی /
  یادگیری segments, جلسه/اهداف/گزارش/مربیان تخصصی row, صبح/ظهر/عصر,
  «جلسه ظهر — بررسی میانه روز», honest empty coach suggestions.
  BUT the «مربیان تخصصی» segment tap did NOT switch in 3 attempts
  (click (62,190) ×2, touch (62,190) ×1 — shots byte-identical to the
  Coach page): either the 0.7.0 segment row's hit area moved, or a real
  0.7.0 UI issue. NOT yet diagnosed — the 11:40 coordinate (62,92) was
  for the 0.4.0 layout and is wrong here. The pilot path itself was
  NOT re-checked after migration (no یادگیری list shot taken).
- **Per the task body + the 12:10 decision guard: STOPPED here.** No owed
  Phase 4 shots (04, 05, 06, 07, 08, 10, 11, 12) taken as Phase 4
  evidence; report verdicts left as OWED; cron
  `phase4-verification-retry` left in place. Probe files kept as
  evidence (`probe-070-*.png`, all read by my own eyes); probe profile
  copies deleted after use (recreatable byte-identically from the
  untouched original); my server killed by exact PID (37769).
- **DECISION NEEDED — now sharper (user / main agent):** (a) re-scope
  Phase 4 visual verification to the CURRENT build (now 0.8.0+10, was
  0.7.0+9 an hour ago — the target keeps moving while siblings build),
  accepting a migrated or re-seeded profile and NEW coordinates
  (5-group nav; یادگیری is now a segment inside رشد; segment taps need
  re-measuring), or (b) rebuild the Phase 4 0.4.0+4 build from source,
  or (c) fold into the quit-tracker/nutrition/fitness verification.
  PLUS a new bug to triage regardless of the decision: **v4→v8 first-load
  crash** (blank page on first launch after migration — the user would
  hit this on upgrade if the profile migrates the same way).
- Still owed: 04, 05, 06, 07, 08, 10, 11, 12 (8 shots); 03 + 09 PASS
  evidence still stands from the 11:40 run (0.4.0 build only).

## RETRY 2026-11-12 15:40–15:41 Tehran — STOPPED: loopback OK, Chrome still SIGTRAP (environment check 2 failed)
- **Loopback HTTP OK**: no server was listening on 8765 at run start
  (sibling's server from earlier runs is gone); started a FRESH
  `tools/serve-web.py 8765` (pid 79701) and `curl
  http://127.0.0.1:8765/` returns **200** (also /index.html 200).
  Loopback itself is healthy this run.
- **Headless Chrome STILL BLOCKED**: chrome-headless-shell
  (`chromium_headless_shell-1248`) died at startup with
  **SIGTRAP (Trace/breakpoint trap, exit 133)** on a real launch with
  remote debugging (port 9350, throwaway profile in /tmp, since
  removed); no /json listener. The sibling's v391 Chrome (pid 1910,
  port 9222, started 10:00 UTC) still answers — so a Chrome launched
  earlier survives, but a FRESH launch still traps; the VM block has
  not cleared.
- Per the task body: STOPPED here. No screenshots taken, no report
  verdicts touched, cron `phase4-verification-retry` left in place.
  My fresh server was killed by exact PID (79701); port 8765 is free.
- **Disk build STILL 0.7.0+9, not the Phase 4 build (0.4.0+4)** —
  `version.json` = 0.7.0+9, `main.dart.js` rebuilt Nov 12 10:12 UTC.
  The 12:10 DECISION NEEDED still stands unresolved: (a) re-scope to
  0.7.0, (b) rebuild Phase 4 0.4.0+4 from source, or (c) fold into the
  quit-tracker/nutrition verification.
- **Siblings STILL actively working** (observed 15:40): flutter_tester
  pid 21259 (started 10:06 UTC), v391 Chrome pid 1910 (10:00 UTC).
  Did NOT touch any sibling process.
- Still owed: 04, 05, 06, 07, 08, 10, 11, 12 (8 shots); 03 + 09 PASS
  evidence still stands from the 11:40 run.

## RETRY 2026-11-12 15:10–15:11 Tehran — STOPPED: loopback OK, Chrome still SIGTRAP (environment check 2 failed)
- **Loopback HTTP OK**: `curl http://127.0.0.1:8765/` returns **200**
  (sibling's server, pid 71268, started 10:45 UTC — did NOT touch it).
- **Headless Chrome STILL BLOCKED**: chrome-headless-shell
  (`chromium_headless_shell-1248`) died at startup with
  **SIGTRAP (Trace/breakpoint trap)** on a real launch with remote
  debugging (port 9349, throwaway profile in /tmp, since removed); no
  /json listener. The sibling's v391 Chrome (pid 1910, port 9222,
  started 10:00 UTC) still answers /json (200) — so a Chrome launched
  earlier survives, but a FRESH launch still traps; the VM block has
  not cleared.
- Per the task body: STOPPED here. No screenshots taken, no report
  verdicts touched, cron `phase4-verification-retry` left in place.
- **Disk build STILL 0.7.0+9, not the Phase 4 build (0.4.0+4)** —
  `version.json` = 0.7.0+9, `main.dart.js` rebuilt Nov 12 10:12 UTC.
  The 12:10 DECISION NEEDED still stands unresolved: (a) re-scope to
  0.7.0, (b) rebuild Phase 4 0.4.0+4 from source, or (c) fold into the
  quit-tracker/nutrition verification.
- **Siblings STILL actively working** (observed 15:10): flutter_tester
  pid 21259 (started 10:06 UTC), v391 Chrome pid 1910 (10:00 UTC),
  serve-web pid 71268 (10:45 UTC). Did NOT touch any sibling process.
- Still owed: 04, 05, 06, 07, 08, 10, 11, 12 (8 shots); 03 + 09 PASS
  evidence still stands from the 11:40 run.

## RETRY 2026-11-12 14:40–14:42 Tehran — STOPPED: loopback OK, Chrome still SIGTRAP (environment check 2 failed)
- **Loopback HTTP OK**: `curl http://127.0.0.1:8765/` returns **200**
  (sibling's server, pid 71268, started 10:45 UTC — did NOT touch it).
- **Headless Chrome STILL BLOCKED**: chrome-headless-shell
  (`chromium_headless_shell-1248`) died at startup with
  **SIGTRAP (Trace/breakpoint trap)** on a real launch with remote
  debugging (port 9348, throwaway profile in /tmp, since removed); no
  /json listener. The sibling's v391 Chrome (pid 1910, port 9222,
  started 10:00 UTC) is still running — so a Chrome launched earlier
  survives, but a FRESH launch still traps; the VM block has not
  cleared.
- Per the task body: STOPPED here. No screenshots taken, no report
  verdicts touched, cron `phase4-verification-retry` left in place.
- **Disk build STILL 0.7.0+9, not the Phase 4 build (0.4.0+4)** —
  `version.json` = 0.7.0+9, `main.dart.js` rebuilt Nov 12 10:12 UTC.
  The 12:10 DECISION NEEDED still stands unresolved: (a) re-scope to
  0.7.0, (b) rebuild Phase 4 0.4.0+4 from source, or (c) fold into the
  quit-tracker/nutrition verification.
- **Siblings STILL actively working** (observed 14:40): flutter_tester
  pid 21259 (started 10:06 UTC), v391 Chrome pid 1910 (10:00 UTC),
  serve-web pid 71268 (10:45 UTC). Did NOT touch any sibling process.
- Still owed: 04, 05, 06, 07, 08, 10, 11, 12 (8 shots); 03 + 09 PASS
  evidence still stands from the 11:40 run.

## RETRY 2026-11-12 14:10–14:12 Tehran — STOPPED: loopback HTTP broken AGAIN (environment check 1 failed)
- **Loopback HTTP BROKEN again** (the documented intermittent VM failure):
  `curl http://127.0.0.1:8765/` connects but gets **Empty reply from
  server** (2 attempts, HTTP 000). The server IS listening — sibling's
  `python3 -u tools/serve-web.py 8765` (pid 38824, started 10:17 UTC) —
  so it is loopback itself, not the server. Did NOT touch it.
  Per the task body: STOPPED here — did not start a fresh server (it
  would fail the same way, and the port is held by the sibling's
  server), did not probe Chrome (check 1 already failed), no
  screenshots taken, no report verdicts touched, cron
  `phase4-verification-retry` left in place.
- **Chrome note (not probed, but observed):** a sibling's
  chrome-headless-shell IS running right now (pid 1910, port 9222,
  started 10:00 UTC, v391 verification profile) — so Chrome startup
  may have recovered, but check 1 blocks any shot work regardless.
- **Disk build NOW 0.7.0+9, not 0.6.0+7 and not the Phase 4 build
  (0.4.0+4)** — `version.json` = 0.7.0+9, `main.dart.js` rebuilt Nov 12
  10:12 UTC. The 12:10 DECISION NEEDED still stands, now wider:
  (a) re-scope to the current 0.7.0 build, (b) rebuild Phase 4
  0.4.0+4 from source, or (c) fold into the quit-tracker/nutrition
  verification.
- **Siblings STILL actively working** (observed 14:10): flutter_tester
  pid 21259 (started 10:06 UTC), v391 Chrome pid 1910 (10:00 UTC),
  serve-web pid 38824 (10:17 UTC). Did NOT touch any sibling process.
- Still owed: 04, 05, 06, 07, 08, 10, 11, 12 (8 shots); 03 + 09 PASS
  evidence still stands from the 11:40 run.

## RETRY 2026-11-12 13:40–13:42 Tehran — STOPPED: loopback HTTP broken AGAIN (environment check 1 failed)
- **Loopback HTTP BROKEN again** (the documented intermittent VM failure):
  `curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1:8765/` returns
  **000** (one attempt; the pattern from 12:40 was identical and a retry
  there added nothing). No server is LISTENing on 8765 right now (no
  serve-web.py process found; `ss`/`netstat` show no 8765 listener).
  Per the task body: STOPPED here — did not start a fresh server (it
  would fail the same way), did not probe Chrome (check 1 already
  failed), no screenshots taken, no report verdicts touched, cron
  `phase4-verification-retry` left in place.
- **A sibling is ACTIVELY working right now** (observed 13:40): a
  `flutter build web --release` (pid 29105, started 10:10 UTC) plus a
  `flutter test` run (flutter_tester pid 21259, started 10:06 UTC) are
  running — the disk build is being rebuilt under us again. Did NOT
  touch any sibling process.
- **Disk build STILL 0.6.0+7, not the Phase 4 build (0.4.0+4)** —
  `version.json` = 0.6.0+7. The 12:10 DECISION NEEDED still stands
  unresolved: (a) re-scope to 0.6.0, (b) rebuild Phase 4 0.4.0+4 from
  source, or (c) fold into the quit-tracker/nutrition verification.
- Still owed: 04, 05, 06, 07, 08, 10, 11, 12 (8 shots); 03 + 09 PASS
  evidence still stands from the 11:40 run.

## RETRY 2026-11-12 12:40–12:42 Tehran — STOPPED: loopback HTTP broken AGAIN (environment check 1 failed)
- **Loopback HTTP BROKEN again** (the documented intermittent VM failure):
  sibling's server pid 63144 still LISTENs on 8765, but `curl
  http://127.0.0.1:8765/` returns **000 / Empty reply from server** (3
  attempts). A fresh `python3 -m http.server 8766` on a different port
  also returned **000** — so it is loopback itself, not that one server.
  Per the task body: STOPPED here. No screenshots taken, no report
  verdicts touched, cron `phase4-verification-retry` left in place.
- **Shell-write EPERM is back too** (echo to /tmp failed with
  «Operation not permitted» during the 8766 probe). The fresh 8766
  server did not survive / left no stray process (no listener, no
  http.server process found afterwards). The sibling's server pid 63144
  was NOT touched.
- **Disk build STILL 0.6.0+7, not the Phase 4 build (0.4.0+4)** —
  `main.dart.js` md5 c9bd3599… (rebuilt 08:31 UTC, after the 12:10 check).
  The 12:10 DECISION NEEDED still stands unresolved: (a) re-scope to
  0.6.0, (b) rebuild Phase 4 0.4.0+4 from source, or (c) fold into the
  quit-tracker/nutrition verification. A sibling is STILL actively
  working (nutrition_test wrapper pid 80283, started 09:09).
- Chrome was NOT probed this run (check 1 already failed — stop per
  the task body). Still owed: 04, 05, 06, 07, 08, 10, 11, 12 (8 shots);
  03 + 09 PASS evidence still stands from the 11:40 run.

## RETRY 2026-11-12 13:10–13:11 Tehran — STOPPED: loopback OK, Chrome still SIGTRAP (environment check 2 failed)
- **Loopback HTTP RECOVERED**: server on 8765 returns **200**
  (sibling's server, pid 81459, started 09:19 UTC by a sibling bash
  that killed 63144 first — did NOT touch it).
- **Headless Chrome STILL BLOCKED**: chrome-headless-shell
  (`chromium_headless_shell-1248`) died at startup with
  **SIGTRAP (Trace/breakpoint trap)** on a real launch with remote
  debugging (port 9346, throwaway profile); no /json listener.
  `--version` still prints (Google Chrome for Testing 156.0.8078.4).
  The VM block has not cleared.
- Per the task body: STOPPED here. No screenshots taken, no report
  verdicts touched, cron `phase4-verification-retry` left in place.
- **Disk build STILL 0.6.0+7, not the Phase 4 build (0.4.0+4)** —
  `version.json` = 0.6.0+7. The 12:10 DECISION NEEDED still stands
  unresolved: (a) re-scope to 0.6.0, (b) rebuild Phase 4 0.4.0+4 from
  source, or (c) fold into the quit-tracker/nutrition verification.
  No sibling flutter_tester/chrome processes visible now (only the
  sibling's serve-web.py on 8765), but the decision is still needed
  before any shot on the 0.6.0 build can count as Phase 4 evidence.
- Still owed: 04, 05, 06, 07, 08, 10, 11, 12 (8 shots); 03 + 09 PASS
  evidence still stands from the 11:40 run.

# Phase 4 visual verification — PARTIAL (2026-11-12 ~06:40 Tehran)

## RETRY 2026-11-12 12:10–12:15 Tehran — ENVIRONMENT RECOVERED, BOOT FIXED, but Phase 4 build GONE — DECISION NEEDED, shots NOT taken
- Environment **RECOVERED**: server on 8765 returns 200 (sibling's
  server, pid 63144 — did NOT restart or touch it); chrome-headless-shell
  `--version` OK and a real launch answered on /json (probe port 9347,
  throwaway profile, since deleted).
- **Boot failure FIXED**: the 0.6.0+7 build now boots. Probe screenshot
  (read with my own eyes, then deleted) showed the home screen rendering
  fully — Persian, correct Jalali date «پنجشنبه، ۲۱ آبان ۱۴۰۵», bottom
  nav, Bento cards. Console: only the known harmless Roboto woff2
  ERR_TUNNEL_CONNECTION_FAILED; NO MissingPluginException.
- **Disk build is STILL 0.6.0+7, NOT the Phase 4 build (0.4.0+4).** No
  copy of the Phase 4 build exists on disk (no git repo in the app dir,
  no zip found). The Phase 4 build cannot be restored from disk as-is.
- **Did NOT capture the 8 owed shots** (04, 05, 06, 07, 08, 10, 11, 12).
  Per the 11:40 decision, later-build shots must not be presented as
  Phase 4 evidence without a decision — and three fresh reasons:
  (1) the sibling is ACTIVELY working right now (flutter_tester pid
  10026 since 08:04 UTC, chrome on port 9362 with the quit-tracker
  profile) — a rebuild could land mid-capture again, exactly as at
  11:40; (2) loading the shared phase4 profile (schema v4 seed) into
  the 0.6.0 build (schema v5) would run a migration and destroy the
  pristine Phase 4 seed state; (3) the 0.6.0 bottom nav now has 9 tabs
  (تغذیه and ترک عادت added), so the Phase 4 coordinate sheet
  (e.g. یادگیری at 84,800) is WRONG for this build.
- **DECISION NEEDED (user / main agent):** (a) re-scope Phase 4 visual
  verification to the current 0.6.0 build (verify the learning features
  there, re-seed or accept the migrated profile, update the report's
  version line), or (b) rebuild the Phase 4 0.4.0+4 build from source
  (no git — may need the sibling's help / a source snapshot), or
  (c) fold the Phase 4 shots into the quit-tracker/nutrition
  verification already running on 0.6.0. Until one is chosen, this cron
  keeps finding the same state.
- Report verdicts left as OWED; cron `phase4-verification-retry` left in
  place. Probe files removed. The 2 PASS shots (03, 09) still stand as
  Phase 4 evidence from the 11:40 run.

## RETRY 2026-11-12 11:40–11:53 Tehran — PARTIAL PROGRESS, then BLOCKED by a concurrent rebuild (not the VM)
- Environment **RECOVERED** at 11:40: fresh `tools/serve-web.py 8765`
  serves `app/build/web`, `curl` 200; chrome-headless-shell answers on
  its /json endpoint (HeadlessChrome/156.0.8078.4). The VM block cleared.
- **02 shots captured and read, PASS: `03-path-detail-mobile.png` and
  `09-specialists-mobile.png`** (details below). Report verdicts left as
  OWED per the task body (report updates only on FULL success); the PASS
  evidence is recorded here so the next run can carry it into the report.
- **STOPPED at shot 10:** from ~11:48 the app no longer boots — blank
  page, uncaught `MissingPluginException` from a microtask at startup
  (main.dart.js, `Error__throw` ← `call$0` ← `_microtaskLoop`), even
  with a completely fresh Chrome profile. Same failure on the new build
  after it finished rebuilding (probe port 9359, fresh profile).
- **Root cause — a CONCURRENT sibling run rebuilt the app under me:**
  another process (a `flutter_tester` run, pid 10026, started 08:04 UTC,
  plus a bash process pid 36860) killed my server (pid 24520) at 08:17
  UTC and restarted it, and rebuilt `app/build/web`: `version.json` is
  now **0.6.0+7** (Phase 4 build was 0.4.0+4), `main.dart.js` md5 changed
  7566d6de… → ab1e0ad7…, `flutter_bootstrap.js`/`index.html` rewritten
  08:19:57 UTC, `main.dart.js`/`drift_worker.*`/`sqlite3.wasm` rewritten
  08:21:58–08:22:01 UTC. The Phase 4 build NO LONGER EXISTS on disk, so
  no further Phase 4 shot taken now would be evidence for the Phase 4
  build — and the new 0.6.0 build does not boot (blank page), so no shots
  are possible at all until that boot failure is fixed. The sibling
  (quit-tracker verification) owns that build/boot problem now.
- Did NOT touch the sibling's server (pid 36862, still serving the new
  build) or its processes. My temp probe files/profiles were removed.
- Still owed: 04, 05, 06, 07, 08, 10, 11, 12 (8 shots). Next run must
  FIRST check what build is on disk and whether it boots; if the disk
  build is still not the Phase 4 build, do not present later-build shots
  as Phase 4 evidence — that needs a decision, not a silent substitution.

## PASS this run (read pixel-by-pixel)
- `03-path-detail-mobile.png` — **PASS.** Path detail renders: title
  «ژاپنی (دولینگو)», starter-template disclaimer, «۰ از ۸ مرحله» with
  thin progress bar, blue «شروع آزمون» + outlined «ثبت جلسه مطالعه»
  buttons, 8 steps each with checkbox + delete icon, «+ مرحله جدید»,
  «پرسش‌های آزمون» section starting below. Steps: هیراگانا، کاتاکانا،
  سلام و معرفی خود، اعداد ۱ تا ۱۰۰، واژگان پایه N5، ذرات پایه، افعال
  پایه، کانجی پایه N5. NOTE (VM-only, not an app bug): Japanese glyphs
  inside step titles render BLANK — e.g. «سلام و معرفی خود ( )»,
  «ذرات پایه ( )» — because Noto Sans JP woff2 fails to load in this VM
  (fonts.gstatic.com ERR_TUNNEL_CONNECTION_FAILED, same as the known
  Roboto note). Persian text renders fine; on the user's phone the
  Japanese should load. Measured: first step checkbox ≈ (59,317);
  «شروع آزمون» button ≈ (283,218). The detail page hides the bottom
  nav — go back via the arrow at (362,28) before tapping a tab.
- `09-specialists-mobile.png` — **PASS.** «مربیان تخصصی» segment
  selected; 8 specialist coaches listed: مربی زمان، مربی یادگیری
  (badge ۱)، مربی تناسب، مربی آرامش، مربی کسب‌وکار، مربی فنی، مربی زبان
  (badge ۱)، مربی موسیقی (8th, below the fold — 7 visible in one
  viewport). Learning + language badges fire exactly as expected for
  the idle pilot path; other coaches show collapsed chevrons (honest
  no-data states until expanded). MINOR COSMETIC: when selected, the
  «مربیان تخصصی» pill's label wraps MID-WORD («مربیا / ن / تخص / صی»)
  because the ✓ checkmark shrinks the label width — the unselected
  pill wraps cleanly («مربیان / تخصصی»). Worth a fix, not a fail.
  Measured: learning coach card centre ≈ (195,393).

## COORDINATE CORRECTION (measure, don't eyeball — this run's lesson)
- The Coach segment row is at **y≈73–110, centre y≈92** (measured by
  pixel scan of the green selected pill: x 285–372, y 73–110). My first
  taps at y=115/118/120 MISSED below the row — that is why the segment
  would not switch, not a widget problem. Correct tap for «مربیان
  تخصصی»: (62,92). The RESUME's old «y≈113» figure is WRONG for the
  Coach tab; re-measure the Learning segments from a real shot too
  before tapping them (they may also sit higher than 113).
- Nav taps (84,800) یادگیری / (139,800) مربی, pilot card (195,180),
  back arrow (362,28) all verified working this run.

## RETRY 2026-11-12 11:10 Tehran — STILL BLOCKED (loopback recovered, Chrome still SIGTRAP)
- Loopback HTTP **RECOVERED**: fresh `tools/serve-web.py 8765` (started as a
  tracked background exec, since `nohup ... &` dies when the shell exits)
  serves `app/build/web`; `curl http://127.0.0.1:8765/` returns **200**
  (also /index.html 200). External egress still 200.
- Headless Chrome **STILL BLOCKED**: chrome-headless-shell
  (`chromium_headless_shell-1248`) died at startup with **SIGTRAP
  (signal 5)**, dbus errors only, no /json listener (curl exit 7 on
  :9345). Note: `--version` DOES print (Google Chrome for Testing
  156.0.8078.4, exit 0) — the crash happens only on a real launch with
  remote debugging, same as the 10:40 retry. The VM block has not cleared.
- Per the task body: STOPPED here. No screenshots taken, no report
  verdicts touched, cron `phase4-verification-retry` left in place.
  The test server was killed (SIGTERM via its tracked session); port 8765
  is free.
- Still owed: the same 10 shots listed below (03–12).

## RETRY 2026-11-12 10:40 Tehran — STILL BLOCKED (partial recovery)
- Loopback HTTP **RECOVERED**: fresh `tools/serve-web.py 8765` serves
  `app/build/web` and `curl http://127.0.0.1:8765/` returns **200**
  (the ~06:36 loopback failure is gone).
- Headless Chrome **STILL BLOCKED**: chrome-headless-shell
  (`chromium_headless_shell-1248`) died at startup with **SIGTRAP
  (signal 5)**, dbus errors only, no /json listener (curl exit 7 on
  :9341). Full Playwright chromium (`chromium-1248/chrome-linux64/
  chrome --headless=new`) died the same way — **SIGTRAP, silent exit**,
  no /json listener on :9342. Two binaries, same failure: the VM block
  has not cleared.
- Per the task body: STOPPED here. No screenshots taken, no report
  verdicts touched, cron `phase4-verification-retry` left in place.
  The wedged test server was killed by exact PID; port 8765 is free.
- Still owed: the same 10 shots listed below (03–12).

Code + tests + web build are DONE and verified (see PHASE4-REPORT.md).
Visual verification is BLOCKED by the environment, not the app: at ~06:36
Tehran headless Chrome stopped starting (all binaries: chrome-headless-shell,
full Playwright chromium, /usr/bin/google-chrome — all exit silently, no log)
AND loopback HTTP broke at the same time (servers LISTEN but every connection
gets an empty reply; external egress still 200). This is the documented
intermittent VM failure (Phase 2/3 history: SIGTRAP/SIGILL at Chrome startup,
clears after a VM swap). Nothing in the app caused it. Cron
`phase4-verification-retry` (every 30m, goal-owned) retries from here.

## DONE — read pixel-by-pixel, PASS
- `01-home-mobile.png` — home renders: RTL Persian, correct Jalali
  (پنجشنبه، ۲۱ آبان ۱۴۰۵ / November 12, 2026), blue primary, 7 bottom-nav
  tabs. Minor pre-existing note (Phase 2 home, NOT Phase 4): the two Bento
  cards in row 2 have uneven heights («فعالیت بعدی» shorter than
  «پیشرفت امروز»).
- `02-learning-mobile.png` — Learning tab: 3 segments (مسیرها / مرور امروز /
  کارنامه) and the Japanese pilot path «ژاپنی (دولینگو)» seeded with its
  starter-template description and «۰ از ۸ مرحله».
- Console: only the known harmless Roboto woff2 ERR_TUNNEL_CONNECTION_FAILED
  (fonts.gstatic.com unreachable from VM) on every run.

## Seeded data (in shared profile — do NOT delete it)
Profile: `verification/phase4/.cdp-p4-profile` (in workspace, NOT /tmp —
/tmp was wiped mid-run by a VM swap in Phase 3; the /tmp copy is stale).
IndexedDB holds the pilot path (8 steps, 3 quiz questions). NO learning
activity has been logged yet (no step completed, no study log, no quiz
attempt), so the pilot path's lastActivityDay is still null — the learning
and language specialist coaches should still fire. Capture the specialists
shots BEFORE completing any step, or they may go silent.

## STILL OWED (in order)
1. `03-path-detail-mobile.png` — Learning tab → tap pilot card (195,180) →
   detail page: 8 steps, progress bar, شروع آزمون + ثبت جلسه مطالعه buttons.
2. `09-specialists-mobile.png` — Coach tab (139,800) → 4th segment
   «مربیان تخصصی» → 8 coach cards. Expect learning + language suggestions
   (pilot idle); other coaches show honest no-data states.
3. `10-specialist-expanded-mobile.png` — tap the learning (or language)
   coach card → its suggestions WITH evidence lines («بر اساس داده: …»).
4. `04-step-completed-mobile.png` — back in path detail, tap the first
   step's checkbox → progress «۱ از ۸ مرحله».
5. `05-quiz-mobile.png` — tap «شروع آزمون» → Q1 with 4 choices.
   Measure choice positions from this shot; do NOT eyeball.
6. `06-quiz-result-mobile.png` — answer all 3 questions → result screen
   with the score (e.g. «۳ از ۳»). The attempt is stored; report card
   will show it.
7. `07-review-queue-mobile.png` — Learning → «مرور امروز» segment.
   EXPECTED honest empty state: the completed step's next review is
   TOMORROW (interval 1 day), so nothing is due today. Screenshot it and
   record that; the due logic itself is proven by the unit test
   (learning_test: dueReviews with a back-dated review day).
8. `08-report-card-mobile.png` — Learning → «کارنامه» segment: pilot card
   with ۱/۸ steps, ۱ quiz attempt + score, streak.
9. `11-learning-desktop.png` + `12-specialists-desktop.png` — 1280×800,
   same profile: Learning list, then Coach → specialists.

## Coordinates (measured from real screenshots — do NOT eyeball)
- Bottom nav (mobile 390×844, RTL, left→right): تنظیمات ~28, یادگیری ~84,
  مربی ~139, عادت‌ها ~195, تقویم ~251, وظایف ~307, خانه ~362. Verified
  working taps: (84,800) → یادگیری; (307,800) → وظایف. Nav y 800–815.
- Learning segments y≈113: مسیرها ~329, مرور امروز ~195, کارنامه ~60.
- Pilot path card center (195,180).
- Coach segments: 4 segments; «مربیان تخصصی» is the 4th (rightmost in RTL
  ≈ x 60–90 — measure from the Coach screenshot before tapping).
- Task `--do "type:..."` MUST be shell-quoted or spaces split the arg.
- App clock is UTC in the browser: «today» = Nov 12 = ۲۱ آبان ۱۴۰۵.

## Environment notes (for the retry run)
- FIRST verify the environment recovered: `curl -s -o /dev/null -w
  "%{http_code}" http://127.0.0.1:8765/` must be 200 AND a chrome
  headless-shell launch must answer on its /json endpoint. If either
  fails, STOP, update this file with the time, and leave the cron alone.
- Server: restart fresh — `python3 -u tools/serve-web.py 8765` from
  ~/workspace/personal-life-os (serves app/build/web). Kill a stale one by
  exact PID only — NEVER `pkill -f` (it SIGTERMs your own shell).
- Driver: `verification/phase2/cdp-shot.mjs` (supports `--do shot:path`
  mid-run). Chrome: `~/.cache/ms-playwright/chromium_headless_shell-1248/
  chrome-headless-shell-linux64/chrome-headless-shell`. Profile:
  `verification/phase4/.cdp-p4-profile` (use --profile with this path).
- Ports: use fresh --port values per run (934x). If a port is taken by a
  stale server, kill by exact PID.
- On full success: update PHASE4-REPORT.md section 3 (one verdict line per
  shot), mark the phase visually verified, then `cron.remove` id
  `phase4-verification-retry`. Do NOT mark verified without all 10 shots
  read by your own eyes.
