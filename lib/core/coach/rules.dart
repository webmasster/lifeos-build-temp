import 'package:shamsi_date/shamsi_date.dart';

import '../logic/dates.dart';
import '../quit/quit_logic.dart';
import '../time/jalali.dart';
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
  CoachThresholds thresholds,
) {
  final suggestions = <CoachSuggestion>[];
  final today = data.todayEpoch;

  String key(String ruleId) => '${ruleId}_$today';
  String fa(int n) => toPersianDigits(n.toString());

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
        title: 'بار امروز بیشتر از ظرفیت است',
        body:
            'زمان تخمینی وظایف امروز از ظرفیت روزانه‌ات بیشتر است. '
            'یکی از وظایف را به روز دیگری منتقل کن یا زمانش را کمتر کن.',
        evidence:
            'بار امروز ${formatMinutesFa(load)}، ظرفیت امروز '
            '${formatMinutesFa(capacity)}',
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
              !t.completed &&
              t.dueDayEpoch != null &&
              t.dueDayEpoch! < today,
        )
        .length;
    suggestions.add(
      CoachSuggestion(
        key: key('overdue_streak'),
        ruleId: 'overdue_streak',
        title: 'چند روز است وظیفه عقب‌افتاده داری',
        body:
            'به‌جای اضافه کردن کار جدید، اول عقب‌افتاده‌ها را جمع کن. '
            'می‌توانی بعضی را به روزهای بعد منتقل کنی.',
        evidence:
            '${fa(overdueDays)} روز پیاپی وظیفه عقب‌افتاده؛ '
            'الان ${fa(overdueNow)} وظیفه عقب‌افتاده است',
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
    final streakBefore =
        _streakEndingAt(habit.checkedDays, today - quietDays);
    if (streakBefore < thresholds.habitMinStreak) continue;
    suggestions.add(
      CoachSuggestion(
        key: key('habit_risk_${habit.title.hashCode.abs()}'),
        ruleId: 'habit_risk',
        title: 'گیاه «${habit.title}» تشنه‌ست',
        body:
            'این گیاه ${fa(streakBefore)} روز پیاپی آب خورده و '
            '${fa(quietDays)} روزه آبیاری نشده. یه جرعهٔ کوچیک امروز '
            'کافیه؛ روزهای آبیاریت هیچ‌وقت از بین نمی‌رن.',
        evidence:
            'رگه ${fa(streakBefore)} روزه؛ '
            '${fa(quietDays)} روز بدون ثبت',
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
        title: 'فردا ${fa(tomorrow)} وظیفه داری',
        body: 'نگاهی به وظایف فردا بینداز تا امروز برایشان آماده شوی.',
        evidence: '${fa(tomorrow)} وظیفه با سررسید فردا',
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
          title: 'نرخ تکمیل این هفته پایین‌تر از هفته قبل است',
          body:
              'این هفته کمتر از هفته قبل کامل کرده‌ای. اگر بار زیاد '
              'است، چند وظیفه را سبک‌تر یا به بعد موکول کن.',
          evidence:
              'این هفته ${fa((thisRate * 100).round())}٪، '
              'هفته قبل ${fa((lastRate * 100).round())}٪',
          action: CoachAction.openTasks,
        ),
      );
    }
  }

  // --- Quit Tracker rules (4-ج): suggestions from quit data. ---
  suggestions.addAll(evaluateQuitCoachRules(data));

  return suggestions;
}

/// Quit-tracker rules (REVIEW.md §9.5). Four rules, all with
/// evidence lines, all non-shaming: a slip is a prompt to journal
/// and take one small step, never a scolding. Quit names are the
/// neutral display names (discreet mode is on by default).
List<CoachSuggestion> evaluateQuitCoachRules(CoachData data) {
  final suggestions = <CoachSuggestion>[];
  final today = data.todayEpoch;
  final now = data.now;

  String key(String ruleId) => '${ruleId}_$today';
  String fa(int n) => toPersianDigits(n.toString());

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
            title: 'لغزش بخشی از مسیر است، نه پایان آن',
            body:
                'برای «$name» لغزشی ثبت شده. ژورنال آن را کامل کن و '
                'یک قدم کوچک بردار — تایمر از نو شروع شده و رکوردت '
                'حفظ شده است.',
            evidence: 'لغزش ${fa(hoursAgo)} ساعت پیش',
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
            title: 'به مایل‌استون ${reached.milestone.label} رسیدی',
            body:
                '«$name» به ${reached.milestone.label} پاکی رسید. '
                'این رکورد واقعی است — با همین ریتم ادامه بده.',
            evidence:
                'رکورد فعلی ${formatStreakShort(q.currentStreak)}',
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
            title: '۳ روز پیاپی وسوسه برای «$name»',
            body:
                'وسوسه سه روز پشت سر هم آمده. به‌جای آن، '
                '۱۰ دقیقه «${q.replacementPathTitle}» را انجام بده؟',
            evidence: 'وسوسه در ۳ روز پیاپی ثبت شده',
            action: CoachAction.openLearning,
          ),
        );
      } else if (q.replacementHabitTitle != null) {
        suggestions.add(
          CoachSuggestion(
            key: key('quit_urge3_${q.id}'),
            ruleId: 'quit_urge_streak',
            title: '۳ روز پیاپی وسوسه برای «$name»',
            body:
                'وسوسه سه روز پشت سر هم آمده. به‌جاش '
                '«${q.replacementHabitTitle}» را انجام بده؟',
            evidence: 'وسوسه در ۳ روز پیاپی ثبت شده',
            action: CoachAction.openHabits,
          ),
        );
      } else {
        suggestions.add(
          CoachSuggestion(
            key: key('quit_urge3_${q.id}'),
            ruleId: 'quit_urge_streak',
            title: '۳ روز پیاپی وسوسه برای «$name»',
            body:
                'وسوسه سه روز پشت سر هم آمده. یک عادت جایگزین '
                'برای این ترک تعریف کن تا در لحظه وسوسه، '
                'به‌جاش آن را انجام بدهی.',
            evidence: 'وسوسه در ۳ روز پیاپی ثبت شده',
            action: CoachAction.openQuit,
          ),
        );
      }
    } else if (q.urgesToday > 0) {
      suggestions.add(
        CoachSuggestion(
          key: key('quit_urge_${q.id}'),
          ruleId: 'quit_urge_win',
          title: 'امروز ${fa(q.urgesToday)} وسوسه را رد کردی',
          body:
              'مقاومت هم دیده می‌شود، نه فقط لغزش. اگر وسوسه '
              'دوباره آمد، یک تمرین تنفس ۲ دقیقه‌ای بگیر.',
          evidence:
              '${fa(q.urgesToday)} وسوسه ثبت‌شده بدون لغزش امروز',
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
          title: 'امروز از سقف سوشیال‌مدیا گذشتی',
          body:
              'ساعت ۲۳ به بعد گوشی را کنار بگذار و فردا با سقف '
              'تازه شروع کن. یک روز بد، رکورد را پاک نمی‌کند.',
          evidence:
              'امروز ${fa(q.screenMinutesToday)} دقیقه، '
              'سقف ${fa(q.screenCapMinutes)} دقیقه',
          action: CoachAction.openQuit,
        ),
      );
    }
  }

  return suggestions;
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
