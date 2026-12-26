import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/tasks/task_repository.dart';
import 'package:personal_life_os/features/voice_plan/speech_service.dart';
import 'package:personal_life_os/features/voice_plan/voice_dictation_controller.dart';
import 'package:personal_life_os/features/voice_plan/voice_plan_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 12, 12, 10, 0); // Saturday 21 Azar 1405

class FakeSpeechService implements VoiceSpeechService {
  int sessionsStarted = 0;
  final _events = StreamController<VoiceSpeechEvent>.broadcast();
  @override
  Stream<VoiceSpeechEvent> get events => _events.stream;
  void emit(VoiceSpeechEvent e) => _events.add(e);
  @override
  Future<bool> hasPermission() async => false;
  @override
  Future<VoiceSpeechAvailability> initialize() async =>
      VoiceSpeechAvailability.ready;
  @override
  Future<void> startListening() async => sessionsStarted++;
  @override
  Future<void> stopListening() async {}
  @override
  Future<void> cancelListening() async {}
}

Future<AppDatabase> _pump(WidgetTester tester, FakeSpeechService fake) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await db.ensureReady();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  final tokens = GardenTokens.light();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(SettingsRepository(prefs)),
        appDatabaseProvider.overrideWithValue(db),
        voiceSpeechServiceProvider.overrideWithValue(fake),
      ],
      child: MaterialApp(
        // Persian dictation: pushed routes must inherit fa/RTL,
        // not the default en/LTR.
        locale: const Locale('fa', 'IR'),
        supportedLocales: const [Locale('fa', 'IR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: tokens.bodyFontFamily,
          extensions: [tokens],
          snackBarTheme: const SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
          ),
        ),
        home: GardenEffectsScope(
          reduceMotion: true,
          performanceMode: PerformanceMode.on,
          particlesEnabled: false,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => VoicePlanPage(now: _now),
                      ),
                    ),
                    child: const Text('باز کن'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.tap(find.text('باز کن'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.text('شروع کن، گوش می‌دم'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  return db;
}

Future<void> _say(WidgetTester tester, FakeSpeechService fake, String s) async {
  fake.emit(VoiceFinalResult(s));
  fake.emit(const VoiceSessionEnded());
  await tester.pump(const Duration(milliseconds: 450));
}

void main() {
  group('controller pause/resume/edit', () {
    test('pause keeps transcript, resume accumulates, edit replaces', () async {
      final fake = FakeSpeechService();
      final c = VoiceDictationController(
        fake,
        restartDelay: const Duration(milliseconds: 10),
        stopGrace: const Duration(milliseconds: 10),
      );
      addTearDown(c.dispose);
      await c.start();
      fake.emit(const VoiceFinalResult('فردا ساعت هشت صبحانه می‌خورم'));
      await Future<void>.delayed(Duration.zero);
      await c.pause();
      expect(c.phase, VoiceDictationPhase.paused);
      expect(c.transcript, contains('صبحانه'));

      // Stray results while paused never mutate the settled text.
      fake.emit(const VoiceFinalResult('امروز ساعت نه جلسه دارم'));
      await Future<void>.delayed(Duration.zero);
      expect(c.transcript, isNot(contains('جلسه')));

      await c.resume();
      expect(c.phase, VoiceDictationPhase.listening);
      fake.emit(const VoiceFinalResult('بعد ساعت نه جلسه کاری دارم'));
      await Future<void>.delayed(Duration.zero);
      expect(c.transcript, contains('صبحانه'));
      expect(c.transcript, contains('جلسه کاری'));

      await c.pause();
      c.replaceTranscript('فردا ساعت هشت صبحانه می‌خورم بعد ساعت ده جلسه دارم');
      expect(c.transcript, contains('ساعت ده'));
      await c.stop(); // from paused: settles done, text kept
      expect(c.phase, VoiceDictationPhase.done);
      expect(c.transcript, contains('صبحانه'));
    });
  });

  group('type-first flow', () {
    testWidgets('confirm parses owner sentence with day-lock', (tester) async {
      final fake = FakeSpeechService();
      await _pump(tester, fake);
      await _say(tester, fake, 'فردا ساعت هشت صبح صبحانه می‌خورم');
      // Typed live, not arranged yet.
      expect(find.textContaining('صبحانه می‌خورم'), findsWidgets);
      expect(find.text('ثبت همه (۲)'), findsNothing);
      await _say(tester, fake, 'بعد ساعت نه می‌رم جلسه کاری دارم');
      await tester.tap(find.text('بررسی و چیدن'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('ثبت همه (۲)'), findsOneWidget);
      expect(find.textContaining('فردا، یکشنبه ۲۲ آذر'), findsWidgets);
      expect(find.text('صبحانه'), findsWidgets);
      expect(find.text('جلسه کاری'), findsWidgets);
    });

    testWidgets('pause, edit a word, confirm uses edited text', (tester) async {
      final fake = FakeSpeechService();
      await _pump(tester, fake);
      await _say(tester, fake, 'فردا ساعت هشت صبحانه می‌خورم');
      await tester.tap(find.text('مکث'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('مکث کردم'), findsOneWidget);
      await tester.tap(find.text('ویرایش متن'));
      await tester.pump();
      await tester.enterText(
        find.byType(TextField),
        'پس‌فردا ساعت هشت صبحانه می‌خورم بعد ساعت نه جلسه دارم',
      );
      await tester.pump();
      await tester.tap(find.text('بررسی و چیدن'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('ثبت همه (۲)'), findsOneWidget);
      expect(find.textContaining('پس‌فردا، دوشنبه ۲۳ آذر'), findsWidgets);
    });

    testWidgets('resume after pause keeps accumulating', (tester) async {
      final fake = FakeSpeechService();
      await _pump(tester, fake);
      await _say(tester, fake, 'امروز ساعت پنج خرید کنم');
      await tester.tap(find.text('مکث'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('ادامه صحبت'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await _say(tester, fake, 'ساعت شش ورزش کنم');
      await tester.tap(find.text('بررسی و چیدن'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('ثبت همه (۲)'), findsOneWidget);
      expect(find.textContaining('امروز، شنبه ۲۱ آذر'), findsWidgets);
    });

    testWidgets('review: add manually, speak more, back to text', (
      tester,
    ) async {
      final fake = FakeSpeechService();
      final db = await _pump(tester, fake);
      await _say(tester, fake, 'فردا ساعت هشت صبحانه می‌خورم');
      await tester.tap(find.text('بررسی و چیدن'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('ثبت همه (۱)'), findsOneWidget);

      // Add manually: empty title blocks save until typed.
      await tester.tap(find.text('افزودن کار'));
      await tester.pump();
      expect(find.text('ثبت همه (۲)'), findsOneWidget);
      // Manual all-day card sorts first within the day.
      await tester.enterText(find.byType(TextField).first, 'تماس با علی');
      await tester.pump();

      // Speak more: appends to transcript, existing items survive.
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pump();
      await tester.tap(find.text('بیشتر می‌گم'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await _say(tester, fake, 'ساعت نه جلسه کاری دارم');
      await tester.tap(find.text('بررسی و چیدن'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      // صبحانه + جلسه کاری from speech (both locked to فردا) and
      // the manually added تماس با علی all survive.
      expect(find.text('ثبت همه (۳)'), findsOneWidget);
      expect(find.textContaining('فردا، یکشنبه ۲۲ آذر'), findsWidgets);
      expect(find.text('جلسه کاری'), findsWidgets);
      expect(find.text('تماس با علی'), findsWidgets);

      // Back to text, fix day, re-arrange.
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pump();
      await tester.tap(find.text('برگرد به متن و اصلاحش کن'));
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, contains('صبحانه'));
      await tester.enterText(
        find.byType(TextField),
        'پس‌فردا ساعت هشت صبحانه می‌خورم ساعت نه جلسه کاری دارم',
      );
      await tester.pump();
      await tester.tap(find.text('بررسی و چیدن'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('پس‌فردا، دوشنبه ۲۳ آذر'), findsWidgets);
      expect(find.text('ثبت همه (۲)'), findsOneWidget);

      await tester.tap(find.text('ثبت همه (۲)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(await TaskRepository(db).listTasks(), hasLength(2));
    });
  });
}
