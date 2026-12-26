import '../logic/dates.dart';
import '../quit/quit_logic.dart';

/// What the coach can ask the app to do when the user accepts a
/// suggestion. Accepting NEVER moves, deletes or reschedules anything
/// by itself — it only opens the relevant screen (usually filtered),
/// and the user does the moving.
enum CoachAction {
  /// Open the task list filtered to overdue tasks.
  openOverdueTasks,

  /// Open the task list (all tasks).
  openTasks,

  /// Open the habits tab.
  openHabits,

  /// Open the goals section of the coach tab.
  openGoals,

  /// Open the learning tab.
  openLearning,

  /// Open the quit-tracker tab.
  openQuit,

  /// No navigation — the suggestion is information only.
  none,
}

/// One suggestion from the rule engine.
///
/// Every suggestion carries its [evidence]: a plain-language line
/// naming the real data behind it (e.g. «۳ وظیفه عقب‌افتاده در ۳ روز
/// گذشته»). A suggestion is never shown without its evidence line —
/// the user must be able to trace every coach statement to data.
class CoachSuggestion {
  const CoachSuggestion({
    required this.key,
    required this.ruleId,
    required this.title,
    required this.body,
    required this.evidence,
    this.action = CoachAction.none,
  });

  /// Stable per-day key: `<ruleId>_<dayEpoch>`. Feedback
  /// (accept/dismiss) is stored against this key, so dismissing a
  /// suggestion hides it for the rest of the day only.
  final String key;

  /// Which rule produced this suggestion (e.g. 'overload').
  final String ruleId;
  final String title;
  final String body;
  final String evidence;
  final CoachAction action;
}

/// Minimal task facts the rule engine needs. The engine never reads
/// the database or the UI models directly — the controller maps real
/// [TaskItem]s into these inputs, which keeps the rules pure and
/// unit-testable.
class CoachTaskInput {
  const CoachTaskInput({
    required this.dueDayEpoch,
    required this.completed,
    this.completedDayEpoch,
    this.estimatedMinutes,
    this.createdDayEpoch,
    this.projectId,
  });

  /// Day epoch of the due date, or null for "no due date".
  final int? dueDayEpoch;

  final bool completed;

  /// Day epoch the task was completed, or null if still open.
  final int? completedDayEpoch;

  /// Estimated length in minutes, or null (default applies).
  final int? estimatedMinutes;

  /// Day epoch the task was created (for weekly aggregation).
  final int? createdDayEpoch;

  /// Project id, or null for "no project" (Phase 4, specialist
  /// business coach).
  final String? projectId;
}

/// Minimal habit facts the rule engine needs.
class CoachHabitInput {
  const CoachHabitInput({
    required this.title,
    required this.streak,
    required this.checkedDays,
  });

  final String title;
  final int streak;

  /// Day epochs with a check-in.
  final Set<int> checkedDays;
}

/// Minimal quit facts the rule engine needs (Quit Tracker module).
/// The engine never reads the database directly — the coach
/// controller maps real quit data into these inputs.
class CoachQuitInput {
  const CoachQuitInput({
    required this.id,
    required this.title,
    required this.displayName,
    required this.type,
    required this.startAt,
    this.lastSlipAt,
    required this.currentStreak,
    required this.bestStreak,
    this.lastReachedMilestone,
    required this.urgesToday,
    required this.urgeDaysLast3,
    required this.screenMinutesToday,
    required this.screenCapMinutes,
    this.replacementHabitTitle,
    this.replacementPathTitle,
  });

  final String id;
  final String title;
  final String displayName;
  final QuitType type;
  final DateTime startAt;
  final DateTime? lastSlipAt;
  final Duration currentStreak;
  final Duration bestStreak;

  /// Most recent milestone reached, or null.
  final ReachedMilestone? lastReachedMilestone;

  /// Resisted urges recorded today (wins, not slips).
  final int urgesToday;

