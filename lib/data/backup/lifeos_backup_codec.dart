import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Phase 1.3 — the `.lifeos` encrypted backup file format.
///
/// ## Format (version 1)
///
/// The file is a UTF-8 JSON envelope (so it survives share sheets,
/// messengers and cloud drives that mangle binary), shaped like:
///
/// ```json
/// {
///   "magic": "LIFEOS-BACKUP",
///   "formatVersion": 1,
///   "createdAt": "2026-12-12T05:00:00.000Z",
///   "schemaVersion": 10,
///   "kdf": {
///     "algorithm": "argon2id",
///     "memoryKiB": 19456,
///     "iterations": 2,
///     "parallelism": 1,
///     "salt": "<base64, 16 random bytes>"
///   },
///   "cipher": {
///     "algorithm": "aes-256-gcm",
///     "nonce": "<base64, 12 random bytes>",
///     "mac": "<base64, 16-byte GCM tag>"
///   },
///   "payload": "<base64 ciphertext>"
/// }
/// ```
///
/// * Plaintext = `gzip(utf8(json({"checksum": …, "documentJson": …})))`
///   where `document` is the same backup document the legacy
///   (v1.0.0) plain-JSON export produced, and `checksum` is the
///   hex SHA-256 of `utf8(json(document))`. The checksum lives
///   INSIDE the encryption, so it cannot be recomputed by an
///   attacker who edits the file; it is a second integrity check
///   on top of the GCM tag, verified after decryption.
/// * Key = Argon2id(password, salt) → 32 bytes → AES-256-GCM.
///   Production parameters follow the OWASP cheat sheet
///   (19 MiB, t=2, p=1). Parameters are stored in the header so
///   they can be raised later without breaking old files; on
///   decode they are bounds-checked so a crafted file cannot
///   force a huge allocation.
/// * The whole header (everything except `payload`) is fed to
///   AES-GCM as additional authenticated data (AAD), in a
///   canonical re-encoding, so editing `createdAt`,
///   `schemaVersion` or the KDF parameters invalidates the file.
///
/// ## Honest limits
///
/// * There is NO password recovery. A forgotten password makes
///   the file unreadable forever; the UI must say so before the
///   user sets one.
/// * Wrong password and a tampered/corrupt file are
///   indistinguishable under AES-GCM (both fail the tag check),
///   so both get the same friendly message that names both
///   possibilities instead of pretending to know which happened.
/// * Metadata (`createdAt`, `schemaVersion`) is readable without
///   the password — by design, for the restore preview — but it
///   is authenticated, so it cannot be forged.
class LifeosBackupCodec {
  const LifeosBackupCodec();

  static const String magic = 'LIFEOS-BACKUP';
  static const int formatVersion = 1;
  static const String fileExtension = 'lifeos';

  /// Production Argon2id parameters (OWASP: 19 MiB, t=2, p=1).
  static const int argonMemoryKiB = 19456;
  static const int argonIterations = 2;
  static const int argonParallelism = 1;

  static const int _saltLength = 16;
  static const int _nonceLength = 12;
  static const int _keyLength = 32;

  /// Decode-side bounds for header values (crafted-file defence).
  static const int _maxMemoryKiB = 262144; // 256 MiB
  static const int _maxIterations = 10;
  static const int _maxParallelism = 8;

  /// True when [bytes] look like a `.lifeos` envelope (as opposed
  /// to a legacy plain-JSON backup). Cheap sniff only — full
  /// validation happens in [decrypt].
  static bool looksLikeLifeosFile(List<int> bytes) {
    try {
      final text = utf8.decode(bytes, allowMalformed: false);
      final decoded = jsonDecode(text);
      return decoded is Map && decoded['magic'] == magic;
    } catch (_) {
      return false;
    }
  }

