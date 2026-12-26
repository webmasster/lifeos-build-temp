import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/focus/focus_logic.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/focus/focus_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FocusRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.ensureReady();
    repo = FocusRepository(db);
    // FK 787: focus_sessions.task_id REFERENCES tasks(id) with
    // PRAGMA foreign_keys = ON, so the parent task rows must exist
    // before any session references them.
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    for (final taskId in ['task-1', 'task-2']) {
      await db.customInsert(
        'INSERT INTO tasks (id, title, created_at, updated_at) '
        'VALUES (?, ?, ?, ?)',
        variables: [
          Variable.withString(taskId),
          Variable.withString('وظیفه $taskId'),
          Variable.withInt(nowMs),
          Variable.withInt(nowMs),
        ],
      );
    }
  });

  tearDown(() async {
    await db.close();
  });

  group('schema v9 migration', () {
    test('v9 tables exist after ensureReady', () async {
      expect(await db.hasV9Schema(), isTrue);
      expect(await db.hasV8Schema(), isTrue);
      expect(db.schemaVersion, 15);
    });

    test('deleteAllLocalData removes focus rows', () async {
      final id = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        plannedMinutes: 25,
        endsAt: DateTime.now().add(const Duration(minutes: 25)),
      );
      await repo.finishSession(id, status: 'complete', realMinutes: 25);
      expect((await repo.listSessions()).length, 1);
      await db.deleteAllLocalData();
      expect(await repo.listSessions(), isEmpty);
      expect((await repo.getSettings()).cycleCompleted, 0);
    });
  });

  group('settings', () {
    test('defaults are 25/5/15 after 4, auto-break on', () async {
      final settings = await repo.getSettings();
      expect(settings.focusMinutes, 25);
      expect(settings.shortBreakMinutes, 5);
      expect(settings.longBreakMinutes, 15);
      expect(settings.sessionsBeforeLong, 4);
      expect(settings.autoStartBreak, isTrue);
      // Classic law auto-sequence: next focus also starts itself.
      expect(settings.autoStartFocus, isTrue);
      expect(settings.dailyGoalSessions, 4);
      expect(settings.mode, FocusMode.pomodoro);
      expect(settings.cycleCompleted, 0);
    });

    test('save round-trips and clamps out-of-range values', () async {
      final saved = await repo.saveSettings(
        FocusSettings(
          focusMinutes: 120,
          shortBreakMinutes: 0,
          longBreakMinutes: 90,
          sessionsBeforeLong: 9,
          autoStartBreak: false,
          autoStartFocus: true,
          dailyGoalSessions: 20,
          mode: FocusMode.flow,
          cycleCompleted: 2,
        ),
      );
      expect(saved.focusMinutes, 90);
      expect(saved.shortBreakMinutes, 1);
      expect(saved.longBreakMinutes, 60);
      expect(saved.sessionsBeforeLong, 6);
      expect(saved.autoStartBreak, isFalse);
      expect(saved.autoStartFocus, isTrue);
      expect(saved.dailyGoalSessions, 12);
      expect(saved.mode, FocusMode.flow);
      expect(saved.cycleCompleted, 2);

      final reloaded = await repo.getSettings();
      expect(reloaded.focusMinutes, 90);
      expect(reloaded.mode, FocusMode.flow);
    });

    test('setCycleCompleted only moves the counter', () async {
      await repo.setCycleCompleted(3);
      final settings = await repo.getSettings();
      expect(settings.cycleCompleted, 3);
      expect(settings.focusMinutes, 25);
    });
  });

  group('sessions', () {
    test('start + complete records planned minutes as real', () async {
      final now = DateTime.now();
      final id = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        taskId: 'task-1',
        taskTitleSnapshot: 'خواندن فصل ۷',
        plannedMinutes: 25,
        endsAt: now.add(const Duration(minutes: 25)),
        startedAt: now,
      );
      final running = await repo.getRunningSession();
      expect(running, isNotNull);
      expect(running!.id, id);
      expect(running.status, 'running');
      expect(running.taskId, 'task-1');
      expect(running.taskTitleSnapshot, 'خواندن فصل ۷');

      final finished = await repo.finishSession(
        id,
        status: 'complete',
        realMinutes: 25,
      );
      expect(finished.isFinished, isTrue);
      expect(finished.realMinutes, 25);
      expect(await repo.getRunningSession(), isNull);
    });

    test('partial finish keeps the real minutes, not zero', () async {
      final id = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        plannedMinutes: 25,
        endsAt: DateTime.now().add(const Duration(minutes: 25)),
      );
      final finished = await repo.finishSession(
        id,
        status: 'partial',
        realMinutes: 12,
      );
      expect(finished.status, 'partial');
      expect(finished.realMinutes, 12);
      expect(finished.countsAsFocus, isTrue);
    });

    test('skipped session does not count as focus', () async {
      final id = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        plannedMinutes: 25,
        endsAt: DateTime.now().add(const Duration(minutes: 25)),
      );
      final finished = await repo.finishSession(
        id,
        status: 'skipped',
        realMinutes: 10,
      );
      expect(finished.countsAsFocus, isFalse);
      expect(await repo.focusSessionsToday(), 0);
      expect(await repo.focusMinutesForDay(
        dayEpoch(DateTime.now()),
      ), 0);
    });

    test('pause stores remaining, resume restores the end time',
        () async {
      final now = DateTime.now();
      final id = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        plannedMinutes: 25,
        endsAt: now.add(const Duration(minutes: 25)),
        startedAt: now,
      );
      await repo.pauseSession(id, 1200);
      final paused = (await repo.getSession(id))!;
      expect(paused.status, 'paused');
      expect(paused.pausedRemainingSeconds, 1200);
      expect(paused.endsAt, isNull);

      final resumeEndsAt = now.add(const Duration(minutes: 20));
      await repo.resumeSession(id, resumeEndsAt);
      final resumed = (await repo.getSession(id))!;
      expect(resumed.status, 'running');
      // SQLite stores DateTime at millisecond precision; compare at
      // that precision, not Dart's microsecond precision.
      expect(
        resumed.endsAt!.millisecondsSinceEpoch,
        resumeEndsAt.millisecondsSinceEpoch,
      );
      expect(resumed.pausedRemainingSeconds, isNull);
    });

    test('extend updates planned minutes and end time', () async {
      final now = DateTime.now();
      final id = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        plannedMinutes: 25,
        endsAt: now.add(const Duration(minutes: 25)),
        startedAt: now,
      );
      final newEndsAt = now.add(const Duration(minutes: 30));
      await repo.extendSession(
        id,
        newPlannedMinutes: 30,
        newEndsAt: newEndsAt,
      );
      final extended = (await repo.getSession(id))!;
      expect(extended.plannedMinutes, 30);
      expect(
        extended.endsAt!.millisecondsSinceEpoch,
        newEndsAt.millisecondsSinceEpoch,
      );
    });

    test('shiftSessionStart moves the start (Flow resume)', () async {
      final now = DateTime.now();
      final id = await repo.startSession(
        type: 'flow',
        phase: FocusPhase.flowFocus,
        plannedMinutes: 0,
        startedAt: now,
      );
      final newStart = now.subtract(const Duration(minutes: 30));
      await repo.shiftSessionStart(id, newStart);
      final shifted = (await repo.getSession(id))!;
      expect(
        shifted.startedAt.millisecondsSinceEpoch,
        newStart.millisecondsSinceEpoch,
      );
    });

    test('history lists newest first and deletes', () async {
      final first = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        plannedMinutes: 25,
        endsAt: DateTime.now().add(const Duration(minutes: 25)),
      );
      await repo.finishSession(first, status: 'complete', realMinutes: 25);
      final second = await repo.startSession(
        type: 'break',
        phase: FocusPhase.shortBreak,
        plannedMinutes: 5,
        endsAt: DateTime.now().add(const Duration(minutes: 5)),
      );
      await repo.finishSession(second, status: 'complete', realMinutes: 5);
      final sessions = await repo.listSessions();
      expect(sessions.length, 2);
      expect(sessions.first.type, 'break');
      await repo.deleteSession(second);
      final remaining = await repo.listSessions();
      expect(remaining.length, 1);
      expect(remaining.first.id, first);
    });
  });

  group('task progress and stats', () {
    test('completedFocusForTask counts complete + partial, not skipped',
        () async {
      final complete = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        taskId: 'task-1',
        plannedMinutes: 25,
        endsAt: DateTime.now().add(const Duration(minutes: 25)),
      );
      await repo.finishSession(
        complete,
        status: 'complete',
        realMinutes: 25,
      );
      final partial = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        taskId: 'task-1',
        plannedMinutes: 25,
        endsAt: DateTime.now().add(const Duration(minutes: 25)),
      );
      await repo.finishSession(partial, status: 'partial', realMinutes: 10);
      final skipped = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        taskId: 'task-1',
        plannedMinutes: 25,
        endsAt: DateTime.now().add(const Duration(minutes: 25)),
      );
      await repo.finishSession(skipped, status: 'skipped', realMinutes: 5);
      final other = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        taskId: 'task-2',
        plannedMinutes: 25,
        endsAt: DateTime.now().add(const Duration(minutes: 25)),
      );
      await repo.finishSession(other, status: 'complete', realMinutes: 25);

      expect(await repo.completedFocusForTask('task-1'), 2);
      expect(await repo.completedFocusForTask('task-2'), 1);
      expect(await repo.completedFocusForTask('task-3'), 0);
    });

    test('today stats count only finished focus/flow sessions',
        () async {
      expect(await repo.focusSessionsToday(), 0);
      final id = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        plannedMinutes: 25,
        endsAt: DateTime.now().add(const Duration(minutes: 25)),
      );
      await repo.finishSession(id, status: 'complete', realMinutes: 25);
      final breakId = await repo.startSession(
        type: 'break',
        phase: FocusPhase.shortBreak,
        plannedMinutes: 5,
        endsAt: DateTime.now().add(const Duration(minutes: 5)),
      );
      await repo.finishSession(breakId, status: 'complete', realMinutes: 5);
      expect(await repo.focusSessionsToday(), 1);
      expect(
        await repo.focusMinutesForDay(dayEpoch(DateTime.now())),
        25,
      );
    });

    test('last7Days has 7 entries with today last', () async {
      final id = await repo.startSession(
        type: 'flow',
        phase: FocusPhase.flowFocus,
        plannedMinutes: 0,
        startedAt: DateTime.now(),
      );
      await repo.finishSession(id, status: 'complete', realMinutes: 40);
      final days = await repo.last7Days();
      expect(days.length, 7);
      expect(days.last.minutes, 40);
      expect(days.first.minutes, 0);
    });

    test('streak is 0 before, 1 after one today, 2 with yesterday',
        () async {
      expect(await repo.focusStreak(), 0);
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final oldId = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        plannedMinutes: 25,
        startedAt: yesterday,
        endsAt: yesterday.add(const Duration(minutes: 25)),
      );
      await repo.finishSession(
        oldId,
        status: 'complete',
        realMinutes: 25,
        endedAt: yesterday.add(const Duration(minutes: 25)),
      );
      expect(await repo.focusStreak(), 1);
      final todayId = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        plannedMinutes: 25,
        endsAt: DateTime.now().add(const Duration(minutes: 25)),
      );
      await repo.finishSession(
        todayId,
        status: 'complete',
        realMinutes: 25,
      );
      expect(await repo.focusStreak(), 2);
    });
  });
}
