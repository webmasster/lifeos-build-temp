import '../l10n/app_locale.dart';

/// Pure notification-trigger math. No plugin, no platform code —
/// fully unit-testable.
///
/// A task reminder fires [notifyMinutesBefore] minutes before the
/// task's due time. Returns null when there is nothing to schedule:
/// no due time, reminders disabled (<= 0), or the trigger time has
/// already passed.
DateTime? computeReminderTrigger({
  required DateTime? dueAt,
  required int notifyMinutesBefore,
  required DateTime now,
}) {
  if (dueAt == null || notifyMinutesBefore <= 0) return null;
  final trigger = dueAt.subtract(Duration(minutes: notifyMinutesBefore));
  if (!trigger.isAfter(now)) return null;
  return trigger;
}

/// Reminder choices offered in the task editor (minutes before due).
/// 0 = no reminder.
const reminderChoices = <int>[0, 10, 30, 60];

/// Persian reference label for a reminder choice; display sites
/// use `AppStrings.reminderLabel` (already localized).
String reminderLabel(int minutesBefore) =>
    const AppStrings(AppLanguage.fa).reminderLabel(minutesBefore);
