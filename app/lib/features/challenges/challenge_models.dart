import '../../core/billing/billing_config.dart';

/// Garden challenges (Productive/Fabulous journey pattern, garden
/// voice): preset 7/21-day programs. Joining creates a REAL habit
/// through the existing habit repository — the challenge is a
/// guided path over that habit's real check-ins, never a parallel
/// fake counter.
///
/// Forgiving by design (same law as the plants): a missed day
/// never wilts anything and never resets progress. A program of
/// N days completes after N real check-in days, whenever they
/// happen; leaving is free at any time and the created habit
/// stays in the garden until the user deletes it.
///
/// Premium/free split (MONETIZATION.md is silent on challenges,
/// so this follows the brief's suggestion): the FIRST challenge a
/// free user joins is free — including rejoining that same
/// program after leaving — and the rest of the library is
/// premium. The free habit cap (5) applies on top, honestly:
/// joining never silently fails or creates an over-cap habit.

/// One preset program in the library.
class ChallengeProgram {
  const ChallengeProgram({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.days,
    required this.habitTitle,
    this.targetPerWeek = 7,
  });

  /// Stable id, persisted in enrollments + the badge hook.
  final String id;
  final String title;
  final String subtitle;

  /// Program length in check-in days (7 or 21).
  final int days;

  /// Title of the real habit created on join.
  final String habitTitle;
  final int targetPerWeek;
}

/// The preset library. Persian reference text, warm «تو» voice,
/// no medical or therapeutic claims; display uses
/// `strings.programTitle/programSubtitle/programHabit(id)` —
/// never these fields raw (habitTitle is the stored-value
/// reference for the habit created on join).
const List<ChallengeProgram> challengePrograms = [
  ChallengeProgram(
    id: 'early-morning',
    title: 'صبح زود',
    subtitle: 'یه هفته، هر روز یه کم زودتر بیدار شو و صبحت رو آروم شروع کن.',
    days: 7,
    habitTitle: 'بیدار شدن سر وقت صبح',
  ),
  ChallengeProgram(
    id: 'daily-reading',
    title: 'مطالعه روزانه',
    subtitle: 'بیست‌ویک روز، هر روز چند صفحه؛ کتاب رو مثل آبیاری روزانه ببین.',
    days: 21,
    habitTitle: 'مطالعه روزانه',
  ),
  ChallengeProgram(
    id: 'no-added-sugar',
    title: 'بدون قند افزوده',
    subtitle: 'یه هفته شیرینی رو کنار بذار و ببین ذائقه‌ت چطور عوض می‌شه.',
    days: 7,
    habitTitle: 'بدون قند افزوده',
  ),
  ChallengeProgram(
    id: 'daily-walk',
    title: 'پیاده‌روی روزانه',
    subtitle: 'یه هفته، هر روز یه پیاده‌روی کوتاه؛ حتی دور خونه هم حسابه.',
    days: 7,
    habitTitle: 'پیاده‌روی روزانه',
  ),
  ChallengeProgram(
    id: 'enough-water',
    title: 'آب کافی',
    subtitle: 'یه هفته به خودت هم مثل گیاه‌هات آب بده؛ منظم و بی‌عجله.',
    days: 7,
    habitTitle: 'آب کافی خوردن',
  ),
  ChallengeProgram(
    id: 'calm-breathing',
    title: 'تنفس آرام',
    subtitle: 'بیست‌ویک روز، هر روز چند دقیقه تنفس آروم و بی‌حواس‌پرتی.',
    days: 21,
    habitTitle: 'تنفس آرام روزانه',
  ),
];

ChallengeProgram? challengeProgramById(String id) {
  for (final program in challengePrograms) {
    if (program.id == id) return program;
  }
  return null;
}

enum ChallengeStatus { active, left, completed }

/// One user's enrollment in one program. [habitId] points at the
/// real habit created (or reused) on join.
class ChallengeEnrollment {
  const ChallengeEnrollment({
    required this.programId,
    required this.habitId,
    required this.startDayEpoch,
    required this.status,
    this.completedDayEpoch,
    this.celebrationSeen = false,
  });

  final String programId;
  final String habitId;

  /// Day epoch (see `dayEpoch`) the current run started. Check-ins
  /// before this day never count toward this run, so rejoining a
  /// program starts a fresh path over the same plant.
  final int startDayEpoch;
  final ChallengeStatus status;
  final int? completedDayEpoch;

