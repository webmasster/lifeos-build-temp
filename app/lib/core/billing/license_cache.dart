import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'entitlement.dart';

/// Signed on-device license cache (MONETIZATION.md 3/4.1).
///
/// What is stored: the last store-verified purchase, the
/// grandfathering flag, the trial start, and whether the
/// monetization epoch check has run. Nothing personal — no names,
/// no content, no identifiers beyond a store order id the user
/// themselves paid with.
///
/// How it is protected: the JSON payload is HMAC-SHA256-signed
/// with a random per-install device key. Both the payload and the
/// key live in platform secure storage (Android Keystore-backed
/// via flutter_secure_storage), in separate entries. A payload
/// whose signature does not verify is treated as absent — never
/// as premium, never as an error the user is punished for.
///
/// Honest limit: this is tamper-evidence against casual edits,
/// not DRM. A rooted device can extract the key. That trade-off
/// is deliberate (no server, offline-first; MONETIZATION.md 7.7)
/// and the alternative — locking honest users out offline — is
/// worse. The 7-day offline grace lives in [resolveEntitlement].
class LicenseRecord {
  const LicenseRecord({
    this.epochChecked = false,
    this.grandfathered = false,
    this.trialStartedAt,
    this.purchase,
  });

  /// True once the first-run-of-monetization-build check has run
  /// (see EntitlementController). Before that, grandfathering is
  /// undecided; after it, the decision is sticky for this install.
  final bool epochChecked;

  /// Pre-monetization user: permanent premium, free (earned
  /// entitlement, not a sellable plan).
  final bool grandfathered;

  /// Local trial start; null = trial never started.
  final DateTime? trialStartedAt;

  /// Last store-verified purchase, if any.
  final VerifiedPurchase? purchase;

  LicenseRecord copyWith({
    bool? epochChecked,
    bool? grandfathered,
    DateTime? trialStartedAt,
    VerifiedPurchase? purchase,
    bool clearPurchase = false,
  }) {
    return LicenseRecord(
      epochChecked: epochChecked ?? this.epochChecked,
      grandfathered: grandfathered ?? this.grandfathered,
      trialStartedAt: trialStartedAt ?? this.trialStartedAt,
      purchase: clearPurchase ? null : (purchase ?? this.purchase),
    );
  }

  Map<String, Object?> toJson() => {
    'v': 1,
    'epochChecked': epochChecked,
    'grandfathered': grandfathered,
    'trialStartedAt': trialStartedAt?.millisecondsSinceEpoch,
    'purchase': purchase?.toJson(),
  };

  static LicenseRecord? fromJson(Map<String, Object?> json) {
    if (json['v'] != 1) return null;
    final trial = json['trialStartedAt'];
    final purchase = json['purchase'];
    return LicenseRecord(
      epochChecked: json['epochChecked'] == true,
      grandfathered: json['grandfathered'] == true,
      trialStartedAt: trial is int
          ? DateTime.fromMillisecondsSinceEpoch(trial)
          : null,
      purchase: purchase is Map
          ? VerifiedPurchase.fromJson(Map<String, Object?>.from(purchase))
          : null,
    );
  }
}

/// Where the signed license record lives. Production is secure
/// storage; tests use [InMemoryLicenseStore].
abstract interface class LicenseStore {
  Future<LicenseRecord?> read();
  Future<void> write(LicenseRecord record);
}

/// Signs/verifies [LicenseRecord] payloads with a device key kept
/// in the same backing key-value store under a separate key.
class SignedLicenseCodec {
  SignedLicenseCodec(this._readKey, this._writeKey);

  final Future<String?> Function() _readKey;
  final Future<void> Function(String value) _writeKey;

  static final Hmac _hmac = Hmac.sha256();

  Future<List<int>> _deviceKey() async {
    final existing = await _readKey();
    if (existing != null && existing.isNotEmpty) {
      try {
        return base64Decode(existing);
      } on FormatException {
        // Corrupt key entry: fall through and mint a fresh key.
        // Old payloads then fail verification and are ignored,
        // which is the safe direction.
      }
    }
    final random = Random.secure();
    final key = List<int>.generate(32, (_) => random.nextInt(256));
    await _writeKey(base64Encode(key));
    return key;
  }

  Future<String> encode(LicenseRecord record) async {
    final payload = base64Encode(utf8.encode(jsonEncode(record.toJson())));
    final mac = await _hmac.calculateMac(
      utf8.encode(payload),
      secretKey: SecretKey(await _deviceKey()),
    );
    return '$payload.${base64Encode(mac.bytes)}';
  }

  /// Returns null for absent, malformed or tampered payloads.
  Future<LicenseRecord?> decode(String? raw) async {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split('.');
    if (parts.length != 2) return null;
    final List<int> presentedMac;
    try {
      presentedMac = base64Decode(parts[1]);
    } on FormatException {
      return null;
    }
    final expected = await _hmac.calculateMac(
      utf8.encode(parts[0]),
      secretKey: SecretKey(await _deviceKey()),
    );
    if (!_constantTimeEquals(expected.bytes, presentedMac)) return null;
    try {
      final json = jsonDecode(utf8.decode(base64Decode(parts[0])));
      if (json is! Map) return null;
      return LicenseRecord.fromJson(Map<String, Object?>.from(json));
    } on FormatException {
      return null;
    }
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

/// [LicenseStore] backed by `flutter_secure_storage`, with the
/// same `resetOnError: false` choice as the app-lock/database key
/// stores: a storage hiccup must surface, never silently wipe the
/// record (wiping it would silently revoke grandfathering/trial).
class SecureLicenseStore implements LicenseStore {
  SecureLicenseStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: false),
          ) {
    _codec = SignedLicenseCodec(
      () => _storage.read(key: deviceKeyStorageKey),
      (value) => _storage.write(key: deviceKeyStorageKey, value: value),
    );
  }

  static const String storageKey = 'personal_life_os.license.v1';
  static const String deviceKeyStorageKey =
      'personal_life_os.license_device_key.v1';

  final FlutterSecureStorage _storage;
  late final SignedLicenseCodec _codec;

  @override
  Future<LicenseRecord?> read() async =>
      _codec.decode(await _storage.read(key: storageKey));

  @override
  Future<void> write(LicenseRecord record) async =>
      _storage.write(key: storageKey, value: await _codec.encode(record));
}

/// In-memory [LicenseStore] for tests. Still goes through the real
/// signing codec so tamper tests exercise production code; tests
/// can corrupt [rawPayload] to simulate an edited record.
class InMemoryLicenseStore implements LicenseStore {
  InMemoryLicenseStore() {
    _codec = SignedLicenseCodec(
      () async => _deviceKey,
      (value) async => _deviceKey = value,
    );
  }

  String? rawPayload;
  String? _deviceKey;
  late final SignedLicenseCodec _codec;

  @override
  Future<LicenseRecord?> read() => _codec.decode(rawPayload);

  @override
  Future<void> write(LicenseRecord record) async =>
      rawPayload = await _codec.encode(record);
}
