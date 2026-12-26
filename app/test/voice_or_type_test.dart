import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/voice_or_type_field.dart';
import 'package:personal_life_os/core/l10n/app_locale.dart';
import 'package:personal_life_os/core/l10n/strings_voice_type.dart';
import 'package:personal_life_os/features/voice_plan/speech_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Scripted speech service, same fake pattern as
/// voice_flow_test.dart: tests emit recognizer events by hand,
/// nothing is transcribed for real and nothing is faked by the
/// widget — text appears only from these events.
class FakeSpeechService implements VoiceSpeechService {
  FakeSpeechService({this.availability = VoiceSpeechAvailability.ready});

  VoiceSpeechAvailability availability;
  int sessionsStarted = 0;
  int cancelCount = 0;
  final _events = StreamController<VoiceSpeechEvent>.broadcast();

  @override
  Stream<VoiceSpeechEvent> get events => _events.stream;
  void emit(VoiceSpeechEvent e) => _events.add(e);

  @override
  Future<bool> hasPermission() async =>
      availability == VoiceSpeechAvailability.ready;
  @override
  Future<VoiceSpeechAvailability> initialize() async => availability;
  @override
  Future<void> startListening() async => sessionsStarted++;
  @override
  Future<void> stopListening() async {}
  @override
  Future<void> cancelListening() async => cancelCount++;
}

final _fa = AppStrings(AppLanguage.fa);

Future<void> _pumpField(
  WidgetTester tester,
  FakeSpeechService fake,
  TextEditingController controller, {
  int? minLines,
  int? maxLines = 1,
  ValueChanged<String>? onChanged,
  ValueChanged<String>? onSubmitted,
}) async {
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(
    ProviderScope(
      overrides: [voiceSpeechServiceProvider.overrideWithValue(fake)],
      child: MaterialApp(
        locale: const Locale('fa', 'IR'),
        supportedLocales: const [Locale('fa', 'IR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: VoiceOrTypeField(
              controller: controller,
              minLines: minLines,
              maxLines: maxLines,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _tapMic(WidgetTester tester) async {
  await tester.tap(find.byTooltip(_fa.vtSpeak));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _tapStop(WidgetTester tester) async {
  await tester.tap(find.byTooltip(_fa.vtStop));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('voice-or-type strings', () {
    test('every vt key exists in all six languages', () {
      for (final language in AppLanguage.values) {
        final s = AppStrings(language);
        for (final value in [
          s.vtSpeak,
          s.vtStop,
          s.vtListening,
          s.vtHint,
          s.vtPermissionDenied,
          s.vtUnavailable,
          s.vtError,
        ]) {
          expect(value, isNotEmpty, reason: '$language');
          expect(value, isNot(startsWith('vt')), reason: '$language');
        }
      }
      expect(_fa.vtSpeak, 'با صدا بنویس');
      expect(AppStrings(AppLanguage.en).vtSpeak, 'Dictate by voice');
    });
  });

  group('VoiceOrTypeField', () {
    testWidgets('partial and final transcript land editable after typed text, '
        'nothing auto-submitted', (tester) async {
      final fake = FakeSpeechService();
      final controller = TextEditingController(text: 'یادداشت من');
      addTearDown(controller.dispose);
      final changes = <String>[];
      var submitted = false;
      await _pumpField(
        tester,
        fake,
        controller,
        onChanged: changes.add,
        onSubmitted: (_) => submitted = true,
      );

      await _tapMic(tester);
      expect(fake.sessionsStarted, 1);
      expect(find.byTooltip(_fa.vtStop), findsOneWidget);

      // Live partial appends after the pre-existing typed text.
      fake.emit(const VoicePartialResult('امروز خوب بود'));
      await tester.pump();
      expect(controller.text, 'یادداشت من امروز خوب بود');

      // Final replaces the partial, base text still preserved.
      fake.emit(const VoiceFinalResult('امروز خیلی خوب بود'));
      await tester.pump();
      expect(controller.text, 'یادداشت من امروز خیلی خوب بود');
      expect(changes.last, controller.text);

      await _tapStop(tester);
      expect(find.byTooltip(_fa.vtSpeak), findsOneWidget);
      expect(controller.text, 'یادداشت من امروز خیلی خوب بود');
      expect(submitted, isFalse);

      // Fully editable after stop — saving stays explicit.
      await tester.enterText(
        find.byType(TextField),
        'یادداشت من امروز خیلی خوب بود و فردا بهتره',
      );
      expect(controller.text, endsWith('و فردا بهتره'));
      expect(submitted, isFalse);
    });

    testWidgets('dictating again appends without duplicating', (tester) async {
      final fake = FakeSpeechService();
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await _pumpField(tester, fake, controller);

      await _tapMic(tester);
      fake.emit(const VoiceFinalResult('جمله اول'));
      await tester.pump();
      await _tapStop(tester);
      expect(controller.text, 'جمله اول');

      await _tapMic(tester);
      fake.emit(const VoiceFinalResult('جمله دوم'));
      await tester.pump();
      await _tapStop(tester);
      expect(controller.text, 'جمله اول جمله دوم');
      expect(fake.sessionsStarted, 2);
    });

    testWidgets('multiline field starts a new line after a sentence', (
      tester,
    ) async {
      final fake = FakeSpeechService();
      final controller = TextEditingController(text: 'جمله اول.');
      addTearDown(controller.dispose);
      await _pumpField(tester, fake, controller, minLines: 2, maxLines: 5);

      await _tapMic(tester);
      fake.emit(const VoiceFinalResult('جمله دوم'));
      await tester.pump();
      await _tapStop(tester);
      expect(controller.text, 'جمله اول.\nجمله دوم');
    });

    testWidgets('permission denied shows localized message, typing works', (
      tester,
    ) async {
      final fake = FakeSpeechService(
        availability: VoiceSpeechAvailability.permissionDenied,
      );
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await _pumpField(tester, fake, controller);

      await _tapMic(tester);
      expect(find.text(_fa.vtPermissionDenied), findsOneWidget);
      expect(fake.sessionsStarted, 0);
      expect(find.byTooltip(_fa.vtSpeak), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'تایپ می‌کنم');
      expect(controller.text, 'تایپ می‌کنم');
      // Let the SnackBar timer finish.
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('unavailable recognizer shows message, typing works', (
      tester,
    ) async {
      final fake = FakeSpeechService(
        availability: VoiceSpeechAvailability.unavailable,
      );
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await _pumpField(tester, fake, controller);

      await _tapMic(tester);
      expect(find.text(_fa.vtUnavailable), findsOneWidget);
      expect(fake.sessionsStarted, 0);

      await tester.enterText(find.byType(TextField), 'هنوز تایپ می‌کنم');
      expect(controller.text, 'هنوز تایپ می‌کنم');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('disposing without ever tapping the mic is clean', (
      tester,
    ) async {
      // Regression: the pulse controller must not be created
      // lazily inside dispose() on never-dictated surfaces
      // (quick-add / task editor mount this field constantly).
      final fake = FakeSpeechService();
      final controller = TextEditingController(text: 'فقط تایپ');
      addTearDown(controller.dispose);
      await _pumpField(tester, fake, controller);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(fake.sessionsStarted, 0);
    });

    testWidgets('disposing the field cancels dictation', (tester) async {
      final fake = FakeSpeechService();
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await _pumpField(tester, fake, controller);

      await _tapMic(tester);
      expect(fake.sessionsStarted, 1);

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(fake.cancelCount, greaterThanOrEqualTo(1));
    });
  });
}