  /// Reads the unauthenticated-but-AAD-bound header metadata
  /// without the password, for the restore preview. Throws
  /// [BackupFileException] with a friendly message when the file
  /// is not a readable `.lifeos` envelope.
  static LifeosHeader readHeader(List<int> bytes) {
    final envelope = _decodeEnvelope(bytes);
    return LifeosHeader(
      createdAt: envelope.createdAt,
      schemaVersion: envelope.schemaVersion,
      formatVersion: envelope.formatVersion,
    );
  }

  /// Encrypts [document] (the backup document map) under
  /// [password] and returns the `.lifeos` file bytes.
  ///
  /// [kdfMemoryKiB]/[kdfIterations]/[kdfParallelism] exist for
  /// tests only; production callers must use the defaults.
  Future<Uint8List> encrypt(
    Map<String, Object?> document, {
    required String password,
    DateTime? createdAt,
    int kdfMemoryKiB = argonMemoryKiB,
    int kdfIterations = argonIterations,
    int kdfParallelism = argonParallelism,
    // Test-only: forces a wrong checksum to prove rejection.
    String? checksumOverrideForTest,
  }) async {
    if (password.isEmpty) {
      throw const BackupFileException(
        BackupFileError.emptyPassword,
        'برای پشتیبان رمزدار اول یه رمز انتخاب کن.',
      );
    }
    final schemaVersion = document['schemaVersion'];
    final created = (createdAt ?? DateTime.now()).toUtc();
    final salt = _randomBytes(_saltLength);
    final nonce = _randomBytes(_nonceLength);

    final documentJson = jsonEncode(document);
    final checksum =
        checksumOverrideForTest ?? await _sha256Hex(utf8.encode(documentJson));
    // The document travels as its exact JSON string so the
    // checksum is verified over identical bytes (no re-encode
    // of numbers/strings on the decrypt side).
    final plaintext = gzip.encode(
      utf8.encode(
        jsonEncode({'checksum': checksum, 'documentJson': documentJson}),
      ),
    );

    final header = <String, Object?>{
      'magic': magic,
      'formatVersion': formatVersion,
      'createdAt': created.toIso8601String(),
      'schemaVersion': schemaVersion is int ? schemaVersion : 0,
      'kdf': <String, Object?>{
        'algorithm': 'argon2id',
        'memoryKiB': kdfMemoryKiB,
        'iterations': kdfIterations,
        'parallelism': kdfParallelism,
        'salt': base64Encode(salt),
      },
      'cipher': <String, Object?>{
        'algorithm': 'aes-256-gcm',
        'nonce': base64Encode(nonce),
      },
    };

    final key = await _deriveKey(
      password,
      salt: salt,
      memoryKiB: kdfMemoryKiB,
      iterations: kdfIterations,
      parallelism: kdfParallelism,
    );
    final box = await AesGcm.with256bits().encrypt(
      plaintext,
      secretKey: key,
      nonce: nonce,
      aad: _canonicalHeaderBytes(header),
    );

    final envelope = <String, Object?>{
      ...header,
      'cipher': <String, Object?>{
        'algorithm': 'aes-256-gcm',
        'nonce': base64Encode(nonce),
        'mac': base64Encode(box.mac.bytes),
      },
      'payload': base64Encode(box.cipherText),
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
  }

  /// Decrypts `.lifeos` [bytes] with [password] and returns the
  /// backup document. Throws [BackupFileException] with a
  /// friendly Persian message on any failure — the message never
  /// contains technical jargon.
  Future<Map<String, Object?>> decrypt(
    List<int> bytes, {
    required String password,
  }) async {
    final envelope = _decodeEnvelope(bytes);
    if (password.isEmpty) {
      throw const BackupFileException(
        BackupFileError.emptyPassword,
        'رمز این پشتیبان رو وارد کن تا بازش کنم.',
      );
    }
    final key = await _deriveKey(
      password,
      salt: envelope.salt,
      memoryKiB: envelope.memoryKiB,
      iterations: envelope.iterations,
      parallelism: envelope.parallelism,
    );
    final List<int> plaintext;
    try {
      plaintext = await AesGcm.with256bits().decrypt(
        SecretBox(
          envelope.cipherText,
          nonce: envelope.nonce,
          mac: Mac(envelope.mac),
        ),
        secretKey: key,
        aad: _canonicalHeaderBytes(envelope.headerForAad),
      );
    } on SecretBoxAuthenticationError {
      // Wrong password OR tampered file — AES-GCM cannot tell
      // them apart, so the message honestly names both.
      throw const BackupFileException(
        BackupFileError.wrongPasswordOrCorrupt,
        'این پشتیبان باز نشد. یا رمز رو اشتباه وارد کردی، یا '
        'فایل خراب و ناقص شده. رمز رو یه بار دیگه با دقت وارد کن.',
      );
    }
    final Object? inner;
    try {
      inner = jsonDecode(utf8.decode(gzip.decode(plaintext)));
    } catch (_) {
      throw const BackupFileException(
        BackupFileError.corrupt,
        'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست.',
      );
    }
    if (inner is! Map<String, Object?> ||
        inner['documentJson'] is! String ||
        inner['checksum'] is! String) {
      throw const BackupFileException(
        BackupFileError.corrupt,
        'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست.',
      );
    }
    final documentJson = inner['documentJson'] as String;
    final expected = await _sha256Hex(utf8.encode(documentJson));
    if (expected != inner['checksum']) {
      throw const BackupFileException(
        BackupFileError.corrupt,
        'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست.',
      );
    }
    final Object? document;
    try {
      document = jsonDecode(documentJson);
    } catch (_) {
      throw const BackupFileException(
        BackupFileError.corrupt,
        'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست.',
      );
    }
    if (document is! Map<String, Object?>) {
      throw const BackupFileException(
        BackupFileError.corrupt,
        'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست.',
      );
    }
    return document;
  }

  Future<SecretKey> _deriveKey(
    String password, {
    required List<int> salt,
    required int memoryKiB,
    required int iterations,
    required int parallelism,
  }) {
    return Argon2id(
      parallelism: parallelism,
      memory: memoryKiB,
      iterations: iterations,
      hashLength: _keyLength,
    ).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);
  }

