import 'package:shamsi_date/shamsi_date.dart';

import '../l10n/app_locale.dart';
import '../l10n/strings_learning_coach.dart';
import '../logic/dates.dart';
import '../quit/quit_logic.dart';
import 'capacity.dart';
import 'coach_models.dart';
import 'coach_thresholds.dart';

/// The rule engine: pure functions over a [CoachData] snapshot.
///
/// Every rule has a transparent trigger (see the audit): it fires
/// only when its data exists, and every suggestion it produces
/// carries its evidence line. The engine never moves, deletes or
/// reschedules anything — it only suggests, and the user acts.
List<CoachSuggestion> evaluateCoachRules(
  CoachData data,
  CoachThresholds thresholds, [
  AppStrings strings = const AppStrings(AppLanguage.fa),
]) {
  final suggestions = <CoachSuggestion>[];
  final today = data.todayEpoch;

  String key(String ruleId) => '${ruleId}_$today';
  String fa(int n) => strings.digits(n.toString());

  // --- (a) Overload: today's estimated load exceeds capacity. ---
  final capacity = dailyCapacityMinutes(
    wakeTime: data.wakeTime,
    sleepTime: data.sleepTime,
    thresholds: thresholds,
  );
  final load = estimatedLoadMinutes(data.todayTasks, thresholds);
  if (load > capacity && capacity > 0) {
    suggestions.add(
      CoachSuggestion(
        key: key('overload'),
        ruleId: 'overload',
        title: strings.lcRuleOverloadTitle,
        body: strings.lcRuleOverloadBody,
        evidence: strings.lcRuleOverloadEvidence(
          formatMinutesFa(load, strings),
          formatMinutesFa(capacity, strings),
        ),
        action: CoachAction.openTasks,
      ),
    );
  }

  // --- (b) Overdue streak: N consecutive days with overdue tasks. ---
  final overdueDays = consecutiveOverdueDays(data.allTasks, data.now);
  if (overdueDays >= thresholds.overdueDays) {
    final overdueNow = data.allTasks
        .where(
          (t) =>
              !t.completed && t.dueDayEpoch != null && t.dueDayEpoch! < today,
        )
        .length;
    suggestions.add(
      CoachSuggestion(
        key: key('overdue_streak'),
        ruleId: 'overdue_streak',
        title: strings.lcRuleOverdueTitle,
        body: strings.lcRuleOverdueBody,
        evidence: strings.lcRuleOverdueEvidence(
          fa(overdueDays),
          fa(overdueNow),
        ),
        action: CoachAction.openOverdueTasks,
      ),
    );
  }

  // --- (c) Habit at risk: was on a streak, now quiet for N days. ---
  for (final habit in data.habits) {
    final quietDays = thresholds.habitRiskDays;
    final checkedRecently = List.generate(
      quietDays,
      (i) => today - i,
    ).any(habit.checkedDays.contains);
    if (checkedRecently) continue;
    final streakBefore = _streakEndingAt(habit.checkedDays, today - quietDays);
    if (streakBefore < thresholds.habitMinStreak) continue;
    suggestions.add(
      CoachSuggestion(
        key: key('habit_risk_${habit.title.hashCode.abs()}'),
        ruleId: 'habit_risk',
        title: strings.lcRuleHabitRiskTitle(habit.title),
        body: strings.lcRuleHabitRiskBody(fa(streakBefore), fa(quietDays)),
        evidence: strings.lcRuleHabitRiskEvidence(
          fa(streakBefore),
          fa(quietDays),
        ),
        action: CoachAction.openHabits,
      ),
    );
  }

  // --- (d) Tomorrow preview: tasks due tomorrow. ---
  final tomorrow = data.allTasks
      .where((t) => !t.completed && t.dueDayEpoch == today + 1)
      .length;
  if (tomorrow > 0) {
    suggestions.add(
      CoachSuggestion(
        key: key('tomorrow_preview'),
        ruleId: 'tomorrow_preview',
        title: strings.lcRuleTomorrowTitle(fa(tomorrow)),
        body: strings.lcRuleTomorrowBody,
        evidence: strings.lcRuleTomorrowEvidence(fa(tomorrow)),
        action: CoachAction.openTasks,
      ),
    );
  }

  // --- (e) Weekly trend: completion rate fell vs last week. ---
  final trend = weeklyCompletionTrend(data.allTasks, data.now);
  if (trend != null) {
    final (thisRate, lastRate) = trend;
    if (thisRate < lastRate) {
      suggestions.add(
        CoachSuggestion(
          key: key('weekly_trend'),
          ruleId: 'weekly_trend',
          title: strings.lcRuleTrendTitle,
          body: strings.lcRuleTrendBody,
          evidence: strings.lcRuleTrendEvidence(
            strings.lcPercent(fa((thisRate * 100).round())),
            strings.lcPercent(fa((lastRate * 100).round())),
          ),
          action: CoachAction.openTasks,
        ),
      );
    }
  }

  // --- Quit Tracker rules (4-ج): suggestions from quit data. ---
  suggestions.addAll(evaluateQuitCoachRules(data, strings));

  return suggestions;
}

