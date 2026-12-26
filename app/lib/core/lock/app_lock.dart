import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'biometric_auth.dart';

/// Whole-app lock (Track A2) — optional, OFF by default.
///
/// ## What this is, honestly
/// A garden gate, not a second encryption layer. The database is
/// already SQLCipher-encrypted with a Keystore-backed key (see
/// `data/database/database_encryption.dart`); this lock stops a
/// casual hand that picks up the unlocked phone from opening the
/// garden. It does not change the database key, and anyone who can
/// extract the app's secure storage still faces the PIN hash below.
///
/// ## PIN storage
/// The plaintext PIN is never stored anywhere. Only an Argon2id
/// hash (OWASP parameters, the same KDF the `.lifeos` backup codec
/// uses: 19 MiB, t=2, p=1, 16-byte random salt, 32-byte output)
/// lives in `flutter_secure_storage` (Android Keystore-backed),
/// together with the lock's own configuration (timeout, biometric
/// opt-in, PIN length for auto-submit, failed-attempt counter and
/// delay deadline). Keeping the configuration in the same secure
/// record matters: if "enabled" were a plain preference, clearing
/// preferences would silently disable the lock while the hash
/// remained. Here, enabled == a record exists in secure storage.
///
/// ## Forgotten PIN — no backdoor
/// There is deliberately NO recovery path. A forgotten PIN leaves
/// the app locked; the data stays encrypted on the device and the
/// only way back is the user's own encrypted backup restored into
/// a fresh install (or clearing app data and losing what was not
/// backed up). The settings and lock-screen copy says exactly
/// this, before the PIN is set and while locked. Wrong PINs never
/// wipe anything — they only earn a gentle, escalating delay.
///
/// ## Alarm / widget / notification interaction
/// * The focus-alarm ringing page is never blocked: it sets
///   [AppLockController.setAlarmOpen] while open and the gate
///   hides the lock overlay until the alarm is dismissed, then
///   the lock returns. Dismissing/snoozing an alarm never unlocks.
/// * Home-widget taps route underneath the lock (the shell page
///   changes while locked) and are revealed after unlocking.
/// * Non-alarm notification taps open the app onto the lock; the
///   alarm notification opens the ringing page (above).
/// * The home-screen widget still shows its last-known counts on
///   the launcher — the app lock cannot hide those, and the
///   settings copy says so.

/// Normalises Persian (۰-۹) and Arabic-Indic (٠-٩) digits to
/// ASCII, dropping anything that is not a digit. The PIN pad
/// renders Persian numerals; hardware keyboards and pasted text
/// may deliver any of the three digit sets.
String normalizePinDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x30 && rune <= 0x39) {
      buffer.writeCharCode(rune); // ASCII 0-9
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + rune - 0x06F0); // Persian ۰-۹
    } else if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + rune - 0x0660); // Arabic-Indic ٠-٩
    }
  }
  return buffer.toString();
}

/// A valid app PIN: 4–6 digits (any digit set, normalised first).
bool isValidAppPin(String pin) {
  final normalized = normalizePinDigits(pin);
  return normalized.length >= 4 &&
      normalized.length <= 6 &&
      normalized.length == pin.trim().length;
}

/// When the lock re-engages after the app leaves the foreground.
enum AppLockTimeout {
  immediate(0, 'فوراً'),
  oneMinute(1, '۱ دقیقه'),
  fiveMinutes(5, '۵ دقیقه'),
  fifteenMinutes(15, '۱۵ دقیقه');

  const AppLockTimeout(this.minutes, this.labelFa);

  final int minutes;
  final String labelFa;

  static AppLockTimeout fromMinutes(int? minutes) => values.firstWhere(
    (t) => t.minutes == minutes,
    orElse: () => AppLockTimeout.oneMinute,
  );
}

