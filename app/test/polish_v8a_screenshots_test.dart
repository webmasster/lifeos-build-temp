import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/calendar/calendar_page.dart';
import 'package:personal_life_os/features/challenges/challenges_page.dart';
import 'package:personal_life_os/features/focus/focus_page.dart';
import 'package:personal_life_os/features/goals/goals_page.dart';
import 'package:personal_life_os/features/habits/garden_page.dart';
import 'package:personal_life_os/features/habits/habit_repository.dart';
import 'package:personal_life_os/features/hubs/garden_hubs.dart';
import 'package:personal_life_os/features/quit/quit_page.dart';
import 'package:personal_life_os/features/tasks/task_repository.dart';
import 'package:personal_life_os/features/tasks/tasks_page.dart';
import 'package:personal_life_os/features/today/today_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Polish v8 lane A screenshots: امروز / برنامه / وظایف / تقویم /
/// هدف‌ها / تمرکز / باغ / ترک / چالش‌ها at 390dp, light + dark,
/// seeded with real rows (two habits, one task today) so the
/// populated hierarchy renders. Regenerate with
/// `flutter test --update-goldens test/polish_v8a_screenshots_test.dart`;
/// files land in redesign-screenshots/v8a-*.png.
Future<void> _loadFonts() async {
  Future<void> loadFamily(String family, List<String> paths) async {
    final loader = FontLoader(family);
    var added = false;
    for (final path in paths) {
      final file = File(path);
      if (file.existsSync()) {
        loader.addFont(
          file.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
        );
        added = true;
      }
    }
    if (added) await loader.load();
  }

  await loadFamily('Pinar', [
    'assets/fonts/Pinar-Regular.ttf',
    'assets/fonts/Pinar-Medium.ttf',
    'assets/fonts/Pinar-SemiBold.ttf',
    'assets/fonts/Pinar-Bold.ttf',
  ]);
  await loadFamily('Leila', [
    'assets/fonts/Leila-Light.ttf',
    'assets/fonts/Leila-Regular.ttf',
  ]);
  await loadFamily('Kaghaz', ['assets/fonts/KaghazAlef-Bold.ttf']);
  await loadFamily('Vazirmatn', [
    'assets/fonts/Vazirmatn-Regular.ttf',
    'assets/fonts/Vazirmatn-Bold.ttf',
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late SharedPreferences prefs;

  setUpAll(_loadFonts);
  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.ensureReady();
    final habits = HabitRepository(db);
    final morning = await habits.createHabit(title: 'ورزش صبحگاهی');
    await habits.createHabit(title: 'مطالعه');
    final now = DateTime.now();
    for (var i = 1; i <= 6; i++) {
      await habits.checkIn(morning.id, day: now.subtract(Duration(days: i)));
    }
    await TaskRepository(db).createTask(title: 'مرتب‌کردن میز کار', dueAt: now);
  });
  tearDown(() async => db.close());

  Future<void> pumpPage(
    WidgetTester tester,
    Widget page, {
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          settingsRepositoryProvider.overrideWithValue(
            SettingsRepository(prefs),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale('fa', 'IR'),
          supportedLocales: const [Locale('fa', 'IR')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          builder: (context, child) => GardenEffectsScope(
            reduceMotion: true,
            performanceMode: PerformanceMode.on,
            particlesEnabled: false,
            child: child!,
          ),
          home: Scaffold(body: page),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 800)),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  final dayNow = DateTime(2026, 12, 12, 10);
  final pages = <String, Widget Function()>{
    'today': () => TodayPage(now: dayNow),
    'plan': () => const PlanHubPage(),
    'tasks': () => const TasksPage(),
    'calendar': () => const CalendarPage(),
    'goals': () => const GoalsPage(),
    'focus': () => const FocusPage(),
    'garden': () => GardenPage(now: dayNow),
    'quit': () => const QuitPage(),
    'challenges': () => const ChallengesPage(),
  };

  for (final entry in pages.entries) {
    for (final brightness in Brightness.values) {
      final mode = brightness == Brightness.dark ? 'dark' : 'light';
      // Skipped in the suite: shots carry the real date/clock
      // (timeline now-line, calendar today), so golden compare
      // rots daily. Regenerate explicitly with --update-goldens
      // and this skip removed, or run with --run-skipped.
      testWidgets('v8a shot: ${entry.key} $mode', (tester) async {
        await pumpPage(tester, entry.value(), brightness: brightness);
        await expectLater(
          find.byType(Scaffold).first,
          matchesGoldenFile(
            '../../redesign-screenshots/v8a-${entry.key}-$mode.png',
          ),
        );
      }, skip: true);
    }
  }
}
