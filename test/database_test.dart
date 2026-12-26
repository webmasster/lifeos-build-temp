import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/data/database/app_database.dart';

AppDatabase openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  test('v1 migration creates all tables', () async {
    final db = openTestDb();
    addTearDown(db.close);
    final tables = await db.tableNames();
    for (final name in ['profiles', 'settings', 'tasks', 'habits', 'goals']) {
      expect(tables, contains(name));
    }
  });

  test('profile upsert and read back', () async {
    final db = openTestDb();
    addTearDown(db.close);
    expect(await db.getLocalProfile(), isNull);

    final now = DateTime.now().millisecondsSinceEpoch;
    await db.upsertProfile(
      ProfilesCompanion(
        id: const Value('local-profile'),
        displayName: const Value('محمدرضا'),
        wakeTime: const Value('06:30'),
        sleepTime: const Value('23:00'),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    final row = await db.getLocalProfile();
    expect(row?.displayName, 'محمدرضا');
    expect(row?.wakeTime, '06:30');
    expect(row?.sleepTime, '23:00');

    // Second upsert updates the same single row instead of duplicating it.
    await db.upsertProfile(
      ProfilesCompanion(
        id: const Value('local-profile'),
        displayName: const Value('محمدرضا صفری'),
        wakeTime: const Value('06:30'),
        sleepTime: const Value('23:00'),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    final rows = await db.select(db.profiles).get();
    expect(rows.length, 1);
    expect(rows.first.displayName, 'محمدرضا صفری');
  });

  test('Phase 2 tables start empty', () async {
    final db = openTestDb();
    addTearDown(db.close);
    final c = await db.counts();
    expect((c.tasks, c.habits, c.goals), (0, 0, 0));
  });

  test('deleteAllLocalData clears the profile', () async {
    final db = openTestDb();
    addTearDown(db.close);
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.upsertProfile(
      ProfilesCompanion(
        id: const Value('local-profile'),
        displayName: const Value('محمدرضا'),
        wakeTime: const Value('06:30'),
        sleepTime: const Value('23:00'),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    expect(await db.getLocalProfile(), isNotNull);
    await db.deleteAllLocalData();
    expect(await db.getLocalProfile(), isNull);
  });

  test('v2 schema: new tables and columns exist after ensureReady',
      () async {
    final db = openTestDb();
    addTearDown(db.close);
    await db.ensureReady();
    expect(await db.hasV2Schema(), isTrue);
    final tables = await db.tableNames();
    for (final name in [
      'projects',
      'habit_logs',
      'scheduled_notifications',
    ]) {
      expect(tables, contains(name));
    }
  });

  test('ensureReady is idempotent and keeps existing data', () async {
    final db = openTestDb();
    addTearDown(db.close);
    await db.ensureReady();
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.upsertProfile(
      ProfilesCompanion(
        id: const Value('local-profile'),
        displayName: const Value('محمدرضا'),
        wakeTime: const Value('06:30'),
        sleepTime: const Value('23:00'),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    // A second call must not drop or duplicate anything.
    await db.ensureReady();
    await db.ensureReady();
    expect(await db.hasV2Schema(), isTrue);
    expect((await db.getLocalProfile())?.displayName, 'محمدرضا');
  });

  test('v2 columns have safe defaults for old rows', () async {
    final db = openTestDb();
    addTearDown(db.close);
    await db.ensureReady();
    // Insert a task the "v1 way" (only v1 columns) — the v2 columns
    // must default instead of failing.
    await db.customInsert(
      'INSERT INTO tasks (id, title, notes, due_at, priority, status, '
      'created_at, updated_at, deleted_at) '
      'VALUES (?, ?, NULL, NULL, 1, ?, ?, ?, NULL)',
      variables: [
        Variable.withString('legacy-task'),
        Variable.withString('وظیفه قدیمی'),
        Variable.withString('open'),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
      ],
    );
    final rows = await db
        .customSelect(
          'SELECT project_id, completed_at, notify_minutes_before '
          'FROM tasks WHERE id = ?',
          variables: [Variable.withString('legacy-task')],
        )
        .getSingle();
    expect(rows.readNullable<String>('project_id'), isNull);
    expect(rows.readNullable<int>('completed_at'), isNull);
    expect(rows.read<int>('notify_minutes_before'), 0);
  });
}
