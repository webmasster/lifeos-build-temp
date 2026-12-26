import '../../core/logic/dates.dart';

/// Forgiving streaks — reserve drops «قطره ذخیره»
///
/// (DESIGN-RESEARCH.md pattern 7: a forgiving streak plus a
/// cumulative watering count, never a fragile number that resets
/// to zero and punishes. COMPETITORS.md: تارگتیو's streak shield
/// proves Iranian users already know this language; Habitica's
/// punishment loop is the anti-pattern this avoids.)
///
/// Rules (exact):
///
/// * Every [wateringDaysPerDrop] cumulative watering days of a
///   habit earn one reserve drop. Cumulative means lifetime
///   check-in days — the count never goes down.
/// * At most [reserveDropCap] drops are held ready. A drop earned
///   while the reserve is full is NOT lost: it stays as a pending
///   credit and moves into the reserve as soon as a drop is spent.
///   Invariant: `earned == balance + pending + spent`.
/// * The thirsty grace is the existing plant rule:
///   `grace = ceil(7 / targetPerWeek) + 1` days. Missed days
///   inside the grace never break the streak and never spend a
///   drop — the garden already forgives them.
/// * A drop is auto-spent only on the day the plant *would* turn
///   thirsty (`daysSinceLastCovered == grace + 1`) and only while
///   a streak chain is alive. That day becomes a protected day:
///   the plant does not turn thirsty, the streak counts it, and
///   the grace clock restarts from it. One drop therefore covers
///   one would-be-thirsty day plus the grace days around it.
/// * Spending for *today* is provisional by construction: if the
///   user waters later today, the replay sees a watering day
///   instead of a missed day and the drop is simply never spent.
///   Copy must say so («با آبیاری امروز قطره‌ات سر جایش می‌ماند»).
/// * If no drop is available on the would-be-thirsty day, the
///   chain ends gently: the plant turns thirsty (never dies, the
///   stage never drops) and the cumulative watering count is
///   kept. Further missed days spend nothing — drops are never
///   burned protecting an already-ended chain, and the balance
///   can never go negative.
/// * The forgiving streak counts covered days (watered +
///   protected) in the current chain. Grace days between covered
///   days do not break it and do not inflate it.
///
/// Derivation: a deterministic replay over the existing
/// `habit_logs` day epochs. No new storage, no migration — the
/// same history always produces the same drops, including for
/// habits that existed before this feature shipped.

/// Cumulative watering days that earn one reserve drop.
const int wateringDaysPerDrop = 7;

/// Maximum drops held ready at once (overflow stays pending).
const int reserveDropCap = 3;

/// The thirsty grace in days for a weekly [targetPerWeek],
/// identical to the plant rule in `garden_plant.dart` for the
/// stored 1..7 range. A target of 0 or less means "every day",
/// matching `weeklyProgress` in habit_logic.dart.
int thirstyGraceDays(int targetPerWeek) {
  final target = targetPerWeek <= 0 ? 7 : targetPerWeek.clamp(1, 7);
  return (7 / target).ceil() + 1;
}

/// Reserve-drop state for one habit, derived by replay.
class ReserveDropState {
  const ReserveDropState({
    required this.cumulativeWateringDays,
    required this.balance,
    required this.pendingCredits,
    required this.earnedTotal,
    required this.spentTotal,
    required this.protectedDays,
    required this.forgivingStreak,
    required this.chainAlive,
    required this.wateringDaysToNextDrop,
  });

  /// The empty state (no watering yet).
  static const empty = ReserveDropState(
    cumulativeWateringDays: 0,
    balance: 0,
    pendingCredits: 0,
    earnedTotal: 0,
    spentTotal: 0,
    protectedDays: <int>{},
    forgivingStreak: 0,
    chainAlive: false,
    wateringDaysToNextDrop: wateringDaysPerDrop,
  );

  /// Lifetime watering days up to today («روزهای آبیاری»).
  /// Never decreases when days are missed.
  final int cumulativeWateringDays;

