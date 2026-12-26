import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/coach/coach_models.dart';
import 'package:personal_life_os/core/coach/coach_thresholds.dart';
import 'package:personal_life_os/core/coach/rules.dart';
import 'package:personal_life_os/core/logic/dates.dart';

/// Fixed "now": Wednesday 2026-11-11, 10:00.
/// (Nov 7 2026 was a Saturday, so this week starts Nov 7.)
final _now = DateTime(2026, 11, 11, 10);
final _today = dayEpoch(_now);

CoachTaskInput task({
  int? dueOffset,
  bool done = false,
  int? doneOffset,
  int? minutes,
  int? createdOffset,
}) {
  return CoachTaskInput(
    dueDayEpoch: dueOffset == null ? null : _today + dueOffset,
    completed: done,
    completedDayEpoch: doneOffset == null ? null : _today + doneOffset,
    estimatedMinutes: minutes,
    createdDayEpoch:
        createdOffset == null ? null : _today + createdOffset,
  );
}

CoachHabitInput habit({
  String title = 'پیاده‌روی',
  List<int> checkedOffsets = const [],
}) {
  final checked =
      checkedOffsets.map((o) => _today + o).toSet();
  // Streak computed the same way the app does (from today/yesterday).
  var streak = 0;
  var cursor = checked.contains(_today) ? _today : _today - 1;
  while (checked.contains(cursor)) {
    streak++;
    cursor--;
  }
  return CoachHabitInput(
    title: title,
    streak: streak,
    checkedDays: checked,
  );
}

CoachData data({
  List<CoachTaskInput> todayTasks = const [],
  List<CoachTaskInput> allTasks = const [],
  List<CoachHabitInput> habits = const [],
  String wake = '07:00',
  String sleep = '23:00',
}) {
  return CoachData(
    now: _now,
    todayTasks: todayTasks,
    allTasks: allTasks,
    habits: habits,
    wakeTime: wake,
    sleepTime: sleep,
    sessionsHeldThisWeek: const {},
  );
}

