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
import 'package:personal_life_os/features/tasks/quick_add_bar.dart';
import 'package:personal_life_os/features/tasks/task_repository.dart';
import 'package:personal_life_os/features/voice_plan/speech_service.dart';
import 'package:personal_life_os/features/voice_plan/voice_dictation_controller.dart';
import 'package:personal_life_os/features/voice_plan/voice_plan_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saturday 21 Azar 1405, 10:00 — same reference as parser tests.
final _now = DateTime(2026, 12, 12, 10, 0);

/// Scripted speech service: the test drives events by hand,
/// exactly like Android sessions ending after each pause.
class FakeSpeechService implements VoiceSpeechService {
  FakeSpeechService({this.availability = VoiceSpeechAvailability.ready});

  VoiceSpeechAvailability availability;
  bool permitted = false;
  int sessionsStarted = 0;
  final _events = StreamController<VoiceSpeechEvent>.broadcast();

  @override
  Stream<VoiceSpeechEvent> get events => _events.stream;

  void emit(VoiceSpeechEvent event) => _events.add(event);

  @override
  Future<bool> hasPermission() async => permitted;

  @override
  Future<VoiceSpeechAvailability> initialize() async {
    if (availability == VoiceSpeechAvailability.ready) permitted = true;
    return availability;
  }

  @override
  Future<void> startListening() async => sessionsStarted++;

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> cancelListening() async {}
}

