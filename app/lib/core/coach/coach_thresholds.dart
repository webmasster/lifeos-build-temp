/// Coach thresholds — the numbers behind every rule.
///
/// All thresholds are adjustable by the user (stored in Settings,
/// see [AppSettings]) and have safe defaults from the audit. A rule
/// never fires on a hardcoded magic number hidden in code: every
/// number a rule uses comes from here, so the user can see and
/// change why the coach said what it said.
class CoachThresholds {
  const CoachThresholds({
    this.overloadBufferPercent = 20,
    this.mealsMinutes = 90,
    this.commuteMinutes = 0,
    this.overdueDays = 3,
    this.habitRiskDays = 3,
    this.habitMinStreak = 3,
    this.defaultTaskMinutes = 30,
  });

  /// Percentage of waking time kept as buffer (audit: 20%).
  /// Valid range 0..50.
  final int overloadBufferPercent;

  /// Minutes per day reserved for meals (audit default: 90).
  final int mealsMinutes;

  /// Minutes per day reserved for commuting (default: 0).
  final int commuteMinutes;

  /// Consecutive days with overdue tasks before the coach suggests
  /// reducing load (audit example: 3).
  final int overdueDays;

  /// Days without a check-in before a habit is "at risk".
  final int habitRiskDays;

  /// Minimum streak for a habit to be worth warning about.
  final int habitMinStreak;

  /// Assumed length (minutes) of a task with no estimate.
  final int defaultTaskMinutes;

  CoachThresholds copyWith({
    int? overloadBufferPercent,
    int? mealsMinutes,
    int? commuteMinutes,
    int? overdueDays,
    int? habitRiskDays,
    int? habitMinStreak,
    int? defaultTaskMinutes,
  }) {
    return CoachThresholds(
      overloadBufferPercent:
          overloadBufferPercent ?? this.overloadBufferPercent,
      mealsMinutes: mealsMinutes ?? this.mealsMinutes,
      commuteMinutes: commuteMinutes ?? this.commuteMinutes,
      overdueDays: overdueDays ?? this.overdueDays,
      habitRiskDays: habitRiskDays ?? this.habitRiskDays,
      habitMinStreak: habitMinStreak ?? this.habitMinStreak,
      defaultTaskMinutes: defaultTaskMinutes ?? this.defaultTaskMinutes,
    );
  }

  /// Clamps every value into its valid range (used when loading
  /// stored settings, so a bad stored value can never break a rule).
  CoachThresholds clamped() {
    return CoachThresholds(
      overloadBufferPercent: overloadBufferPercent.clamp(0, 50),
      mealsMinutes: mealsMinutes.clamp(0, 300),
      commuteMinutes: commuteMinutes.clamp(0, 300),
      overdueDays: overdueDays.clamp(1, 14),
      habitRiskDays: habitRiskDays.clamp(1, 14),
      habitMinStreak: habitMinStreak.clamp(1, 30),
      defaultTaskMinutes: defaultTaskMinutes.clamp(5, 480),
    );
  }
}
