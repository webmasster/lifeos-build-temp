import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/focus/focus_logic.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/data/database/backup_service.dart';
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
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await db.customInsert(
      'INSERT INTO tasks (id, title, created_at, updated_at) '
      'VALUES (?, ?, ?, ?)',
      variables: [
        Variable.withString('task-1'),
        Variable.withString('Write report'),
        Variable.withInt(nowMs),
        Variable.withInt(nowMs),
      ],
    );
  });

  tearDown(() async => db.close());

  test('schema v13 with interruptions table', () async {
    expect(db.schemaVersion, 15);
    final rows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type='table' "
          "AND name='focus_interruptions'",
        )
        .get();
    expect(rows.length, 1);
  });

  test('presets match and custom rhythm matches none', () {
    expect(
      matchingPreset(
        focusMinutes: 25,
        shortBreakMinutes: 5,
        longBreakMinutes: 15,
        sessionsBeforeLong: 4,
      )?.id,
      'classic',
    );
    expect(
      matchingPreset(
        focusMinutes: 50,
        shortBreakMinutes: 10,
        longBreakMinutes: 30,
        sessionsBeforeLong: 4,
      )?.id,
      'deep',
    );
    expect(
      matchingPreset(
        focusMinutes: 33,
        shortBreakMinutes: 5,
        longBreakMinutes: 15,
        sessionsBeforeLong: 4,
      ),
      isNull,
    );
  });

  test('completion rate and estimate verdict', () {
    expect(completionRate(complete: 3, partial: 1, voided: 1), 0.6);
    expect(completionRate(complete: 0, partial: 0, voided: 0), 0);
    final v = estimateVerdict(estimatedPomodorosCount: 8, actualPomodoros: 3);
    expect(v.remaining, 5);
    expect(v.shouldSplit, isTrue);
    expect(
      estimateVerdict(
        estimatedPomodorosCount: 4,
        actualPomodoros: 6,
      ).remaining,
      -2,
    );
  });

  test('interruption log bumps distractions and lists by session', () async {
    final id = await repo.startSession(
      type: 'focus',
      phase: FocusPhase.focus,
      taskId: 'task-1',
      taskTitleSnapshot: 'Write report',
      plannedMinutes: 25,
      endsAt: DateTime.now().add(const Duration(minutes: 25)),
    );
    await repo.addInterruption(
      sessionId: id,
      kind: InterruptionKind.internal,
      note: 'check messages later',
    );
    await repo.addInterruption(
      sessionId: id,
      kind: InterruptionKind.external,
      note: 'doorbell',
    );
    final list = await repo.interruptionsForSession(id);
    expect(list.length, 2);
    expect(list.first.kind, InterruptionKind.internal);
    expect(list.last.kind, InterruptionKind.external);
    final session = await repo.getSession(id);
    expect(session!.distractions, 2);
  });

  test('void keeps real minutes + reason, not counted as focus', () async {
    final id = await repo.startSession(
      type: 'focus',
      phase: FocusPhase.focus,
      taskId: 'task-1',
      taskTitleSnapshot: 'Write report',
      plannedMinutes: 25,
      endsAt: DateTime.now().add(const Duration(minutes: 25)),
    );
    final done = await repo.finishSession(
      id,
      status: 'voided',
      realMinutes: 9,
      voidReason: VoidReason.tired.name,
      note: 'too tired',
    );
    expect(done.status, 'voided');
    expect(done.voidReason, 'tired');
    expect(done.note, 'too tired');
    expect(done.countsAsFocus, isFalse);
    expect(await repo.completedFocusForTask('task-1'), 0);
    final month = await repo.rangeStats(30);
    expect(month.voided, 1);
    expect(month.minutes, 0);
  });

  test('range + per-task stats aggregate real rows', () async {
    for (var i = 0; i < 2; i++) {
      final id = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        taskId: 'task-1',
        taskTitleSnapshot: 'Write report',
        plannedMinutes: 25,
        endsAt: DateTime.now().add(const Duration(minutes: 25)),
      );
      await repo.finishSession(id, status: 'complete', realMinutes: 25);
      await repo.addInterruption(
        sessionId: id,
        kind: InterruptionKind.internal,
      );
    }
    final month = await repo.rangeStats(30);
    expect(month.complete, 2);
    expect(month.minutes, 50);
    expect(month.internalInterruptions, 2);
    expect(month.rate, 1.0);
    expect(month.bestHour, DateTime.now().hour);
    final perTask = await repo.perTaskStats();
    expect(perTask.single.sessions, 2);
    expect(perTask.single.minutes, 50);
  });

  test('strict + vibrate settings persist; estimate round-trips', () async {
    final saved = await repo.saveSettings(
      FocusSettings.defaults().copyWith(strictMode: true, vibrateOnEnd: false),
    );
    expect(saved.strictMode, isTrue);
    final loaded = await repo.getSettings();
    expect(loaded.strictMode, isTrue);
    expect(loaded.vibrateOnEnd, isFalse);
    expect(await repo.taskPomodoroEstimate('task-1'), isNull);
    await repo.setTaskPomodoroEstimate('task-1', 6);
    expect(await repo.taskPomodoroEstimate('task-1'), 6);
    await repo.setTaskPomodoroEstimate('task-1', null);
    expect(await repo.taskPomodoroEstimate('task-1'), isNull);
  });

  test('interruptions survive backup export/restore; delete-all wipes',
      () async {
    final id = await repo.startSession(
      type: 'focus',
      phase: FocusPhase.focus,
      taskId: 'task-1',
      taskTitleSnapshot: 'Write report',
      plannedMinutes: 25,
      endsAt: DateTime.now().add(const Duration(minutes: 25)),
    );
    await repo.addInterruption(
      sessionId: id,
      kind: InterruptionKind.external,
      note: 'call',
    );
    final service = BackupService(db);
    final json = await service.exportJson();
    await repo.deleteAllFocusData();
    expect(await repo.recentInterruptions(), isEmpty);
    final restored = await service.restoreFromJson(json);
    expect(restored['focus_interruptions'], 1);
    expect((await repo.recentInterruptions()).single.note, 'call');
  });
}