/// Quit-tracker rules (REVIEW.md §9.5). Four rules, all with
/// evidence lines, all non-shaming: a slip is a prompt to journal
/// and take one small step, never a scolding. Quit names are the
/// neutral display names (discreet mode is on by default).
List<CoachSuggestion> evaluateQuitCoachRules(
  CoachData data, [
  AppStrings strings = const AppStrings(AppLanguage.fa),
]) {
  final suggestions = <CoachSuggestion>[];
  final today = data.todayEpoch;
  final now = data.now;

  String key(String ruleId) => '${ruleId}_$today';
  String fa(int n) => strings.digits(n.toString());

  for (final q in data.quits) {
    final name = q.displayName;

    // --- (1) Slip in the last 48 hours: gentle recovery step. ---
    final slip = q.lastSlipAt;
    if (slip != null) {
      final hoursAgo = now.difference(slip).inHours;
      if (hoursAgo >= 0 && hoursAgo < 48) {
        suggestions.add(
          CoachSuggestion(
            key: key('quit_slip_${q.id}'),
            ruleId: 'quit_slip',
            title: strings.lcQuitSlipTitle,
            body: strings.lcQuitSlipBody(name),
            evidence: strings.lcQuitSlipEvidence(fa(hoursAgo)),
            action: CoachAction.openQuit,
          ),
        );
      }
    }

    // --- (2) Milestone reached in the last 24 hours: celebrate. ---
    final reached = q.lastReachedMilestone;
    if (reached != null) {
      final hoursAgo = now.difference(reached.reachedAt).inHours;
      if (hoursAgo >= 0 && hoursAgo < 24) {
        suggestions.add(
          CoachSuggestion(
            key: key('quit_milestone_${q.id}'),
            ruleId: 'quit_milestone',
            title: strings.lcQuitMilestoneTitle(
              strings.milestoneLabel(reached.milestone.hours),
            ),
            body: strings.lcQuitMilestoneBody(
              name,
              strings.milestoneLabel(reached.milestone.hours),
            ),
            evidence: strings.lcQuitMilestoneEvidence(
              _streakShort(strings, q.currentStreak),
            ),
            action: CoachAction.openQuit,
          ),
        );
      }
    }

    // --- (3) Urges: today's wins, and 3 consecutive urge days. ---
    final urgeDays = q.urgeDaysLast3;
    final threeDays =
        urgeDays.contains(today) &&
        urgeDays.contains(today - 1) &&
        urgeDays.contains(today - 2);
    if (threeDays) {
      if (q.replacementPathTitle != null) {
        suggestions.add(
          CoachSuggestion(
            key: key('quit_urge3_${q.id}'),
            ruleId: 'quit_urge_streak',
            title: strings.lcQuitUrge3Title(name),
            body: strings.lcQuitUrge3BodyPath(q.replacementPathTitle!),
            evidence: strings.lcQuitUrge3Evidence,
            action: CoachAction.openLearning,
          ),
        );
      } else if (q.replacementHabitTitle != null) {
        suggestions.add(
          CoachSuggestion(
            key: key('quit_urge3_${q.id}'),
            ruleId: 'quit_urge_streak',
            title: strings.lcQuitUrge3Title(name),
            body: strings.lcQuitUrge3BodyHabit(q.replacementHabitTitle!),
            evidence: strings.lcQuitUrge3Evidence,
            action: CoachAction.openHabits,
          ),
        );
      } else {
        suggestions.add(
          CoachSuggestion(
            key: key('quit_urge3_${q.id}'),
            ruleId: 'quit_urge_streak',
            title: strings.lcQuitUrge3Title(name),
            body: strings.lcQuitUrge3BodyNone,
            evidence: strings.lcQuitUrge3Evidence,
            action: CoachAction.openQuit,
          ),
        );
      }
    } else if (q.urgesToday > 0) {
      suggestions.add(
        CoachSuggestion(
          key: key('quit_urge_${q.id}'),
          ruleId: 'quit_urge_win',
          title: strings.lcQuitUrgeWinTitle(fa(q.urgesToday)),
          body: strings.lcQuitUrgeWinBody,
          evidence: strings.lcQuitUrgeWinEvidence(fa(q.urgesToday)),
          action: CoachAction.openQuit,
        ),
      );
    }

    // --- (4) Screen time over the daily cap. ---
    if (q.type == QuitType.screen &&
        q.screenCapMinutes > 0 &&
        q.screenMinutesToday > q.screenCapMinutes) {
      suggestions.add(
        CoachSuggestion(
          key: key('quit_screen_${q.id}'),
          ruleId: 'quit_screen_over',
          title: strings.lcQuitScreenTitle,
          body: strings.lcQuitScreenBody,
          evidence: strings.lcQuitScreenEvidence(
            fa(q.screenMinutesToday),
            fa(q.screenCapMinutes),
          ),
          action: CoachAction.openQuit,
        ),
      );
    }
  }

  return suggestions;
}

