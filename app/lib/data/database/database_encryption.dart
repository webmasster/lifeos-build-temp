/// Phase 1.2 — SQLCipher database encryption: key material, key
/// storage, file classification and the typed failure surface.
///
/// This library is platform-agnostic (no `dart:io`, no FFI) so the
/// web preview can import it too. The actual opening/migration lives
/// behind the conditional export in `database_opener.dart`:
///
/// * native (`database_opener_native.dart`): the database file is
///   SQLCipher-encrypted from first creation; a plaintext database
///   left by v1.0.0 is migrated in place (see
///   `encrypted_database_opener.dart` for the state machine).
/// * web (`database_opener_web.dart`): **unencrypted preview only**.
///   The bundled `sqlite3.wasm` has no SQLCipher, so no key is ever
///   generated or stored on web and nothing here claims otherwise.
/// * anything else: opening throws [DatabaseEncryptionException]
///   with [DatabaseEncryptionFailure.unsupportedPlatform] instead of
///   silently falling back to a plaintext database.
///
/// Key lifecycle (delete-all-data): wiping rows
/// (`AppDatabase.deleteAllLocalData`) keeps the same key — the
/// database file still exists and must stay readable. The key may
/// only be deleted after the database file itself is gone; that is
/// what `deleteDatabaseEncryptionKeyAfterDataWipe()` in
/// `database_opener.dart` enforces for the settings/coordinator
/// flow. Deleting the key while an encrypted file exists would make
/// the data unrecoverable, so there is deliberately no unconditional
/// "delete key" API.
library;

import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_remnants.dart';

/// Why opening the encrypted database failed. Every value is
/// fail-closed: the database file and the stored key are left
/// exactly as they were, and the app never falls back to plaintext.
enum DatabaseEncryptionFailure {
  /// An encrypted database exists but no key is stored. The file is
  /// never overwritten — without the key it cannot be opened, and
  /// replacing it would destroy the user's data.
  keyMissing,

  /// Reading (or writing back) the key in secure storage failed.
  /// The stored value may still be intact; nothing was overwritten.
  keyUnreadable,

  /// A key is stored but is not a valid 256-bit hex key.
  keyInvalid,

  /// The loaded SQLite library is not SQLCipher
  /// (`PRAGMA cipher_version` is empty), so `PRAGMA key` would be
  /// silently ignored and the database would stay plaintext.
  cipherUnavailable,

  /// The stored key does not decrypt the database, or the file is
  /// corrupt / not a database at all. The two are indistinguishable
  /// from outside SQLCipher, and the file is left untouched either
  /// way.
  wrongKeyOrCorrupt,

  /// Migrating a plaintext database to SQLCipher failed. The
  /// original plaintext file was restored/left in place.
  migrationFailed,

  /// This platform has no SQLCipher opener (and is not the web
  /// preview). Opening is refused rather than done in plaintext.
  unsupportedPlatform,
}

/// Typed startup failure for database encryption.
///
/// [userMessage] is warm, jargon-free copy in the user's
/// language that the friendly startup page can show as-is; it
/// never contains paths, key material or raw exception text.
/// [cause] keeps the underlying error for logs/support. The key
/// itself is never included.
class DatabaseEncryptionException implements Exception {
  const DatabaseEncryptionException(this.failure, {this.cause});

  final DatabaseEncryptionFailure failure;
  final Object? cause;

  /// Stable `rm…` message key for this failure.
  String get userMessageKey => switch (failure) {
    DatabaseEncryptionFailure.keyMissing ||
    DatabaseEncryptionFailure.keyUnreadable ||
    DatabaseEncryptionFailure.keyInvalid ||
    DatabaseEncryptionFailure.wrongKeyOrCorrupt => 'rmDbUnlockFailed',
    DatabaseEncryptionFailure.cipherUnavailable ||
    DatabaseEncryptionFailure.unsupportedPlatform => 'rmDbSecureUnavailable',
    DatabaseEncryptionFailure.migrationFailed => 'rmDbMigrationFailed',
  };

  /// Localized user message for the friendly startup page.
  String userMessage(AppStrings strings) => strings.rmText(userMessageKey);

  /// Persian reference message; display sites use [userMessage].
  String get userMessageFa => userMessage(const AppStrings(AppLanguage.fa));

  @override
  String toString() =>
      'DatabaseEncryptionException(${failure.name}'
      '${cause == null ? '' : ', cause: $cause'})';
}

