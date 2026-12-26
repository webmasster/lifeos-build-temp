import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/coach/coach_models.dart';
import 'package:personal_life_os/core/coach/coach_thresholds.dart';
import 'package:personal_life_os/core/coach/sessions.dart';
import 'package:personal_life_os/core/coach/weekly_report.dart';
import 'package:personal_life_os/core/logic/dates.dart';

final _now = DateTime(2026, 11, 11, 10);
final _today = dayEpoch(_now);

CoachTaskInput task({
  int? dueOffset,
  bool done = false,
  int? doneOffset,
  int? minutes,
}) {
  return CoachTaskInput(
    dueDayEpoch: dueOffset == null ? null : _today + dueOffset,
    completed: done,
    completedDayEpoch: doneOffset == null ? null : _today + doneOffset,
    estimatedMinutes: minutes,
  );
}

CoachData data({
  List<CoachTaskInput> todayTasks = const [],
  List<CoachTaskInput> allTasks = const [],
  List<CoachHabitInput> habits = const [],
}) {
  return CoachData(
    now: _now,
    todayTasks: todayTasks,
    allTasks: allTasks,
    habits: habits,
    wakeTime: '07:00',
    sleepTime: '23:00',
    sessionsHeldThisWeek: const {},
  );
}

void main() {
  const thresholds = CoachThresholds();

  group('morning session', () {
    test('shows capacity, top tasks and habits from real data', () {
      final tasks = [task(dueOffset: 0, minutes: 60), task(dueOffset: 0)];
      final habits = [
        CoachHabitInput(
          title: 'ورزش',
          streak: 2,
          checkedDays: {_today - 1},
        ),
      ];
      final session = buildMorningSession(
        data(todayTasks: tasks, allTasks: tasks, habits: habits),
        thresholds,
        const [],
      );
      expect(session.type, 'morning');
      expect(session.lines, isNotEmpty);
      expect(
        session.lines.any((l) => l.label == 'وظایف امروز'),
        isTrue,
      );
      expect(
        session.lines.any((l) => l.label == 'ظرفیت امروز'),
        isTrue,
      );
      expect(session.note, isNotEmpty);
    });

    test('empty day says so honestly', () {
      final session = buildMorningSession(data(), thresholds, const []);
      expect(session.note, contains('چیزی ثبت نشده'));
    });

    test('overload note names the problem', () {
      final tasks =
          List.generate(12, (_) => task(dueOffset: 0, minutes: 60));
      final session = buildMorningSession(
        data(todayTasks: tasks, allTasks: tasks),
        thresholds,
        const [],
      );
      expect(session.note, contains('بار زیادی'));
    });
  });

  group('midday session', () {
    test('progress line reflects completed vs total', () {
      final tasks = [
        task(dueOffset: 0, done: true, doneOffset: 0),
        task(dueOffset: 0),
        task(dueOffset: 0),
        task(dueOffset: 0),
      ];
      final session = buildMiddaySession(
        data(todayTasks: tasks, allTasks: tasks),
        thresholds,
        const [],
      );
      expect(session.type, 'midday');
      final progress = session.lines
          .firstWhere((l) => l.label == 'پیشرفت تا ظهر');
      expect(progress.value, contains('۱ از ۴'));
      expect(session.note, contains('نصف'));
    });

    test('all done -> completion note', () {
      final tasks = [task(dueOffset: 0, done: true, doneOffset: 0)];
      final session = buildMiddaySession(
        data(todayTasks: tasks, allTasks: tasks),
        thresholds,
        const [],
      );
      expect(session.note, contains('همه وظایف امروز'));
    });
  });

  group('evening session', () {
    test('review line shows completed vs planned', () {
      final tasks = [
        task(dueOffset: 0, done: true, doneOffset: 0),
        task(dueOffset: 0),
      ];
      final session = buildEveningSession(
        data(todayTasks: tasks, allTasks: tasks),
        thresholds,
        const [],
      );
      expect(session.type, 'evening');
      final review = session.lines
          .firstWhere((l) => l.label == 'انجام‌شده در برابر برنامه');
      expect(review.value, contains('۱ از ۲'));
    });

    test('overdue tasks are named in the note', () {
      final tasks = [task(dueOffset: -2)];
      final session = buildEveningSession(
        data(todayTasks: const [], allTasks: tasks),
        thresholds,
        const [],
      );
      expect(session.note, contains('عقب‌افتاده'));
    });

    test('perfect day -> completion note', () {
      final tasks = [task(dueOffset: 0, done: true, doneOffset: 0)];
      final session = buildEveningSession(
        data(todayTasks: tasks, allTasks: tasks),
        thresholds,
        const [],
      );
      expect(session.note, contains('یک روز کامل'));
    });
  });

  group('weekly report', () {
    test('week starts on Saturday Nov 7 2026 for Wed Nov 11', () {
      final report = buildWeeklyReport(
        now: _now,
        tasksCreated: 5,
        tasksCompleted: 3,
        tasksOverdueNow: 1,
        habitCheckIns: 4,
        habitsWithStreak: 2,
        sessionsHeld: const {'morning': 2, 'evening': 1},
        suggestionsAccepted: 1,
        suggestionsDismissed: 0,
      );
      expect(report.weekStart, DateTime(2026, 11, 7));
      expect(report.weekEnd, DateTime(2026, 11, 11));
      expect(report.totalSessions, 3);
      expect(report.isEmpty, isFalse);
    });

    test('all zeros -> empty report (honest empty state)', () {
      final report = buildWeeklyReport(
        now: _now,
        tasksCreated: 0,
        tasksCompleted: 0,
        tasksOverdueNow: 0,
        habitCheckIns: 0,
        habitsWithStreak: 0,
        sessionsHeld: const {},
        suggestionsAccepted: 0,
        suggestionsDismissed: 0,
      );
      expect(report.isEmpty, isTrue);
    });

    test('jalaliWeekdayOf: Wednesday Nov 11 2026 is 5', () {
      expect(jalaliWeekdayOf(DateTime(2026, 11, 11)), 5);
      expect(jalaliWeekdayOf(DateTime(2026, 11, 7)), 1);
      expect(jalaliWeekdayOf(DateTime(2026, 11, 13)), 7);
    });
  });
}
