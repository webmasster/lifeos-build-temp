import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart'
    show BlackPillButton;
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/focus/focus_page.dart';
import 'package:personal_life_os/features/goals/goals_page.dart';
import 'package:personal_life_os/features/habits/garden_page.dart';
import 'package:personal_life_os/features/habits/habit_repository.dart';
import 'package:personal_life_os/features/hubs/garden_hubs.dart';
import 'package:personal_life_os/features/hubs/garden_v2_kit.dart';
import 'package:personal_life_os/features/tasks/task_repository.dart';
import 'package:personal_life_os/features/today/today_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Redesign workstream R2 (امروز، باغ، برنامه): v2 kit behaviour,
/// page hierarchy, and light/dark goldens for the rebuilt pages.
///
/// Same determinism rules as the page goldens: in-memory DB seeded
/// relative to the run day, pinned living-background phase,
/// particles off, performance mode + reduce motion on (so the
/// entrance stagger collapses and goldens are stable), bundled
/// Persian fonts loaded explicitly.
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
    final habits = HabitRepository(db);
    final morning = await habits.createHabit(title: 'ورزش صبحگاهی');
    final reading = await habits.createHabit(title: 'مطالعه');
    final now = DateTime.now();
    for (var i = 1; i <= 16; i++) {
      await habits.checkIn(morning.id, day: now.subtract(Duration(days: i)));
    }
    for (var i = 5; i <= 9; i++) {
      await habits.checkIn(reading.id, day: now.subtract(Duration(days: i)));
    }
    // Fixed clock time (still today): the golden shows the due
    // time, so seeding with wall-clock now rots every minute.
    await TaskRepository(db).createTask(
      title: 'مرتب‌کردن میز کار',
      dueAt: DateTime(now.year, now.month, now.day, 9),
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
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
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

  Widget kitHarness(Widget child, {bool reduceMotion = true}) {
    // Kit widgets are Consumers now (localized strings).
    return ProviderScope(
      child: MaterialApp(
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light,
      builder: (context, inner) => GardenEffectsScope(
        reduceMotion: reduceMotion,
        performanceMode: PerformanceMode.on,
        particlesEnabled: false,
        child: inner!,
      ),
        home: Scaffold(
          body: Padding(padding: const EdgeInsets.all(20), child: child),
        ),
      ),
    );
  }

  group('v2 kit', () {
    testWidgets('entrance renders immediately under reduce motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        kitHarness(const GardenV2Entrance(index: 3, child: Text('بخش باغ'))),
      );
      // No pump of animation time: content is already fully there.
      expect(find.text('بخش باغ'), findsOneWidget);
      expect(find.byType(Opacity), findsNothing);
    });

    testWidgets('section header shows eyebrow, title and caption', (
      tester,
    ) async {
      await tester.pumpWidget(
        kitHarness(
          const GardenV2SectionHeader(
            eyebrow: 'مسیر سنگفرش امروز',
            title: 'کارهای امروز',
            caption: 'قدم‌به‌قدم جلو برو.',
          ),
        ),
      );
      expect(find.text('مسیر سنگفرش امروز'), findsOneWidget);
      expect(find.text('کارهای امروز'), findsOneWidget);
      expect(find.text('قدم‌به‌قدم جلو برو.'), findsOneWidget);
    });

    testWidgets('skeleton announces loading once', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(kitHarness(const GardenV2Skeleton(rows: 2)));
      expect(find.bySemanticsLabel('در حال خواندن…'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('error state retry is a >=48dp target and fires', (
      tester,
    ) async {
      var retries = 0;
      await tester.pumpWidget(
        kitHarness(GardenV2Error(onRetry: () => retries++)),
      );
      // v6: retry is the black pill CTA.
      final button = find.byType(BlackPillButton);
      expect(button, findsOneWidget);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      await tester.tap(button);
      expect(retries, 1);
    });

    testWidgets('progress bar carries Persian percent semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        kitHarness(
          const GardenV2ProgressBar(
            value: 0.5,
            semanticLabel: 'پیشرفت آبیاری امروز',
          ),
        ),
      );
      final node = tester.getSemantics(find.byType(GardenV2ProgressBar));
      expect(node.label, 'پیشرفت آبیاری امروز');
      expect(node.value, '۵۰٪');
      handle.dispose();
    });

    testWidgets('celebration shows pill only while active', (tester) async {
      await tester.pumpWidget(
        kitHarness(
          const SizedBox(
            width: 160,
            height: 160,
            child: GardenCelebrationBurst(active: false, label: 'آبیاری شد'),
          ),
        ),
      );
      expect(find.text('آبیاری شد'), findsNothing);
      await tester.pumpWidget(
        kitHarness(
          const SizedBox(
            width: 160,
            height: 160,
            child: GardenCelebrationBurst(active: true, label: 'آبیاری شد'),
          ),
        ),
      );
      expect(find.text('آبیاری شد'), findsOneWidget);
    });
  });

  group('rebuilt pages', () {
    final dayNow = DateTime(2026, 12, 12, 10);

    testWidgets('today: tasks, then watering, then mood (superapp order)', (
      tester,
    ) async {
      await pumpPage(tester, TodayPage(now: dayNow));
      // Day plan first; watering is the growth feedback layer
      // below tasks/focus/essentials, mood below watering —
      // reached by scrolling down in page order.
      expect(find.text('کارهای امروز'), findsOneWidget);
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.textContaining('آبیاری امروز'),
        300,
        scrollable: scrollable,
      );
      await tester.pump();
      expect(find.textContaining('آبیاری امروز'), findsWidgets);
      await tester.scrollUntilVisible(
        find.textContaining('حال امروزت'),
        300,
        scrollable: scrollable,
      );
      await tester.pump();
      expect(find.textContaining('حال امروزت'), findsWidgets);
    });

    testWidgets('garden: summary band + plant section header', (tester) async {
      await pumpPage(tester, GardenPage(now: dayNow));
      expect(find.text('گیاه‌های تو'), findsOneWidget);
      expect(find.text('آبیاری امروز'), findsOneWidget);
      // v8: reserve drops live on the plant cards' quiet line
      // only — the hero no longer repeats them.
      expect(find.textContaining('قطره ذخیره'), findsWidgets);
      // Tap-to-water affordance stays on the plant cards.
      expect(find.textContaining('آبیاری'), findsWidgets);
    });

    testWidgets('plan hub: timeline first, then destination section', (
      tester,
    ) async {
      await pumpPage(tester, const PlanHubPage());
      expect(find.text('روز تو'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('بخش‌های برنامه‌ت'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('بخش‌های برنامه‌ت'), findsOneWidget);
    });

    testWidgets('golden: today dark RTL', (tester) async {
      await pumpPage(
        tester,
        TodayPage(now: DateTime(2026, 12, 12, 21)),
        brightness: Brightness.dark,
      );
      await expectLater(
        find.byType(TodayPage),
        matchesGoldenFile('goldens/garden_today_dark_rtl.png'),
      );
    });

    testWidgets('golden: garden light RTL', (tester) async {
      await pumpPage(tester, GardenPage(now: dayNow));
      await expectLater(
        find.byType(GardenPage),
        matchesGoldenFile('goldens/garden_garden_light_rtl.png'),
      );
    });

    // No plan-hub golden: the day timeline's now-line is wall-clock
    // dependent, so a pixel golden would rot within the hour. The
    // برنامه destinations below are deterministic instead.
    testWidgets('golden: goals light RTL', (tester) async {
      await pumpPage(tester, const GoalsPage());
      await expectLater(
        find.byType(GoalsPage),
        matchesGoldenFile('goldens/garden_goals_light_rtl.png'),
      );
    });

    testWidgets('golden: focus dark RTL 200% text', (tester) async {
      await pumpPage(
        tester,
        const FocusPage(),
        brightness: Brightness.dark,
        textScale: 2,
      );
      await expectLater(
        find.byType(FocusPage),
        matchesGoldenFile('goldens/garden_focus_dark_rtl_large_text.png'),
      );
    });
  });
}