  /// The completion celebration is shown once, then this flips.
  final bool celebrationSeen;

  ChallengeEnrollment copyWith({
    String? habitId,
    int? startDayEpoch,
    ChallengeStatus? status,
    int? completedDayEpoch,
    bool? celebrationSeen,
  }) {
    return ChallengeEnrollment(
      programId: programId,
      habitId: habitId ?? this.habitId,
      startDayEpoch: startDayEpoch ?? this.startDayEpoch,
      status: status ?? this.status,
      completedDayEpoch: completedDayEpoch ?? this.completedDayEpoch,
      celebrationSeen: celebrationSeen ?? this.celebrationSeen,
    );
  }

  Map<String, Object?> toJson() => {
    'programId': programId,
    'habitId': habitId,
    'startDayEpoch': startDayEpoch,
    'status': status.name,
    'completedDayEpoch': completedDayEpoch,
    'celebrationSeen': celebrationSeen,
  };

  static ChallengeEnrollment? fromJson(Map<String, Object?> json) {
    final programId = json['programId'];
    final habitId = json['habitId'];
    final startDayEpoch = json['startDayEpoch'];
    if (programId is! String || habitId is! String || startDayEpoch is! int) {
      return null;
    }
    final status = ChallengeStatus.values.firstWhere(
      (s) => s.name == json['status'],
      orElse: () => ChallengeStatus.left,
    );
    final completedDayEpoch = json['completedDayEpoch'];
    return ChallengeEnrollment(
      programId: programId,
      habitId: habitId,
      startDayEpoch: startDayEpoch,
      status: status,
      completedDayEpoch: completedDayEpoch is int ? completedDayEpoch : null,
      celebrationSeen: json['celebrationSeen'] == true,
    );
  }
}

/// Progress of one enrollment, computed from the habit's REAL
/// checked days.
class ChallengeProgress {
  const ChallengeProgress({
    required this.doneDays,
    required this.totalDays,
    required this.todayDone,
    required this.elapsedDays,
  });

  /// Check-in days inside this run, capped at [totalDays] for
  /// display. Missed days simply do not fill a dot — the path
  /// stays open until the check-ins are done.
  final int doneDays;
  final int totalDays;
  final bool todayDone;

  /// Calendar days since the run started (today = 1), for honest
  /// «روز X مسیر» copy even when check-ins lag behind.
  final int elapsedDays;

  bool get isComplete => doneDays >= totalDays;
  double get fraction =>
      totalDays <= 0 ? 0 : (doneDays / totalDays).clamp(0.0, 1.0);
}

/// Computes [ChallengeProgress] from real [checkedDays] (day
/// epochs). Only days on/after the run's start count.
ChallengeProgress challengeProgress({
  required ChallengeProgram program,
  required ChallengeEnrollment enrollment,
  required Set<int> checkedDays,
  required int todayEpoch,
}) {
  final done = checkedDays
      .where((day) => day >= enrollment.startDayEpoch && day <= todayEpoch)
      .length;
  final elapsed = todayEpoch - enrollment.startDayEpoch + 1;
  return ChallengeProgress(
    doneDays: done > program.days ? program.days : done,
    totalDays: program.days,
    todayDone: checkedDays.contains(todayEpoch),
    elapsedDays: elapsed < 1 ? 1 : elapsed,
  );
}

/// Library gate: premium users join anything; a free user's first
/// challenge is free, and rejoining that same first program stays
/// free (leaving must never lock you out of your own first path).
bool canJoinChallengeLibrary({
  required String programId,
  required bool isPremium,
  required String? firstJoinedProgramId,
}) {
  if (isPremium) return true;
  return firstJoinedProgramId == null || firstJoinedProgramId == programId;
}

/// Habit-cap gate for a join that would CREATE a habit. Reusing
/// the enrollment's existing habit never touches the cap. When
/// this returns true the caller shows the existing habit-cap
/// paywall moment — joining must never silently fail.
bool joinBlockedByHabitCap({
  required int activeHabitCount,
  required bool isPremium,
  required bool reusingExistingHabit,
}) {
  if (isPremium || reusingExistingHabit) return false;
  return activeHabitCount >= BillingConfig.freeHabitCap;
}
