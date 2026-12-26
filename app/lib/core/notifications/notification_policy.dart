/// Notification policy (competitor round, workstream 5): the daily
/// cap, quiet hours, the warm garden voice every notification
/// speaks in, and the priming re-ask rule. Pure Dart — no plugin,
/// no platform code — so every rule is unit-testable
/// (test/notification_policy_test.dart).
///
/// ## The promise the priming screen makes, enforced here
/// * At most [NotificationPolicy.maxPerDay] garden notifications a
///   day (DESIGN-RESEARCH pattern 10). A reminder that would be
///   the third one that day is not scheduled; the scheduler
///   records it as `capped` so the state is honest, never silent.
/// * Quiet hours: nothing garden-voiced fires while the user
///   sleeps. The window comes from the personalization wake/sleep
///   times when a profile exists, else 23:00–07:00. A reminder
///   landing inside quiet hours is deferred to the wake edge —
///   it still arrives, just after sleep, never during it.
/// * Exempt, always: alarms the user explicitly started — the
///   focus/break ringing alarm (and its snooze). Those are not
///   "notifications from the garden", they are the user's own
///   alarm clock; the cap and quiet hours never touch them
///   ([decideNotification] `exempt: true`, and the focus path in
///   notification_service.dart never consults this policy).
///
/// ## Voice
/// Warm «تو», garden metaphors, zero guilt: a missed day is a
/// thirsty plant waiting, never a broken streak or a scolding.
/// Every string a notification can show is built here, and the
/// priming preview cards render these exact builders, so what the
/// user sees in priming is byte-for-byte what later arrives.
library;

import '../l10n/app_locale.dart';
import '../l10n/strings_shell_misc.dart';

/// A daily quiet window in minutes-of-day, e.g. 23:00–07:00.
/// [startMinutes] is inclusive, [endMinutes] exclusive; the window
/// may wrap past midnight (the normal sleep case).
class QuietHours {
  const QuietHours({required this.startMinutes, required this.endMinutes});

  /// Default when no wake/sleep personalization exists yet.
  static const QuietHours fallback = QuietHours(
    startMinutes: 23 * 60,
    endMinutes: 7 * 60,
  );

  /// Quiet = sleep → wake, from the profile's personalization
  /// times (`HH:MM`). Unparseable or identical times fall back to
  /// [fallback] rather than guessing a window.
  factory QuietHours.fromWakeSleep({
    required String? wakeTime,
    required String? sleepTime,
  }) {
    final wake = _parseHHmm(wakeTime);
    final sleep = _parseHHmm(sleepTime);
    if (wake == null || sleep == null || wake == sleep) return fallback;
    return QuietHours(startMinutes: sleep, endMinutes: wake);
  }

  final int startMinutes;
  final int endMinutes;

  bool get _wraps => startMinutes > endMinutes;

  /// True when [time]'s local clock sits inside the window.
  bool contains(DateTime time) {
    final minute = time.hour * 60 + time.minute;
    if (_wraps) return minute >= startMinutes || minute < endMinutes;
    return minute >= startMinutes && minute < endMinutes;
  }

  /// The first moment at or after [time] outside the window: [time]
  /// itself when already allowed, else the next wake edge
  /// ([endMinutes] today or tomorrow, seconds zeroed).
  DateTime nextAllowed(DateTime time) {
    if (!contains(time)) return time;
    final endToday = DateTime(
      time.year,
      time.month,
      time.day,
      endMinutes ~/ 60,
      endMinutes % 60,
    );
    return endToday.isAfter(time)
        ? endToday
        : endToday.add(const Duration(days: 1));
  }

  /// Persian clock label, e.g. «۲۳:۰۰ تا ۰۷:۰۰», for priming copy.
  String get labelFa => labelFor(const AppStrings(AppLanguage.fa));

  String labelFor(AppStrings s) =>
      s.smTo.smArgs([_clock(s, startMinutes), _clock(s, endMinutes)]);

  @override
  bool operator ==(Object other) =>
      other is QuietHours &&
      other.startMinutes == startMinutes &&
      other.endMinutes == endMinutes;

  @override
  int get hashCode => Object.hash(startMinutes, endMinutes);
}