  Future<String> _sha256Hex(List<int> bytes) async {
    final hash = await Sha256().hash(bytes);
    return hash.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  List<int> _randomBytes(int length) {
    final random = Random.secure();
    return List<int>.generate(length, (_) => random.nextInt(256));
  }

  /// Canonical AAD: the header re-encoded from parsed values in a
  /// fixed field order, so whitespace/key-order edits in the file
  /// do not matter but any value edit breaks authentication.
  /// `cipher.mac` is excluded (it is the tag itself).
  List<int> _canonicalHeaderBytes(Map<String, Object?> header) {
    final kdf = header['kdf'] as Map<String, Object?>;
    final cipher = header['cipher'] as Map<String, Object?>;
    return utf8.encode(
      jsonEncode(<String, Object?>{
        'magic': header['magic'],
        'formatVersion': header['formatVersion'],
        'createdAt': header['createdAt'],
        'schemaVersion': header['schemaVersion'],
        'kdf': <String, Object?>{
          'algorithm': kdf['algorithm'],
          'memoryKiB': kdf['memoryKiB'],
          'iterations': kdf['iterations'],
          'parallelism': kdf['parallelism'],
          'salt': kdf['salt'],
        },
        'cipher': <String, Object?>{
          'algorithm': cipher['algorithm'],
          'nonce': cipher['nonce'],
        },
      }),
    );
  }

  static _Envelope _decodeEnvelope(List<int> bytes) {
    const notOurs = BackupFileException(
      BackupFileError.notABackup,
      'این فایل پشتیبان این برنامه نیست. فایلی رو انتخاب کن که '
      'از همین برنامه پشتیبان گرفتی.',
    );
    const corrupt = BackupFileException(
      BackupFileError.corrupt,
      'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست.',
    );
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(bytes));
    } catch (_) {
      throw notOurs;
    }
    if (decoded is! Map<String, Object?> || decoded['magic'] != magic) {
      throw notOurs;
    }
    final format = decoded['formatVersion'];
    if (format is! int) throw corrupt;
    if (format != formatVersion) {
      throw const BackupFileException(
        BackupFileError.newerVersion,
        'این پشتیبان با نسخهٔ جدیدتری از برنامه ساخته شده. '
        'اول برنامه رو به‌روز کن، بعد دوباره تلاش کن.',
      );
    }
    final createdAt = DateTime.tryParse('${decoded['createdAt']}');
    final schemaVersion = decoded['schemaVersion'];
    final kdf = decoded['kdf'];
    final cipher = decoded['cipher'];
    final payload = decoded['payload'];
    if (createdAt == null ||
        schemaVersion is! int ||
        kdf is! Map<String, Object?> ||
        cipher is! Map<String, Object?> ||
        payload is! String) {
      throw corrupt;
    }
    if (kdf['algorithm'] != 'argon2id' ||
        cipher['algorithm'] != 'aes-256-gcm') {
      throw corrupt;
    }
    final memoryKiB = kdf['memoryKiB'];
    final iterations = kdf['iterations'];
    final parallelism = kdf['parallelism'];
    if (memoryKiB is! int ||
        iterations is! int ||
        parallelism is! int ||
        memoryKiB < 8 ||
        memoryKiB > _maxMemoryKiB ||
        iterations < 1 ||
        iterations > _maxIterations ||
        parallelism < 1 ||
        parallelism > _maxParallelism) {
      throw corrupt;
    }
    final List<int> salt;
    final List<int> nonce;
    final List<int> mac;
    final List<int> cipherText;
    try {
      salt = base64Decode('${kdf['salt']}');
      nonce = base64Decode('${cipher['nonce']}');
      mac = base64Decode('${cipher['mac']}');
      cipherText = base64Decode(payload);
    } catch (_) {
      throw corrupt;
    }
    if (salt.length < 8 ||
        salt.length > 64 ||
        nonce.length != _nonceLength ||
        mac.length != 16 ||
        cipherText.isEmpty) {
      throw corrupt;
    }
    return _Envelope(
      formatVersion: format,
      createdAt: createdAt,
      schemaVersion: schemaVersion,
      memoryKiB: memoryKiB,
      iterations: iterations,
      parallelism: parallelism,
      salt: salt,
      nonce: nonce,
      mac: mac,
      cipherText: cipherText,
      headerForAad: decoded,
    );
  }
}

