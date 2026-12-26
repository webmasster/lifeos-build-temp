import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/coach/coach_models.dart';
import 'package:personal_life_os/core/coach/coach_thresholds.dart';
import 'package:personal_life_os/core/coach/rules.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/core/quit/quit_logic.dart';

/// Fixed "now": Wednesday 2026-11-11, 10:00.
final _now = DateTime(2026, 11, 11, 10);
final _today = dayEpoch(_now);
const _thresholds = CoachThresholds();

CoachQuitInput quit({
  String id = 'q1',
  String displayName = 'عادت ۱',
  QuitType type = QuitType.behavioral,
  DateTime? startAt,
  DateTime? lastSlipAt,
  Duration currentStreak = const Duration(days: 5),
  Duration bestStreak = const Duration(days: 5),
  ReachedMilestone? lastReached,
  int urgesToday = 0,
  Set<int> urgeDaysLast3 = const {},
  int screenMinutesToday = 0,
  int screenCapMinutes = 0,
  String? replacementHabitTitle,
  String? replacementPathTitle,
}) {
  return CoachQuitInput(
    id: id,
    title: 'پورن',
    displayName: displayName,
    type: type,
    startAt: startAt ?? DateTime(2026, 11, 6, 10),
    lastSlipAt: lastSlipAt,
    currentStreak: currentStreak,
    bestStreak: bestStreak,
    lastReachedMilestone: lastReached,
    urgesToday: urgesToday,
    urgeDaysLast3: urgeDaysLast3,
    screenMinutesToday: screenMinutesToday,
    screenCapMinutes: screenCapMinutes,
    replacementHabitTitle: replacementHabitTitle,
    replacementPathTitle: replacementPathTitle,
  );
}

CoachData data(List<CoachQuitInput> quits) {
  return CoachData(
    now: _now,
    todayTasks: const [],
    allTasks: const [],
    habits: const [],
    wakeTime: '07:00',
    sleepTime: '23:00',
    sessionsHeldThisWeek: const {},
    quits: quits,
  );
}

List<CoachSuggestion> suggestionsFor(List<CoachQuitInput> quits) {
  return evaluateCoachRules(data(quits), _thresholds);
}