Future<AppDatabase> _pumpPage(
  WidgetTester tester,
  FakeSpeechService fake, {
  Widget? home,
}) async {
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
          // Mirrors app_theme.dart: garden snackbars float.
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
            // The page is pushed over a shell scaffold, exactly as
            // in the app, so popping after save leaves a scaffold
            // for the Undo-all snackbar.
            child:
                home ??
                Scaffold(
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
  await tester.pump(const Duration(milliseconds: 50));
  if (home == null) {
    await tester.tap(find.text('باز کن'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }
  return db;
}

void main() {
  group('dictation controller', () {
    test('continuous dictation accumulates across session restarts', () async {
      final fake = FakeSpeechService();
      final controller = VoiceDictationController(
        fake,
        restartDelay: const Duration(milliseconds: 10),
        stopGrace: const Duration(milliseconds: 10),
      );
      addTearDown(controller.dispose);

      await controller.start();
      expect(controller.phase, VoiceDictationPhase.listening);
      expect(fake.sessionsStarted, 1);

      fake.emit(const VoicePartialResult('فردا ساعت هشت'));
      await Future<void>.delayed(Duration.zero);
      expect(controller.transcript, 'فردا ساعت هشت');

      fake.emit(const VoiceFinalResult('فردا ساعت هشت صبح بیدار بشم'));
      fake.emit(const VoiceSessionEnded());
      // Poll instead of a fixed delay: under full-suite load the
      // 10ms restart timer can fire late (proven flake).
      for (var i = 0; i < 100 && fake.sessionsStarted < 2; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(fake.sessionsStarted, 2, reason: 'auto-restart after pause');

      // Transient timeout error also restarts, never kills dictation.
      fake.emit(const VoiceFinalResult('ساعت نه و نیم کلاس دارم'));
      fake.emit(
        const VoiceSpeechError('error_speech_timeout', permanent: false),
      );
      for (var i = 0; i < 100 && fake.sessionsStarted < 3; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(fake.sessionsStarted, 3);
      expect(
        controller.transcript,
        'فردا ساعت هشت صبح بیدار بشم ساعت نه و نیم کلاس دارم',
      );

      await controller.stop();
      expect(controller.phase, VoiceDictationPhase.done);
    });

    test('empty sessions back off and give up honestly', () async {
      final fake = FakeSpeechService();
      final controller = VoiceDictationController(
        fake,
        restartDelay: const Duration(milliseconds: 5),
        maxEmptySessions: 2,
      );
      addTearDown(controller.dispose);
      await controller.start();
      for (var i = 0; i < 5; i++) {
        fake.emit(const VoiceSessionEnded());
        await Future<void>.delayed(const Duration(milliseconds: 30));
      }
      expect(controller.phase, VoiceDictationPhase.error);
    });

    test('permission error stops with permissionDenied phase', () async {
      final fake = FakeSpeechService(
        availability: VoiceSpeechAvailability.permissionDenied,
      );
      final controller = VoiceDictationController(fake);
      addTearDown(controller.dispose);
      await controller.start();
      expect(controller.phase, VoiceDictationPhase.permissionDenied);
    });
  });

  group('repository batch', () {
    test('createTasksBatch is atomic and deleteTasksBatch undoes it', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      final repo = TaskRepository(db);

      // One invalid title rejects the whole batch.
      await expectLater(
        repo.createTasksBatch([
          (
            title: 'کلاس',
            notes: null,
            dueAt: _now,
            priority: 1,
            estimatedMinutes: null,
          ),
          (
            title: '  ',
            notes: null,
            dueAt: _now,
            priority: 1,
            estimatedMinutes: null,
          ),
        ]),
        throwsArgumentError,
      );
      expect(await repo.listTasks(), isEmpty);

      final created = await repo.createTasksBatch([
        (
          title: 'بیدار بشم',
          notes: null,
          dueAt: DateTime(2026, 12, 13, 8),
          priority: 1,
          estimatedMinutes: null,
        ),
        (
          title: 'کلاس دارم',
          notes: null,
          dueAt: DateTime(2026, 12, 13, 9, 30),
          priority: 1,
          estimatedMinutes: 60,
        ),
      ]);
      expect(created, hasLength(2));
      expect(await repo.listTasks(), hasLength(2));

      await repo.deleteTasksBatch([for (final t in created) t.id]);
      expect(await repo.listTasks(), isEmpty);
    });
  });

  group('voice plan flow', () {
    testWidgets('rationale → live typing → confirm → review → save → undo', (
      tester,
    ) async {
      final fake = FakeSpeechService();
      final db = await _pumpPage(tester, fake);

      // Rationale with honest privacy copy before any prompt.
      expect(find.text('برنامه‌ت رو بگو، من می‌چینمش'), findsOneWidget);
      expect(find.textContaining('سرویس تشخیص گفتار خود گوشی'), findsOneWidget);

      await tester.tap(find.text('شروع کن، گوش می‌دم'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('دارم گوش می‌دم…'), findsOneWidget);
      expect(fake.sessionsStarted, 1);

      // Session 1: partial, then final + pause-end.
      fake.emit(const VoicePartialResult('فردا ساعت هشت صبح'));
      await tester.pump();
      fake.emit(const VoiceFinalResult('فردا ساعت هشت صبح بیدار بشم'));
      fake.emit(const VoiceSessionEnded());
      await tester.pump(const Duration(milliseconds: 450));
      expect(fake.sessionsStarted, 2, reason: 'continuous restart');

      // Session 2 + 3: the rest of the owner's list.
      fake.emit(const VoiceFinalResult('ساعت نه و نیم کلاس دارم'));
      fake.emit(const VoiceSessionEnded());
      await tester.pump(const Duration(milliseconds: 450));
      fake.emit(
        const VoiceFinalResult(
          'ساعت ده یه جای دیگه برم دوشنبه این کار رو دارم پس‌فردا مهمونی دارم',
        ),
      );
      await tester.pump();

      // Type-first: words typed live, nothing arranged yet —
      // no day headers or item cards while listening.
      expect(find.textContaining('فردا ساعت هشت صبح بیدار بشم'), findsWidgets);
      expect(find.textContaining('فردا، یکشنبه ۲۲ آذر'), findsNothing);
      expect(find.text('۰۸:۰۰'), findsNothing);

      await tester.tap(find.text('بررسی و چیدن'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();

      // Review: 5 items, grouped, save-all labelled with count.
      expect(find.text('برنامه‌ت رو بررسی کن'), findsWidgets);
      expect(find.text('ثبت همه (۵)'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pump();
      expect(find.textContaining('پس‌فردا، دوشنبه ۲۳ آذر'), findsWidgets);
      // Rewritten title prominent, spoken original small under
      // it (scroll back to the first card first).
      await tester.drag(find.byType(ListView), const Offset(0, 600));
      await tester.pump();
      expect(find.text('گفتی: بیدار بشم'), findsOneWidget);

      await tester.tap(find.text('ثبت همه (۵)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      final tasks = await TaskRepository(db).listTasks();
      expect(tasks, hasLength(5));
      final titles = tasks.map((t) => t.title).toSet();
      expect(
        titles,
        containsAll([
          // Saved titles are the tidy rewrites, not the raw
          // spoken sentences.
          'بیداری',
          'کلاس',
          'جای دیگه',
          'این کار',
          'مهمونی',
        ]),
      );

      // Undo-all snackbar removes the whole batch.
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('برنامه‌ت ثبت شد.'), findsOneWidget);
      await tester.tap(find.text('بازگردانی'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(await TaskRepository(db).listTasks(), isEmpty);
    });

    testWidgets('permission denied offers typed fallback that still plans', (
      tester,
    ) async {
      final fake = FakeSpeechService(
        availability: VoiceSpeechAvailability.permissionDenied,
      );
      final db = await _pumpPage(tester, fake);

      await tester.tap(find.text('شروع کن، گوش می‌دم'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('اجازهٔ میکروفون رو ندادی'), findsOneWidget);

      await tester.tap(find.text('به‌جاش تایپ می‌کنم'));
      await tester.pump();
      await tester.enterText(
        find.byType(TextField),
        'فردا ساعت هشت صبح بیدار بشم، ساعت نه و نیم کلاس دارم',
      );
      await tester.tap(find.text('برنامه‌م رو بچین'));
      await tester.pump();
      expect(find.text('ثبت همه (۲)'), findsOneWidget);

      await tester.tap(find.text('ثبت همه (۲)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(await TaskRepository(db).listTasks(), hasLength(2));
    });

    testWidgets('unavailable recognizer is honest, typing still offered', (
      tester,
    ) async {
      final fake = FakeSpeechService(
        availability: VoiceSpeechAvailability.unavailable,
      );
      await _pumpPage(tester, fake);
      await tester.tap(find.text('شروع کن، گوش می‌دم'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('تشخیص گفتار روی این گوشی نیست'), findsOneWidget);
      expect(find.text('به‌جاش تایپ می‌کنم'), findsOneWidget);
    });

    testWidgets('review edits title and deletes an item before saving', (
      tester,
    ) async {
      final fake = FakeSpeechService(
        availability: VoiceSpeechAvailability.unavailable,
      );
      final db = await _pumpPage(tester, fake);
      await tester.tap(find.text('به‌جاش تایپ می‌کنم'));
      await tester.pump();
      await tester.enterText(
        find.byType(TextField),
        'فردا ساعت هشت بیدار بشم، ساعت نه کلاس دارم، ساعت ده جلسه دارم',
      );
      await tester.tap(find.text('برنامه‌م رو بچین'));
      await tester.pump();
      expect(find.text('ثبت همه (۳)'), findsOneWidget);

      // Edit the first title.
      await tester.enterText(find.byType(TextField).first, 'بیدار شدن');
      await tester.pump();

      // Delete the first item; count drops.
      await tester.tap(find.bySemanticsLabel('حذف این مورد').first);
      await tester.pump();
      expect(find.text('ثبت همه (۲)'), findsOneWidget);

      await tester.tap(find.text('ثبت همه (۲)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final tasks = await TaskRepository(db).listTasks();
      expect(tasks.map((t) => t.title).toSet(), {'کلاس', 'جلسه'});
    });

    testWidgets('typed fallback keeps the heard transcript', (tester) async {
      final fake = FakeSpeechService();
      await _pumpPage(tester, fake);
      await tester.tap(find.text('شروع کن، گوش می‌دم'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      fake.emit(const VoiceFinalResult('فردا ساعت هشت صبح صبحانه می‌خورم'));
      await tester.pump();
      await tester.tap(find.text('به‌جاش تایپ می‌کنم'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, contains('فردا ساعت هشت'));
    });

    testWidgets('re-dictating shows fresh titles, not stale ones', (
      tester,
    ) async {
      final fake = FakeSpeechService();
      await _pumpPage(tester, fake);
      await tester.tap(find.text('شروع کن، گوش می‌دم'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      fake.emit(const VoiceFinalResult('فردا ساعت هشت صبح بیدار بشم'));
      await tester.pump();
      await tester.tap(find.text('بررسی و چیدن'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('بیداری'), findsWidgets);

      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pump();
      await tester.tap(find.text('از اول می‌گم').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      fake.emit(const VoiceFinalResult('پس‌فردا ساعت ده جلسه دارم'));
      await tester.pump();
      await tester.tap(find.text('بررسی و چیدن'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('جلسه'), findsWidgets);
      expect(find.text('بیداری'), findsNothing);
    });

    testWidgets('quick-add bar carries the voice entry button', (tester) async {
      final fake = FakeSpeechService();
      await _pumpPage(
        tester,
        fake,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: QuickAddBar(now: _now),
          ),
        ),
      );
      expect(find.text('برنامه‌ریزی با صدا'), findsOneWidget);
      await tester.tap(find.text('برنامه‌ریزی با صدا'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('برنامه‌ت رو بگو، من می‌چینمش'), findsOneWidget);
    });
  });
}
