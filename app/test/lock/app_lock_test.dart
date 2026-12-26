import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/lock/app_lock.dart';
import 'package:personal_life_os/core/lock/biometric_auth.dart';

/// Whole-app lock (Track A2): PIN hashing, state machine,
/// timeout/resume, wrong-PIN delay, biometric, auth-gated
/// settings changes. Cheap KDF params; production params are
/// asserted as constants, not paid per test.
class FakeBiometric implements BiometricAuth {
  FakeBiometric({
    this.availabilityResult = BiometricAvailability.available,
    this.authenticateResult = true,
  });

  BiometricAvailability availabilityResult;
  bool authenticateResult;
  int authenticateCalls = 0;

  @override
  Future<BiometricAvailability> availability() async => availabilityResult;

  @override
  Future<bool> authenticate(String reasonFa) async {
    authenticateCalls++;
    return authenticateResult;
  }
}

class ThrowingStore implements AppLockStore {
  ThrowingStore(this.error);
  final Object error;

  @override
  Future<AppLockRecord?> read() async => throw error;

  @override
  Future<void> write(AppLockRecord record) async {}

  @override
  Future<void> clear() async {}
}

void main() {
  group('PIN normalisation and validation', () {
    test('Persian and Arabic-Indic digits normalise to ASCII', () {
      expect(normalizePinDigits('۱۲۳۴'), '1234');
      expect(normalizePinDigits('١٢٣٤٥٦'), '123456');
      expect(normalizePinDigits('1۲3٤'), '1234');
      expect(normalizePinDigits(' ۱۲ ۳۴ '), '1234');
    });

    test('valid PIN is 4-6 digits in any digit set', () {
      expect(isValidAppPin('1234'), isTrue);
      expect(isValidAppPin('۱۲۳۴۵۶'), isTrue);
      expect(isValidAppPin('123'), isFalse);
      expect(isValidAppPin('1234567'), isFalse);
      expect(isValidAppPin('12a4'), isFalse);
      expect(isValidAppPin(''), isFalse);
    });

    test('production KDF is Argon2id OWASP (backup-codec params)', () {
      expect(PinKdfParams.production.memoryKiB, 19456);
      expect(PinKdfParams.production.iterations, 2);
      expect(PinKdfParams.production.parallelism, 1);
      expect(PinKdfParams.production.saltLength, 16);
      expect(PinKdfParams.production.hashLength, 32);
    });
  });

  group('delay schedule and resume decision (pure)', () {
    test('wrong-PIN delay escalates gently and caps, never wipes', () {
      expect(wrongPinDelay(1), Duration.zero);
      expect(wrongPinDelay(2), Duration.zero);
      expect(wrongPinDelay(3), const Duration(seconds: 5));
      expect(wrongPinDelay(4), const Duration(seconds: 15));
      expect(wrongPinDelay(5), const Duration(seconds: 30));
      expect(wrongPinDelay(6), const Duration(seconds: 60));
      expect(wrongPinDelay(7), const Duration(seconds: 120));
      expect(wrongPinDelay(8), const Duration(seconds: 300));
      expect(wrongPinDelay(50), const Duration(seconds: 300));
    });

    test('shouldLockOnResume honours timeout and clock skew', () {
      final start = DateTime(2026, 12, 12, 10);
      expect(
        shouldLockOnResume(
          timeout: AppLockTimeout.oneMinute,
          backgroundedAt: start,
          now: start.add(const Duration(seconds: 59)),
        ),
        isFalse,
      );
      expect(
        shouldLockOnResume(
          timeout: AppLockTimeout.oneMinute,
          backgroundedAt: start,
          now: start.add(const Duration(minutes: 1)),
        ),
        isTrue,
      );
      expect(
        shouldLockOnResume(
          timeout: AppLockTimeout.fifteenMinutes,
          backgroundedAt: start,
          now: start.add(const Duration(minutes: 14)),
        ),
        isFalse,
      );
      expect(
        shouldLockOnResume(
          timeout: AppLockTimeout.immediate,
          backgroundedAt: start,
          now: start,
        ),
        isTrue,
      );
      expect(
        shouldLockOnResume(
          timeout: AppLockTimeout.oneMinute,
          backgroundedAt: null,
          now: start,
        ),
        isFalse,
      );
      expect(
        shouldLockOnResume(
          timeout: AppLockTimeout.oneMinute,
          backgroundedAt: start,
          now: start.subtract(const Duration(minutes: 5)),
        ),
        isFalse,
      );
    });
  });

  group('record encoding', () {
    test('round-trips and never contains the plaintext PIN', () async {
      final store = InMemoryAppLockStore();
      final controller = AppLockController(
        store: store,
        biometric: FakeBiometric(),
        params: PinKdfParams.test,
      );
      await controller.init();
      expect(controller.state.phase, AppLockPhase.disabled);

      final ok = await controller.enable(
        pin: '۹۷۵۳۱',
        timeout: AppLockTimeout.fiveMinutes,
        biometricEnabled: true,
      );
      expect(ok, isTrue);
      expect(controller.state.phase, AppLockPhase.unlocked);

      final encoded = store.record!.encode();
      expect(encoded.contains('97531'), isFalse);
      expect(encoded.contains('۹۷۵۳۱'), isFalse);
      final decoded = AppLockRecord.decode(encoded);
      expect(decoded, store.record);
      expect(decoded.pinLength, 5);
      expect(decoded.timeout, AppLockTimeout.fiveMinutes);
      expect(decoded.biometricEnabled, isTrue);
    });

    test('corrupt record throws instead of reading as disabled', () {
      expect(() => AppLockRecord.decode('not json'), throwsFormatException);
      expect(() => AppLockRecord.decode('{"salt": 1}'), throwsFormatException);
    });

    test(
      'storage failure fails closed; missing plugin is unavailable',
      () async {
        final broken = AppLockController(
          store: ThrowingStore(StateError('keystore gone')),
          biometric: FakeBiometric(),
          params: PinKdfParams.test,
        );
        await broken.init();
        expect(broken.state.phase, AppLockPhase.error);
        expect(broken.state.overlayVisible, isTrue);

        final missing = AppLockController(
          store: ThrowingStore(MissingPluginException()),
          biometric: FakeBiometric(),
          params: PinKdfParams.test,
        );
        await missing.init();
        expect(missing.state.phase, AppLockPhase.unavailable);
        expect(missing.state.overlayVisible, isFalse);
      },
    );
  });

  group('lock state machine', () {
    late InMemoryAppLockStore store;
    late FakeBiometric biometric;
    late DateTime now;

    AppLockController controller() => AppLockController(
      store: store,
      biometric: biometric,
      params: PinKdfParams.test,
      now: () => now,
    );

    setUp(() {
      store = InMemoryAppLockStore();
      biometric = FakeBiometric();
      now = DateTime(2026, 12, 12, 10);
    });

    Future<AppLockController> enabled({
      AppLockTimeout timeout = AppLockTimeout.oneMinute,
      bool biometricEnabled = false,
    }) async {
      final c = controller();
      await c.init();
      await c.enable(
        pin: '1234',
        timeout: timeout,
        biometricEnabled: biometricEnabled,
      );
      return c;
    }

    test('cold start with a record is locked; correct PIN unlocks', () async {
      await enabled();
      final cold = controller();
      await cold.init();
      expect(cold.state.phase, AppLockPhase.locked);
      expect(cold.state.overlayVisible, isTrue);

      expect(await cold.unlockWithPin('9999'), PinUnlockResult.wrongPin);
      expect(cold.state.phase, AppLockPhase.locked);
      // Persian-digit entry unlocks the ASCII-set PIN.
      expect(await cold.unlockWithPin('۱۲۳۴'), PinUnlockResult.success);
      expect(cold.state.phase, AppLockPhase.unlocked);
      expect(store.record!.failedAttempts, 0);
    });

    test('timeout: resume before keeps unlocked, after locks', () async {
      final c = await enabled(timeout: AppLockTimeout.oneMinute);
      c.onBackgrounded();
      now = now.add(const Duration(seconds: 30));
      c.onResumed();
      expect(c.state.phase, AppLockPhase.unlocked);

      c.onBackgrounded();
      now = now.add(const Duration(minutes: 2));
      c.onResumed();
      expect(c.state.phase, AppLockPhase.locked);
    });

    test('immediate timeout locks on backgrounding itself', () async {
      final c = await enabled(timeout: AppLockTimeout.immediate);
      c.onBackgrounded();
      expect(c.state.phase, AppLockPhase.locked);
      c.onResumed();
      expect(c.state.phase, AppLockPhase.locked);
    });

    test(
      'wrong PINs earn a persisted delay; restart cannot reset it',
      () async {
        await enabled();
        final cold = controller();
        await cold.init();
        for (var i = 0; i < 3; i++) {
          expect(await cold.unlockWithPin('0000'), PinUnlockResult.wrongPin);
        }
        expect(store.record!.failedAttempts, 3);
        expect(cold.delayRemaining, const Duration(seconds: 5));
        // Even the right PIN waits out the delay.
        expect(await cold.unlockWithPin('1234'), PinUnlockResult.delayed);

        // A fresh controller (app restart) sees the same delay.
        final restarted = controller();
        await restarted.init();
        expect(restarted.delayRemaining, const Duration(seconds: 5));
        expect(await restarted.unlockWithPin('1234'), PinUnlockResult.delayed);

        now = now.add(const Duration(seconds: 6));
        expect(await restarted.unlockWithPin('1234'), PinUnlockResult.success);
        expect(store.record!.failedAttempts, 0);
        expect(store.record!.lockedUntilEpochMs, isNull);
      },
    );

    test('biometric unlock only when opted in and enrolled', () async {
      await enabled(biometricEnabled: true);
      final cold = controller();
      await cold.init();
      expect(await cold.unlockWithBiometric(), isTrue);
      expect(cold.state.phase, AppLockPhase.unlocked);
      expect(biometric.authenticateCalls, 1);

      // Not enrolled any more: PIN remains the way in.
      biometric.availabilityResult = BiometricAvailability.notEnrolled;
      final cold2 = controller();
      await cold2.init();
      expect(await cold2.unlockWithBiometric(), isFalse);
      expect(cold2.state.phase, AppLockPhase.locked);
      expect(await cold2.unlockWithPin('1234'), PinUnlockResult.success);
    });

    test('alarm exemption hides overlay without unlocking', () async {
      await enabled();
      final cold = controller();
      await cold.init();
      expect(cold.state.overlayVisible, isTrue);
      cold.setAlarmOpen(true);
      expect(cold.state.overlayVisible, isFalse);
      expect(cold.state.phase, AppLockPhase.locked);
      cold.setAlarmOpen(false);
      expect(cold.state.overlayVisible, isTrue);
    });

    test('change/disable/timeout require current PIN or biometric', () async {
      final c = await enabled(biometricEnabled: true);

      expect(
        await c.setTimeout(AppLockTimeout.fifteenMinutes, pin: '0000'),
        isFalse,
      );
      expect(store.record!.timeout, AppLockTimeout.oneMinute);
      expect(
        await c.setTimeout(AppLockTimeout.fifteenMinutes, pin: '1234'),
        isTrue,
      );
      expect(store.record!.timeout, AppLockTimeout.fifteenMinutes);

      expect(await c.changePin(newPin: '5678', currentPin: '0000'), isFalse);
      expect(
        await c.changePin(newPin: '5678', biometricVerified: true),
        isTrue,
      );
      expect(store.record!.pinLength, 4);

      expect(await c.disable(pin: '1234'), isFalse);
      expect(await c.disable(pin: '5678'), isTrue);
      expect(c.state.phase, AppLockPhase.disabled);
      expect(store.record, isNull);
    });

    test('enabling biometric requires a successful prompt', () async {
      final c = await enabled();
      biometric.authenticateResult = false;
      expect(await c.setBiometricEnabled(true), isFalse);
      expect(store.record!.biometricEnabled, isFalse);
      biometric.authenticateResult = true;
      expect(await c.setBiometricEnabled(true), isTrue);
      expect(store.record!.biometricEnabled, isTrue);
    });
  });
}
