import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/data/database/cipher_database_engine.dart';
import 'package:personal_life_os/data/database/database_encryption.dart';
import 'package:personal_life_os/data/database/database_opener.dart';
import 'package:personal_life_os/data/database/encrypted_database_opener.dart';
import 'package:sqlite3/sqlite3.dart';

/// Phase 1.2 — SQLCipher encryption tests.
///
/// The migration state machine is proven against a fake
/// [CipherDatabaseEngine] with real temp files (this VM has only
/// plain libsqlite3, no SQLCipher). The real engine is exercised
/// as far as the host allows: plaintext inspection/backup and the
/// fail-closed cipher probe here; a full plaintext→encrypted
/// migration runs automatically wherever a real SQLCipher library
/// is loadable (device/CI), and is skipped — loudly, via the
/// branch below — where it is not.
void main() {
  group('DatabaseKey', () {
    test('generate produces 64 lowercase hex chars, unique per call', () {
      final a = DatabaseKey.generate();
      final b = DatabaseKey.generate();
      expect(a.hex, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(b.hex, isNot(a.hex));
    });

    test('generate honours an injected Random (deterministic bytes)', () {
      final key = DatabaseKey.generate(random: Random(42));
      expect(key.hex, hasLength(64));
      expect(DatabaseKey.parse(key.hex), key);
    });

    test('parse rejects anything that is not strict lowercase hex', () {
      for (final bad in [
        '',
        'abcd',
        'A' * 64, // uppercase
        'g' * 64, // non-hex
        '${'a' * 63} ',
        // Injection attempts must never reach the pragma.
        "x'${'a' * 64}'; DROP TABLE tasks; --",
      ]) {
        expect(
          () => DatabaseKey.parse(bad),
          throwsA(
            isA<DatabaseEncryptionException>().having(
              (e) => e.failure,
              'failure',
              DatabaseEncryptionFailure.keyInvalid,
            ),
          ),
          reason: bad,
        );
      }
    });

    test('toString never leaks key material', () {
      final key = DatabaseKey.generate();
      expect(key.toString(), isNot(contains(key.hex)));
    });
  });

  group('classifyDatabaseHeader', () {
    test('empty is absent', () {
      expect(classifyDatabaseHeader(const []), DatabaseFileKind.absent);
    });

    test('plaintext magic is plaintext', () {
      expect(
        classifyDatabaseHeader([...sqlitePlaintextMagic, 1, 2, 3]),
        DatabaseFileKind.plaintext,
      );
    });

    test('non-magic and short files are encryptedOrUnknown', () {
      expect(
        classifyDatabaseHeader(List.filled(64, 0xAB)),
        DatabaseFileKind.encryptedOrUnknown,
      );
      expect(
        classifyDatabaseHeader(const [1, 2, 3]),
        DatabaseFileKind.encryptedOrUnknown,
      );
      final almostMagic = [...sqlitePlaintextMagic];
      almostMagic[15] = 0x01;
      expect(
        classifyDatabaseHeader(almostMagic),
        DatabaseFileKind.encryptedOrUnknown,
      );
    });
  });

  group('DatabaseEncryptionException', () {
    test('every failure has a Persian user message without jargon', () {
      for (final failure in DatabaseEncryptionFailure.values) {
        final message = DatabaseEncryptionException(failure).userMessageFa;
        expect(message, isNotEmpty);
        expect(message, isNot(contains('SQLCipher')));
        expect(message, isNot(contains('/')));
      }
    });
  });

  group('EncryptedDatabasePreparer (fake engine, real files)', () {
    late Directory dir;
    late EncryptedDatabaseFiles files;
    late FakeKeyStore keyStore;
    late FakeCipherEngine engine;

    EncryptedDatabasePreparer preparer() => EncryptedDatabasePreparer(
      files: files,
      keyStore: keyStore,
      engine: engine,
    );

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('lifeos-enc-');
      files = EncryptedDatabaseFiles(
        File('${dir.path}/personal_life_os.sqlite'),
      );
      keyStore = FakeKeyStore();
      engine = FakeCipherEngine();
    });

    tearDown(() => dir.delete(recursive: true));

    test('fresh install: generates, stores and read-back-verifies a key, '
        'creates no file yet', () async {
      final key = await preparer().prepare();
      expect(keyStore.value, key.hex);
      expect(files.databaseFile.existsSync(), isFalse);
    });

    test('fresh install reuses a previously stored valid key', () async {
      final existing = DatabaseKey.generate();
      keyStore.value = existing.hex;
      final key = await preparer().prepare();
      expect(key, existing);
      expect(keyStore.writes, 0);
    });

    test('fresh install replaces an invalid stored key (nothing to lose) '
        'and removes a zero-length placeholder file', () async {
      keyStore.value = 'not-a-key';
      files.databaseFile.writeAsBytesSync(const []);
      final key = await preparer().prepare();
      expect(keyStore.value, key.hex);
      expect(files.databaseFile.existsSync(), isFalse);
    });

    test('fresh install fails closed when the key cannot be stored', () async {
      keyStore.failWrites = true;
      await expectLater(
        preparer().prepare(),
        throwsA(
          isA<DatabaseEncryptionException>().having(
            (e) => e.failure,
            'failure',
            DatabaseEncryptionFailure.keyUnreadable,
          ),
        ),
      );
    });

    test('cipher unavailable: nothing is touched, no key generated', () async {
      engine.cipherAvailable = false;
      writePlaintext(files.databaseFile);
      final before = files.databaseFile.readAsBytesSync();
      await expectLater(
        preparer().prepare(),
        throwsA(
          isA<DatabaseEncryptionException>().having(
            (e) => e.failure,
            'failure',
            DatabaseEncryptionFailure.cipherUnavailable,
          ),
        ),
      );
      expect(files.databaseFile.readAsBytesSync(), before);
      expect(keyStore.value, isNull);
    });

    test('plaintext migration: encrypted in place, copies cleaned, '
        'sidecars removed', () async {
      writePlaintext(files.databaseFile);
      for (final sidecar in files.sidecarFiles) {
        sidecar.writeAsStringSync('stale');
      }
      final key = await preparer().prepare();
      expect(keyStore.value, key.hex);
      final header = files.databaseFile.readAsBytesSync().take(16).toList();
      expect(
        classifyDatabaseHeader(header),
        DatabaseFileKind.encryptedOrUnknown,
      );
      // The fake encrypted payload still carries the snapshot.
      expect(
        engine.inspectEncrypted(files.databaseFile.path, key).tableRowCounts,
        {'tasks': 3, 'habits': 2},
      );
      expect(files.backupFile.existsSync(), isFalse);
      expect(files.rollbackFile.existsSync(), isFalse);
      expect(files.migrationTempFile.existsSync(), isFalse);
      for (final sidecar in files.sidecarFiles) {
        expect(sidecar.existsSync(), isFalse);
      }
    });

    test('plaintext migration reuses an existing valid key', () async {
      final existing = DatabaseKey.generate();
      keyStore.value = existing.hex;
      writePlaintext(files.databaseFile);
      final key = await preparer().prepare();
      expect(key, existing);
      expect(keyStore.writes, 0);
    });

    test(
      'plaintext + invalid stored key fails closed, key not overwritten',
      () async {
        keyStore.value = 'corrupt';
        writePlaintext(files.databaseFile);
        final before = files.databaseFile.readAsBytesSync();
        await expectLater(
          preparer().prepare(),
          throwsA(
            isA<DatabaseEncryptionException>().having(
              (e) => e.failure,
              'failure',
              DatabaseEncryptionFailure.keyInvalid,
            ),
          ),
        );
        expect(files.databaseFile.readAsBytesSync(), before);
        expect(keyStore.value, 'corrupt');
      },
    );

    test('plaintext + unreadable key store fails closed', () async {
      keyStore.failReads = true;
      writePlaintext(files.databaseFile);
      await expectLater(
        preparer().prepare(),
        throwsA(
          isA<DatabaseEncryptionException>().having(
            (e) => e.failure,
            'failure',
            DatabaseEncryptionFailure.keyUnreadable,
          ),
        ),
      );
      expect(
        classifyDatabaseHeader(
          files.databaseFile.readAsBytesSync().take(16).toList(),
        ),
        DatabaseFileKind.plaintext,
      );
    });

    test('export failure: original plaintext intact, copies cleaned', () async {
      engine.failExport = true;
      writePlaintext(files.databaseFile);
      final before = files.databaseFile.readAsBytesSync();
      await expectLater(
        preparer().prepare(),
        throwsA(
          isA<DatabaseEncryptionException>().having(
            (e) => e.failure,
            'failure',
            DatabaseEncryptionFailure.migrationFailed,
          ),
        ),
      );
      expect(files.databaseFile.readAsBytesSync(), before);
      expect(files.backupFile.existsSync(), isFalse);
      expect(files.migrationTempFile.existsSync(), isFalse);
    });

    test('export verification mismatch: original plaintext intact', () async {
      engine.corruptExportCounts = true;
      writePlaintext(files.databaseFile);
      final before = files.databaseFile.readAsBytesSync();
      await expectLater(
        preparer().prepare(),
        throwsA(
          isA<DatabaseEncryptionException>().having(
            (e) => e.failure,
            'failure',
            DatabaseEncryptionFailure.migrationFailed,
          ),
        ),
      );
      expect(files.databaseFile.readAsBytesSync(), before);
      expect(files.backupFile.existsSync(), isFalse);
      expect(files.migrationTempFile.existsSync(), isFalse);
    });

    test('post-swap verification failure rolls the original back', () async {
      engine.failLiveInspect = true;
      engine.livePath = files.databaseFile.path;
      writePlaintext(files.databaseFile);
      final before = files.databaseFile.readAsBytesSync();
      await expectLater(
        preparer().prepare(),
        throwsA(
          isA<DatabaseEncryptionException>().having(
            (e) => e.failure,
            'failure',
            DatabaseEncryptionFailure.migrationFailed,
          ),
        ),
      );
      expect(files.databaseFile.readAsBytesSync(), before);
      expect(files.rollbackFile.existsSync(), isFalse);
      expect(files.backupFile.existsSync(), isFalse);
    });

    test('encrypted + missing key: keyMissing, file byte-identical', () async {
      final key = DatabaseKey.generate();
      writeEncrypted(files.databaseFile, key);
      final before = files.databaseFile.readAsBytesSync();
      await expectLater(
        preparer().prepare(),
        throwsA(
          isA<DatabaseEncryptionException>().having(
            (e) => e.failure,
            'failure',
            DatabaseEncryptionFailure.keyMissing,
          ),
        ),
      );
      expect(files.databaseFile.readAsBytesSync(), before);
      expect(keyStore.value, isNull, reason: 'no replacement key generated');
    });

    test('encrypted + unreadable/invalid/wrong key all fail closed', () async {
      final key = DatabaseKey.generate();
      writeEncrypted(files.databaseFile, key);
      final before = files.databaseFile.readAsBytesSync();

      keyStore.failReads = true;
      await expectLater(
        preparer().prepare(),
        throwsA(
          isA<DatabaseEncryptionException>().having(
            (e) => e.failure,
            'failure',
            DatabaseEncryptionFailure.keyUnreadable,
          ),
        ),
      );
      keyStore.failReads = false;

      keyStore.value = 'zz';
      await expectLater(
        preparer().prepare(),
        throwsA(
          isA<DatabaseEncryptionException>().having(
            (e) => e.failure,
            'failure',
            DatabaseEncryptionFailure.keyInvalid,
          ),
        ),
      );

      keyStore.value = DatabaseKey.generate().hex; // wrong key
      await expectLater(
        preparer().prepare(),
        throwsA(
          isA<DatabaseEncryptionException>().having(
            (e) => e.failure,
            'failure',
            DatabaseEncryptionFailure.wrongKeyOrCorrupt,
          ),
        ),
      );

      expect(files.databaseFile.readAsBytesSync(), before);
    });

    test(
      'encrypted + correct key: opens and deletes stale plaintext copies',
      () async {
        final key = DatabaseKey.generate();
        keyStore.value = key.hex;
        writeEncrypted(files.databaseFile, key);
        writePlaintext(files.backupFile);
        writePlaintext(files.rollbackFile);
        writeEncrypted(files.migrationTempFile, key);
        final result = await preparer().prepare();
        expect(result, key);
        expect(files.backupFile.existsSync(), isFalse);
        expect(files.rollbackFile.existsSync(), isFalse);
        expect(files.migrationTempFile.existsSync(), isFalse);
      },
    );

    test('crash mid-swap (live absent, rollback present) recovers and '
        'migrates', () async {
      writePlaintext(files.rollbackFile);
      writeEncrypted(files.migrationTempFile, DatabaseKey.generate());
      final key = await preparer().prepare();
      expect(
        classifyDatabaseHeader(
          files.databaseFile.readAsBytesSync().take(16).toList(),
        ),
        DatabaseFileKind.encryptedOrUnknown,
      );
      expect(
        engine.inspectEncrypted(files.databaseFile.path, key).userVersion,
        10,
      );
      expect(files.rollbackFile.existsSync(), isFalse);
    });

    test(
      'live and rollback absent but backup present: restored and migrated',
      () async {
        writePlaintext(files.backupFile);
        await preparer().prepare();
        expect(files.databaseFile.existsSync(), isTrue);
        expect(
          classifyDatabaseHeader(
            files.databaseFile.readAsBytesSync().take(16).toList(),
          ),
          DatabaseFileKind.encryptedOrUnknown,
        );
        expect(files.backupFile.existsSync(), isFalse);
      },
    );
  });

  group('real SqlCipherEngine on this host', () {
    late Directory dir;
    late File dbFile;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('lifeos-enc-real-');
      dbFile = File('${dir.path}/personal_life_os.sqlite');
      final db = sqlite3.open(dbFile.path);
      db.execute('CREATE TABLE tasks (id TEXT PRIMARY KEY, title TEXT)');
      db.execute("INSERT INTO tasks VALUES ('1', 'a'), ('2', 'b')");
      db.execute('PRAGMA user_version = 10');
      db.dispose();
    });

    tearDown(() => dir.delete(recursive: true));

    test('plaintext inspection and backup copy against real SQLite', () {
      final engine = SqlCipherEngine();
      final snapshot = engine.inspectPlaintext(dbFile.path);
      expect(snapshot.userVersion, 10);
      expect(snapshot.tableRowCounts, {'tasks': 2});
      final backup = File('${dir.path}/backup.sqlite');
      engine.createPlaintextBackupCopy(dbFile.path, backup.path);
      expect(engine.inspectPlaintext(backup.path).matches(snapshot), isTrue);
    });

    test('cipher probe gates everything: full migration when SQLCipher '
        'is loadable, fail-closed when it is not', () async {
      final engine = SqlCipherEngine();
      final keyStore = FakeKeyStore();
      final preparer = EncryptedDatabasePreparer(
        files: EncryptedDatabaseFiles(dbFile),
        keyStore: keyStore,
        engine: engine,
      );
      if (!engine.cipherAvailable) {
        // This VM: plain libsqlite3 only. PRAGMA key would be
        // silently ignored, so preparation must refuse and leave
        // the plaintext file and key store untouched. The real
        // migration below is device/CI-only until a SQLCipher
        // library is available here.
        final before = dbFile.readAsBytesSync();
        await expectLater(
          preparer.prepare(),
          throwsA(
            isA<DatabaseEncryptionException>().having(
              (e) => e.failure,
              'failure',
              DatabaseEncryptionFailure.cipherUnavailable,
            ),
          ),
        );
        expect(dbFile.readAsBytesSync(), before);
        expect(keyStore.value, isNull);

        // The Drift setup callback likewise refuses a plaintext
        // library instead of applying a no-op key.
        final memory = sqlite3.openInMemory();
        expect(
          () => applyEncryptionKeyToConnection(
            memory,
            DatabaseKey.generate().hex,
          ),
          throwsA(isA<DatabaseEncryptionException>()),
        );
        memory.dispose();
        return;
      }

      // Real SQLCipher available (device/CI): full migration.
      final key = await preparer.prepare();
      final header = dbFile.readAsBytesSync().take(16).toList();
      expect(
        classifyDatabaseHeader(header),
        DatabaseFileKind.encryptedOrUnknown,
      );
      final snapshot = engine.inspectEncrypted(dbFile.path, key);
      expect(snapshot.userVersion, 10);
      expect(snapshot.tableRowCounts, {'tasks': 2});
      expect(
        () => engine.inspectEncrypted(dbFile.path, DatabaseKey.generate()),
        throwsA(
          isA<DatabaseEncryptionException>().having(
            (e) => e.failure,
            'failure',
            DatabaseEncryptionFailure.wrongKeyOrCorrupt,
          ),
        ),
      );
    });
  });

  group('temp verification executor', () {
    test('is in-memory and runs the full schema without a file', () async {
      final db = AppDatabase(await openTempVerificationExecutor());
      addTearDown(db.close);
      await db.ensureReady();
      final rows = await db
          .customSelect(
            "SELECT COUNT(*) AS c FROM sqlite_master WHERE type = 'table'",
          )
          .getSingle();
      expect(rows.read<int>('c'), greaterThanOrEqualTo(37));
    });
  });

  group('SecureStorageDatabaseKeyStore', () {
    test('uses a versioned storage key and is constructible', () {
      expect(
        SecureStorageDatabaseKeyStore.storageKey,
        'personal_life_os.db_key.v1',
      );
      expect(SecureStorageDatabaseKeyStore(), isA<DatabaseKeyStore>());
    });
  });
}

