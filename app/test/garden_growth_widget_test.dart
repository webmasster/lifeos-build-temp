import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/garden_growth/garden_growth_repository.dart';
import 'package:personal_life_os/features/garden_growth/garden_growth_widgets.dart';
import 'package:personal_life_os/features/garden_growth/garden_xp.dart';

/// Records seen-badge writes instead of touching the database.
class _FakeGrowthRepository extends GardenGrowthRepository {
  _FakeGrowthRepository(super.db);

  final List<Set<String>> savedSeen = [];

  @override
  Future<void> saveSeenBadgeIds(Set<String> ids) async {
    savedSeen.add({...ids});
  }
}

GardenGrowthState _state({
  required GardenGrowthStats stats,
  required Set<String>? seen,
}) => GardenGrowthState(
  stats: stats,
  level: resolveGardenLevel(stats.totalXp),
  badges: resolveGardenBadges(stats),
  seenBadgeIds: seen,
);

Widget _harness(
  _FakeGrowthRepository repo,
  GardenGrowthState state, {
  bool strip = false,
}) {
  final tokens = GardenTokens.light();
  return ProviderScope(
    overrides: [
      gardenGrowthRepositoryProvider.overrideWithValue(repo),
      gardenGrowthProvider.overrideWith((ref) async => state),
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
        brightness: Brightness.light,
        fontFamily: tokens.bodyFontFamily,
        extensions: [tokens],
      ),
      home: GardenEffectsScope(
        reduceMotion: true,
        performanceMode: PerformanceMode.on,
        particlesEnabled: false,
        child: Scaffold(
          body: ListView(
            children: [
              if (strip)
                const GardenLevelTodayStrip()
              else
                const GardenLevelProfileSection(),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  void phoneSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('profile section shows level, XP breakdown and badge grid; '
      'a newly earned badge celebrates once and is marked seen', (
    tester,
  ) async {
    phoneSurface(tester);
    final repo = _FakeGrowthRepository(db);
    // 7 watering days: first seed + هفتهٔ سبز earned, unseen.
    final state = _state(
      stats: const GardenGrowthStats(habitCount: 1, wateringDays: 7),
      seen: const {},
    );
    await tester.pumpWidget(_harness(repo, state));
    await tester.pumpAndSettle();

    // Celebration moment for the most advanced unseen badge.
    expect(find.text('نشان تازه گرفتی!'), findsOneWidget);
    expect(find.textContaining('هفتهٔ سبز'), findsWidgets);
    expect(repo.savedSeen, hasLength(1));
    expect(
      repo.savedSeen.single,
      containsAll([GardenBadgeId.firstSeed, GardenBadgeId.watering7]),
    );

    await tester.tap(find.text('چه خوب!'));
    await tester.pumpAndSettle();
    expect(find.text('نشان تازه گرفتی!'), findsNothing);

    // Level card (v6: quiet label, stage name, bold XP number +
    // quiet unit): 70 XP, still دانه, 30 to جوانه (Persian digits).
    expect(find.text('سطح باغ تو'), findsOneWidget);
    expect(find.text('دانه'), findsOneWidget);
    expect(find.text('۷۰'), findsOneWidget);
    expect(find.textContaining('امتیاز رشد'), findsWidgets);
    expect(find.textContaining('۳۰ امتیاز تا جوانه'), findsOneWidget);
    // Transparent XP breakdown.
    expect(find.textContaining('آبیاری عادت‌ها: ۷'), findsOneWidget);
    // Badge grid: earned + locked with progress.
    expect(find.text('نشان‌های باغ'), findsOneWidget);
    expect(find.text('اولین دانه'), findsOneWidget);
    expect(find.text('گرفته شد'), findsWidgets);
    expect(find.text('باغبان صبور'), findsOneWidget);
    expect(find.text('۷ از ۱۰۰'), findsOneWidget);
  });

  testWidgets('already-seen badges do not celebrate again', (tester) async {
    phoneSurface(tester);
    final repo = _FakeGrowthRepository(db);
    final state = _state(
      stats: const GardenGrowthStats(habitCount: 1, wateringDays: 7),
      seen: const {GardenBadgeId.firstSeed, GardenBadgeId.watering7},
    );
    await tester.pumpWidget(_harness(repo, state));
    await tester.pumpAndSettle();
    expect(find.text('نشان تازه گرفتی!'), findsNothing);
    expect(repo.savedSeen, isEmpty);
  });

  testWidgets('today strip is subtle: stage, level, next-stage progress', (
    tester,
  ) async {
    phoneSurface(tester);
    final repo = _FakeGrowthRepository(db);
    // 10 waterings (100) + 5 tasks (50) + 25 focus = 175 XP: جوانه.
    final state = _state(
      stats: const GardenGrowthStats(
        habitCount: 2,
        wateringDays: 10,
        completedTasks: 5,
        focusSessions: 1,
        focusMinutes: 25,
      ),
      seen: const {},
    );
    await tester.pumpWidget(_harness(repo, state, strip: true));
    await tester.pumpAndSettle();
    expect(find.textContaining('باغ تو: جوانه'), findsOneWidget);
    expect(find.textContaining('سطح ۲'), findsOneWidget);
    expect(find.textContaining('۱۲۵ امتیاز تا نهال'), findsOneWidget);
    // v6 gradient progress (was LinearProgressIndicator).
    expect(find.byType(GradientProgressBar), findsOneWidget);
    expect(find.byType(BigCard), findsOneWidget);
  });
}