void main() {
  const defaults = CoachThresholds();

  group('overload rule', () {
    test('load above capacity fires with evidence', () {
      // Capacity 07:00–23:00 = 696m. 12 tasks × 60m = 720m.
      final tasks =
          List.generate(12, (_) => task(minutes: 60));
      final suggestions = evaluateCoachRules(
        data(todayTasks: tasks, allTasks: tasks),
        defaults,
      );
      final overload = suggestions
          .where((s) => s.ruleId == 'overload')
          .toList();
      expect(overload, hasLength(1));
      expect(overload.first.evidence, contains('ظرفیت'));
      expect(overload.first.action.name, 'openTasks');
    });

    test('load exactly at capacity does not fire (boundary)', () {
      // 696m exactly: 11 × 60 + 36.
      final tasks = [
        ...List.generate(11, (_) => task(minutes: 60)),
        task(minutes: 36),
      ];
      final suggestions = evaluateCoachRules(
        data(todayTasks: tasks, allTasks: tasks),
        defaults,
      );
      expect(
        suggestions.where((s) => s.ruleId == 'overload'),
        isEmpty,
      );
    });

    test('load one minute over capacity fires (boundary)', () {
      final tasks = [
        ...List.generate(11, (_) => task(minutes: 60)),
        task(minutes: 37),
      ];
      final suggestions = evaluateCoachRules(
        data(todayTasks: tasks, allTasks: tasks),
        defaults,
      );
      expect(
        suggestions.where((s) => s.ruleId == 'overload'),
        hasLength(1),
      );
    });

    test('no tasks today -> no overload', () {
      expect(
        evaluateCoachRules(data(), defaults)
            .where((s) => s.ruleId == 'overload'),
        isEmpty,
      );
    });
  });

  group('overdue streak rule', () {
    test('3 consecutive overdue days fires (threshold = 3)', () {
      // One task due 3 days ago, still open: overdue on
      // today, yesterday and the day before.
      final tasks = [task(dueOffset: -3)];
      final suggestions = evaluateCoachRules(
        data(allTasks: tasks),
        defaults,
      );
      final found = suggestions
          .where((s) => s.ruleId == 'overdue_streak')
          .toList();
      expect(found, hasLength(1));
      expect(found.first.evidence, contains('۳ روز پیاپی'));
      expect(found.first.action.name, 'openOverdueTasks');
    });

    test('2 consecutive overdue days does not fire (boundary)', () {
      final tasks = [task(dueOffset: -2)];
      final suggestions = evaluateCoachRules(
        data(allTasks: tasks),
        defaults,
      );
      expect(
        suggestions.where((s) => s.ruleId == 'overdue_streak'),
        isEmpty,
      );
    });

    test('streak broken by a completed day does not fire', () {
      // Due 4 days ago, completed yesterday: overdue on
      // -3 and -2 only (completed yesterday, so not overdue
      // yesterday or today) -> 2 consecutive days at most.
      final tasks = [
        task(dueOffset: -4, done: true, doneOffset: -1),
      ];
      expect(consecutiveOverdueDays(tasks, _now), 0);
      final suggestions = evaluateCoachRules(
        data(allTasks: tasks),
        defaults,
      );
      expect(
        suggestions.where((s) => s.ruleId == 'overdue_streak'),
        isEmpty,
      );
    });

    test('consecutiveOverdueDays counts correctly', () {
      // Due 5 days ago, still open -> overdue today..-4 = 5 days.
      expect(
        consecutiveOverdueDays([task(dueOffset: -5)], _now),
        5,
      );
      // No tasks -> 0.
      expect(consecutiveOverdueDays([], _now), 0);
      // Due today -> not overdue yet.
      expect(
        consecutiveOverdueDays([task(dueOffset: 0)], _now),
        0,
      );
    });
  });

  group('habit at risk rule', () {
    test('streak of 5 then 3 quiet days fires', () {
      // Checked -7..-3 (5 days), nothing since.
      final h = habit(checkedOffsets: [-7, -6, -5, -4, -3]);
      final suggestions = evaluateCoachRules(
        data(habits: [h]),
        defaults,
      );
      final found = suggestions
          .where((s) => s.ruleId == 'habit_risk')
          .toList();
      expect(found, hasLength(1));
      expect(found.first.evidence, contains('۵ روزه'));
    });

    test('2 quiet days does not fire (boundary)', () {
      final h = habit(checkedOffsets: [-6, -5, -4, -3, -2]);
      final suggestions = evaluateCoachRules(
        data(habits: [h]),
        defaults,
      );
      expect(
        suggestions.where((s) => s.ruleId == 'habit_risk'),
        isEmpty,
      );
    });

    test('short streak (2 days) then quiet does not fire', () {
      final h = habit(checkedOffsets: [-4, -3]);
      final suggestions = evaluateCoachRules(
        data(habits: [h]),
        defaults,
      );
      expect(
        suggestions.where((s) => s.ruleId == 'habit_risk'),
        isEmpty,
      );
    });

    test('habit checked today does not fire', () {
      final h = habit(checkedOffsets: [-2, -1, 0]);
      final suggestions = evaluateCoachRules(
        data(habits: [h]),
        defaults,
      );
      expect(
        suggestions.where((s) => s.ruleId == 'habit_risk'),
        isEmpty,
      );
    });
  });

  group('tomorrow preview rule', () {
    test('tasks due tomorrow produce one informational suggestion', () {
      final tasks = [task(dueOffset: 1), task(dueOffset: 1)];
      final suggestions = evaluateCoachRules(
        data(allTasks: tasks),
        defaults,
      );
      final found = suggestions
          .where((s) => s.ruleId == 'tomorrow_preview')
          .toList();
      expect(found, hasLength(1));
      expect(found.first.evidence, contains('۲ وظیفه'));
    });

    test('completed task due tomorrow does not count', () {
      final tasks = [task(dueOffset: 1, done: true, doneOffset: 0)];
      final suggestions = evaluateCoachRules(
        data(allTasks: tasks),
        defaults,
      );
      expect(
        suggestions.where((s) => s.ruleId == 'tomorrow_preview'),
        isEmpty,
      );
    });

    test('nothing due tomorrow -> no suggestion', () {
      expect(
        evaluateCoachRules(data(), defaults)
            .where((s) => s.ruleId == 'tomorrow_preview'),
        isEmpty,
      );
    });
  });

  group('weekly trend rule', () {
    // This week starts Nov 7 (offset -4). Last week: Oct 31..Nov 6
    // (offsets -11..-5).
    test('rate fell (100% -> 50%) fires with both percentages', () {
      final tasks = [
        // Last week: 4 due, all completed.
        task(dueOffset: -10, done: true, doneOffset: -10),
        task(dueOffset: -9, done: true, doneOffset: -9),
        task(dueOffset: -8, done: true, doneOffset: -8),
        task(dueOffset: -7, done: true, doneOffset: -7),
        // This week: 2 due, 1 completed.
        task(dueOffset: -3, done: true, doneOffset: -3),
        task(dueOffset: -2),
      ];
      final suggestions = evaluateCoachRules(
        data(allTasks: tasks),
        defaults,
      );
      final found = suggestions
          .where((s) => s.ruleId == 'weekly_trend')
          .toList();
      expect(found, hasLength(1));
      expect(found.first.evidence, contains('۵۰٪'));
      expect(found.first.evidence, contains('۱۰۰٪'));
    });

    test('rate improved -> no suggestion', () {
      final tasks = [
        task(dueOffset: -10, done: true, doneOffset: -10),
        task(dueOffset: -9),
        task(dueOffset: -8),
        task(dueOffset: -7),
        task(dueOffset: -3, done: true, doneOffset: -3),
        task(dueOffset: -2, done: true, doneOffset: -2),
      ];
      final suggestions = evaluateCoachRules(
        data(allTasks: tasks),
        defaults,
      );
      expect(
        suggestions.where((s) => s.ruleId == 'weekly_trend'),
        isEmpty,
      );
    });

    test('last week with fewer than 3 due tasks -> no comparison', () {
      final tasks = [
        task(dueOffset: -10, done: true, doneOffset: -10),
        task(dueOffset: -3),
      ];
      final suggestions = evaluateCoachRules(
        data(allTasks: tasks),
        defaults,
      );
      expect(
        suggestions.where((s) => s.ruleId == 'weekly_trend'),
        isEmpty,
      );
    });
  });

  group('suggestion keys and evidence', () {
    test('every suggestion has a key and a non-empty evidence line',
        () {
      final tasks = [
        ...List.generate(12, (_) => task(minutes: 60)),
        task(dueOffset: -3),
        task(dueOffset: 1),
      ];
      final suggestions = evaluateCoachRules(
        data(todayTasks: tasks, allTasks: tasks),
        defaults,
      );
      expect(suggestions, isNotEmpty);
      for (final s in suggestions) {
        expect(s.key, isNotEmpty);
        expect(s.evidence, isNotEmpty);
        expect(s.title, isNotEmpty);
        expect(s.body, isNotEmpty);
      }
    });

    test('empty data -> no suggestions at all', () {
      expect(evaluateCoachRules(data(), defaults), isEmpty);
    });
  });
}
