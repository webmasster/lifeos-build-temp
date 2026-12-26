import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/l10n/app_locale.dart';
import 'package:personal_life_os/core/l10n/strings_remnants.dart';
import 'package:personal_life_os/data/backup/auto_backup.dart';
import 'package:personal_life_os/data/backup/lifeos_backup_codec.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/data/database/backup_service.dart';
import 'package:personal_life_os/features/fitness/fitness_repository.dart';
import 'package:personal_life_os/features/nutrition/nutrition_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phase 1.3 — encrypted `.lifeos` backup, restore preview,
/// pre-restore snapshot, daily auto-backup retention, weekly
/// reminder, legacy import, and friendly (jargon-free) errors.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Exception messages / preview labels are stable rm… keys;
  // the user sees them resolved through AppStrings.rmText.
  const fa = AppStrings(AppLanguage.fa);

  const codec = LifeosBackupCodec();
  // Light KDF for tests; production defaults are asserted below.
  Future<List<int>> encryptLight(
    Map<String, Object?> doc, {
    String password = 'correct horse battery',
    String? checksumOverrideForTest,
  }) => codec.encrypt(
    doc,
    password: password,
    kdfMemoryKiB: 1024,
    kdfIterations: 1,
    kdfParallelism: 1,
    checksumOverrideForTest: checksumOverrideForTest,
  );

  Map<String, Object?> sampleDoc() => {
    'format': 'personal-life-os-backup',
    'formatVersion': 1,
    'schemaVersion': 12,
    'exportedAt': '2026-12-01T10:00:00.000',
    'tables': {
      'tasks': [
        {'id': 1, 'title': 'الف'},
        {'id': 2, 'title': 'ب'},
        {'id': 3, 'title': 'ج'},
      ],
      'habits': [
        {'id': 1, 'title': 'ورزش'},
        {'id': 2, 'title': 'مطالعه'},
      ],
      'exercises': [
        {'id': 1},
        {'id': 2},
        {'id': 3},
        {'id': 4},
        {'id': 5},
      ],
    },
  };

  void expectFriendly(String message) {
    for (final banned in [
      'JSON',
      'جدول',
      'ردیف',
      'رکورد',
      'پایگاه',
      'format',
      'schema',
      'Exception',
      'argon',
      'aes',
    ]) {
      expect(
        message,
        isNot(contains(banned)),
        reason: 'message must not contain "$banned": $message',
      );
    }
  }

  group('.lifeos codec', () {
    test('production KDF parameters are OWASP-strength', () {
      expect(LifeosBackupCodec.argonMemoryKiB, 19456);
      expect(LifeosBackupCodec.argonIterations, 2);
      expect(LifeosBackupCodec.argonParallelism, 1);
    });

    test('encrypted round-trip returns the same document', () async {
      final doc = sampleDoc();
      final bytes = await encryptLight(doc);
      expect(LifeosBackupCodec.looksLikeLifeosFile(bytes), isTrue);
      // The plaintext must not be visible in the file.
      expect(utf8.decode(bytes), isNot(contains('ورزش')));
      final restored = await codec.decrypt(
        bytes,
        password: 'correct horse battery',
      );
      expect(restored, doc);
    });

    test('header metadata is readable without the password', () async {
      final bytes = await encryptLight(sampleDoc());
      final header = LifeosBackupCodec.readHeader(bytes);
      expect(header.schemaVersion, 12);
      expect(header.formatVersion, 1);
    });

    test('wrong password fails with a friendly message', () async {
      final bytes = await encryptLight(sampleDoc());
      await expectLater(
        codec.decrypt(bytes, password: 'wrong password'),
        throwsA(
          isA<BackupFileException>()
              .having(
                (e) => e.error,
                'error',
                BackupFileError.wrongPasswordOrCorrupt,
              )
              .having(
                (e) => e.message,
                'message key',
                'rmBackupWrongPasswordOrCorrupt',
              )
              .having(
                (e) => fa.rmText(e.message),
                'resolved fa',
                allOf(contains('رمز'), isNot(contains('argon'))),
              ),
        ),
      );
    });

    test('tampered payload fails authentication', () async {
      final bytes = await encryptLight(sampleDoc());
      final envelope = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final payload = base64Decode(envelope['payload'] as String);
      payload[0] ^= 0xFF;
      envelope['payload'] = base64Encode(payload);
      await expectLater(
        codec.decrypt(
          utf8.encode(jsonEncode(envelope)),
          password: 'correct horse battery',
        ),
        throwsA(isA<BackupFileException>()),
      );
    });

    test('tampered header (createdAt) fails authentication', () async {
      final bytes = await encryptLight(sampleDoc());
      final envelope = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      envelope['createdAt'] = '2030-01-01T00:00:00.000Z';
      await expectLater(
        codec.decrypt(
          utf8.encode(jsonEncode(envelope)),
          password: 'correct horse battery',
        ),
        throwsA(isA<BackupFileException>()),
      );
    });

    test('checksum mismatch is rejected as corrupt', () async {
      final bytes = await encryptLight(
        sampleDoc(),
        checksumOverrideForTest: '0' * 64,
      );
      await expectLater(
        codec.decrypt(bytes, password: 'correct horse battery'),
        throwsA(
          isA<BackupFileException>().having(
            (e) => e.error,
            'error',
            BackupFileError.corrupt,
          ),
        ),
      );
    });

    test('crafted huge KDF parameters are refused', () async {
      final bytes = await encryptLight(sampleDoc());
      final envelope = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      (envelope['kdf'] as Map<String, dynamic>)['memoryKiB'] = 999999999;
      await expectLater(
        codec.decrypt(
          utf8.encode(jsonEncode(envelope)),
          password: 'correct horse battery',
        ),
        throwsA(isA<BackupFileException>()),
      );
    });

    test('every codec error message is jargon-free', () async {
      final messages = <String>[];
      Future<void> collect(Future<Object?> future) async {
        try {
          await future;
          fail('expected a BackupFileException');
        } on BackupFileException catch (e) {
          expect(e.message, startsWith('rm'), reason: 'stable key');
          messages.add(fa.rmText(e.message));
        }
      }

      final bytes = await encryptLight(sampleDoc());
      await collect(codec.decrypt(bytes, password: 'nope'));
      await collect(codec.decrypt(bytes, password: ''));
      await collect(codec.decrypt(utf8.encode('hello'), password: 'x'));
      await collect(codec.encrypt(sampleDoc(), password: ''));
      expect(messages.length, 4);
      messages.forEach(expectFriendly);
    });
  });

  group('preview + legacy import', () {
    test('preview counts use plain Persian labels', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      final service = BackupService(db);
      final prepared = await service.prepareRestore(
        utf8.encode(jsonEncode(sampleDoc())),
      );
      expect(prepared.preview.isLegacy, isTrue);
      expect(prepared.preview.isEncrypted, isFalse);
      expect(prepared.preview.counts['rmBackupTableTasks'], 3);
      expect(prepared.preview.counts['rmBackupTableHabits'], 2);
      expect(prepared.preview.counts['rmBackupTableOther'], 5);
      // Resolved, the keys are the plain Persian labels.
      expect(fa.rmText('rmBackupTableTasks'), 'وظیفه');
      expect(fa.rmText('rmBackupTableHabits'), 'عادت');
      expect(fa.rmText('rmBackupTableOther'), 'بقیهٔ اطلاعات');
      for (final key in prepared.preview.counts.keys) {
        expectFriendly(fa.rmText(key));
      }
      expect(prepared.preview.totalItems, 10);
      expect(prepared.preview.createdAt, DateTime(2026, 12, 1, 10));
    });

    test('a foreign file is rejected with a friendly message', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      final service = BackupService(db);
      await expectLater(
        service.prepareRestore(utf8.encode('{"hello": 1}')),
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
  });

  group('service round-trip, legacy restore, snapshot', () {
    late Directory tmpRoot;
    late Directory autoDir;

    setUp(() async {
      tmpRoot = await Directory.systemTemp.createTemp('lifeos-p13-');
      autoDir = Directory('${tmpRoot.path}/auto_backups');
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'getApplicationDocumentsDirectory':
          case 'getApplicationSupportDirectory':
          case 'getTemporaryDirectory':
            return tmpRoot.path;
          default:
            return null;
        }
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      addTearDown(() => tmpRoot.delete(recursive: true));
      SharedPreferences.setMockInitialValues({});
    });

    Future<(AppDatabase, BackupService, AutoBackupManager)> fixture() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      late BackupService service;
      final manager = AutoBackupManager(
        documentProvider: () => service.buildBackupDocument(),
        keyStore: _MemoryKeyStore(),
        directoryProvider: () async => autoDir,
        prefs: await SharedPreferences.getInstance(),
      );
      service = BackupService(db, autoBackupManager: manager);
      return (db, service, manager);
    }

    test('encrypted backup restores after a wipe, with snapshot', () async {
      final (db, service, manager) = await fixture();
      final fitness = FitnessRepository(db);
      final nutrition = NutritionRepository(db);
      await fitness.ensureSeedExercises();
      await nutrition.logWeight(day: DateTime(2026, 11, 20), weightKg: 80.5);

      final bytes = await service.createEncryptedBackup('رمز-قوی-من-۱۲۳');
      expect(BackupService.needsPassword(bytes), isTrue);

      // Change current state, then restore the backup over it.
      await db.deleteAllLocalData();
      await nutrition.logWeight(day: DateTime(2026, 11, 21), weightKg: 90);

      final prepared = await service.prepareRestore(
        bytes,
        password: 'رمز-قوی-من-۱۲۳',
      );
      expect(prepared.preview.isEncrypted, isTrue);
      expect(prepared.preview.counts['rmBackupTableWeightLogs'], 1);
      expect(fa.rmText('rmBackupTableWeightLogs'), 'ثبت وزن');

      final result = await service.restorePrepared(prepared);
      expect(await fitness.exerciseCount(), 100);
      final weights = await nutrition.listWeightLogs();
      expect(weights.single.weightKg, 80.5);

      // The pre-restore snapshot holds the state we replaced.
      expect(result.snapshotFile, isNotNull);
      final snapshotDoc = await manager.readAutoBackup(result.snapshotFile!);
      final snapshotWeights =
          (snapshotDoc['tables'] as Map<String, Object?>)['weight_logs']
              as List;
      expect(snapshotWeights.single['weight_kg'], 90.0);
    });

    test('wrong password leaves live data untouched', () async {
      final (db, service, _) = await fixture();
      final fitness = FitnessRepository(db);
      await fitness.ensureSeedExercises();
      final bytes = await service.createEncryptedBackup('right-password-1');
      await expectLater(
        service.prepareRestore(bytes, password: 'wrong-password'),
        throwsA(isA<BackupException>()),
      );
      expect(await fitness.exerciseCount(), 100);
    });

    test('legacy v1.0.0 plain backup file still restores', () async {
      final (db, service, _) = await fixture();
      final fitness = FitnessRepository(db);
      final nutrition = NutritionRepository(db);
      await fitness.ensureSeedExercises();
      await nutrition.logWeight(day: DateTime(2026, 11, 20), weightKg: 80.5);
      final legacyBytes = utf8.encode(await service.exportJson());

      await db.deleteAllLocalData();
      expect(await fitness.exerciseCount(), 0);

      final prepared = await service.prepareRestore(legacyBytes);
      expect(prepared.preview.isLegacy, isTrue);
      final result = await service.restorePrepared(prepared);
      expect(result.totalRestored, greaterThan(100));
      expect(await fitness.exerciseCount(), 100);
      expect((await nutrition.listWeightLogs()).single.weightKg, 80.5);
    });
  });

  group('auto-backup retention (silent, no reminder)', () {
    test('keeps only the newest 7 daily auto-backups', () async {
      final dir = await Directory.systemTemp.createTemp('lifeos-auto-');
      addTearDown(() => dir.delete(recursive: true));
      SharedPreferences.setMockInitialValues({});
      var now = DateTime(2026, 12, 1, 9);
      final manager = AutoBackupManager(
        documentProvider: () async => sampleDoc(),
        keyStore: _MemoryKeyStore(),
        directoryProvider: () async => dir,
        prefs: await SharedPreferences.getInstance(),
        now: () => now,
      );
      for (var day = 0; day < 9; day++) {
        now = DateTime(2026, 12, 1 + day, 9);
        final entry = await manager.createAutoBackup();
        expect(entry, isNotNull);
      }
      final entries = await manager.listAutoBackups();
      expect(entries.length, AutoBackupManager.keepCount);
      // Newest first; the two oldest days were pruned.
      expect(entries.first.createdAt.day, 9);
      expect(entries.last.createdAt.day, 3);
      // And each kept file really decrypts with the device key.
      final doc = await manager.readAutoBackup(entries.first.file);
      expect(doc['format'], 'personal-life-os-backup');
    });

    test('daily check creates once, then waits 24h', () async {
      final dir = await Directory.systemTemp.createTemp('lifeos-auto-');
      addTearDown(() => dir.delete(recursive: true));
      SharedPreferences.setMockInitialValues({});
      var now = DateTime(2026, 12, 1, 9);
      final manager = AutoBackupManager(
        documentProvider: () async => sampleDoc(),
        keyStore: _MemoryKeyStore(),
        directoryProvider: () async => dir,
        prefs: await SharedPreferences.getInstance(),
        now: () => now,
      );
      expect((await manager.runStartupCheck()).createdNow, isTrue);
      now = now.add(const Duration(hours: 5));
      expect((await manager.runStartupCheck()).createdNow, isFalse);
      now = now.add(const Duration(hours: 20));
      expect((await manager.runStartupCheck()).createdNow, isTrue);
      expect((await manager.listAutoBackups()).length, 2);
    });

    // Owner order 2026-12-15: the weekly manual-backup
    // reminder (banner + snackbar + state machine) was removed
    // entirely — backup is silent background work.

    test('clearAll removes files, key and legacy state', () async {
      final dir = await Directory.systemTemp.createTemp('lifeos-auto-');
      addTearDown(() => dir.delete(recursive: true));
      SharedPreferences.setMockInitialValues({});
      final keyStore = _MemoryKeyStore();
      final manager = AutoBackupManager(
        documentProvider: () async => sampleDoc(),
        keyStore: keyStore,
        directoryProvider: () async => dir,
        prefs: await SharedPreferences.getInstance(),
      );
      await manager.createAutoBackup();
      await manager.createAutoBackup(prefix: 'pre-restore');
      expect(await dir.list().length, 2);
      expect(await keyStore.readDeviceKey(), isNotNull);

      await manager.clearAll();
      expect(await dir.list().length, 0);
      expect(await keyStore.readDeviceKey(), isNull);
      expect((await manager.status()).lastAutoBackupAt, isNull);
    });

    test('no device key storage → no plaintext auto-backup', () async {
      final dir = await Directory.systemTemp.createTemp('lifeos-auto-');
      addTearDown(() => dir.delete(recursive: true));
      SharedPreferences.setMockInitialValues({});
      final manager = AutoBackupManager(
        documentProvider: () async => sampleDoc(),
        keyStore: _BrokenKeyStore(),
        directoryProvider: () async => dir,
        prefs: await SharedPreferences.getInstance(),
      );
      expect(await manager.createAutoBackup(), isNull);
      expect(await manager.listAutoBackups(), isEmpty);
    });
  });

  group('settings backup UI source', () {
    test('no raw exception text, no paste-text restore', () async {
      final settings = await File(
        'lib/features/settings/settings_page.dart',
      ).readAsString();
      final section = await File(
        'lib/features/settings/backup_section.dart',
      ).readAsString();
      for (final source in [settings, section]) {
        expect(source, isNot(contains('\$e')));
        expect(source, isNot(contains('بچسبان')));
        expect(source, isNot(contains('file.path}')));
      }
      expect(section, contains('FilePicker.pickFiles'));
      expect(section, contains('SharePlus.instance.share'));
      // No backup section in settings UI (owner order
      // 2026-12-15); the export helpers survive only for the
      // delete-data safety step.
      expect(settings, isNot(contains('BackupSection(')));
    });
  });
}

class _MemoryKeyStore implements BackupKeyStore {
  String? _key;

  @override
  Future<String?> readDeviceKey() async => _key;

  @override
  Future<void> writeDeviceKey(String base64Key) async {
    _key = base64Key;
  }

  @override
  Future<void> deleteDeviceKey() async {
    _key = null;
  }
}

class _BrokenKeyStore implements BackupKeyStore {
  @override
  Future<String?> readDeviceKey() async =>
      throw StateError('secure storage unavailable');

  @override
  Future<void> writeDeviceKey(String base64Key) async =>
      throw StateError('secure storage unavailable');

  @override
  Future<void> deleteDeviceKey() async =>
      throw StateError('secure storage unavailable');
}