void main() {
  group('quit_slip (rule 1)', () {
    test('slip in the last 48h suggests a gentle recovery step', () {
      final suggestions = suggestionsFor([
        quit(lastSlipAt: DateTime(2026, 11, 10, 12)),
      ]);
      final slip = suggestions.where((s) => s.ruleId == 'quit_slip');
      expect(slip.length, 1);
      expect(slip.first.evidence, contains('۲۲ ساعت پیش'));
      expect(slip.first.action, CoachAction.openQuit);
      // Non-shaming copy: no scolding words. The gentle phrase is
      // the suggestion title (the body is the concrete next step).
      expect(slip.first.title, contains('لغزش بخشی از مسیر است'));
    });

    test('slip older than 48h does not fire', () {
      final suggestions = suggestionsFor([
        quit(lastSlipAt: DateTime(2026, 11, 8, 10)),
      ]);
      expect(
        suggestions.where((s) => s.ruleId == 'quit_slip'),
        isEmpty,
      );
    });

    test('no slip means no slip suggestion', () {
      final suggestions = suggestionsFor([quit()]);
      expect(
        suggestions.where((s) => s.ruleId == 'quit_slip'),
        isEmpty,
      );
    });
  });

  group('quit_milestone (rule 2)', () {
    test('milestone reached in the last 24h is celebrated', () {
      final reached = ReachedMilestone(
        milestone: quitMilestones[5], // ۷ روز
        reachedAt: DateTime(2026, 11, 10, 18),
      );
      final suggestions = suggestionsFor([
        quit(
          currentStreak: const Duration(days: 7, hours: 2),
          lastReached: reached,
        ),
      ]);
      final found =
          suggestions.where((s) => s.ruleId == 'quit_milestone');
      expect(found.length, 1);
      expect(found.first.title, contains('۷ روز'));
      expect(found.first.evidence, contains('۷ روز'));
    });

    test('milestone older than 24h does not fire', () {
      final reached = ReachedMilestone(
        milestone: quitMilestones[3], // ۱ روز
        reachedAt: DateTime(2026, 11, 9, 10),
      );
      final suggestions = suggestionsFor([
        quit(lastReached: reached),
      ]);
      expect(
        suggestions.where((s) => s.ruleId == 'quit_milestone'),
        isEmpty,
      );
    });
  });

  group('quit_urge (rule 3)', () {
    test('urges today without a 3-day streak suggest breathing', () {
      final suggestions = suggestionsFor([
        quit(urgesToday: 2, urgeDaysLast3: {_today}),
      ]);
      final found =
          suggestions.where((s) => s.ruleId == 'quit_urge_win');
      expect(found.length, 1);
      expect(found.first.evidence, contains('۲ وسوسه'));
      expect(found.first.action, CoachAction.openQuit);
    });

    test('3 consecutive urge days with a learning path suggest it', () {
      final suggestions = suggestionsFor([
        quit(
          urgesToday: 1,
          urgeDaysLast3: {_today, _today - 1, _today - 2},
          replacementPathTitle: 'ژاپنی (دولینگو)',
        ),
      ]);
      final found = suggestions.where(
        (s) => s.ruleId == 'quit_urge_streak',
      );
      expect(found.length, 1);
      expect(found.first.body, contains('ژاپنی (دولینگو)'));
      expect(found.first.action, CoachAction.openLearning);
      expect(
        suggestions.where((s) => s.ruleId == 'quit_urge_win'),
        isEmpty,
      );
    });

    test('3 consecutive urge days with a habit suggest it', () {
      final suggestions = suggestionsFor([
        quit(
          urgeDaysLast3: {_today, _today - 1, _today - 2},
          replacementHabitTitle: 'پیاده‌روی روزانه',
        ),
      ]);
      final found = suggestions.where(
        (s) => s.ruleId == 'quit_urge_streak',
      );
      expect(found.length, 1);
      expect(found.first.body, contains('پیاده‌روی روزانه'));
      expect(found.first.action, CoachAction.openHabits);
    });

    test('3 consecutive urge days without replacement ask for one', () {
      final suggestions = suggestionsFor([
        quit(urgeDaysLast3: {_today, _today - 1, _today - 2}),
      ]);
      final found = suggestions.where(
        (s) => s.ruleId == 'quit_urge_streak',
      );
      expect(found.length, 1);
      expect(found.first.body, contains('عادت جایگزین'));
      expect(found.first.action, CoachAction.openQuit);
    });

    test('urge days with a gap do not count as a streak', () {
      final suggestions = suggestionsFor([
        quit(urgesToday: 1, urgeDaysLast3: {_today, _today - 2}),
      ]);
      expect(
        suggestions.where((s) => s.ruleId == 'quit_urge_streak'),
        isEmpty,
      );
      expect(
        suggestions.where((s) => s.ruleId == 'quit_urge_win').length,
        1,
      );
    });

    test('no urges means no urge suggestion', () {
      final suggestions = suggestionsFor([quit()]);
      expect(
        suggestions.where((s) => s.ruleId.startsWith('quit_urge')),
        isEmpty,
      );
    });
  });

  group('quit_screen_over (rule 4)', () {
    test('social minutes over the cap fire the time rule', () {
      final suggestions = suggestionsFor([
        quit(
          type: QuitType.screen,
          screenMinutesToday: 95,
          screenCapMinutes: 60,
        ),
      ]);
      final found = suggestions.where(
        (s) => s.ruleId == 'quit_screen_over',
      );
      expect(found.length, 1);
      expect(found.first.evidence, contains('۹۵ دقیقه'));
      expect(found.first.evidence, contains('۶۰ دقیقه'));
      expect(found.first.action, CoachAction.openQuit);
    });

    test('at the cap exactly does not fire', () {
      final suggestions = suggestionsFor([
        quit(
          type: QuitType.screen,
          screenMinutesToday: 60,
          screenCapMinutes: 60,
        ),
      ]);
      expect(
        suggestions.where((s) => s.ruleId == 'quit_screen_over'),
        isEmpty,
      );
    });

    test('no cap set means the rule never fires', () {
      final suggestions = suggestionsFor([
        quit(
          type: QuitType.screen,
          screenMinutesToday: 300,
          screenCapMinutes: 0,
        ),
      ]);
      expect(
        suggestions.where((s) => s.ruleId == 'quit_screen_over'),
        isEmpty,
      );
    });

    test('non-screen quits never fire the screen rule', () {
      final suggestions = suggestionsFor([
        quit(
          screenMinutesToday: 300,
          screenCapMinutes: 60,
        ),
      ]);
      expect(
        suggestions.where((s) => s.ruleId == 'quit_screen_over'),
        isEmpty,
      );
    });
  });

  group('no quit data', () {
    test('no quits means no quit suggestions', () {
      expect(suggestionsFor(const []), isEmpty);
    });
  });
}