/// Argon2id parameters for the PIN hash. Production values match
/// the backup codec's OWASP set; tests inject a cheap set so the
/// suite does not pay 19 MiB × t=2 per assertion. The parameters
/// are stored in the record, so verification never depends on
/// these constants and they can be raised later.
@immutable
class PinKdfParams {
  const PinKdfParams({
    this.memoryKiB = 19456,
    this.iterations = 2,
    this.parallelism = 1,
    this.hashLength = 32,
    this.saltLength = 16,
  });

  /// OWASP cheat-sheet Argon2id (19 MiB, t=2, p=1).
  static const PinKdfParams production = PinKdfParams();

  /// Cheap parameters for tests only.
  static const PinKdfParams test = PinKdfParams(
    memoryKiB: 256,
    iterations: 1,
    parallelism: 1,
  );

  final int memoryKiB;
  final int iterations;
  final int parallelism;
  final int hashLength;
  final int saltLength;

  Map<String, Object?> toJson() => {
    'memoryKiB': memoryKiB,
    'iterations': iterations,
    'parallelism': parallelism,
    'hashLength': hashLength,
    'saltLength': saltLength,
  };

  factory PinKdfParams.fromJson(Map<String, Object?> json) {
    int read(String key, int fallback) {
      final value = json[key];
      return value is int && value > 0 ? value : fallback;
    }

    // Bounds mirror the backup codec's crafted-file defence: a
    // tampered record must not force a huge allocation at unlock.
    return PinKdfParams(
      memoryKiB: read('memoryKiB', 19456).clamp(8, 262144),
      iterations: read('iterations', 2).clamp(1, 10),
      parallelism: read('parallelism', 1).clamp(1, 8),
      hashLength: read('hashLength', 32).clamp(16, 64),
      saltLength: read('saltLength', 16).clamp(8, 64),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PinKdfParams &&
      other.memoryKiB == memoryKiB &&
      other.iterations == iterations &&
      other.parallelism == parallelism &&
      other.hashLength == hashLength &&
      other.saltLength == saltLength;

  @override
  int get hashCode =>
      Object.hash(memoryKiB, iterations, parallelism, hashLength, saltLength);
}

/// Derives the Argon2id hash of [pin] under [salt].
Future<List<int>> derivePinHash(
  String pin, {
  required List<int> salt,
  required PinKdfParams params,
}) async {
  final key =
      await Argon2id(
        parallelism: params.parallelism,
        memory: params.memoryKiB,
        iterations: params.iterations,
        hashLength: params.hashLength,
      ).deriveKey(
        secretKey: SecretKey(utf8.encode(normalizePinDigits(pin))),
        nonce: salt,
      );
  return key.extractBytes();
}

/// Fixed-time byte comparison (lengths are public: both are the
/// stored hash length).
bool constantTimeBytesEqual(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

/// Gentle escalating delay after [failedAttempts] wrong PINs.
/// The first two mistakes are free (typos happen); from the third
/// the wait grows and caps at 5 minutes. Never a wipe, never a
/// permanent lockout — the garden just asks you to breathe.
Duration wrongPinDelay(int failedAttempts) {
  return switch (failedAttempts) {
    <= 2 => Duration.zero,
    3 => const Duration(seconds: 5),
    4 => const Duration(seconds: 15),
    5 => const Duration(seconds: 30),
    6 => const Duration(seconds: 60),
    7 => const Duration(seconds: 120),
    _ => const Duration(seconds: 300),
  };
}

/// Pure resume decision, unit-tested without widgets: lock when
/// the app was backgrounded for at least the configured timeout.
/// [AppLockTimeout.immediate] locks on backgrounding itself (the
/// controller handles that); here any elapsed time locks.
bool shouldLockOnResume({
  required AppLockTimeout timeout,
  required DateTime? backgroundedAt,
  required DateTime now,
}) {
  if (backgroundedAt == null) return false;
  final elapsed = now.difference(backgroundedAt);
  if (elapsed.isNegative) return false; // Clock moved backwards.
  return elapsed >= Duration(minutes: timeout.minutes);
}

/// The persisted lock record (secure storage only — see file doc).
@immutable
class AppLockRecord {
  const AppLockRecord({
    required this.saltBase64,
    required this.hashBase64,
    required this.params,
    required this.pinLength,
    required this.timeout,
    required this.biometricEnabled,
    this.failedAttempts = 0,
    this.lockedUntilEpochMs,
  });

  final String saltBase64;
  final String hashBase64;
  final PinKdfParams params;

  /// PIN length (4–6) so the pad can auto-submit. Inside the
  /// Keystore-encrypted record; knowing the length alone does not
  /// meaningfully shrink an Argon2id-protected search.
  final int pinLength;
  final AppLockTimeout timeout;
  final bool biometricEnabled;

  /// Persisted so restarting the app cannot reset the delay.
  final int failedAttempts;
  final int? lockedUntilEpochMs;

  AppLockRecord copyWith({
    String? saltBase64,
    String? hashBase64,
    PinKdfParams? params,
    int? pinLength,
    AppLockTimeout? timeout,
    bool? biometricEnabled,
    int? failedAttempts,
    int? lockedUntilEpochMs,
    bool clearLockedUntil = false,
  }) {
    return AppLockRecord(
      saltBase64: saltBase64 ?? this.saltBase64,
      hashBase64: hashBase64 ?? this.hashBase64,
      params: params ?? this.params,
      pinLength: pinLength ?? this.pinLength,
      timeout: timeout ?? this.timeout,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockedUntilEpochMs: clearLockedUntil
          ? null
          : (lockedUntilEpochMs ?? this.lockedUntilEpochMs),
    );
  }

  String encode() => jsonEncode({
    'v': 1,
    'salt': saltBase64,
    'hash': hashBase64,
    'kdf': params.toJson(),
    'pinLength': pinLength,
    'timeoutMinutes': timeout.minutes,
    'biometricEnabled': biometricEnabled,
    'failedAttempts': failedAttempts,
    'lockedUntilEpochMs': lockedUntilEpochMs,
  });

  /// Strict parse: a corrupt record throws, and the controller
  /// fails closed (locked with a retry) rather than treating
  /// corruption as "lock disabled".
  factory AppLockRecord.decode(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('app lock record is not an object');
    }
    final salt = decoded['salt'];
    final hash = decoded['hash'];
    final kdf = decoded['kdf'];
    final pinLength = decoded['pinLength'];
    if (salt is! String ||
        hash is! String ||
        kdf is! Map<String, Object?> ||
        pinLength is! int ||
        pinLength < 4 ||
        pinLength > 6) {
      throw const FormatException('app lock record is incomplete');
    }
    // Validate base64 now so unlock never meets garbage.
    base64Decode(salt);
    base64Decode(hash);
    final failed = decoded['failedAttempts'];
    final until = decoded['lockedUntilEpochMs'];
    return AppLockRecord(
      saltBase64: salt,
      hashBase64: hash,
      params: PinKdfParams.fromJson(kdf),
      pinLength: pinLength,
      timeout: AppLockTimeout.fromMinutes(
        decoded['timeoutMinutes'] is int
            ? decoded['timeoutMinutes'] as int
            : null,
      ),
      biometricEnabled: decoded['biometricEnabled'] == true,
      failedAttempts: failed is int && failed >= 0 ? failed : 0,
      lockedUntilEpochMs: until is int ? until : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppLockRecord &&
      other.saltBase64 == saltBase64 &&
      other.hashBase64 == hashBase64 &&
      other.params == params &&
      other.pinLength == pinLength &&
      other.timeout == timeout &&
      other.biometricEnabled == biometricEnabled &&
      other.failedAttempts == failedAttempts &&
      other.lockedUntilEpochMs == lockedUntilEpochMs;

  @override
  int get hashCode => Object.hash(
    saltBase64,
    hashBase64,
    params,
    pinLength,
    timeout,
    biometricEnabled,
    failedAttempts,
    lockedUntilEpochMs,
  );
}

/// Where the lock record lives. Production is secure storage;
/// tests use [InMemoryAppLockStore].
abstract interface class AppLockStore {
  Future<AppLockRecord?> read();
  Future<void> write(AppLockRecord record);
  Future<void> clear();
}

/// [AppLockStore] backed by `flutter_secure_storage`, with the
/// same `resetOnError: false` choice as the database key store:
/// a storage hiccup must surface, never silently wipe the record
/// (wiping it would silently disable the lock).
class SecureAppLockStore implements AppLockStore {
  SecureAppLockStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: false),
          );

  static const String storageKey = 'personal_life_os.app_lock.v1';

  final FlutterSecureStorage _storage;

  @override
  Future<AppLockRecord?> read() async {
    final raw = await _storage.read(key: storageKey);
    if (raw == null) return null;
    return AppLockRecord.decode(raw);
  }

  @override
  Future<void> write(AppLockRecord record) =>
      _storage.write(key: storageKey, value: record.encode());

  @override
  Future<void> clear() => _storage.delete(key: storageKey);
}

/// In-memory store for tests and previews. Never used in
/// production wiring.
class InMemoryAppLockStore implements AppLockStore {
  InMemoryAppLockStore([this.record]);

  AppLockRecord? record;

  @override
  Future<AppLockRecord?> read() async => record;

  @override
  Future<void> write(AppLockRecord next) async => record = next;

  @override
  Future<void> clear() async => record = null;
}

enum AppLockPhase {
  /// Reading secure storage at cold start; overlay shows the
  /// garden backdrop so content never flashes before the check.
  checking,

  /// No record: lock off (the default for everyone).
  disabled,

  /// Record exists and the gate is closed.
  locked,

  /// Record exists and the user has unlocked this session.
  unlocked,

  /// Secure storage could not be read: fail closed, offer retry.
  error,

  /// The secure-storage plugin is not registered on this
  /// platform/build (e.g. a test harness or an unsupported
  /// preview). The lock cannot be offered; the app stays usable
  /// and settings says so honestly. On Android production the
  /// plugin is always registered — the database key depends on
  /// it too — so this never silently disables a real lock there.
  unavailable,
}

@immutable
class AppLockState {
  const AppLockState({
    required this.phase,
    this.record,
    this.alarmOpen = false,
  });

  const AppLockState.checking() : this(phase: AppLockPhase.checking);

  final AppLockPhase phase;
  final AppLockRecord? record;

  /// True while the focus-alarm ringing page is open; the gate
  /// hides the overlay so the alarm is never blocked.
  final bool alarmOpen;

  bool get isEnabled => record != null;

  /// Whether the lock overlay should cover the app right now.
  bool get overlayVisible =>
      !alarmOpen &&
      (phase == AppLockPhase.checking ||
          phase == AppLockPhase.locked ||
          phase == AppLockPhase.error);

  /// Whether the overlay blocks input/semantics underneath.
  /// Checking does not block: production wiring pre-reads the
  /// record in bootstrap (see [AppLockController.loadInitialState])
  /// so checking never happens on a real cold start — it only
  /// exists for previews/tests where secure storage may be
  /// absent, and there a blocking overlay would brick the UI.
  bool get blockingOverlay =>
      !alarmOpen &&
      (phase == AppLockPhase.locked || phase == AppLockPhase.error);

  AppLockState copyWith({
    AppLockPhase? phase,
    AppLockRecord? record,
    bool clearRecord = false,
    bool? alarmOpen,
  }) {
    return AppLockState(
      phase: phase ?? this.phase,
      record: clearRecord ? null : (record ?? this.record),
      alarmOpen: alarmOpen ?? this.alarmOpen,
    );
  }
}

enum PinUnlockResult { success, wrongPin, delayed, notLocked, error }

/// The lock state machine. All transitions live here so widget
/// code only renders state and forwards taps/lifecycle events.
class AppLockController extends StateNotifier<AppLockState> {
  AppLockController({
    required AppLockStore store,
    required BiometricAuth biometric,
    PinKdfParams params = PinKdfParams.production,
    DateTime Function()? now,
    AppLockState? initialState,
  }) : _store = store,
       _biometric = biometric,
       _params = params,
       _now = now ?? DateTime.now,
       super(initialState ?? const AppLockState.checking()) {
    // Production passes [initialState] from the bootstrap
    // pre-read, so the first frame is already correct (locked
    // or disabled, never a content flash). Without it, load now.
    if (initialState == null) unawaited(init());
  }

  final AppLockStore _store;
  final BiometricAuth _biometric;
  final PinKdfParams _params;
  final DateTime Function() _now;

  DateTime? _backgroundedAt;

  /// True while a system biometric prompt we launched is up, so
  /// the lifecycle dip it causes cannot re-lock mid-prompt.
  bool _authInProgress = false;

  /// Cold-start check: a stored record means "locked", no record
  /// means the default OFF state existing users keep.
  Future<void> init() async {
    // No timeout here: this path is previews/tests without the
    // bootstrap pre-read, where a pending timer would outlive
    // the widget tree. The checking overlay does not block.
    final initial = await loadInitialState(_store, timeout: null);
    if (!mounted) return;
    // Preserve an alarm exemption that landed during the read.
    state = initial.copyWith(alarmOpen: state.alarmOpen);
  }

  /// Reads the record once, for bootstrap pre-loading before the
  /// first frame. Bounded by a timeout: a hung storage read
  /// fails closed ([AppLockPhase.error], retry offered) instead
  /// of leaving the garden behind a spinner forever.
  static Future<AppLockState> loadInitialState(
    AppLockStore store, {
    Duration? timeout = const Duration(seconds: 3),
  }) async {
    try {
      final read = store.read();
      final record = timeout == null ? await read : await read.timeout(timeout);
      return record == null
          ? const AppLockState(phase: AppLockPhase.disabled)
          : AppLockState(phase: AppLockPhase.locked, record: record);
    } on MissingPluginException {
      return const AppLockState(phase: AppLockPhase.unavailable);
    } catch (_) {
      return const AppLockState(phase: AppLockPhase.error);
    }
  }

  /// Retry after [AppLockPhase.error].
  Future<void> retryInit() async {
    state = const AppLockState.checking();
    await init();
  }

  /// Remaining wrong-PIN delay, or zero when the pad is usable.
  Duration get delayRemaining {
    final until = state.record?.lockedUntilEpochMs;
    if (until == null) return Duration.zero;
    final remaining = DateTime.fromMillisecondsSinceEpoch(
      until,
    ).difference(_now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  // ---- Lifecycle -------------------------------------------------

  /// App left the foreground (paused/hidden — NOT inactive, which
  /// fires for notification shade, dialogs and the biometric
  /// prompt itself).
  void onBackgrounded() {
    if (!state.isEnabled || state.phase != AppLockPhase.unlocked) return;
    if (_authInProgress) return;
    _backgroundedAt = _now();
    if (state.record!.timeout == AppLockTimeout.immediate) {
      state = state.copyWith(phase: AppLockPhase.locked);
    }
  }

  /// App returned to the foreground.
  void onResumed() {
    if (!state.isEnabled || state.phase != AppLockPhase.unlocked) {
      _backgroundedAt = null;
      return;
    }
    final shouldLock = shouldLockOnResume(
      timeout: state.record!.timeout,
      backgroundedAt: _backgroundedAt,
      now: _now(),
    );
    _backgroundedAt = null;
    if (shouldLock) {
      state = state.copyWith(phase: AppLockPhase.locked);
    }
  }

  /// The ringing page opened/closed. While open the overlay is
  /// hidden (alarm first, always); closing it restores whatever
  /// phase the lock was in — it never unlocks by itself.
  void setAlarmOpen(bool open) {
    if (state.alarmOpen == open) return;
    state = state.copyWith(alarmOpen: open);
  }

  // ---- Unlocking -------------------------------------------------

  Future<PinUnlockResult> unlockWithPin(String pin) async {
    final record = state.record;
    if (record == null || state.phase != AppLockPhase.locked) {
      return PinUnlockResult.notLocked;
    }
    if (delayRemaining > Duration.zero) return PinUnlockResult.delayed;
    final bool matches;
    try {
      matches = await _verify(pin, record);
    } catch (_) {
      return PinUnlockResult.error;
    }
    if (matches) {
      final cleared = record.copyWith(
        failedAttempts: 0,
        clearLockedUntil: true,
      );
      await _persist(cleared);
      _backgroundedAt = null;
      state = AppLockState(phase: AppLockPhase.unlocked, record: cleared);
      return PinUnlockResult.success;
    }
    final attempts = record.failedAttempts + 1;
    final delay = wrongPinDelay(attempts);
    final next = record.copyWith(
      failedAttempts: attempts,
      lockedUntilEpochMs: delay == Duration.zero
          ? null
          : _now().add(delay).millisecondsSinceEpoch,
      clearLockedUntil: delay == Duration.zero,
    );
    await _persist(next);
    state = state.copyWith(record: next);
    return PinUnlockResult.wrongPin;
  }

  /// Biometric unlock from the lock screen. Only when the user
  /// opted in AND hardware + enrollment are present right now.
  Future<bool> unlockWithBiometric() async {
    final record = state.record;
    if (record == null ||
        state.phase != AppLockPhase.locked ||
        !record.biometricEnabled) {
      return false;
    }
    final availability = await _biometric.availability();
    if (availability != BiometricAvailability.available) return false;
    final ok = await _authenticate('برای بازکردن باغت تأیید کن');
    if (!ok) return false;
    final cleared = record.copyWith(failedAttempts: 0, clearLockedUntil: true);
    await _persist(cleared);
    _backgroundedAt = null;
    state = AppLockState(phase: AppLockPhase.unlocked, record: cleared);
    return true;
  }

  Future<bool> _authenticate(String reason) async {
    _authInProgress = true;
    try {
      return await _biometric.authenticate(reason);
    } catch (_) {
      return false;
    } finally {
      _authInProgress = false;
    }
  }

  Future<bool> _verify(String pin, AppLockRecord record) async {
    final derived = await derivePinHash(
      pin,
      salt: base64Decode(record.saltBase64),
      params: record.params,
    );
    return constantTimeBytesEqual(derived, base64Decode(record.hashBase64));
  }

  Future<void> _persist(AppLockRecord record) async {
    try {
      await _store.write(record);
    } catch (_) {
      // A failed counter/delay write must not unlock or crash;
      // the in-memory record still carries the delay this session.
    }
  }

  // ---- Settings operations ---------------------------------------
  // Changing or disabling the lock always requires the current
  // PIN (verified here) or a biometric prompt that just succeeded
  // in the same flow ([biometricVerified], set by the settings UI
  // only after [authenticateForSettings] returns true).

  Future<BiometricAvailability> biometricAvailability() =>
      _biometric.availability();

  /// Runs the system biometric prompt for a settings change.
  Future<bool> authenticateForSettings() async {
    final availability = await _biometric.availability();
    if (availability != BiometricAvailability.available) return false;
    return _authenticate('برای تغییر قفل برنامه تأیید کن');
  }

  Future<bool> _authorize({String? pin, bool biometricVerified = false}) async {
    final record = state.record;
    if (record == null) return false;
    if (biometricVerified && record.biometricEnabled) return true;
    if (pin == null) return false;
    try {
      return await _verify(pin, record);
    } catch (_) {
      return false;
    }
  }

  /// Enables the lock with a fresh PIN. The session stays
  /// unlocked — the user just proved they know the PIN by
  /// setting it; the gate engages on the next cold start /
  /// timeout like any other unlock.
  Future<bool> enable({
    required String pin,
    required AppLockTimeout timeout,
    required bool biometricEnabled,
  }) async {
    if (state.isEnabled || !isValidAppPin(pin)) return false;
    final record = await _newRecord(
      pin,
      timeout: timeout,
      biometricEnabled: biometricEnabled,
    );
    try {
      await _store.write(record);
    } catch (_) {
      return false;
    }
    state = AppLockState(phase: AppLockPhase.unlocked, record: record);
    return true;
  }

  Future<bool> changePin({
    required String newPin,
    String? currentPin,
    bool biometricVerified = false,
  }) async {
    final record = state.record;
    if (record == null || !isValidAppPin(newPin)) return false;
    if (!await _authorize(
      pin: currentPin,
      biometricVerified: biometricVerified,
    )) {
      return false;
    }
    final next = await _newRecord(
      newPin,
      timeout: record.timeout,
      biometricEnabled: record.biometricEnabled,
    );
    try {
      await _store.write(next);
    } catch (_) {
      return false;
    }
    state = AppLockState(phase: AppLockPhase.unlocked, record: next);
    return true;
  }

  Future<bool> disable({String? pin, bool biometricVerified = false}) async {
    if (state.record == null) return false;
    if (!await _authorize(pin: pin, biometricVerified: biometricVerified)) {
      return false;
    }
    try {
      await _store.clear();
    } catch (_) {
      return false;
    }
    _backgroundedAt = null;
    state = const AppLockState(phase: AppLockPhase.disabled);
    return true;
  }

  Future<bool> setTimeout(
    AppLockTimeout timeout, {
    String? pin,
    bool biometricVerified = false,
  }) async {
    final record = state.record;
    if (record == null) return false;
    if (!await _authorize(pin: pin, biometricVerified: biometricVerified)) {
      return false;
    }
    final next = record.copyWith(timeout: timeout);
    try {
      await _store.write(next);
    } catch (_) {
      return false;
    }
    state = state.copyWith(record: next);
    return true;
  }

  /// Turning biometric ON requires a successful biometric prompt
  /// (that prompt is also the authorization); turning it OFF
  /// requires PIN or biometric like every other change.
  Future<bool> setBiometricEnabled(
    bool enabled, {
    String? pin,
    bool biometricVerified = false,
  }) async {
    final record = state.record;
    if (record == null) return false;
    if (enabled && !biometricVerified) {
      // Prove enrollment works before relying on it at the gate.
      if (!await authenticateForSettings()) return false;
    } else if (!await _authorize(
      pin: pin,
      biometricVerified: biometricVerified,
    )) {
      return false;
    }
    final next = record.copyWith(biometricEnabled: enabled);
    try {
      await _store.write(next);
    } catch (_) {
      return false;
    }
    state = state.copyWith(record: next);
    return true;
  }

  /// Clears the lock as part of the settings "delete all local
  /// data" wipe (which itself required an encrypted export
  /// first). Without this, a wiped app would stay locked behind
  /// a PIN protecting data that no longer exists.
  Future<void> clearAfterDataWipe() async {
    try {
      await _store.clear();
    } catch (_) {
      // Best-effort: the wipe already happened; a stale record
      // would only re-lock an empty garden.
    }
    _backgroundedAt = null;
    state = const AppLockState(phase: AppLockPhase.disabled);
  }

  Future<AppLockRecord> _newRecord(
    String pin, {
    required AppLockTimeout timeout,
    required bool biometricEnabled,
  }) async {
    final random = Random.secure();
    final salt = List<int>.generate(
      _params.saltLength,
      (_) => random.nextInt(256),
    );
    final hash = await derivePinHash(pin, salt: salt, params: _params);
    return AppLockRecord(
      saltBase64: base64Encode(salt),
      hashBase64: base64Encode(hash),
      params: _params,
      pinLength: normalizePinDigits(pin).length,
      timeout: timeout,
      biometricEnabled: biometricEnabled,
    );
  }
}

final appLockStoreProvider = Provider<AppLockStore>(
  (ref) => SecureAppLockStore(),
);

final biometricAuthProvider = Provider<BiometricAuth>(
  (ref) => LocalAuthBiometricAuth(),
);

final appLockControllerProvider =
    StateNotifierProvider<AppLockController, AppLockState>((ref) {
      return AppLockController(
        store: ref.watch(appLockStoreProvider),
        biometric: ref.watch(biometricAuthProvider),
      );
    });
