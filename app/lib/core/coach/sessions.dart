import '../l10n/app_locale.dart';
import '../l10n/strings_learning_coach.dart';
import 'capacity.dart';
import 'coach_models.dart';
import 'coach_thresholds.dart';

/// Builds the three coach sessions from a [CoachData] snapshot.
/// Sessions are generated on demand from real data — never scheduled
/// fake content. Each session shows the data it is based on, and its
/// single reflection [CoachSessionDraft.note] is derived from that
/// data, never a generic motivational sentence.

CoachSessionDraft buildMorningSession(
  CoachData data,
  CoachThresholds thresholds,
  List<CoachSuggestion> suggestions, [
  AppStrings strings = const AppStrings(AppLanguage.fa),
]) {
  String num(int n) => strings.digits(n.toString());
  final today = data.todayEpoch;
  final openToday = data.todayTasks.where((t) => !t.completed).toList();
  final doneToday = data.todayTasks.where((t) => t.completed).length;
  final capacity = dailyCapacityMinutes(
    wakeTime: data.wakeTime,
    sleepTime: data.sleepTime,
    thresholds: thresholds,
  );
  final load = estimatedLoadMinutes(data.todayTasks, thresholds);
  final habitsDue = data.habits
      .where((h) => !h.checkedDays.contains(today))
      .length;
  final topTasks = List<CoachTaskInput>.from(openToday)
    ..sort((a, b) {
      final aDue = a.dueDayEpoch ?? 1 << 30;
      final bDue = b.dueDayEpoch ?? 1 << 30;
      return aDue.compareTo(bDue);
    });

  final lines = <SessionLine>[
    SessionLine(
      label: strings.lcSesTodayTasks,
      value: strings.lcSesTasksValue(
        num(data.todayTasks.length),
        num(doneToday),
      ),
    ),
    SessionLine(
      label: strings.lcSesCapacity,
      value: strings.lcSesCapacityValue(
        formatMinutesFa(load, strings),
        formatMinutesFa(capacity, strings),
      ),
    ),
    SessionLine(
      label: strings.lcSesTodayHabits,
      value: habitsDue == 0
          ? strings.lcSesAllLogged
          : strings.lcSesHabitsPending(num(habitsDue)),
    ),
  ];

  String note;
  if (data.todayTasks.isEmpty && data.habits.isEmpty) {
    note = strings.lcSesMorningNoteEmpty;
  } else if (load > capacity && capacity > 0) {
    note = strings.lcSesMorningNoteOverload;
  } else if (topTasks.isNotEmpty) {
    note = strings.lcSesMorningNoteTop;
  } else {
    note = strings.lcSesMorningNoteHabits;
  }

  return CoachSessionDraft(
    type: 'morning',
    title: strings.lcSesMorningTitle,
    lines: lines,
    suggestions: suggestions,
    note: note,
  );
}

CoachSessionDraft buildMiddaySession(
  CoachData data,
  CoachThresholds thresholds,
  List<CoachSuggestion> suggestions, [
  AppStrings strings = const AppStrings(AppLanguage.fa),
]) {
  String num(int n) => strings.digits(n.toString());
  final total = data.todayTasks.length;
  final done = data.todayTasks.where((t) => t.completed).length;
  final remaining = total - done;
  final habitsDone = data.habits
      .where((h) => h.checkedDays.contains(data.todayEpoch))
      .length;

  final lines = <SessionLine>[
    SessionLine(
      label: strings.lcSesProgressNoon,
      value: total == 0
          ? strings.lcSesNoTaskToday
          : strings.lcSesTasksDoneValue(num(done), num(total)),
    ),
    SessionLine(
      label: strings.lcSesRemaining,
      value: remaining == 0
          ? strings.lcSesNothingLeft
          : strings.lcSesTasksValueOnly(num(remaining)),
    ),
    SessionLine(
      label: strings.lcSesHabitsLoggedToday,
      value: data.habits.isEmpty
          ? strings.lcSesNoHabitLogged
          : strings.lcOfTotal(num(habitsDone), num(data.habits.length)),
    ),
  ];

  String note;
  if (total == 0) {
    note = strings.lcSesMiddayNoteNone;
  } else if (done == total) {
    note = strings.lcSesMiddayNoteAllDone;
  } else if (done * 2 < total) {
    note = strings.lcSesMiddayNoteLessHalf;
  } else {
    note = strings.lcSesMiddayNoteMost;
  }

  return CoachSessionDraft(
    type: 'midday',
    title: strings.lcSesMiddayTitle,
    lines: lines,
    suggestions: suggestions,
    note: note,
  );
}

CoachSessionDraft buildEveningSession(
  CoachData data,
  CoachThresholds thresholds,
  List<CoachSuggestion> suggestions, [
  AppStrings strings = const AppStrings(AppLanguage.fa),
]) {
  String num(int n) => strings.digits(n.toString());
  final total = data.todayTasks.length;
  final done = data.todayTasks.where((t) => t.completed).length;
  final overdueNow = data.allTasks
      .where(
        (t) =>
            !t.completed &&
            t.dueDayEpoch != null &&
            t.dueDayEpoch! < data.todayEpoch,
      )
      .length;
  final habitsDone = data.habits
      .where((h) => h.checkedDays.contains(data.todayEpoch))
      .length;
  final activeStreaks = data.habits.where((h) => h.streak > 0).length;

  final lines = <SessionLine>[
    SessionLine(
      label: strings.lcSesDoneVsPlan,
      value: total == 0
          ? strings.lcSesNoTaskWas
          : strings.lcTasksOf(num(done), num(total)),
    ),
    SessionLine(
      label: strings.lcSesOverdue,
      value: overdueNow == 0
          ? strings.lcSesNoOverdue
          : strings.lcSesOverdueValue(num(overdueNow)),
    ),
    SessionLine(
      label: strings.lcSesTodayHabits,
      value: data.habits.isEmpty
          ? strings.lcSesNoHabitLogged
          : strings.lcSesHabitsValue(
              num(habitsDone),
              num(data.habits.length),
              num(activeStreaks),
            ),
    ),
  ];

  String note;
  if (total > 0 && done == total && overdueNow == 0) {
    note = strings.lcSesEveningNotePerfect;
  } else if (overdueNow > 0) {
    note = strings.lcSesEveningNoteOverdue(num(overdueNow));
  } else if (total == 0) {
    note = strings.lcSesEveningNoteNone;
  } else {
    note = strings.lcSesEveningNoteLeft(num(total - done));
  }

  return CoachSessionDraft(
    type: 'evening',
    title: strings.lcSesEveningTitle,
    lines: lines,
    suggestions: suggestions,
    note: note,
  );
}
