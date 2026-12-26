import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart'
    show QueryExecutor, QueryExecutorUser, OpeningDetails;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/l10n/app_locale.dart';
import 'package:personal_life_os/core/l10n/strings_remnants.dart';
import 'package:personal_life_os/data/backup/auto_backup.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/data/database/backup_service.dart';

/// Phase 3 — data security & upgrade without data loss.
///
/// Covers the gaps the phase-1 audit found in the existing
/// suite: misleading backup-version errors, silently dropped
/// unknown backup columns, duplicate rows hidden by
/// INSERT OR REPLACE, restore proceeding without its promised
/// pre-restore snapshot, downgrade opening, destructive orphan
/// cleanup on every startup, and crash/interruption safety of
/// a save. Representative-data round-trip compares counts AND
/// content before/after.
///
/// NOTE: written in an environment without Flutter/Dart; these
/// tests still have to be executed in a Flutter environment
/// before anyone claims they pass.
class _BrokenKeyStore implements BackupKeyStore {
  @override
  Future<String?> readDeviceKey() async => throw StateError('no keystore');
  @override
  Future<void> writeDeviceKey(String base64Key) async =>
      throw StateError('no keystore');
  @override
  Future<void> deleteDeviceKey() async {}
}

class _StampUser implements QueryExecutorUser {
  const _StampUser(this.schemaVersion);
  @override
  final int schemaVersion;
  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

const _now = 1700000000000;

Future<void> _seedRepresentative(AppDatabase db) async {
  await db.customStatement(
    "INSERT INTO profiles (id, display_name, wake_time, sleep_time, "
    "created_at, updated_at) VALUES ('p1', 'محمدرضا', '06:30', "
    "'23:30', $_now, $_now)",
  );
  await db.customStatement(
    "INSERT INTO settings (key, value) VALUES ('theme', 'dark')",
  );
  await db.customStatement(
    "INSERT INTO projects (id, name, color_index, created_at, "
    "updated_at) VALUES ('pr1', 'پروژه', 1, $_now, $_now)",
  );
  await db.customStatement(
    "INSERT INTO goals (id, title, created_at, updated_at) "
    "VALUES ('g1', 'هدف', $_now, $_now)",
  );
  await db.customStatement(
    "INSERT INTO goal_milestones (id, goal_id, title, target_value, "
    "current_value, position, created_at, updated_at) VALUES "
    "('m1', 'g1', 'نقطه', 10, 3, 0, $_now, $_now)",
  );
  await db.customStatement(
    "INSERT INTO tasks (id, title, priority, status, project_id, "
    "goal_id, milestone_id, created_at, updated_at, "
    "notify_minutes_before) VALUES ('t1', 'کار مهم', 2, 'open', "
    "'pr1', 'g1', 'm1', $_now, $_now, 15)",
  );
  await db.customStatement(
    "INSERT INTO habits (id, title, created_at, updated_at, "
    "target_per_week) VALUES ('h1', 'مطالعه', $_now, $_now, 5)",
  );
  await db.customStatement(
    "INSERT INTO habit_logs (id, habit_id, day_epoch, created_at) "
    "VALUES ('hl1', 'h1', 20000, $_now)",
  );
}

Future<int> _count(AppDatabase db, String table) async {
  final row = await db
      .customSelect('SELECT COUNT(*) AS c FROM $table')
      .getSingle();
  return row.read<int>('c');
}

String _docWithTables(Map<String, Object?> tables) => jsonEncode({
  'format': 'personal-life-os-backup',
  'formatVersion': 1,
  'schemaVersion': 12,
  'exportedAt': '2026-12-24T00:00:00.000Z',
  'tables': tables,
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // BackupException.message is a stable rm… key; the user sees
  // it resolved through AppStrings.rmText. Assert both.
  const fa = AppStrings(AppLanguage.fa);

  group('backup validation honesty', () {
    test('an OLD backup is told it is old, not told to update', () {
      expect(
        () => BackupService.parseAndValidateBackup(
          jsonEncode({
            'format': 'personal-life-os-backup',
            'formatVersion': 1,
            'schemaVersion': 3,
            'tables': {'tasks': []},
          }),
        ),
        throwsA(
          isA<BackupException>()
              .having((e) => e.message, 'message key', 'rmBackupTooOld')
              .having(
                (e) => fa.rmText(e.message),
                'resolved fa',
                allOf(
                  contains('قدیمیه'),
                  isNot(contains('به‌روز کن')),
                  isNot(contains('پایگاه')),
                ),
              ),
        ),
      );
    });

    test(
      'unknown backup column rejects whole restore, live data intact',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        await db.ensureReady();
        await _seedRepresentative(db);
        final service = BackupService(db);
        final bad = _docWithTables({
          'tasks': [
            {
              'id': 't9',
              'title': 'از آینده',
              'priority': 1,
              'status': 'open',
              'created_at': _now,
              'updated_at': _now,
              'notify_minutes_before': 0,
              'future_column': 'داده‌ای که نباید بی‌صدا گم شود',
            },
          ],
        });
        await expectLater(
          service.restoreFromJson(bad),
          throwsA(isA<BackupException>()),
        );
        expect(await _count(db, 'tasks'), 1);
        final title = await db
            .customSelect("SELECT title FROM tasks WHERE id = 't1'")
            .getSingle();
        expect(title.read<String>('title'), 'کار مهم');
      },
    );

    test('duplicate rows in backup reject, live data intact', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      await _seedRepresentative(db);
      final service = BackupService(db);
      Map<String, Object?> taskRow(String title) => {
        'id': 't9',
        'title': title,
        'priority': 1,
        'status': 'open',
        'created_at': _now,
        'updated_at': _now,
        'notify_minutes_before': 0,
      };
      final bad = _docWithTables({
        'tasks': [taskRow('اول'), taskRow('دوم — نباید اولی را بپوشاند')],
      });
      await expectLater(
        service.restoreFromJson(bad),
        throwsA(isA<BackupException>()),
      );
      expect(await _count(db, 'tasks'), 1);
    });

    test(
      'restore aborts when the promised snapshot cannot be written',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        await db.ensureReady();
        await _seedRepresentative(db);
        final service = BackupService(
          db,
          autoBackupManager: AutoBackupManager(
            documentProvider: () async => <String, Object?>{},
            keyStore: _BrokenKeyStore(),
          ),
        );
        final prepared = await service.prepareRestore(
          utf8.encode(_docWithTables({'tasks': []})),
        );
        await expectLater(
          service.restorePrepared(prepared),
          throwsA(isA<BackupException>()),
        );
        // Nothing was replaced: the seeded task is still there.
        expect(await _count(db, 'tasks'), 1);
      },
    );
  });

  group('representative data round-trip', () {
    test('export → wipe → restore: counts and content identical', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      await _seedRepresentative(db);
      final service = BackupService(db);

      final before = await service.exportData();
      final json = await service.exportJson();
      await db.deleteAllLocalData();
      expect(await _count(db, 'tasks'), 0);

      await service.restoreFromJson(json);
      final after = await service.exportData();
      for (final table in BackupService.backupTables) {
        expect(
          after[table]!.length,
          before[table]!.length,
          reason: 'row count of $table',
        );
        expect(
          jsonEncode(after[table]),
          jsonEncode(before[table]),
          reason: 'content of $table',
        );
      }
    });
  });

  group('interruption & reopen safety', () {
    test('a save interrupted mid-transaction rolls back whole', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      await _seedRepresentative(db);
      await expectLater(
        db.transaction(() async {
          await db.customStatement(
            "INSERT INTO tasks (id, title, priority, status, "
            "created_at, updated_at, notify_minutes_before) VALUES "
            "('t-kill', 'نیمه‌کاره', 1, 'open', $_now, $_now, 0)",
          );
          await db.customStatement(
            "UPDATE tasks SET title = 'خراب' WHERE id = 't1'",
          );
          throw StateError('simulated kill during save');
        }),
        throwsStateError,
      );
      expect(await _count(db, 'tasks'), 1);
      final title = await db
          .customSelect("SELECT title FROM tasks WHERE id = 't1'")
          .getSingle();
      expect(title.read<String>('title'), 'کار مهم');
    });

    test('close and reopen a file database keeps every row', () async {
      final dir = await Directory.systemTemp.createTemp('lifeos-phase3-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/lifeos.sqlite');

      var db = AppDatabase.forTesting(NativeDatabase(file));
      await db.ensureReady();
      await _seedRepresentative(db);
      await db.close();

      db = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(db.close);
      await db.ensureReady();
      expect(await _count(db, 'tasks'), 1);
      expect(await _count(db, 'habit_logs'), 1);
      expect(await _count(db, 'goal_milestones'), 1);
      final profile = await db
          .customSelect("SELECT display_name FROM profiles WHERE id = 'p1'")
          .getSingle();
      expect(profile.read<String>('display_name'), 'محمدرضا');
      // Crash-safe durability setting is actually in effect.
      final sync = await db.customSelect('PRAGMA synchronous').getSingle();
      expect(sync.read<int>('synchronous'), 2, reason: 'FULL == 2');
    });

    test('downgrade: a newer-schema database is refused, untouched', () async {
      final dir = await Directory.systemTemp.createTemp('lifeos-phase3-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/lifeos.sqlite');

      var db = AppDatabase.forTesting(NativeDatabase(file));
      await db.ensureReady();
      await _seedRepresentative(db);
      await db.close();

      // Stamp the file as written by a newer schema (v15, one
      // past the current v14).
      final raw = NativeDatabase(file);
      await raw.ensureOpen(const _StampUser(15));
      await raw.runCustom('PRAGMA user_version = 16');
      await raw.close();

      db = AppDatabase.forTesting(NativeDatabase(file));
      await expectLater(db.ensureReady(), throwsStateError);
      await db.close();

      // The data is still there for the newer app to open.
      final raw2 = NativeDatabase(file);
      await raw2.ensureOpen(const _StampUser(15));
      final rows = await raw2.runSelect(
        'SELECT title FROM tasks WHERE id = ?',
        ['t1'],
      );
      expect(rows.single['title'], 'کار مهم');
      await raw2.close();
    });

    test(
      'orphan cleanup runs once at convergence, not every startup',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        await db.ensureReady();
        await _seedRepresentative(db);

        // Simulate a pre-convergence database: remove the marker,
        // plant an orphan with FK off, converge once.
        await db.customStatement('DELETE FROM settings WHERE key = ?', [
          AppDatabase.v10ConvergedSettingKey,
        ]);
        await db.customStatement('PRAGMA foreign_keys = OFF');
        await db.customStatement(
          "INSERT INTO habit_logs (id, habit_id, day_epoch, "
          "created_at) VALUES ('hl-orphan', 'ghost', 20001, $_now)",
        );
        await db.customStatement('PRAGMA foreign_keys = ON');
        await db.applyV10Schema();
        expect(await _count(db, 'habit_logs'), 1, reason: 'orphan gone');

        // After convergence, startup must not silently delete:
        // plant another orphan and re-run; it stays (FK
        // enforcement prevents creating it through the app, and
        // surfacing it beats silent deletion).
        await db.customStatement('PRAGMA foreign_keys = OFF');
        await db.customStatement(
          "INSERT INTO habit_logs (id, habit_id, day_epoch, "
          "created_at) VALUES ('hl-orphan-2', 'ghost', 20002, $_now)",
        );
        await db.customStatement('PRAGMA foreign_keys = ON');
        await db.ensureReady();
        expect(await _count(db, 'habit_logs'), 2);
      },
    );
  });
}