/// Localised short streak («۲۵ روز» / «۵ ساعت» / «۵ دقیقه»),
/// mirroring formatStreakShort's choice of unit.
String _streakShort(AppStrings strings, Duration streak) {
  String num(int n) => strings.digits(n.toString());
  final days = streak.inDays;
  final hours = streak.inHours % 24;
  final minutes = streak.inMinutes % 60;
  if (days > 0) return strings.lcStreakShortDays(num(days));
  if (hours > 0) return strings.lcStreakShortHours(num(hours));
  return strings.lcStreakShortMinutes(num(minutes));
}

/// Consecutive days ending today on which at least one task was
/// overdue. A task is overdue on day d when it was due before d and
/// still open at the end of d.
int consecutiveOverdueDays(List<CoachTaskInput> tasks, DateTime now) {
  bool overdueOn(int day) {
    return tasks.any((t) {
      if (t.dueDayEpoch == null) return false;
      if (t.dueDayEpoch! >= day) return false;
      if (t.completedDayEpoch == null) return true;
      return t.completedDayEpoch! > day;
    });
  }

  var count = 0;
  var day = dayEpoch(now);
  while (overdueOn(day)) {
    count++;
    day--;
    // A streak longer than a year is a data problem, not a streak.
    if (count > 365) break;
  }
  return count;
}

/// Streak of consecutive checked days ending at [endEpoch].
/// (The shared [currentStreak] only counts back from today.)
int _streakEndingAt(Set<int> checkedDays, int endEpoch) {
  var streak = 0;
  var cursor = endEpoch;
  while (checkedDays.contains(cursor)) {
    streak++;
    cursor--;
  }
  return streak;
}

/// Completion rates (this week, last week) as 0.0–1.0, or null when
/// there is not enough data to compare (either week has no due
/// tasks, or last week had fewer than 3 due tasks).
/// Weeks are Jalali weeks, Saturday to Friday.
(double, double)? weeklyCompletionTrend(
  List<CoachTaskInput> tasks,
  DateTime now,
) {
  final today = dayEpoch(now);
  final jalaliWeekday = _jalaliWeekday(now);
  final thisStart = today - (jalaliWeekday - 1);
  final lastStart = thisStart - 7;
  final lastEnd = thisStart - 1;

  double? rate(int start, int end) {
    final due = tasks.where((t) {
      final d = t.dueDayEpoch;
      return d != null && d >= start && d <= end;
    }).length;
    if (due == 0) return null;
    final done = tasks.where((t) {
      final d = t.dueDayEpoch;
      final c = t.completedDayEpoch;
      return d != null &&
          d >= start &&
          d <= end &&
          c != null &&
          c >= start &&
          c <= end;
    }).length;
    return done / due;
  }

  final lastDue = tasks.where((t) {
    final d = t.dueDayEpoch;
    return d != null && d >= lastStart && d <= lastEnd;
  }).length;
  if (lastDue < 3) return null;

  final thisRate = rate(thisStart, today);
  final lastRate = rate(lastStart, lastEnd);
  if (thisRate == null || lastRate == null) return null;
  return (thisRate, lastRate);
}

/// Jalali weekday: 1 = Saturday … 7 = Friday (from shamsi_date,
/// the same source habit_logic.dart uses).
int _jalaliWeekday(DateTime date) {
  return Jalali.fromDateTime(date).weekDay;
}