  /// Day epochs (today, today−1, today−2) with an urge event.
  final Set<int> urgeDaysLast3;

  /// Social-media minutes logged today (manual log).
  final int screenMinutesToday;

  /// Daily social cap in minutes (0 = no cap set).
  final int screenCapMinutes;

  final String? replacementHabitTitle;
  final String? replacementPathTitle;
}

/// Everything the rules and sessions read, in one snapshot.
/// Built by the coach controller from the real repositories.
class CoachData {
  const CoachData({
    required this.now,
    required this.todayTasks,
    required this.allTasks,
    required this.habits,
    required this.wakeTime,
    required this.sleepTime,
    required this.sessionsHeldThisWeek,
    this.quits = const [],
  });

  final DateTime now;

  /// Open + completed tasks due today.
  final List<CoachTaskInput> todayTasks;

  /// All live tasks (for overdue streaks and weekly trends).
  final List<CoachTaskInput> allTasks;

  final List<CoachHabitInput> habits;

  /// Profile wake/sleep times as 'HH:MM'.
  final String wakeTime;
  final String sleepTime;

  /// Coach sessions already held this week, by type
  /// ('morning'/'midday'/'evening' -> count).
  final Map<String, int> sessionsHeldThisWeek;

  /// Quit-tracker facts (empty when the module has no quits).
  final List<CoachQuitInput> quits;

  int get todayEpoch => dayEpoch(now);
}

/// One line of a coach session: a label and its real value.
class SessionLine {
  const SessionLine({required this.label, required this.value});

  final String label;
  final String value;
}

/// A generated coach session (morning / midday / evening).
/// [lines] are the data the session is based on; [suggestions] are
/// the rule-engine output relevant to this moment of the day.
/// [note] is a single reflection line derived from the data — never
/// a generic motivational sentence.
class CoachSessionDraft {
  const CoachSessionDraft({
    required this.type,
    required this.title,
    required this.lines,
    required this.suggestions,
    required this.note,
  });

  /// 'morning' | 'midday' | 'evening'.
  final String type;
  final String title;
  final List<SessionLine> lines;
  final List<CoachSuggestion> suggestions;
  final String note;
}

/// Weekly report, aggregated from the last 7 days of real data.
/// All counts come from the database; when everything is zero the
/// report is empty and the UI says so honestly instead of inventing
/// a summary.
class WeeklyReport {
  const WeeklyReport({
    required this.weekStart,
    required this.weekEnd,
    required this.tasksCreated,
    required this.tasksCompleted,
    required this.tasksOverdueNow,
    required this.habitCheckIns,
    required this.habitsWithStreak,
    required this.sessionsHeld,
    required this.suggestionsAccepted,
    required this.suggestionsDismissed,
    this.quitSlipsLast7 = 0,
    this.quitUrgesLast7 = 0,
    this.quitMilestonesLast7 = 0,
  });

  final DateTime weekStart;
  final DateTime weekEnd;
  final int tasksCreated;
  final int tasksCompleted;
  final int tasksOverdueNow;
  final int habitCheckIns;
  final int habitsWithStreak;

  /// Sessions held this week, by type.
  final Map<String, int> sessionsHeld;
  final int suggestionsAccepted;
  final int suggestionsDismissed;

  /// Quit-tracker week (0 when the module has no data).
  final int quitSlipsLast7;
  final int quitUrgesLast7;
  final int quitMilestonesLast7;

  int get totalSessions =>
      sessionsHeld.values.fold(0, (a, b) => a + b);

  bool get isEmpty =>
      tasksCreated == 0 &&
      tasksCompleted == 0 &&
      habitCheckIns == 0 &&
      totalSessions == 0 &&
      suggestionsAccepted == 0 &&
      suggestionsDismissed == 0 &&
      quitSlipsLast7 == 0 &&
      quitUrgesLast7 == 0 &&
      quitMilestonesLast7 == 0;
}
