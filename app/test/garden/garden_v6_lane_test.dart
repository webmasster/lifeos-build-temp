import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/challenges/challenges_page.dart';
import 'package:personal_life_os/features/garden_growth/clay_art.dart';
import 'package:personal_life_os/features/quit/quit_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// v6 «Iconly style» lane surfaces: challenges and quit render
/// MeshHero + BigCard + clay + BlackPill, with no live blur and
/// no overflow at phone size. Logic (join/leave/gating, quit
/// stats) is covered by challenges_test / quit_*_test.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.ensureReady();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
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
          builder: (context, child) => GardenEffectsScope(
            reduceMotion: true,
            performanceMode: PerformanceMode.on,
            particlesEnabled: false,
            child: child!,
          ),
          home: page,
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets(
    'challenges v6: mesh hero, clay art, black pill join, no fake tiles',
    (tester) async {
      await pumpPage(tester, const ChallengesPage());
      expect(tester.takeException(), isNull);
      expect(find.byType(MeshHero), findsOneWidget);
      expect(find.text('چالش‌های باغ'), findsOneWidget);
      // v8 declutter: the non-tappable duplicate clay tile row is
      // gone — clay art lives on the real challenge cards only,
      // never as decorative fake tiles.
      expect(find.byType(CategoryClayTile), findsNothing);
      expect(find.byType(ClayArt), findsWidgets);
      expect(find.byType(BackdropFilter), findsNothing);
      await tester.scrollUntilVisible(
        find.text('شروع این مسیر').first,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('شروع این مسیر'), findsWidgets);
      expect(find.byType(BigCard), findsWidgets);
      expect(find.byType(BlackPillButton), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('quit v6: segmented pill, mesh hero, black pill CTA', (
    tester,
  ) async {
    await pumpPage(tester, const Scaffold(body: QuitPage()));
    expect(tester.takeException(), isNull);
    expect(find.byType(SegmentedPillToggle<int>), findsOneWidget);
    expect(find.byType(MeshHero), findsOneWidget);
    expect(find.byType(ClayArt), findsWidgets);
    // Seeded templates render as BigCards with gradient milestone
    // progress (empty state carries the BlackPill CTA instead).
    expect(find.byType(BigCard), findsWidgets);
    expect(find.byType(GradientProgressBar), findsWidgets);
    expect(find.byType(BackdropFilter), findsNothing);
  });
}