/// Header metadata readable without the password (preview only;
/// authenticated via AAD once decryption succeeds).
class LifeosHeader {
  const LifeosHeader({
    required this.createdAt,
    required this.schemaVersion,
    required this.formatVersion,
  });

  final DateTime createdAt;
  final int schemaVersion;
  final int formatVersion;
}

enum BackupFileError {
  notABackup,
  corrupt,
  newerVersion,
  wrongPasswordOrCorrupt,
  emptyPassword,
}

/// A backup-file failure whose [message] is safe to show to the
/// user as-is: plain Persian, no technical jargon.
class BackupFileException implements Exception {
  const BackupFileException(this.error, this.message);

  final BackupFileError error;
  final String message;

  @override
  String toString() => 'BackupFileException($error): $message';
}

class _Envelope {
  const _Envelope({
    required this.formatVersion,
    required this.createdAt,
    required this.schemaVersion,
    required this.memoryKiB,
    required this.iterations,
    required this.parallelism,
    required this.salt,
    required this.nonce,
    required this.mac,
    required this.cipherText,
    required this.headerForAad,
  });

  final int formatVersion;
  final DateTime createdAt;
  final int schemaVersion;
  final int memoryKiB;
  final int iterations;
  final int parallelism;
  final List<int> salt;
  final List<int> nonce;
  final List<int> mac;
  final List<int> cipherText;
  final Map<String, Object?> headerForAad;
}
