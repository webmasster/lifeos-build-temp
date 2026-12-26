import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/l10n/app_locale.dart';
import 'package:personal_life_os/core/l10n/strings_remnants.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/data/database/backup_service.dart';
import 'package:personal_life_os/features/fitness/fitness_repository.dart';
import 'package:personal_life_os/features/nutrition/nutrition_repository.dart';

/// Backup / export / restore (B-05).
///
/// The validation tests are pure (no database). The round-trip test
/// needs Drift FFI, so it is NOT runnable in the dev VM (no
/// libsqlite3 dev symlink) — run it with the real `flutter test`
/// suite on a machine / device.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // BackupException.message is a stable rm… key; the user sees
  // it resolved through AppStrings.rmText. Assert both.
  const fa = AppStrings(AppLanguage.fa);
  group('parseAndValidateBackup (pure validation)', () {
    String validDoc({int schemaVersion = 12}) => jsonEncode({
      'format': 'personal-life-os-backup',
      'formatVersion': 1,
      'schemaVersion': schemaVersion,
      'exportedAt': '2026-11-20T00:00:00.000Z',
      'tableCount': 1,
      'rowCount': 0,
      'tables': {'tasks': []},
    });

    test('a valid document passes', () {
      final doc = BackupService.parseAndValidateBackup(validDoc());
      expect(doc['schemaVersion'], 12);
    });

    test('v9–v11 backups are accepted (older supported schemas)', () {
      for (final version in [9, 10, 11]) {
        final doc = BackupService.parseAndValidateBackup(
          validDoc(schemaVersion: version),
        );
        expect(doc['schemaVersion'], version);
      }
    });

    test('malformed JSON is rejected with a friendly error', () {
      expect(
        () => BackupService.parseAndValidateBackup('{not json'),
        throwsA(
          isA<BackupException>()
              .having((e) => e.message, 'message key', 'rmBackupNotOurs')
              .having(
                (e) => fa.rmText(e.message),
                'resolved fa',
                allOf(
                  contains('پشتیبان این برنامه نیست'),
                  isNot(contains('JSON')),
                ),
              ),
        ),
      );
    });

    test('a foreign format is rejected', () {
      expect(
        () => BackupService.parseAndValidateBackup(
          jsonEncode({'format': 'something-else'}),
        ),
        throwsA(
          isA<BackupException>()
              .having((e) => e.message, 'message key', 'rmBackupNotOurs')
              .having(
                (e) => fa.rmText(e.message),
                'resolved fa',
                contains('پشتیبان این برنامه نیست'),
              ),
        ),
      );
    });

    test('an unknown schema version is rejected, without jargon', () {
      expect(
        () => BackupService.parseAndValidateBackup(validDoc(schemaVersion: 99)),
        throwsA(
          isA<BackupException>()
              .having((e) => e.message, 'message key', 'rmBackupNewerVersion')
              .having(
                (e) => fa.rmText(e.message),
                'resolved fa',
                allOf(
                  contains('نسخهٔ جدیدتری'),
                  isNot(contains('99')),
                  isNot(contains('پایگاه')),
                ),
              ),
        ),
      );
    });

    test('an unknown table is rejected without leaking its name', () {
      expect(
        () => BackupService.parseAndValidateBackup(
          jsonEncode({
            'format': 'personal-life-os-backup',
            'formatVersion': 1,
            'schemaVersion': 12,
            'tables': {'evil_table': []},
          }),
        ),
        throwsA(
          isA<BackupException>()
              .having((e) => e.message, 'message key', 'rmBackupCorrupt')
              .having(
                (e) => fa.rmText(e.message),
                'resolved fa',
                allOf(
                  contains('خراب یا ناقصه'),
                  isNot(contains('evil_table')),
                  isNot(contains('جدول')),
                ),
              ),
        ),
      );
    });

    test('a missing tables map is rejected', () {
      expect(
        () => BackupService.parseAndValidateBackup(
          jsonEncode({
            'format': 'personal-life-os-backup',
            'formatVersion': 1,
            'schemaVersion': 12,
          }),
        ),
        throwsA(isA<BackupException>()),
      );
    });
  });

  group('export + restore round-trip', () {
    test('export then restore returns the same rows', () async {
      // _verifyInTempDatabase opens a scratch database via
      // driftDatabase(name: 'life_os_restore_tmp'), which resolves
      // its file path through path_provider — and under
      // `flutter test` there is no platform implementation, so the
      // open throws MissingPluginException before any restore runs.
      // Answer the path_provider method channel with a real temp
      // directory so the verify step can open its scratch database.
      final tmpRoot = await Directory.systemTemp.createTemp('lifeos-backup-');
      addTearDown(() => tmpRoot.delete(recursive: true));
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'getApplicationDocumentsDirectory':
          case 'getTemporaryDirectory':
            return tmpRoot.path;
          default:
            return null;
        }
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      final fitness = FitnessRepository(db);
      await fitness.ensureSeedExercises();
      final nutrition = NutritionRepository(db);
      await nutrition.logWeight(day: DateTime(2026, 11, 20), weightKg: 80.5);

      final service = BackupService(db);
      final json = await service.exportJson();
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      expect(decoded['format'], 'personal-life-os-backup');
      expect(decoded['schemaVersion'], 15);
      expect(decoded['tables']['exercises'].length, 100);

      // Wipe, then restore from the export.
      await db.deleteAllLocalData();
      expect(await fitness.exerciseCount(), 0);
      final restored = await service.restoreFromJson(json);
      expect(restored['exercises'], 100);
      expect(restored['weight_logs'], 1);
      expect(await fitness.exerciseCount(), 100);
      final weights = await nutrition.listWeightLogs();
      expect(weights.length, 1);
      expect(weights.first.weightKg, 80.5);
    });

    test('restoring a bad file leaves live data untouched', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      final fitness = FitnessRepository(db);
      await fitness.ensureSeedExercises();
      final service = BackupService(db);
      expect(
        () => service.restoreFromJson('{"format": "nope"}'),
        throwsA(isA<BackupException>()),
      );
      expect(await fitness.exerciseCount(), 100);
    });
  });
}