  /// Drops ready to protect a day right now (0..[reserveDropCap]).
  final int balance;

  /// Earned drops waiting for a free slot in the reserve.
  final int pendingCredits;

  /// Drops earned over the habit's life.
  final int earnedTotal;

  /// Drops auto-spent protecting missed days over the habit's life.
  final int spentTotal;

  /// Day epochs a drop has protected (including, provisionally,
  /// today when today would otherwise be a thirsty day).
  final Set<int> protectedDays;

  /// Covered days (watered + protected) in the current chain.
  /// 0 when no chain is alive.
  final int forgivingStreak;

  /// Whether a streak chain is currently alive (the plant is not
  /// past its grace without protection).
  final bool chainAlive;

  /// Watering days still needed to earn the next drop (1..7).
  final int wateringDaysToNextDrop;

  /// True when a drop is protecting [day] (a day epoch).
  bool protectsDay(int day) => protectedDays.contains(day);

  /// True when a drop is provisionally protecting today.
  bool protectsToday({DateTime? now}) =>
      protectsDay(dayEpoch(now ?? DateTime.now()));
}

/// Replays [checkedDays] (day epochs, see `dates.dart`) for a
/// habit with weekly [targetPerWeek] and returns its reserve-drop
/// state as of [now]. Pure and deterministic: no database, no
/// hidden clock. Check-ins after today are ignored (clock skew
/// must not mint drops from the future).
ReserveDropState resolveReserveDrops({
  required Set<int> checkedDays,
  required int targetPerWeek,
  DateTime? now,
}) {
  final today = dayEpoch(now ?? DateTime.now());
  final grace = thirstyGraceDays(targetPerWeek);
  final watered = checkedDays.where((d) => d <= today).toSet();
  if (watered.isEmpty) return ReserveDropState.empty;

  final firstDay = watered.reduce((a, b) => a < b ? a : b);

  var cumulative = 0;
  var balance = 0;
  var pending = 0;
  var earned = 0;
  var spent = 0;
  var streak = 0;
  var chainAlive = false;
  int? lastCovered;
  final protectedDays = <int>{};

  for (var day = firstDay; day <= today; day++) {
    if (watered.contains(day)) {
      cumulative++;
      // Earn: every 7th cumulative watering day. Overflow waits
      // as a pending credit instead of evaporating.
      if (cumulative % wateringDaysPerDrop == 0) {
        earned++;
        if (balance < reserveDropCap) {
          balance++;
        } else {
          pending++;
        }
      }
      // Chain: watering inside the grace (or on the would-be
      // thirsty day itself) continues it; watering after an
      // unprotected thirsty day starts a fresh, welcome chain.
      if (chainAlive && lastCovered != null && day - lastCovered <= grace + 1) {
        streak++;
      } else {
        streak = 1;
      }
      chainAlive = true;
      lastCovered = day;
    } else if (chainAlive &&
        lastCovered != null &&
        day - lastCovered == grace + 1) {
      // The would-be thirsty day. Spend a drop if one is ready;
      // otherwise the chain ends here, gently, and the reserve
      // stays untouched for the next chain.
      if (balance > 0) {
        balance--;
        spent++;
        protectedDays.add(day);
        streak++;
        lastCovered = day;
        // A pending credit takes the freed slot immediately.
        if (pending > 0 && balance < reserveDropCap) {
          pending--;
          balance++;
        }
      } else {
        chainAlive = false;
        streak = 0;
      }
    }
    // Missed days inside the grace, and missed days after the
    // chain has ended, spend nothing and break nothing further.
  }

  return ReserveDropState(
    cumulativeWateringDays: cumulative,
    balance: balance,
    pendingCredits: pending,
    earnedTotal: earned,
    spentTotal: spent,
    protectedDays: protectedDays,
    forgivingStreak: chainAlive ? streak : 0,
    chainAlive: chainAlive,
    wateringDaysToNextDrop:
        wateringDaysPerDrop - (cumulative % wateringDaysPerDrop),
  );
}
