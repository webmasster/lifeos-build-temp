import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/coach/coach_models.dart';
import 'package:personal_life_os/core/coach/coach_thresholds.dart';
import 'package:personal_life_os/core/coach/specialists.dart';
import 'package:personal_life_os/core/logic/dates.dart';

final _now = DateTime(2026, 11, 12);
int get _today => dayEpoch(_now);

SpecialistData _data({
  List<CoachTaskInput> tasks = const [],
  List<CoachHabitInput> habits = const [],
  List<SpecialistPathInput> paths = const [],
  List<SpecialistProjectInput> projects = const [],
}) {
  return SpecialistData(
    now: _now,
    allTasks: tasks,
    habits: habits,
    paths: paths,
    projects: projects,
    wakeTime: '07:00',
    sleepTime: '23:00',
  );
}

List<SpecialistCoachResult> _eval(SpecialistData data) =>
    evaluateSpecialistCoaches(data, const CoachThresholds());

SpecialistCoachResult _coach(
  List<SpecialistCoachResult> results,
  String id,
) =>
    results.firstWhere((r) => r.coach.id == id);

CoachTaskInput _task({
  int? dueDay,
  bool completed = false,
  int? estimatedMinutes,
  int? createdDay,
  int? completedDay,
}) {
  return CoachTaskInput(
    dueDayEpoch: dueDay,
    completed: completed,
    completedDayEpoch: completedDay,
    estimatedMinutes: estimatedMinutes,
    createdDayEpoch: createdDay,
  );
}

SpecialistPathInput _path({
  String id = 'p1',
  String title = 'ژاپنی (دولینگو)',
  int totalSteps = 8,
  int completedSteps = 2,
  int? lastActivityDay,
  int reviewsDue = 0,
  Set<int> studyDays = const {},
}) {
  return SpecialistPathInput(
    id: id,
    title: title,
    totalSteps: totalSteps,
    completedSteps: completedSteps,
    lastActivityDay: lastActivityDay,
    reviewsDue: reviewsDue,
    studyDays: studyDays,
  );
}

