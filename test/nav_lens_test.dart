import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/l10n/fa_strings.dart';
import 'package:personal_life_os/core/navigation/mobile_nav_dock.dart';
import 'package:personal_life_os/core/navigation/nav_lens.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NavLensGeometry', () {
    // Capsule 284 wide, padding 4, 5 tabs → column 55.2.
    const capsuleWidth = 284.0;
    const padding = 4.0;
    const count = 5;

    test('column width spans the capsule', () {
      expect(
        NavLensGeometry.columnWidth(capsuleWidth, padding, count),
        moreOrLessEquals(55.2),
      );
    });

    test('centers are laid out LTR', () {
      expect(
        NavLensGeometry.centerForIndex(0, capsuleWidth, padding, count, false),
        moreOrLessEquals(31.6),
      );
      expect(
        NavLensGeometry.centerForIndex(4, capsuleWidth, padding, count, false),
        moreOrLessEquals(252.4),
      );
    });

    test('centers mirror in RTL (index 0 is rightmost)', () {
      expect(
        NavLensGeometry.centerForIndex(0, capsuleWidth, padding, count, true),
        moreOrLessEquals(252.4),
      );
      expect(
        NavLensGeometry.centerForIndex(4, capsuleWidth, padding, count, true),
        moreOrLessEquals(31.6),
      );
    });

    test('left edge follows the center', () {
      expect(
        NavLensGeometry.leftForIndex(0, capsuleWidth, padding, count, false),
        moreOrLessEquals(4.0),
      );
      expect(
        NavLensGeometry.leftForIndex(0, capsuleWidth, padding, count, true),
        moreOrLessEquals(224.8),
      );
    });

    test('slide duration scales with distance (250–300ms)', () {
      expect(
        NavLensGeometry.slideDurationForDistance(0),
        const Duration(milliseconds: 250),
      );
      expect(
        NavLensGeometry.slideDurationForDistance(1),
        const Duration(milliseconds: 250),
      );
      expect(
        NavLensGeometry.slideDurationForDistance(2),
        const Duration(milliseconds: 275),
      );
      expect(
        NavLensGeometry.slideDurationForDistance(3),
        const Duration(milliseconds: 300),
      );
      expect(
        NavLensGeometry.slideDurationForDistance(4),
        const Duration(milliseconds: 300),
      );
    });

    test('stretch only on multi-tab jumps', () {
      expect(NavLensGeometry.needsStretch(1), isFalse);
      expect(NavLensGeometry.needsStretch(2), isTrue);
      expect(NavLensGeometry.needsStretch(4), isTrue);
    });
  });

  group('NavLensController', () {
    late NavLensController controller;

    setUp(() {
      controller = NavLensController(vsync: const TestVSync());
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets('setInitial places the lens without animating', (tester) async {
      controller.setInitial(4, 59.2);
      expect(controller.left, 4);
      expect(controller.right, 59.2);
      expect(controller.isAnimating, isFalse);
    });

    testWidgets('jumpTo settles on the target', (tester) async {
      controller.setInitial(4, 59.2);
      controller.jumpTo(
        224.8,
        280,
        stretch: false,
        reducedMotion: false,
        duration: const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();
      expect(controller.left, moreOrLessEquals(224.8, epsilon: 1.0));
      expect(controller.right, moreOrLessEquals(280, epsilon: 1.0));
    });

    testWidgets('stretch delays the trailing edge', (tester) async {
      controller.setInitial(4, 59.2);
      controller.jumpTo(
        224.8,
        280,
        stretch: true,
        reducedMotion: false,
        duration: const Duration(milliseconds: 300),
      );
      // The first pump after an animation starts evaluates the
      // simulation at t≈0 (the ticker's start frame) — prime once,
      // then pump the duration to measure.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      // 50ms in: the leading (right) edge has moved, the trailing
      // (left) edge has not — its spring starts at 60ms.
      expect(controller.right, greaterThan(90));
      expect(controller.left, 4);
      // Fake time 200ms: the 60ms stagger fired, the trailing
      // spring started on the 200ms frame; one more pump lets it
      // tick (its first frame evaluates at t≈0, like the leading
      // edge above).
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 50));
      expect(controller.left, greaterThan(20));
      await tester.pumpAndSettle();
      expect(controller.left, moreOrLessEquals(224.8, epsilon: 1.0));
      expect(controller.right, moreOrLessEquals(280, epsilon: 1.0));
    });

    testWidgets('reduced motion jumps instantly, no squash', (tester) async {
      controller.setInitial(4, 59.2);
      controller.jumpTo(
        224.8,
        280,
        stretch: true,
        reducedMotion: true,
        duration: const Duration(milliseconds: 300),
      );
      expect(controller.left, 224.8);
      expect(controller.right, 280);
      expect(controller.isSquashing, isFalse);
    });

    testWidgets('replaySquash overshoots then settles', (tester) async {
      controller.setInitial(4, 59.2);
      controller.replaySquash(duration: const Duration(milliseconds: 280));
      // Prime (see the stretch test), then measure at 100ms —
      // just past the 35% peak (100/280) the squash is near 1.22.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.squashX.value, greaterThan(1.1));
      expect(controller.squashY, lessThan(0.95));
      await tester.pumpAndSettle();
      expect(controller.squashX.value, 1.0);
      expect(controller.squashY, 1.0);
    });

    testWidgets('a mid-slide retarget lands on the new target', (tester) async {
      controller.setInitial(4, 59.2);
      controller.jumpTo(
        224.8,
        280,
        stretch: true,
        reducedMotion: false,
        duration: const Duration(milliseconds: 300),
      );
      await tester.pump(const Duration(milliseconds: 50));
      controller.jumpTo(
        114.4,
        169.6,
        stretch: false,
        reducedMotion: false,
        duration: const Duration(milliseconds: 250),
      );
      await tester.pumpAndSettle();
      expect(controller.left, moreOrLessEquals(114.4, epsilon: 1.0));
      expect(controller.right, moreOrLessEquals(169.6, epsilon: 1.0));
    });
  });

  group('GardenFloatingDock widget', () {
    Future<void> pumpApp(
      WidgetTester tester, {
      Size physicalSize = const Size(1170, 2532),
      double dpr = 3.0,
    }) async {
      // Returning user: skip the first-run onboarding gate (P0-5).
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      tester.view.physicalSize = physicalSize;
      tester.view.devicePixelRatio = dpr;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(
              SettingsRepository(prefs),
            ),
            appDatabaseProvider.overrideWithValue(db),
          ],
          child: const LifeOsApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Tabs inside the Garden dock are semantic buttons; v5 dock
    /// is icon-only, labels live in semantics only.
    Finder dockTab(String label) => find.descendant(
      of: find.byType(GardenFloatingDock),
      matching: find.bySemanticsLabel(label),
    );

    testWidgets('tap switches tab; dock stays icon-only', (tester) async {
      await pumpApp(tester);
      expect(
        find.descendant(
          of: find.byType(GardenFloatingDock),
          matching: find.text('امروز'),
        ),
        findsNothing,
      );
      await tester.tap(dockTab('سلامت'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(GardenFloatingDock),
          matching: find.text('سلامت'),
        ),
        findsNothing,
      );
      expect(find.text('تغذیه'), findsWidgets);
      expect(find.text('ورزش'), findsWidgets);
    });

    testWidgets('re-pressing the active tab stays on Today', (tester) async {
      await pumpApp(tester);
      await tester.tap(dockTab('امروز'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('today-list')), findsOneWidget);
      expect(dockTab('امروز'), findsOneWidget);
    });

    testWidgets('dock fits a narrow 360dp screen without overflow', (
      tester,
    ) async {
      await pumpApp(tester, physicalSize: const Size(1080, 2400), dpr: 3.0);
      expect(tester.takeException(), isNull);
      expect(find.byType(GardenFloatingDock), findsOneWidget);
      for (final label in ['امروز', 'برنامه', 'باغ', 'سلامت', 'من']) {
        expect(dockTab(label), findsOneWidget);
      }
    });

    testWidgets('app-bar search opens a real search', (tester) async {
      // The search sheet's field, identified by its hint — Today's
      // quick-add field is also in the tree behind the sheet, so a
      // bare TextField finder matches both.
      final searchField = find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.hintText == Fa.mobileSearchHint,
      );
      await pumpApp(tester);
      expect(searchField, findsNothing);
      await tester.tap(find.byTooltip('جستجو'));
      await tester.pumpAndSettle();
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'ددلیفت');
      await tester.pumpAndSettle();
      // Real hits from the seeded exercise bank ('ددلیفت' matches
      // three variants), found by tile type.
      expect(find.byType(NavSearchHitTile), findsWidgets);

      await tester.tap(find.byType(NavSearchHitTile).first);
      await tester.pumpAndSettle();
      // The hit navigated to fitness and the search closed.
      expect(searchField, findsNothing);
      expect(find.text('ورزش'), findsWidgets);
    });

    testWidgets('dock stays visible while Today scrolls', (tester) async {
      await pumpApp(tester);
      await tester.fling(
        find.byKey(const ValueKey('today-list')),
        const Offset(0, -400),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.byType(GardenFloatingDock), findsOneWidget);
      expect(dockTab('من'), findsOneWidget);
    });

    testWidgets('desktop sidebar lens follows the active item', (tester) async {
      await pumpApp(tester, physicalSize: const Size(1280, 800), dpr: 1.0);
      final lensTop0 = tester
          .getTopLeft(find.byKey(const ValueKey('sidebar-lens')))
          .dy;
      // Capture the sidebar label's center BEFORE tapping — after
      // navigation the page title adds a second 'وظایف' text.
      final tasksLabelCenter = tester.getCenter(find.text('وظایف'));
      await tester.tap(find.text('وظایف'));
      await tester.pumpAndSettle();
      final lensTop1 = tester
          .getTopLeft(find.byKey(const ValueKey('sidebar-lens')))
          .dy;
      expect((lensTop1 - lensTop0).abs(), greaterThan(10));
      // The lens is centered on the active row.
      final lensCenter = tester.getCenter(
        find.byKey(const ValueKey('sidebar-lens')),
      );
      expect((lensCenter.dy - tasksLabelCenter.dy).abs(), lessThan(10));
      // The settings item lives below the divider — the lens
      // follows it there too.
      await tester.tap(find.text('تنظیمات'));
      await tester.pumpAndSettle();
      final lensTop2 = tester
          .getTopLeft(find.byKey(const ValueKey('sidebar-lens')))
          .dy;
      expect((lensTop2 - lensTop1).abs(), greaterThan(10));
    });
  });
}
