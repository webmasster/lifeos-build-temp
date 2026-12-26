/// Phase 1.2 — native opener (Android, iOS, macOS, Windows, Linux).
///
/// The database lives at
/// `<application documents>/personal_life_os.sqlite` — exactly
/// where `drift_flutter` put it before Phase 1.2 — so an existing
/// plaintext install is found and migrated in place by
/// [EncryptedDatabasePreparer] before Drift opens it. Fresh
/// installs are encrypted from the first write: the key is stored
/// in secure storage first, then applied in Drift's `setup`
/// callback before any migration statement runs.
///
/// Platform notes:
/// * Android: `open.overrideFor(OperatingSystem.android,
///   openCipherOnAndroid)` in the main isolate (here) and in
///   Drift's background isolate (`isolateSetup`), plus the
///   old-Android dlopen workaround in the main isolate (it needs a
///   method channel, so it cannot run in the background isolate;
///   `openCipherOnAndroid`'s full-path fallback covers that side).
///   The headless boot-reschedule engine registers all plugins, so
///   secure storage and the same encrypted file are reachable
///   there with no special casing.
/// * iOS/macOS: SQLCipher comes from the `sqlcipher_flutter_libs`
///   pod, linked into the process. No other package may link the
///   plaintext sqlite3 (that is why `drift_flutter` /
///   `sqlite3_flutter_libs` had to go).
/// * Windows/Linux: `sqlcipher_flutter_libs` bundles the SQLCipher
///   library next to the executable (building needs OpenSSL on the
///   build machine; it is statically linked, users need nothing).
/// * Every platform: if the loaded library is not SQLCipher
///   (`PRAGMA cipher_version` empty — e.g. a plaintext system
///   library got loaded), opening throws
///   [DatabaseEncryptionFailure.cipherUnavailable] instead of
///   silently writing plaintext. There is no plaintext fallback.
library;

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';

import 'cipher_database_engine.dart';
import 'database_encryption.dart';
import 'encrypted_database_opener.dart';

/// Database file name, unchanged from the `drift_flutter` era.
const String appDatabaseFileName = 'personal_life_os.sqlite';

Future<File> _databaseFile() async {
  final directory = await getApplicationDocumentsDirectory();
  return File(
    '${directory.path}${Platform.pathSeparator}'
    '$appDatabaseFileName',
  );
}

/// Opens the live encrypted database. Preparation (key, migration,
/// verification) runs first; only then is Drift's background
/// isolate spawned with the key-applying `setup`.
Future<DatabaseConnection> openAppDatabaseConnection() async {
  configureSqlCipherLibrary();
  // Old-Android workaround (method channel — main isolate only).
  // Best-effort: openCipherOnAndroid still has its path fallback,
  // and the cipher probe below fails closed if loading truly
  // does not work.
  try {
    await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
  } catch (_) {
    // Ignored deliberately; see above.
  }
  final tempDirectory = await getTemporaryDirectory();
  configureSqlCipherLibrary(tempDirectoryPath: tempDirectory.path);

  final file = await _databaseFile();
  final key = await EncryptedDatabasePreparer(
    files: EncryptedDatabaseFiles(file),
    keyStore: SecureStorageDatabaseKeyStore(),
    engine: SqlCipherEngine(),
  ).prepare();

  final keyHex = key.hex;
  final tempPath = tempDirectory.path;
  return NativeDatabase.createBackgroundConnection(
    file,
    // Sendable closure (captures only Strings): runs in Drift's
    // background isolate before migrations, applies PRAGMA key
    // and re-proves cipher_version there.
    setup: (database) => applyEncryptionKeyToConnection(database, keyHex),
    // Top-level tear-off target: point the background isolate at
    // libsqlcipher.so too — library overrides are per-isolate.
    isolateSetup: () => configureSqlCipherLibrary(tempDirectoryPath: tempPath),
  );
}

/// Scratch executor for restore verification: in-memory, so the
/// decrypted rows being checked never land in a plaintext file
/// (the pre-1.2 code used a named on-disk scratch database).
/// Encryption is meaningless for RAM that dies with the executor.
Future<QueryExecutor> openTempVerificationExecutor() async {
  configureSqlCipherLibrary();
  return NativeDatabase.memory();
}

/// Delete-all-data key lifecycle: deletes the stored key **only**
/// when the database file no longer exists. While the encrypted
/// file exists the key is the only way back into it, so this
/// throws [StateError] instead of orphaning the data. Row wipes
/// (`AppDatabase.deleteAllLocalData`) keep the file and must keep
/// the key — they should not call this. Returns true when a key
/// was deleted.
Future<bool> deleteDatabaseEncryptionKeyAfterDataWipe() async {
  final file = await _databaseFile();
  if (file.existsSync()) {
    throw StateError(
      'Refusing to delete the database key while '
      '$appDatabaseFileName still exists.',
    );
  }
  final store = SecureStorageDatabaseKeyStore();
  final existing = await store.read();
  if (existing == null) return false;
  await store.delete();
  return true;
}
