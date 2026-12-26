import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/features/coach/garden_presentation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Step 4b (سلامت + من) presentation helpers: Saturday-first weeks,
/// honest relative chart fractions, and the real mood-history reader
/// behind the coach weekly report. No fabricated data anywhere:
/// empty input must stay empty.
void main() {
  group('Saturday-first week', () {
    // 2026-12-12 is a Saturday, 2026-12-18 the Friday of that week.
    test('week index runs Saturday 0 to Friday 6', () {
      expect(gardenWeekIndex(DateTime(2026, 12, 12)), 0);
      expect(gardenWeekIndex(DateTime(2026, 12, 13)), 1);
      expect(gardenWeekIndex(DateTime(2026, 12, 14)), 2);
      expect(gardenWeekIndex(DateTime(2026, 12, 18)), 6);
    });

    test('week start is the Saturday at local midnight', () {
      expect(
        gardenWeekStartSaturday(DateTime(2026, 12, 14, 15, 30)),
        DateTime(2026, 12, 12),
      );
      expect(
        gardenWeekStartSaturday(DateTime(2026, 12, 12, 23, 59)),
        DateTime(2026, 12, 12),
      );
      expect(
        gardenWeekStartSaturday(DateTime(2026, 12, 18)),
        DateTime(2026, 12, 12),
      );
    });

    test('labels are Saturday-first Persian week days', () {
      expect(gardenWeekLabels.length, 7);
      expect(gardenWeekLabels.first, 'شنبه');
      expect(gardenWeekLabels.last, 'جمعه');
    });
  });

  group('gardenRelativeFractions', () {
    test('normalizes to the busiest entry', () {
      expect(gardenRelativeFractions([2, 4, 1]), [0.5, 1.0, 0.25]);
    });

    test('all-zero stays all-zero, never a fabricated shape', () {
      expect(gardenRelativeFractions([0, 0, 0]), [0.0, 0.0, 0.0]);
      expect(gardenRelativeFractions(const []), isEmpty);
    });

    test('single entry is full height', () {
      expect(gardenRelativeFractions([3]), [1.0]);
    });
  });

  group('gardenFaNum', () {
    test('Persian digits, one decimal for fractions', () {
      expect(gardenFaNum(12), '۱۲');
      expect(gardenFaNum(62.5), '۶۲٫۵');
      expect(gardenFaNum(0), '۰');
    });
  });

  group('mood history counting', () {
    test('counts known moods, ignores null and unknown values', () {
      final history = countGardenMoods([
        'sun',
        'sun',
        'leaf',
        null,
        'bogus',
        'rain',
      ], days: 28);
      expect(history.total, 4);
      expect(history.counts[GardenMood.sun], 2);
      expect(history.counts[GardenMood.leaf], 1);
      expect(history.counts[GardenMood.cloud], 0);
      expect(history.dominant, GardenMood.sun);
      expect(history.hasEnoughData, isTrue);
    });

    test('fewer than three check-ins is not a distribution', () {
      expect(countGardenMoods(const [], days: 28).hasEnoughData, isFalse);
      expect(
        countGardenMoods(['sun', 'leaf'], days: 28).hasEnoughData,
        isFalse,
      );
      expect(
        countGardenMoods(['sun', 'leaf', 'cloud'], days: 28).hasEnoughData,
        isTrue,
      );
      expect(countGardenMoods(const [], days: 28).dominant, isNull);
    });

    test(
      'reads per-day SharedPreferences keys inside the window only',
      () async {
        SharedPreferences.setMockInitialValues({
          'garden_mood_2026-12-12': 'sun',
          'garden_mood_2026-12-11': 'leaf',
          'garden_mood_2026-12-10': 'sun',
          // Outside a 3-day window ending 2026-12-12: must not count.
          'garden_mood_2026-12-01': 'storm',
        });
        final history = await loadGardenMoodHistory(
          days: 3,
          now: DateTime(2026, 12, 12, 10),
        );
        expect(history.days, 3);
        expect(history.total, 3);
        expect(history.counts[GardenMood.sun], 2);
        expect(history.counts[GardenMood.storm], 0);
      },
    );

    test('empty store yields an honest empty history', () async {
      SharedPreferences.setMockInitialValues({});
      final history = await loadGardenMoodHistory(now: DateTime(2026, 12, 12));
      expect(history.total, 0);
      expect(history.hasEnoughData, isFalse);
    });
  });

  group('GardenHeroImage', () {
    testWidgets('missing asset falls back and keeps its semantic label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final tokens = GardenTokens.light();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(useMaterial3: true, extensions: [tokens]),
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: GardenHeroImage(
                assetPath: 'assets/images/garden/hero_missing.webp',
                semanticLabel: 'رودخانهٔ باغ',
                motif: GardenHeroMotif.river,
              ),
            ),
          ),
        ),
      );
      // Let the asset load fail so errorBuilder swaps in the fallback.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel('رودخانهٔ باغ'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      handle.dispose();
    });
  });
}
