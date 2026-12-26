import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'crash_reporter.dart';
import 'friendly_error_page.dart';

/// Phase 1.4 — global error handling.
///
/// [installGlobalErrorHandlers] wires the three catch points:
///
/// * `FlutterError.onError` — framework/build errors. The previous
///   handler is always chained (the default one presents the error
///   to the console; in tests the framework's handler records the
///   exception), so installing this never swallows an error that
///   would otherwise be visible.
/// * `PlatformDispatcher.onError` — errors escaping the framework.
///   The previous handler is chained too; the error is then marked
///   handled so one stray async/platform error does not kill the
///   app.
/// * `ErrorWidget.builder` — a failed widget shows the friendly
///   Persian [FriendlyErrorPage] instead of the red/grey screen.
///
/// The fourth catch point, `runZonedGuarded`, lives in main() and
/// uses [zoneErrorHandler] so it is testable without running main.
///
/// Every catch point reports through the injected [CrashReporter]
/// (in the app: the consent-gated reporter — off by default, and
/// its sink currently sends nowhere; see crash_reporter.dart).

/// Handle returned by [installGlobalErrorHandlers] so tests (and
/// only tests) can put the previous handlers back exactly.
class GlobalErrorHandlers {
  GlobalErrorHandlers._({
    required FlutterExceptionHandler? previousFlutterErrorHandler,
    required bool Function(Object, StackTrace)? previousPlatformHandler,
    required ErrorWidgetBuilder previousErrorWidgetBuilder,
  })  : _previousFlutterErrorHandler = previousFlutterErrorHandler,
        _previousPlatformHandler = previousPlatformHandler,
        _previousErrorWidgetBuilder = previousErrorWidgetBuilder;

  final FlutterExceptionHandler? _previousFlutterErrorHandler;
  final bool Function(Object, StackTrace)? _previousPlatformHandler;
  final ErrorWidgetBuilder _previousErrorWidgetBuilder;

  /// Restores the handlers that were in place before installation.
  void restore() {
    FlutterError.onError = _previousFlutterErrorHandler;
    PlatformDispatcher.instance.onError = _previousPlatformHandler;
    ErrorWidget.builder = _previousErrorWidgetBuilder;
  }
}

/// Installs the global handlers reporting through [reporter].
///
/// [onRetry] is handed to the [FriendlyErrorPage] shown for build
/// errors (in the app: return to the home page).
GlobalErrorHandlers installGlobalErrorHandlers({
  required CrashReporter reporter,
  VoidCallback? onRetry,
}) {
  final previousFlutterErrorHandler = FlutterError.onError;
  final previousPlatformHandler = PlatformDispatcher.instance.onError;
  final previousErrorWidgetBuilder = ErrorWidget.builder;

  FlutterError.onError = (details) {
    reporter.report(
      CrashReport(
        error: details.exception,
        stackTrace: details.stack,
        source: CrashReportSource.flutterFramework,
      ),
    );
    // Chain, never swallow: the default handler presents the error
    // (console dump), and in tests the framework handler is what
    // fails the test — replacing it silently would hide failures.
    previousFlutterErrorHandler?.call(details);
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    reporter.report(
      CrashReport(
        error: error,
        stackTrace: stackTrace,
        source: CrashReportSource.platformDispatcher,
      ),
    );
    // Give a previously installed handler its say first; if it did
    // not handle the error, we do — returning true keeps a single
    // stray platform/async error from terminating the app.
    final handledByPrevious =
        previousPlatformHandler?.call(error, stackTrace) ?? false;
    if (!handledByPrevious && kDebugMode) {
      debugPrint('Unhandled platform error (reported): $error');
    }
    return true;
  };

  ErrorWidget.builder = (details) => FriendlyErrorPage(onRetry: onRetry);

  return GlobalErrorHandlers._(
    previousFlutterErrorHandler: previousFlutterErrorHandler,
    previousPlatformHandler: previousPlatformHandler,
    previousErrorWidgetBuilder: previousErrorWidgetBuilder,
  );
}

/// The `runZonedGuarded` error callback used by main().
///
/// Reports the uncaught zone error, then runs [onUncaught] — main()
/// uses it to show the friendly error page if startup itself failed
/// before the app ever ran. Kept as a factory so tests can prove
/// the behaviour without executing main().
void Function(Object error, StackTrace stackTrace) zoneErrorHandler({
  required CrashReporter reporter,
  void Function(Object error, StackTrace stackTrace)? onUncaught,
}) {
  return (error, stackTrace) {
    reporter.report(
      CrashReport(
        error: error,
        stackTrace: stackTrace,
        source: CrashReportSource.zone,
      ),
    );
    if (kDebugMode) {
      debugPrint('Uncaught zone error (reported): $error');
    }
    onUncaught?.call(error, stackTrace);
  };
}
