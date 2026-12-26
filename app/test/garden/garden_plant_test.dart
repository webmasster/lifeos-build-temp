import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_plant.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';

/// Plant stage / thirsty mapping (exact thresholds) and the
/// PlantGrowth widget contract: asset fallback, semantics,
/// reduce motion.
void main() {
  group('plantStageForTotalCheckIns', () {
    test('exact thresholds: 0-2 seed, 3-6 sprout, 7-13 sapling, '
        '14-29 growing, 30+ blooming', () {
      expect(plantStageForTotalCheckIns(0), PlantStage.seed);
      expect(plantStageForTotalCheckIns(2), PlantStage.seed);
      expect(plantStageForTotalCheckIns(3), PlantStage.sprout);
      expect(plantStageForTotalCheckIns(6), PlantStage.sprout);
      expect(plantStageForTotalCheckIns(7), PlantStage.sapling);
      expect(plantStageForTotalCheckIns(13), PlantStage.sapling);
      expect(plantStageForTotalCheckIns(14), PlantStage.growing);
      expect(plantStageForTotalCheckIns(29), PlantStage.growing);
      expect(plantStageForTotalCheckIns(30), PlantStage.blooming);
      expect(plantStageForTotalCheckIns(365), PlantStage.blooming);
    });

    test('asset paths follow the DESIGN_SYSTEM naming', () {
      expect(
        PlantStage.seed.assetPath,
        'assets/images/garden/plant_stage_1.webp',
      );
      expect(
        PlantStage.blooming.assetPath,
        'assets/images/garden/plant_stage_5.webp',
      );
      expect(
        gardenPlantThirstyAsset,
        'assets/images/garden/plant_thirsty.webp',
      );
      expect(gardenEmptyPotAsset, 'assets/images/garden/empty_pot.webp');
    });
  });

  group('resolvePlantState thirsty rule', () {
    final now = DateTime(2026, 12, 12, 10);
    final today = dayEpoch(now);
    final longAgo = now.subtract(const Duration(days: 90));

    PlantState resolve(Set<int> days, {int target = 7, DateTime? createdAt}) =>
        resolvePlantState(
          checkedDays: days,
          targetPerWeek: target,
          createdAt: createdAt ?? longAgo,
          now: now,
        );

    test('daily habit: thirsty only from the third day without '
        'a check-in (two full missed days)', () {
      expect(resolve({today}).thirsty, isFalse);
      expect(resolve({today - 1}).thirsty, isFalse);
      expect(resolve({today - 2}).thirsty, isFalse);
      expect(resolve({today - 3}).thirsty, isTrue);
      expect(resolve({today - 30}).thirsty, isTrue);
    });

    test('target-aware grace: 3/week thirsty from day 5, '
        '1/week from day 9', () {
      expect(resolve({today - 4}, target: 3).thirsty, isFalse);
      expect(resolve({today - 5}, target: 3).thirsty, isTrue);
      expect(resolve({today - 8}, target: 1).thirsty, isFalse);
      expect(resolve({today - 9}, target: 1).thirsty, isTrue);
    });

    test('a brand-new seed is never thirsty on arrival', () {
      final state = resolve({}, createdAt: now);
      expect(state.stage, PlantStage.seed);
      expect(state.thirsty, isFalse);
      expect(state.totalCheckIns, 0);
      expect(state.checkInsToNextStage, 3);
    });

    test('never checked in: thirst counts from creation', () {
      expect(
        resolve({}, createdAt: now.subtract(const Duration(days: 2))).thirsty,
        isFalse,
      );
      expect(
        resolve({}, createdAt: now.subtract(const Duration(days: 3))).thirsty,
        isTrue,
      );
    });

    test('stage never regresses when thirsty', () {
      final days = {for (var i = 10; i < 40; i++) today - i};
      final state = resolve(days);
      expect(state.totalCheckIns, 30);
      expect(state.stage, PlantStage.blooming);
      expect(state.thirsty, isTrue);
      expect(state.checkInsToNextStage, isNull);
      expect(state.daysSinceLastCheckIn, 10);
    });

    test('check-ins to next stage counts down to the threshold', () {
      final days = {today, today - 1, today - 2, today - 3, today - 4};
      final state = resolve(days);
      expect(state.stage, PlantStage.sprout);
      expect(state.checkInsToNextStage, 2);
      expect(state.thirsty, isFalse);
    });
  });

  group('PlantGrowth widget', () {
    Widget harness(Widget child, {bool reduceMotion = false}) {
      final tokens = GardenTokens.dark();
      return MaterialApp(
        locale: const Locale('fa', 'IR'),
        supportedLocales: const [Locale('fa', 'IR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          fontFamily: tokens.bodyFontFamily,
          extensions: [tokens],
        ),
        home: GardenEffectsScope(
          reduceMotion: reduceMotion,
          performanceMode: PerformanceMode.on,
          particlesEnabled: false,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: Center(child: child)),
          ),
        ),
      );
    }

    testWidgets('missing asset falls back to the painted plant, '
        'with a stage semantic label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(const PlantGrowth(stage: PlantStage.sapling, size: 120)),
      );
      await tester.pump();
      // The stage asset is not declared yet in this step; the
      // fallback painter must be on screen, never a broken image.
      expect(find.byType(CustomPaint), findsWidgets);
      expect(find.bySemanticsLabel('نهال'), findsOneWidget);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('thirsty label is gentle, never wilting/death copy', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const PlantGrowth(
            stage: PlantStage.growing,
            thirsty: true,
            size: 120,
          ),
        ),
      );
      await tester.pump();
      expect(
        find.bySemanticsLabel('گیاه در حال رشد، تشنه است و منتظر یک جرعه آب'),
        findsOneWidget,
      );
    });

    testWidgets('stage change cross-fades; reduce motion swaps '
        'instantly', (tester) async {
      await tester.pumpWidget(
        harness(const PlantGrowth(stage: PlantStage.seed, size: 120)),
      );
      await tester.pumpWidget(
        harness(const PlantGrowth(stage: PlantStage.sprout, size: 120)),
      );
      // Mid-transition both plants may exist; after settling only
      // the new stage remains.
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('جوانه'), findsOneWidget);
      expect(find.bySemanticsLabel('دانه'), findsNothing);

      await tester.pumpWidget(
        harness(
          const PlantGrowth(stage: PlantStage.seed, size: 120),
          reduceMotion: true,
        ),
      );
      await tester.pumpWidget(
        harness(
          const PlantGrowth(stage: PlantStage.blooming, size: 120),
          reduceMotion: true,
        ),
      );
      await tester.pump();
      expect(find.bySemanticsLabel('گل‌داده'), findsOneWidget);
      expect(find.bySemanticsLabel('دانه'), findsNothing);
    });

    testWidgets('watering flip plays without error, and is a '
        'no-op under reduce motion', (tester) async {
      await tester.pumpWidget(
        harness(const PlantGrowth(stage: PlantStage.sapling, size: 120)),
      );
      await tester.pumpWidget(
        harness(
          const PlantGrowth(
            stage: PlantStage.sapling,
            size: 120,
            watering: true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        harness(
          const PlantGrowth(
            stage: PlantStage.sapling,
            size: 120,
            watering: true,
          ),
          reduceMotion: true,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders at 200% text scale without overflow', (tester) async {
      final tokens = GardenTokens.light();
      await tester.pumpWidget(
        MaterialApp(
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
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: const Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: Center(
                  child: PlantGrowth(stage: PlantStage.blooming, size: 96),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