// ---------------------------------------------------------------------------
// Fakes. The fake encrypted format is `ENC:<keyHex>:<json snapshot>` with no
// plaintext magic; the fake plaintext format is the real magic + JSON.
// ---------------------------------------------------------------------------

const _snapshotJson = {
  'userVersion': 10,
  'applicationId': 0,
  'counts': {'tasks': 3, 'habits': 2},
};

void writePlaintext(File file) {
  file.writeAsBytesSync([
    ...sqlitePlaintextMagic,
    ...utf8.encode(jsonEncode(_snapshotJson)),
  ]);
}

void writeEncrypted(File file, DatabaseKey key) {
  file.writeAsStringSync('ENC:${key.hex}:${jsonEncode(_snapshotJson)}');
}

DatabaseSnapshot snapshotFromJson(Map<String, Object?> json) =>
    DatabaseSnapshot(
      userVersion: json['userVersion'] as int,
      applicationId: json['applicationId'] as int,
      tableRowCounts: (json['counts'] as Map).cast<String, int>(),
    );

class FakeKeyStore implements DatabaseKeyStore {
  String? value;
  bool failReads = false;
  bool failWrites = false;
  int writes = 0;

  @override
  Future<String?> read() async {
    if (failReads) throw StateError('storage unreadable');
    return value;
  }

