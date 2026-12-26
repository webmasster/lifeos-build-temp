import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

/// Biometric unlock abstraction (Track A2).
///
/// The lock controller depends on this interface, never on
/// `local_auth` directly, so tests inject a fake and a platform
/// without the plugin degrades to PIN-only instead of crashing.
enum BiometricAvailability {
  /// Hardware present and at least one biometric enrolled.
  available,

  /// No biometric hardware (or the platform cannot check).
  noHardware,

  /// Hardware present, nothing enrolled in system settings.
  notEnrolled,

  /// Plugin missing / platform unsupported / unexpected error.
  unavailable,
}

abstract interface class BiometricAuth {
  Future<BiometricAvailability> availability();

  /// Shows the system biometric prompt. Returns true only on a
  /// successful biometric match — never on device PIN/pattern
  /// fallback, because the app PIN is already that fallback and
  /// accepting the device credential would quietly widen who can
  /// open the garden to anyone who knows the phone's PIN.
  Future<bool> authenticate(String reasonFa);
}

/// `local_auth` implementation.
///
/// Android notes (local_auth_android README): MainActivity must
/// extend `FlutterFragmentActivity`, the manifest declares
/// `USE_BIOMETRIC`, and the launch theme is an AppCompat theme
/// (crashes on Android ≤ 8 otherwise). minSdk is 24 and the
/// plugin supports SDK 24+; on API 24–27 the plugin uses the
/// fingerprint compatibility path, on 28+ BiometricPrompt.
class LocalAuthBiometricAuth implements BiometricAuth {
  LocalAuthBiometricAuth([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<BiometricAvailability> availability() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      if (!canCheck) return BiometricAvailability.noHardware;
      final enrolled = await _auth.getAvailableBiometrics();
      if (enrolled.isEmpty) return BiometricAvailability.notEnrolled;
      return BiometricAvailability.available;
    } on MissingPluginException {
      return BiometricAvailability.unavailable;
    } on PlatformException {
      return BiometricAvailability.unavailable;
    } on LocalAuthException {
      return BiometricAvailability.unavailable;
    } catch (_) {
      return BiometricAvailability.unavailable;
    }
  }

  @override
  Future<bool> authenticate(String reasonFa) async {
    try {
      return await _auth.authenticate(
        localizedReason: reasonFa,
        biometricOnly: true,
        // If the system backgrounds us mid-prompt (a call, the
        // shade), retry on return instead of failing the unlock.
        persistAcrossBackgrounding: true,
        authMessages: const <AuthMessages>[
          AndroidAuthMessages(
            signInTitle: 'بازکردن باغ',
            signInHint: 'اثر انگشت یا چهره‌ات را تأیید کن',
            cancelButton: 'لغو',
          ),
        ],
      );
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } on LocalAuthException {
      // Cancelled, locked out by the system, nothing enrolled
      // any more — all mean "use the PIN", never an error screen.
      return false;
    } catch (_) {
      return false;
    }
  }
}

/// PIN-only fallback for platforms/tests without biometrics.
class UnavailableBiometricAuth implements BiometricAuth {
  const UnavailableBiometricAuth();

  @override
  Future<BiometricAvailability> availability() async =>
      BiometricAvailability.unavailable;

  @override
  Future<bool> authenticate(String reasonFa) async => false;
}
