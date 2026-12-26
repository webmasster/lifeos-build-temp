/// Phase 1.2 — opener for platforms with neither FFI (native) nor
/// JS interop (web preview). There is no SQLCipher here, so
/// opening is refused with a typed error instead of silently
/// falling back to a plaintext database.
library;

import 'package:drift/drift.dart';

import 'database_encryption.dart';

Never _unsupported() => throw const DatabaseEncryptionException(
  DatabaseEncryptionFailure.unsupportedPlatform,
);

Future<DatabaseConnection> openAppDatabaseConnection() async => _unsupported();

Future<QueryExecutor> openTempVerificationExecutor() async => _unsupported();

Future<bool> deleteDatabaseEncryptionKeyAfterDataWipe() async => _unsupported();