/// A 256-bit raw SQLCipher key, stored and applied as 64 lowercase
/// hex characters (`PRAGMA key = "x'<hex>'"`).
///
/// Raw-key form is deliberate: SQLCipher skips its passphrase KDF,
/// which is correct here because the key is machine-generated
/// randomness protected by the Android Keystore, not a human
/// password. Validation is strict (`^[0-9a-f]{64}$`) so the hex can
/// be interpolated into the pragma with no injection surface —
/// pragmas cannot take bound parameters.
class DatabaseKey {
  const DatabaseKey._(this.hex);

  /// Parses and validates a stored key. Throws
  /// [DatabaseEncryptionException] with
  /// [DatabaseEncryptionFailure.keyInvalid] on anything that is not
  /// exactly 64 lowercase hex characters.
  factory DatabaseKey.parse(String stored) {
    if (!_hexPattern.hasMatch(stored)) {
      throw const DatabaseEncryptionException(
        DatabaseEncryptionFailure.keyInvalid,
      );
    }
    return DatabaseKey._(stored);
  }

  /// Generates a fresh key from [Random.secure] (32 bytes).
  factory DatabaseKey.generate({Random? random}) {
    final rng = random ?? Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    return DatabaseKey._(
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
    );
  }

  static final RegExp _hexPattern = RegExp(r'^[0-9a-f]{64}$');

  /// The 64-character lowercase hex form. Treat as a secret: never
  /// log it, never put it in an exception or a backup.
  final String hex;

  @override
  bool operator ==(Object other) => other is DatabaseKey && other.hex == hex;

  @override
  int get hashCode => hex.hashCode;

  @override
  String toString() => 'DatabaseKey(redacted)';
}

/// What a database file's first bytes say about it, before any key
/// is applied. SQLCipher encrypts the header too, so an encrypted
/// file is recognised by the *absence* of the plaintext magic —
/// which is also true of a corrupt/foreign file, hence
/// [encryptedOrUnknown]: only a successful keyed open (integrity
/// check) proves it is really our encrypted database.
enum DatabaseFileKind {
  /// No file, or a zero-length file (SQLite treats that as a fresh
  /// database; we delete it and create encrypted from scratch).
  absent,

  /// Starts with the plaintext SQLite magic `SQLite format 3\0` —
  /// a v1.0.0 database that must be migrated.
  plaintext,

  /// Non-empty without the plaintext magic: SQLCipher-encrypted,
  /// or corrupt/foreign. Fail closed if the key cannot open it.
  encryptedOrUnknown,
}

/// The 16-byte plaintext SQLite header magic.
const List<int> sqlitePlaintextMagic = [
  0x53, 0x51, 0x4c, 0x69, 0x74, 0x65, 0x20, 0x66, // "SQLite f"
  0x6f, 0x72, 0x6d, 0x61, 0x74, 0x20, 0x33, 0x00, // "ormat 3\0"
];

/// Classifies a database file from its first bytes ([header] may be
/// shorter than 16 bytes for tiny/corrupt files). Pure — the caller
/// reads the bytes.
DatabaseFileKind classifyDatabaseHeader(List<int> header) {
  if (header.isEmpty) return DatabaseFileKind.absent;
  if (header.length < sqlitePlaintextMagic.length) {
    return DatabaseFileKind.encryptedOrUnknown;
  }
  for (var i = 0; i < sqlitePlaintextMagic.length; i++) {
    if (header[i] != sqlitePlaintextMagic[i]) {
      return DatabaseFileKind.encryptedOrUnknown;
    }
  }
  return DatabaseFileKind.plaintext;
}

/// Storage for the database key. Abstracted so the migration state
/// machine is unit-testable with an in-memory fake.
abstract interface class DatabaseKeyStore {
  /// The stored key hex, or null when none has been stored yet.
  /// Throws on storage failure (never returns null for an error —
  /// "missing" and "unreadable" lead to different decisions).
  Future<String?> read();

  Future<void> write(String keyHex);

  Future<void> delete();
}

/// [DatabaseKeyStore] backed by `flutter_secure_storage`.
///
/// Android defaults are kept (RSA-OAEP key wrapping in the Android
/// Keystore + AES-GCM data encryption) with one deliberate change:
/// `resetOnError: false`. The package default (`true`) silently
/// wipes secure storage when it cannot decrypt it — for a database
/// key that would turn a recoverable storage hiccup into permanent
/// data loss. With it off, the error surfaces and opening fails
/// closed with the file and stored value untouched.
class SecureStorageDatabaseKeyStore implements DatabaseKeyStore {
  SecureStorageDatabaseKeyStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: false),
          );

  /// Secure-storage entry name for the database key.
  static const String storageKey = 'personal_life_os.db_key.v1';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: storageKey);

  @override
  Future<void> write(String keyHex) =>
      _storage.write(key: storageKey, value: keyHex);

  @override
  Future<void> delete() => _storage.delete(key: storageKey);
}