  @override
  Future<void> write(String keyHex) async {
    if (failWrites) throw StateError('storage unwritable');
    writes++;
    value = keyHex;
  }

  @override
  Future<void> delete() async => value = null;
}

class FakeCipherEngine implements CipherDatabaseEngine {
  @override
  bool cipherAvailable = true;
  bool failExport = false;
  bool corruptExportCounts = false;
  bool failLiveInspect = false;
  String? livePath;

  @override
  DatabaseSnapshot inspectPlaintext(String path) {
    final bytes = File(path).readAsBytesSync();
    if (classifyDatabaseHeader(bytes.take(16).toList()) !=
        DatabaseFileKind.plaintext) {
      throw const DatabaseEncryptionException(
        DatabaseEncryptionFailure.migrationFailed,
      );
    }
    return snapshotFromJson(
      jsonDecode(utf8.decode(bytes.sublist(16))) as Map<String, Object?>,
    );
  }

  @override
  void createPlaintextBackupCopy(String sourcePath, String destPath) {
    File(sourcePath).copySync(destPath);
  }

  @override
  void exportPlaintextToEncrypted(
    String sourcePath,
    String destPath,
    DatabaseKey key,
  ) {
    if (failExport) {
      throw const DatabaseEncryptionException(
        DatabaseEncryptionFailure.migrationFailed,
      );
    }
    final snapshot = inspectPlaintext(sourcePath);
    final counts = Map<String, int>.of(snapshot.tableRowCounts);
    if (corruptExportCounts) counts['tasks'] = 999;
    File(destPath).writeAsStringSync(
      'ENC:${key.hex}:${jsonEncode({'userVersion': snapshot.userVersion, 'applicationId': snapshot.applicationId, 'counts': counts})}',
    );
  }

  @override
  DatabaseSnapshot inspectEncrypted(String path, DatabaseKey key) {
    if (failLiveInspect && path == livePath) {
      throw const DatabaseEncryptionException(
        DatabaseEncryptionFailure.migrationFailed,
      );
    }
    final content = File(path).readAsStringSync();
    final prefix = 'ENC:${key.hex}:';
    if (!content.startsWith(prefix)) {
      throw const DatabaseEncryptionException(
        DatabaseEncryptionFailure.wrongKeyOrCorrupt,
      );
    }
    return snapshotFromJson(
      jsonDecode(content.substring(prefix.length)) as Map<String, Object?>,
    );
  }
}
