import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/billing/entitlement_controller.dart';
import 'package:personal_life_os/core/billing/license_cache.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/coach/mood_insights.dart';
import 'package:personal_life_os/features/focus/focus_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../billing/fake_billing_repository.dart';

/// Mood insights (Daylio pattern): aggregation math, honest
/// thresholds, empty data, and the free-history / premium-depth
/// split. No causal claims anywhere in the copy.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Ten consecutive mood days ending 2026-12-12.
  Map<int, GardenMood> moodDays(List<GardenMood> moods) {
    final end = DateTime(2026, 12, 12);
    return {
      for (var i = 0; i < moods.length; i++)
        dayEpoch(DateTime(end.year, end.month, end.day - i)): moods[i],
    };
  }

  group('computeMoodInsights', () {
    test('habit comparison math with sample counts', () {
      // Days 0-4 (most recent): sun/leaf (5,4,5,4,5) with the
      // habit done; days 5-9: rain/cloud (2,3,2,3,2) without.
      final mood = moodDays([
        GardenMood.sun,
        GardenMood.leaf,
        GardenMood.sun,
        GardenMood.leaf,
        GardenMood.sun,
        GardenMood.rain,
        GardenMood.cloud,
        GardenMood.rain,
        GardenMood.cloud,
        GardenMood.rain,
      ]);
      final doneDays = mood.keys.take(5).toSet();
      final insights = computeMoodInsights(
        moodByDay: mood,
        habits: [
          (title: 'ورزش', checkedDays: doneDays, createdDayEpoch: null),
        ],
        focusMinutesByDay: const {},
      );
      expect(insights.totalCheckIns, 10);
      expect(insights.averageScore, closeTo(3.5, 0.001));
      final habit = insights.comparisons.firstWhere(
        (c) => c.id == 'habit:ورزش',
      );
      expect(habit.countA, 5);
      expect(habit.countB, 5);
      expect(habit.averageA, closeTo(4.6, 0.001));
      expect(habit.averageB, closeTo(2.4, 0.001));
      expect(habit.difference, closeTo(2.2, 0.001));
      expect(habit.isSufficient, isTrue);
      // Focus: no focus days at all -> group A empty, insufficient.
      final focus = insights.comparisons.firstWhere((c) => c.id == 'focus');
      expect(focus.countA, 0);
      expect(focus.averageA, isNull);
      expect(focus.isSufficient, isFalse);
    });

    test('below 7 check-ins nothing is sufficient', () {
      final mood = moodDays([
        GardenMood.sun,
        GardenMood.sun,
        GardenMood.sun,
        GardenMood.rain,
        GardenMood.rain,
        GardenMood.rain,
      ]);
      final insights = computeMoodInsights(
        moodByDay: mood,
        habits: [
          (
            title: 'ورزش',
            checkedDays: mood.keys.take(3).toSet(),
            createdDayEpoch: null,
          ),
        ],
        focusMinutesByDay: {for (final day in mood.keys.take(3)) day: 30},
      );
      expect(insights.hasEnoughCheckIns, isFalse);
      expect(insights.sufficient, isEmpty);
    });

    test('a group under 3 days is insufficient even with many check-ins', () {
      final mood = moodDays(List.filled(12, GardenMood.leaf));
      final insights = computeMoodInsights(
        moodByDay: mood,
        habits: [
          (
            title: 'ورزش',
            checkedDays: mood.keys.take(2).toSet(),
            createdDayEpoch: null,
          ),
        ],
        focusMinutesByDay: const {},
      );
      final habit = insights.comparisons.firstWhere(
        (c) => c.id == 'habit:ورزش',
      );
      expect(habit.countA, 2);
      expect(habit.isSufficient, isFalse);
    });

    test('days before a habit existed are not counted against it', () {
      final mood = moodDays(List.filled(10, GardenMood.cloud));
      final sortedDays = mood.keys.toList()..sort();
      // Habit created 4 days ago, done on 2 of those days.
      final created = sortedDays[6];
      final insights = computeMoodInsights(
        moodByDay: mood,
        habits: [
          (
            title: 'تازه',
            checkedDays: {sortedDays[8], sortedDays[9]},
            createdDayEpoch: created,
          ),
        ],
        focusMinutesByDay: const {},
      );
      final habit = insights.comparisons.firstWhere(
        (c) => c.id == 'habit:تازه',
      );
      expect(habit.countA, 2);
      // Only the 4 days since creation are in the universe.
      expect(habit.countA + habit.countB, 4);
    });

    test('focus day threshold partitions at 15 minutes', () {
      final mood = moodDays(List.filled(8, GardenMood.leaf));
      final days = mood.keys.toList();
      final insights = computeMoodInsights(
        moodByDay: mood,
        habits: const [],
        focusMinutesByDay: {
          days[0]: 15, // exactly the threshold: focus day
          days[1]: 14, // below: not a focus day
          days[2]: 60,
          days[3]: 25,
        },
      );
      final focus = insights.comparisons.single;
      expect(focus.countA, 3);
      expect(focus.countB, 5);
      expect(focus.isSufficient, isTrue);
    });

    test('empty data: no average, no sufficient comparison', () {
      final insights = computeMoodInsights(
        moodByDay: const {},
        habits: const [],
        focusMinutesByDay: const {},
      );
      expect(insights.totalCheckIns, 0);
      expect(insights.averageScore, isNull);
      expect(insights.sufficient, isEmpty);
    });

    test('focus minutes come only from finished focus/flow sessions', () {
      FocusSession session({
        required String type,
        required String status,
        required int realMinutes,
        required DateTime startedAt,
      }) {
        return FocusSession(
          id: '$type-$status-$realMinutes',
          type: type,
          phase: 'focus',
          startedAt: startedAt,
          plannedMinutes: 25,
          realMinutes: realMinutes,
          status: status,
          distractions: 0,
          createdAt: startedAt,
        );
      }

      final day = DateTime(2026, 12, 10, 9);
      final byDay = focusMinutesByDayFromSessions([
        session(
          type: 'focus',
          status: 'complete',
          realMinutes: 25,
          startedAt: day,
        ),
        session(
          type: 'flow',
          status: 'partial',
          realMinutes: 10,
          startedAt: day,
        ),
        session(
          type: 'break',
          status: 'complete',
          realMinutes: 5,
          startedAt: day,
        ),
        session(
          type: 'focus',
          status: 'skipped',
          realMinutes: 25,
          startedAt: day,
        ),
      ]);
      expect(byDay, {dayEpoch(day): 35});
    });
  });

  group('loadMoodByDay', () {
    test('reads per-day check-ins, ignores unknown values', () async {
      SharedPreferences.setMockInitialValues({
        'garden_mood_2026-12-12': 'sun',
        'garden_mood_2026-12-11': 'rain',
        'garden_mood_2026-12-10': 'not-a-mood',
      });
      final byDay = await loadMoodByDay(now: DateTime(2026, 12, 12));
      expect(byDay[dayEpoch(DateTime(2026, 12, 12))], GardenMood.sun);
      expect(byDay[dayEpoch(DateTime(2026, 12, 11))], GardenMood.rain);
      expect(byDay.length, 2);
    });
  });

  group('MoodInsightsSection', () {
    late AppDatabase db;
    late SettingsRepository settingsRepo;

    setUp(() async {
      final prefs = await SharedPreferences.getInstance();
      settingsRepo = SettingsRepository(prefs);
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.ensureReady();
    });

    tearDown(() async {
      await db.close();
    });

    Future<void> pumpSection(
      WidgetTester tester, {
      bool depthGated = true,
    }) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(settingsRepo),
            appDatabaseProvider.overrideWithValue(db),
            licenseStoreProvider.overrideWithValue(InMemoryLicenseStore()),
            billingRepositoryProvider.overrideWithValue(
              FakeBillingRepository(),
            ),
            initialLicenseRecordProvider.overrideWithValue(
              const LicenseRecord(epochChecked: true),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: MoodInsightsSection(depthGated: depthGated),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('free user: basic history visible, depth locked', (
      tester,
    ) async {
      final today = DateTime.now();
      String key(DateTime d) =>
          'garden_mood_${d.year}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
      SharedPreferences.setMockInitialValues({
        key(today): 'sun',
        key(today.subtract(const Duration(days: 1))): 'leaf',
      });
      await pumpSection(tester);
      // Free basic history.
      expect(find.text('حال‌وهوای تو'), findsOneWidget);
      expect(find.textContaining('چک‌این حال ثبت کردی'), findsOneWidget);
      // Premium depth is the respectful locked card, not fake data.
      expect(find.text('مربی عمیق‌تر باغ'), findsOneWidget);
      expect(find.textContaining('داده کافی نیست'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ungated with too few check-ins: insufficient state', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await pumpSection(tester, depthGated: false);
      expect(find.textContaining('داده کافی نیست'), findsOneWidget);
      expect(find.textContaining('هنوز چک‌این حالی ثبت نکردی'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