void main() {
  group('evaluateSpecialistCoaches', () {
    test('returns all 8 coaches with Persian titles', () {
      final results = _eval(_data());
      expect(results.length, 8);
      expect(
        results.map((r) => r.coach.id).toSet(),
        {
          'time',
          'learning',
          'fitness',
          'calm',
          'business',
          'technical',
          'language',
          'music',
        },
      );
      for (final result in results) {
        expect(result.coach.title, isNotEmpty);
        expect(result.coach.description, isNotEmpty);
      }
    });

    test('empty data: no coach has data and none suggests anything', () {
      final results = _eval(_data());
      for (final result in results) {
        expect(result.hasData, isFalse, reason: result.coach.id);
        expect(result.suggestions, isEmpty, reason: result.coach.id);
      }
    });

    test('every suggestion carries non-empty evidence', () {
      final results = _eval(
        _data(
          tasks: List.generate(
            6,
            (i) => _task(createdDay: _today - 10 - i),
          ),
          paths: [_path(lastActivityDay: _today - 10, reviewsDue: 3)],
        ),
      );
      final all = results.expand((r) => r.suggestions);
      expect(all, isNotEmpty);
      for (final s in all) {
        expect(s.evidence, isNotEmpty);
        expect(s.title, isNotEmpty);
        expect(s.body, isNotEmpty);
      }
    });

    test('time coach fires on >5 undated tasks, silent at 5', () {
      final many = _eval(
        _data(
          tasks: List.generate(
            6,
            (i) => _task(createdDay: _today - 10 - i),
          ),
        ),
      );
      expect(_coach(many, 'time').suggestions, isNotEmpty);
      expect(_coach(many, 'time').hasData, isTrue);

      final five = _eval(
        _data(
          tasks: List.generate(
            5,
            (i) => _task(createdDay: _today - 10 - i),
          ),
        ),
      );
      expect(_coach(five, 'time').suggestions, isEmpty);
    });

    test('time coach fires when today load passes 80% of capacity', () {
      // Capacity: 07:00–23:00 = 960 min − 90 meals = 870; ×80% = 696;
      // the rule fires above 80% of that = 557 min.
      final heavy = _eval(
        _data(
          tasks: List.generate(
            10,
            (_) => _task(dueDay: _today, estimatedMinutes: 60),
          ),
        ),
      );
      expect(_coach(heavy, 'time').suggestions, isNotEmpty);

      final light = _eval(
        _data(
          tasks: [
            _task(dueDay: _today, estimatedMinutes: 30),
            _task(dueDay: _today, estimatedMinutes: 30),
          ],
        ),
      );
      expect(_coach(light, 'time').suggestions, isEmpty);
    });

    test('learning coach fires on a stalled path, silent on a fresh one',
        () {
      final stalled = _eval(
        _data(paths: [_path(lastActivityDay: _today - 10)]),
      );
      expect(_coach(stalled, 'learning').suggestions, isNotEmpty);

      final fresh = _eval(
        _data(paths: [_path(lastActivityDay: _today - 1)]),
      );
      expect(_coach(fresh, 'learning').suggestions, isEmpty);
    });

    test('learning coach fires at exactly 3 reviews due (boundary)', () {
      final atThree = _eval(
        _data(
          paths: [
            _path(lastActivityDay: _today, reviewsDue: 3),
          ],
        ),
      );
      expect(_coach(atThree, 'learning').suggestions, isNotEmpty);

      final atTwo = _eval(
        _data(
          paths: [
            _path(lastActivityDay: _today, reviewsDue: 2),
          ],
        ),
      );
      expect(_coach(atTwo, 'learning').suggestions, isEmpty);
    });

    test('fitness coach fires on a week without a check-in', () {
      final gap = _eval(
        _data(
          habits: [
            CoachHabitInput(
              title: 'پیاده‌روی',
              streak: 1,
              checkedDays: {_today - 10},
            ),
          ],
        ),
      );
      final fitness = _coach(gap, 'fitness');
      expect(fitness.hasData, isTrue);
      expect(fitness.suggestions, isNotEmpty);

      final recent = _eval(
        _data(
          habits: [
            CoachHabitInput(
              title: 'پیاده‌روی',
              streak: 6,
              checkedDays: {_today},
            ),
          ],
        ),
      );
      expect(_coach(recent, 'fitness').suggestions, isEmpty);
    });

    test('fitness coach stays silent with no fitness habit', () {
      final result = _eval(
        _data(
          habits: [
            CoachHabitInput(
              title: 'مطالعه',
              streak: 1,
              checkedDays: {_today - 10},
            ),
          ],
        ),
      );
      final fitness = _coach(result, 'fitness');
      expect(fitness.hasData, isFalse);
      expect(fitness.suggestions, isEmpty);
    });

    test('calm coach fires on 3 consecutive overdue days', () {
      final overloaded = _eval(
        _data(
          tasks: [
            _task(dueDay: _today - 1),
            _task(dueDay: _today - 2),
            _task(dueDay: _today - 3),
          ],
        ),
      );
      expect(_coach(overloaded, 'calm').suggestions, isNotEmpty);

      final oneDay = _eval(
        _data(tasks: [_task(dueDay: _today - 1)]),
      );
      // One overdue day only triggers the "no calm habit" nudge.
      expect(_coach(oneDay, 'calm').suggestions.length, 1);

      final none = _eval(_data());
      expect(_coach(none, 'calm').suggestions, isEmpty);
    });

    test('calm coach stays silent when a calm habit was checked recently',
        () {
      final withCalm = _eval(
        _data(
          tasks: [
            _task(dueDay: _today - 1),
            _task(dueDay: _today - 2),
            _task(dueDay: _today - 3),
          ],
          habits: [
            CoachHabitInput(
              title: 'مدیتیشن',
              streak: 2,
              checkedDays: {_today},
            ),
          ],
        ),
      );
      // Overload rule is silenced by the recent calm check-in;
      // the "no calm habit" rule does not fire either (habit exists).
      expect(_coach(withCalm, 'calm').suggestions, isEmpty);
    });

    test('business coach fires only when a project stalls', () {
      final stalled = _eval(
        _data(
          projects: [
            SpecialistProjectInput(
              id: 'pr1',
              name: 'فروشگاه',
              openTasks: [
                _task(dueDay: _today + 5),
                _task(dueDay: _today + 6),
              ],
              overdueTasks: const [],
              oldestOpenDay: _today - 10,
            ),
          ],
        ),
      );
      final business = _coach(stalled, 'business');
      expect(business.hasData, isTrue);
      expect(business.suggestions, isNotEmpty);

      final empty = _eval(_data());
      expect(_coach(empty, 'business').suggestions, isEmpty);
    });

    test('business coach fires on 2 overdue tasks in a project', () {
      final overdue = _eval(
        _data(
          projects: [
            SpecialistProjectInput(
              id: 'pr1',
              name: 'فروشگاه',
              openTasks: [
                _task(dueDay: _today - 1),
                _task(dueDay: _today - 2),
              ],
              overdueTasks: [
                _task(dueDay: _today - 1),
                _task(dueDay: _today - 2),
              ],
              oldestOpenDay: _today - 2,
            ),
          ],
        ),
      );
      expect(_coach(overdue, 'business').suggestions, isNotEmpty);
    });

    test('technical coach fires on a stalled tech path, silent when fresh',
        () {
      final stalled = _eval(
        _data(
          paths: [
            _path(
              id: 'tech1',
              title: 'فلاتر',
              lastActivityDay: _today - 10,
            ),
          ],
        ),
      );
      final technical = _coach(stalled, 'technical');
      expect(technical.hasData, isTrue);
      expect(technical.suggestions, isNotEmpty);

      final fresh = _eval(
        _data(
          paths: [
            _path(
              id: 'tech1',
              title: 'فلاتر',
              lastActivityDay: _today,
            ),
          ],
        ),
      );
      expect(_coach(fresh, 'technical').suggestions, isEmpty);
    });

    test('language coach fires when the Japanese path is idle', () {
      final idle = _eval(
        _data(paths: [_path(lastActivityDay: _today - 10)]),
      );
      expect(_coach(idle, 'language').suggestions, isNotEmpty);

      final active = _eval(
        _data(paths: [_path(lastActivityDay: _today)]),
      );
      expect(_coach(active, 'language').suggestions, isEmpty);
    });

    test('music coach fires on a practice gap, silent on recent practice',
        () {
      final gap = _eval(
        _data(
          habits: [
            CoachHabitInput(
              title: 'تمرین گیتار',
              streak: 0,
              checkedDays: {_today - 10},
            ),
          ],
        ),
      );
      final music = _coach(gap, 'music');
      expect(music.hasData, isTrue);
      expect(music.suggestions, isNotEmpty);

      final recent = _eval(
        _data(
          habits: [
            CoachHabitInput(
              title: 'تمرین گیتار',
              streak: 4,
              checkedDays: {_today},
            ),
          ],
        ),
      );
      expect(_coach(recent, 'music').suggestions, isEmpty);
    });
  });
}
