import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/billing/entitlement_controller.dart';
import 'package:personal_life_os/core/billing/license_cache.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/coach/coach_controller.dart';
import 'package:personal_life_os/features/coach/coach_page.dart';
import 'package:personal_life_os/features/fitness/fitness_page.dart';
import 'package:personal_life_os/features/habits/garden_page.dart';
import 'package:personal_life_os/features/habits/habit_repository.dart';
import 'package:personal_life_os/features/onboarding/onboarding_page.dart';
import 'package:personal_life_os/features/tasks/task_repository.dart';
import 'package:personal_life_os/features/today/today_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Page goldens for the Living Garden key pages (Step 5):
/// امروز، باغ، سلامت، coach weekly report, onboarding — light/dark,
/// RTL (fa locale) and 200% text across the set.
///
/// Determinism: real in-memory DB seeded relative to the run day
/// (streak/stage shapes stay stable), living-background phase pinned
/// via the pages' `now` seam, particles off, performance mode on,
/// reduce motion on. Bundled fonts are loaded explicitly so Persian
/// renders with Pinar/Leila/Kaghaz glyphs, not test boxes.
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
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    final candidate =
        '${dir.path}/artifacts/material_fonts/MaterialIcons-Regular.otf';
    if (File(candidate).existsSync()) {
      await loadFamily('MaterialIcons', [candidate]);
      break;
    }
    dir = dir.parent;
  }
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
    // Seed real rows: two habits at different growth stages and a
    // task due today, so pages render their populated states.
    final habits = HabitRepository(db);
    final morning = await habits.createHabit(title: 'ورزش صبحگاهی');
    final reading = await habits.createHabit(title: 'مطالعه');
    final now = DateTime.now();
    for (var i = 1; i <= 16; i++) {
      await habits.checkIn(
        morning.id,
        day: now.subtract(Duration(days: i)),
      );
    }
    for (var i = 5; i <= 9; i++) {
      await habits.checkIn(
        reading.id,
        day: now.subtract(Duration(days: i)),
      );
    }
    await TaskRepository(db).createTask(
      title: 'مرتب‌کردن میز کار',
      // Fixed clock time today: dueAt: now renders the run's
      // wall-clock minute in the task row, flaking the golden
      // every minute.
      dueAt: DateTime(now.year, now.month, now.day, 10),
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpPage(
    WidgetTester tester,
    Widget page, {
    Brightness brightness = Brightness.light,
    double textScale = 1,
    List<Override> extraOverrides = const [],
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
          ...extraOverrides,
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
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: GardenEffectsScope(
              reduceMotion: true,
              performanceMode: PerformanceMode.on,
              particlesEnabled: false,
              child: child!,
            ),
          ),
          home: Scaffold(body: page),
        ),
      ),
    );
    // Let async controllers load; avoid pumpAndSettle (focus
    // ticker / orb animations may run). Asset images decode on the
    // real event loop, so give them a runAsync window, then pump.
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
  final nightNow = DateTime(2026, 12, 12, 21);

  testWidgets('golden: today light RTL', (tester) async {
    await pumpPage(tester, TodayPage(now: dayNow));
    await expectLater(
      find.byType(TodayPage),
      matchesGoldenFile('goldens/garden_today_light_rtl.png'),
    );
  });

  testWidgets('golden: garden dark RTL', (tester) async {
    await pumpPage(
      tester,
      GardenPage(now: nightNow),
      brightness: Brightness.dark,
    );
    await expectLater(
      find.byType(GardenPage),
      matchesGoldenFile('goldens/garden_garden_dark_rtl.png'),
    );
  });

  testWidgets('golden: garden light RTL 200% text', (tester) async {
    await pumpPage(tester, GardenPage(now: dayNow), textScale: 2);
    await expectLater(
      find.byType(GardenPage),
      matchesGoldenFile('goldens/garden_garden_light_rtl_large_text.png'),
    );
  });

  testWidgets('golden: health (fitness) light RTL', (tester) async {
    await pumpPage(tester, const FitnessPage());
    await expectLater(
      find.byType(FitnessPage),
      matchesGoldenFile('goldens/garden_health_light_rtl.png'),
    );
  });

  testWidgets('golden: coach weekly report dark RTL', (tester) async {
    await pumpPage(
      tester,
      // Pinned clock: the greeting («شب بخیر») is wall-clock
      // derived, so an unpinned golden rots by time of day.
      CoachPage(now: nightNow),
      brightness: Brightness.dark,
      extraOverrides: [
        selectedCoachSectionProvider.overrideWith((ref) => 2),
        // Weekly report is premium since Phase 2; render the report
        // itself (grandfathered), not the locked card — the locked
        // state has its own goldens in test/billing/.
        initialLicenseRecordProvider.overrideWithValue(
          const LicenseRecord(epochChecked: true, grandfathered: true),
        ),
      ],
    );
    await expectLater(
      find.byType(CoachPage),
      matchesGoldenFile('goldens/garden_coach_report_dark_rtl.png'),
    );
  });

  testWidgets('golden: onboarding first screen light RTL', (tester) async {
    await pumpPage(tester, OnboardingPage(onFinished: () {}));
    await expectLater(
      find.byType(OnboardingPage),
      matchesGoldenFile('goldens/garden_onboarding_light_rtl.png'),
    );
  });
}