int? _parseHHmm(String? value) {
  if (value == null) return null;
  final parts = value.split(':');
  if (parts.length != 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return null;
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return hour * 60 + minute;
}

String _clock(AppStrings s, int minutesOfDay) {
  String two(int v) => s.digits(v.toString().padLeft(2, '0'));
  return '${two(minutesOfDay ~/ 60)}:${two(minutesOfDay % 60)}';
}

/// Cap + quiet hours together; the scheduler's single source.
class NotificationPolicy {
  const NotificationPolicy({
    this.maxPerDay = 2,
    this.quietHours = QuietHours.fallback,
  });

  /// DESIGN-RESEARCH pattern 10: morning plan + evening watering.
  final int maxPerDay;
  final QuietHours quietHours;
}

enum NotificationDecisionKind {
  /// Schedule at the requested trigger.
  scheduled,

  /// Trigger sat in quiet hours; schedule at the wake edge.
  deferredQuiet,

  /// Would exceed the daily cap; do not schedule.
  capped,

  /// User-started alarm; cap and quiet hours do not apply.
  exempt,
}

class NotificationDecision {
  const NotificationDecision(this.kind, this.effectiveTrigger);

  final NotificationDecisionKind kind;

  /// When it will fire (== requested trigger unless deferred).
  final DateTime effectiveTrigger;

  bool get allowed => kind != NotificationDecisionKind.capped;
}

/// Decides one garden notification against the policy.
///
/// [existingTriggers] are the triggers of garden notifications
/// already scheduled (the scheduler reads them from
/// `scheduled_notifications`, excluding the reminder being
/// re-synced). The cap counts the local calendar day of the
/// *effective* (post-deferral) trigger, so a 23:30 reminder
/// deferred to 07:00 tomorrow competes with tomorrow's two, not
/// today's. [exempt] is for user-started alarms only.
NotificationDecision decideNotification({
  required DateTime trigger,
  required Iterable<DateTime> existingTriggers,
  required NotificationPolicy policy,
  bool exempt = false,
}) {
  if (exempt) {
    return NotificationDecision(NotificationDecisionKind.exempt, trigger);
  }
  final effective = policy.quietHours.nextAllowed(trigger);
  final sameDay = existingTriggers.where(
    (t) =>
        t.year == effective.year &&
        t.month == effective.month &&
        t.day == effective.day,
  );
  if (sameDay.length >= policy.maxPerDay) {
    return NotificationDecision(NotificationDecisionKind.capped, effective);
  }
  return NotificationDecision(
    effective == trigger
        ? NotificationDecisionKind.scheduled
        : NotificationDecisionKind.deferredQuiet,
    effective,
  );
}

/// Every notification string, in the garden's voice. The priming
/// preview renders these builders with sample values, so the
/// preview can never drift from what actually arrives.
class GardenNotificationCopy {
  const GardenNotificationCopy._();

  /// Task reminder (the only garden notification scheduled today).
  /// [gardenName] is the user's named garden when set.
  static ({String title, String body}) taskReminder({
    required String taskTitle,
    String? gardenName,
    AppStrings s = const AppStrings(AppLanguage.fa),
  }) {
    final name = gardenName?.trim();
    return (
      title: (name == null || name.isEmpty) ? s.smYourGardenIsCallingYou : name,
      body: s.smIsWaitingForYouOnTodayS.smArgs([taskTitle]),
    );
  }

  /// Morning plan preview (priming sample; same voice/builders).
  static ({String title, String body}) morningPlan({
    String? gardenName,
    AppStrings s = const AppStrings(AppLanguage.fa),
  }) {
    final name = gardenName?.trim();
    return (
      title: (name == null || name.isEmpty) ? s.smGoodMorningGardener : name,
      body: s.smYourTodaySPathIsReadyStart,
    );
  }

  /// Evening watering preview (priming sample). A missed habit is
  /// thirsty, never dead, never a scolding (DESIGN-RESEARCH 10).
  static ({String title, String body}) watering({
    required String habitTitle,
    String? gardenName,
    AppStrings s = const AppStrings(AppLanguage.fa),
  }) {
    final name = gardenName?.trim();
    return (
      title: (name == null || name.isEmpty)
          ? s.smAGlassOfWaterForYourGarden
          : name,
      body: s.smPlantIsThirstyAndWaitingForYou.smArgs([habitTitle]),
    );
  }

  /// Focus alarm copy (exempt from cap/quiet — see file doc).
  static ({String title, String body}) get focusDone =>
      focusDoneFor(const AppStrings(AppLanguage.fa));

  static ({String title, String body}) focusDoneFor(AppStrings s) =>
      (title: s.smTheRiverReachedRest, body: s.smYourFocusIsDoneADeepBreath);
  static ({String title, String body}) get breakDone =>
      breakDoneFor(const AppStrings(AppLanguage.fa));

  static ({String title, String body}) breakDoneFor(AppStrings s) =>
      (title: s.smRestIsOver, body: s.smYourGardenIsReadyComeBackTo);
  static ({String title, String body}) get snoozeDone =>
      snoozeDoneFor(const AppStrings(AppLanguage.fa));

  static ({String title, String body}) snoozeDoneFor(AppStrings s) => (
    title: s.smYourGardenIsWaitingForYou,
    body: s.smMinutesPassedContinueWheneverYouAreReady,
  );
}

/// Priming re-ask rule (never re-nag):
///
/// The pre-permission screen is offered automatically **once** —
/// on the onboarding focus step, a moment of value right before
/// the first seed is planted. Choosing «فعلاً نه» (or finishing
/// onboarding without enabling) is final for automatic prompts:
/// the app never pops the priming screen, and never fires the
/// system permission dialog, on its own again. The only way back
/// is user-initiated: the reminder-reliability page (settings)
/// always shows the same preview + «فعال کن» when notifications
/// are off, because arriving there *is* the user asking.
///
/// [primingSeen] is persisted (see NotificationPrimingStore);
/// permission already granted also suppresses priming forever.
bool shouldOfferPriming({
  required bool primingSeen,
  required bool permissionGranted,
}) => !primingSeen && !permissionGranted;
