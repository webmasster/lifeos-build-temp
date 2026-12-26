import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phase 1.4 — crash reporting abstraction.
///
/// Privacy contract (ROADMAP ۱٫۴):
/// * Reporting is OFF by default and only ever runs after the user
///   turns it on explicitly in Settings (see
///   [crashReportingConsentProvider] and the settings tile).
/// * No crash service is connected yet: the default sink is
///   [NoOpCrashReporter], so even with consent switched on, nothing
///   leaves the device today. When the owner picks a service
///   (Sentry / Crashlytics / …) and supplies its credentials, that
///   sink is injected in main() — no DSN or account is invented here.
/// * A [CrashReport] carries only the error, its stack trace and
///   where it was caught. No user id, device id or personal data is
///   attached by this layer; a future sink must keep it that way
///   (scrub before sending).

/// Where an uncaught error was caught.
enum CrashReportSource {
  /// FlutterError.onError — framework/build errors.
  flutterFramework,

  /// PlatformDispatcher.onError — errors escaping the framework,
  /// e.g. from platform channels / the engine.
  platformDispatcher,

  /// The runZonedGuarded zone handler in main().
  zone,

  /// A caught error that code explicitly chose to report.
  handled,
}

/// One error handed to a [CrashReporter].
class CrashReport {
  const CrashReport({
    required this.error,
    required this.stackTrace,
    required this.source,
  });

  final Object error;
  final StackTrace? stackTrace;
  final CrashReportSource source;
}

/// Sink for crash reports. Implementations must never throw back
/// into the error handlers; [ConsentGatedCrashReporter] also guards
/// against a throwing sink so reporting can never crash the app.
abstract interface class CrashReporter {
  void report(CrashReport report);
}

/// The sink used until a real crash service is chosen and wired in
/// main(): reports go nowhere. This is deliberate — with no service
/// connected, nothing may leave the device.
class NoOpCrashReporter implements CrashReporter {
  const NoOpCrashReporter();

  @override
  void report(CrashReport report) {}
}

/// Consent gate in front of a [CrashReporter] sink.
///
/// Starts with consent NOT granted, so every report is dropped
/// until [setConsentGranted] is called with true — which main()
/// does only from the persisted user choice, and Settings does only
/// when the user flips the switch. Turning consent off stops
/// forwarding immediately, in the same session.
class ConsentGatedCrashReporter implements CrashReporter {
  ConsentGatedCrashReporter({required CrashReporter sink}) : _sink = sink;

  final CrashReporter _sink;
  bool _consentGranted = false;

  bool get consentGranted => _consentGranted;

  void setConsentGranted(bool granted) => _consentGranted = granted;

  @override
  void report(CrashReport report) {
    if (!_consentGranted) return;
    try {
      _sink.report(report);
    } catch (_) {
      // A broken sink must never take the app down with it, and an
      // error inside an error handler would recurse. Dropping the
      // report is the safe failure mode here.
    }
  }
}

/// Persists the user's crash-reporting consent in SharedPreferences
/// (same local storage as the other settings). Default: off.
class CrashReportingConsentStore {
  CrashReportingConsentStore(this._prefs);

  final SharedPreferences _prefs;

  static const String keyConsent = 'crash_reporting_consent';

  /// False unless the user explicitly turned reporting on.
  bool load() => _prefs.getBool(keyConsent) ?? false;

  Future<void> save(bool granted) => _prefs.setBool(keyConsent, granted);
}

/// The live reporter wired into the global error handlers.
/// main() overrides this with the exact instance the handlers use,
/// so the Settings switch controls the same gate. The default (used
/// when a widget tree is pumped without main(), e.g. in tests) is a
/// consent-gated no-op: off, and sending nowhere.
final crashReporterProvider = Provider<ConsentGatedCrashReporter>((ref) {
  return ConsentGatedCrashReporter(sink: const NoOpCrashReporter());
});

/// Whether the user has consented to crash reporting. Default off;
/// main() overrides the initial value from
/// [CrashReportingConsentStore]. The Settings tile writes the
/// persisted value first, then updates this state and the reporter
/// gate (same write-first pattern as the settings controller).
final crashReportingConsentProvider = StateProvider<bool>((ref) => false);
