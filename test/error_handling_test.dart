import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/errors/crash_reporter.dart';
import 'package:personal_life_os/core/errors/friendly_error_page.dart';
import 'package:personal_life_os/core/errors/global_error_handlers.dart';
import 'package:personal_life_os/features/settings/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Recording sink: proves exactly what would be sent, and when.
class _RecordingReporter implements CrashReporter {
  final List<CrashReport> reports = [];

  @override
  void report(CrashReport report) => reports.add(report);
}

class _ThrowingReporter implements CrashReporter {
  @override
  void report(CrashReport report) => throw StateError('sink broken');
}

CrashReport _report(CrashReportSource source) => CrashReport(
      error: StateError('boom'),
      stackTrace: StackTrace.current,
      source: source,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('crash reporting consent (Phase 1.4)', () {
    test('consent defaults to off on first run', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      expect(CrashReportingConsentStore(prefs).load(), isFalse);
    });

    test('consent persists and reloads', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = CrashReportingConsentStore(prefs);
      await store.save(true);
      expect(CrashReportingConsentStore(prefs).load(), isTrue);
      await store.save(false);
      expect(CrashReportingConsentStore(prefs).load(), isFalse);
    });

    test('gate drops reports until consent, forwards after, '
        'stops when revoked', () {
      final sink = _RecordingReporter();
      final gate = ConsentGatedCrashReporter(sink: sink);

      expect(gate.consentGranted, isFalse);
      gate.report(_report(CrashReportSource.zone));
      expect(sink.reports, isEmpty);

      gate.setConsentGranted(true);
      gate.report(_report(CrashReportSource.zone));
      expect(sink.reports, hasLength(1));
      expect(sink.reports.single.source, CrashReportSource.zone);

      gate.setConsentGranted(false);
      gate.report(_report(CrashReportSource.zone));
      expect(sink.reports, hasLength(1));
    });

    test('a throwing sink never propagates into the error handler', () {
      final gate = ConsentGatedCrashReporter(sink: _ThrowingReporter())
        ..setConsentGranted(true);
      expect(
        () => gate.report(_report(CrashReportSource.handled)),
        returnsNormally,
      );
    });

    test('no-op sink (the shipped default) accepts and drops', () {
      const sink = NoOpCrashReporter();
      expect(
        () => sink.report(_report(CrashReportSource.handled)),
        returnsNormally,
      );
    });
  });

  group('global error handlers', () {
    late _RecordingReporter reporter;
    late GlobalErrorHandlers handlers;
    late List<FlutterErrorDetails> previousFlutterCalls;
    late List<Object> previousPlatformCalls;

    setUp(() {
      reporter = _RecordingReporter();
      previousFlutterCalls = [];
      previousPlatformCalls = [];
      // Spies standing in for the handlers that were there before
      // (default presenter / test-framework handler): installation
      // must chain them, never swallow what they would have seen.
      FlutterError.onError = previousFlutterCalls.add;
      PlatformDispatcher.instance.onError = (error, stackTrace) {
        previousPlatformCalls.add(error);
        return false;
      };
      handlers = installGlobalErrorHandlers(reporter: reporter);
    });

    tearDown(() => handlers.restore());

    test('FlutterError.onError reports and chains the previous handler',
        () {
      final details = FlutterErrorDetails(
        exception: StateError('build boom'),
        stack: StackTrace.current,
      );
      FlutterError.onError!(details);

      expect(reporter.reports, hasLength(1));
      expect(
        reporter.reports.single.source,
        CrashReportSource.flutterFramework,
      );
      expect(reporter.reports.single.error, same(details.exception));
      // Not swallowed: the previous handler saw the same details.
      expect(previousFlutterCalls, [same(details)]);
    });

    test('PlatformDispatcher.onError reports, chains, marks handled', () {
      final error = StateError('platform boom');
      final handled =
          PlatformDispatcher.instance.onError!(error, StackTrace.current);

      expect(handled, isTrue);
      expect(reporter.reports, hasLength(1));
      expect(
        reporter.reports.single.source,
        CrashReportSource.platformDispatcher,
      );
      expect(previousPlatformCalls, [same(error)]);
    });

    test('restore puts the previous handlers back', () {
      handlers.restore();
      expect(FlutterError.onError, isNotNull);
      final details = FlutterErrorDetails(exception: StateError('x'));
      FlutterError.onError!(details);
      // Only the spy ran; nothing reached the reporter.
      expect(previousFlutterCalls, [same(details)]);
      expect(reporter.reports, isEmpty);
      // tearDown restores again — must be harmless.
    });

    test('zone error handler reports and runs the uncaught callback', () {
      Object? uncaught;
      final handler = zoneErrorHandler(
        reporter: reporter,
        onUncaught: (error, stackTrace) => uncaught = error,
      );
      final error = StateError('zone boom');
      handler(error, StackTrace.current);

      expect(reporter.reports, hasLength(1));
      expect(reporter.reports.single.source, CrashReportSource.zone);
      expect(reporter.reports.single.error, same(error));
      expect(uncaught, same(error));
    });
  });

  group('friendly error page', () {
    testWidgets('shows Persian guidance, never the technical error',
        (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: FriendlyErrorPage(onRetry: () => retries++),
        ),
      );

      expect(find.text(FriendlyErrorPage.title), findsOneWidget);
      expect(find.text(FriendlyErrorPage.body), findsOneWidget);
      expect(find.text(FriendlyErrorPage.restartHint), findsOneWidget);

      await tester.tap(find.text(FriendlyErrorPage.retryLabel));
      expect(retries, 1);
    });

    testWidgets('without a retry action only restart guidance shows',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: FriendlyErrorPage()),
      );
      expect(find.text(FriendlyErrorPage.restartHint), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('ErrorWidget.builder renders the friendly page and '
        'hides the exception text', (tester) async {
      final handlers = installGlobalErrorHandlers(
        reporter: _RecordingReporter(),
        onRetry: () {},
      );
      // Restored at the end of the body, not in addTearDown: the
      // test binding verifies ErrorWidget.builder is back to its
      // default before tearDown callbacks run.

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ErrorWidget.builder(
              FlutterErrorDetails(
                exception: StateError('secret technical detail'),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(FriendlyErrorPage), findsOneWidget);
      expect(find.text(FriendlyErrorPage.title), findsOneWidget);
      expect(find.textContaining('secret technical detail'), findsNothing);
      expect(find.textContaining('StateError'), findsNothing);

      handlers.restore();
    });
  });

  group('settings consent tile', () {
    testWidgets('default off; toggling persists and drives the gate',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final sink = _RecordingReporter();
      final gate = ConsentGatedCrashReporter(sink: sink);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [crashReporterProvider.overrideWithValue(gate)],
          child: const MaterialApp(
            home: Scaffold(body: CrashReportingConsentTile()),
          ),
        ),
      );

      // Default off, in UI and in the live gate.
      expect(find.text(CrashReportingConsentTile.title), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      expect(gate.consentGranted, isFalse);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      expect(gate.consentGranted, isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(CrashReportingConsentStore(prefs).load(), isTrue);

      // Revoking closes the gate immediately and persists.
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      expect(gate.consentGranted, isFalse);
      expect(CrashReportingConsentStore(prefs).load(), isFalse);
    });
  });
}
