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

/// Persian label for a reminder choice.
String reminderLabel(int minutesBefore) {
  switch (minutesBefore) {
    case 0:
      return 'بدون یادآوری';
    case 10:
      return '۱۰ دقیقه قبل';
    case 30:
      return '۳۰ دقیقه قبل';
    case 60:
      return '۱ ساعت قبل';
    default:
      return '$minutesBefore دقیقه قبل';
  }
}
