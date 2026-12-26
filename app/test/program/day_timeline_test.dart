import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart'
    show GardenChip;
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/features/focus/focus_repository.dart';
import 'package:personal_life_os/features/habits/habit_repository.dart';
import 'package:personal_life_os/features/tasks/day_timeline.dart';
import 'package:personal_life_os/features/tasks/task_models.dart';

/// Day timeline (Structured pattern): real timed blocks at real
/// positions, «بدون ساعت» for untimed work, now-line, calm-gap
/// quick-add, empty day, and 200% text without overflow.
void main() {
  final now = DateTime(2026, 12, 12, 14, 30);

  TaskItem task({
    required String id,
    required String title,
    DateTime? dueAt,
    int? estimatedMinutes,
    bool completed = false,
    int priority = 1,
  }) {
    return TaskItem(
      id: id,
      title: title,
      dueAt: dueAt,
      estimatedMinutes: estimatedMinutes,
      completed: completed,
      priority: priority,
      createdAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 1),
    );
  }

  DayTimelineData sampleData() {
    return buildDayTimeline(
      now: now,
      tasks: [
        task(
          id: 'morning',
          title: 'جلسهٔ کاری',
          dueAt: DateTime(2026, 12, 12, 9),
          estimatedMinutes: 60,
        ),
        task(
          id: 'evening',
          title: 'پیاده‌روی',
          dueAt: DateTime(2026, 12, 12, 16),
          completed: true,
        ),
        task(id: 'undated', title: 'خرید کتاب'),
        task(
          id: 'overdue',
          title: 'تماس عقب‌افتاده',
          dueAt: DateTime(2026, 12, 11, 10),
        ),
        task(
          id: 'tomorrow',
          title: 'کار فردا',
          dueAt: DateTime(2026, 12, 13, 9),
        ),
      ],
      focusSessions: [
        FocusSession(
          id: 'f1',
          type: 'focus',
          taskTitleSnapshot: 'نوشتن گزارش',
          phase: 'focus',
          startedAt: DateTime(2026, 12, 12, 10),
          endedAt: DateTime(2026, 12, 12, 10, 25),
          plannedMinutes: 25,
          realMinutes: 25,
          status: 'complete',
          distractions: 0,
          createdAt: DateTime(2026, 12, 12, 10),
        ),
        // A break is not a day block.
        FocusSession(
          id: 'b1',
          type: 'break',
          phase: 'shortBreak',
          startedAt: DateTime(2026, 12, 12, 10, 25),
          endedAt: DateTime(2026, 12, 12, 10, 30),
          plannedMinutes: 5,
          realMinutes: 5,
          status: 'complete',
          distractions: 0,
          createdAt: DateTime(2026, 12, 12, 10, 25),
        ),
      ],
      habits: [
        HabitProgress(
          habit: HabitItem(
            id: 'h1',
            title: 'آب خوردن',
            reminderMinutes: 8 * 60,
            createdAt: DateTime(2026, 11, 1),
            updatedAt: DateTime(2026, 11, 1),
          ),
          checkedDays: const {},
          todayDone: true,
          streak: 3,
          weekDone: 3,
        ),
        // No reminder: no block, never an invented time.
        HabitProgress(
          habit: HabitItem(
            id: 'h2',
            title: 'مطالعه',
            createdAt: DateTime(2026, 11, 1),
            updatedAt: DateTime(2026, 11, 1),
          ),
          checkedDays: const {},
          todayDone: false,
          streak: 0,
          weekDone: 0,
        ),
      ],
    );
  }

  group('buildDayTimeline', () {
    test('timed blocks come from real times, untimed listed apart', () {
      final data = sampleData();
      expect(
        data.blocks.map((b) => b.id),
        ['habit:h1', 'task:morning', 'focus:f1', 'task:evening'],
      );
      final morning = data.blocks[1];
      expect(morning.startMinutes, 9 * 60);
      expect(morning.endMinutes, 10 * 60);
      // No estimate: the documented 30-minute default, labelled.
      final evening = data.blocks[3];
      expect(evening.endMinutes - evening.startMinutes, 30);
      expect(evening.subtitle, contains('برآورد پیش‌فرض'));
      expect(evening.completed, isTrue);
      // Undated + overdue are untimed; tomorrow's task is absent.
      expect(data.untimedTasks.map((t) => t.id), ['undated', 'overdue']);
      // Wake/sleep window covers now and every block.
      expect(data.rangeStartMinutes, 7 * 60);
      expect(data.rangeEndMinutes, 23 * 60);
    });

    test('free gaps and quick-add rounding', () {
      final data = sampleData();
      final midday = data.gaps.firstWhere(
        (g) => g.startMinutes == 10 * 60 + 25,
      );
      expect(midday.endMinutes, 16 * 60);
      // Rounded up to the next half hour.
      expect(midday.quickAddMinutes, 10 * 60 + 30);
      expect(
        data.gaps.every((g) => g.durationMinutes >= timelineMinGapMinutes),
        isTrue,
      );
    });

    test('empty day has no blocks but a real window and gaps', () {
      final data = buildDayTimeline(
        tasks: const [],
        focusSessions: const [],
        habits: const [],
        now: now,
      );
      expect(data.isEmptyDay, isTrue);
      expect(data.gaps, isNotEmpty);
      expect(data.rangeStartMinutes, lessThanOrEqualTo(14 * 60 + 30));
      expect(data.rangeEndMinutes, greaterThan(14 * 60 + 30));
    });

    test('overlapping blocks get separate lanes', () {
      DayTimelineBlock block(String id, int start, int end) =>
          DayTimelineBlock(
            id: id,
            kind: TimelineBlockKind.task,
            title: id,
            subtitle: '',
            startMinutes: start,
            endMinutes: end,
            completed: false,
          );
      final placements = layoutTimelineBlocks([
        block('a', 540, 600),
        block('b', 570, 630),
        block('c', 660, 690),
      ]);
      final byId = {for (final p in placements) p.block.id: p};
      expect(byId['a']!.lanes, 2);
      expect(byId['b']!.lane, isNot(byId['a']!.lane));
      expect(byId['c']!.lanes, 1);
    });
  });

  group('DayTimelineView', () {
    Future<void> pumpTimeline(
      WidgetTester tester,
      DayTimelineData data, {
      bool dark = false,
      double textScale = 1,
      ValueChanged<DayTimelineBlock>? onBlockTap,
      ValueChanged<int>? onQuickAdd,
    }) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        // DayTimelineView is a Consumer (localized strings).
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('fa', 'IR'),
            supportedLocales: const [Locale('fa', 'IR')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: dark ? AppTheme.dark : AppTheme.light,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: DayTimelineView(
                      data: data,
                      now: now,
                      onBlockTap: onBlockTap ?? (_) {},
                      onUntimedTap: (_) {},
                      onQuickAdd: onQuickAdd ?? (_) {},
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
    }

    testWidgets('blocks render at their real positions, now-line shown', (
      tester,
    ) async {
      DayTimelineBlock? tapped;
      int? quickAdd;
      await pumpTimeline(
        tester,
        sampleData(),
        onBlockTap: (b) => tapped = b,
        onQuickAdd: (m) => quickAdd = m,
      );

      expect(find.text('بدون ساعت'), findsOneWidget);
      expect(find.text('خرید کتاب'), findsOneWidget);
      expect(find.byKey(const ValueKey('timeline-now-line')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('الان ساعت')), findsOneWidget);
      // Persian numerals on the axis.
      expect(find.text('۰۹:۰۰'), findsOneWidget);

      final morningTop = tester
          .getTopLeft(find.byKey(const ValueKey('timeline-block-task:morning')))
          .dy;
      final eveningTop = tester
          .getTopLeft(find.byKey(const ValueKey('timeline-block-task:evening')))
          .dy;
      // 09:00 -> 16:00 is 7 hours at 56dp per hour.
      expect(eveningTop - morningTop, closeTo(7 * 56, 1));

      await tester.tap(
        find.byKey(const ValueKey('timeline-block-task:morning')),
      );
      expect(tapped?.id, 'task:morning');

      // Calm-gap quick-add prefills the rounded gap time (10:30).
      await tester.tap(find.byKey(const ValueKey('timeline-gap-625')));
      expect(quickAdd, 10 * 60 + 30);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty day state is calm and still quick-addable', (
      tester,
    ) async {
      final data = buildDayTimeline(
        tasks: const [],
        focusSessions: const [],
        habits: const [],
        now: now,
      );
      int? quickAdd;
      await pumpTimeline(tester, data, onQuickAdd: (m) => quickAdd = m);
      expect(find.textContaining('امروزت خلوته'), findsOneWidget);
      // v5 compact empty state: no ruled canvas / now-line, just
      // quick-add hour chips that prefill the chosen hour.
      expect(find.byKey(const ValueKey('timeline-now-line')), findsNothing);
      final chip = find.byType(GardenChip).first;
      expect(chip, findsOneWidget);
      await tester.tap(chip);
      expect(quickAdd, isNotNull);
      expect(quickAdd! % 60, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark mode at 200% text does not overflow', (tester) async {
      await pumpTimeline(tester, sampleData(), dark: true, textScale: 2);
      expect(find.text('جلسهٔ کاری'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
