import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/logic/notification_logic.dart';
import 'package:personal_life_os/core/notifications/alarm_sound.dart';
import 'package:personal_life_os/core/notifications/notification_policy.dart';
import 'package:personal_life_os/core/notifications/notification_scheduler.dart';
import 'package:personal_life_os/core/notifications/notification_service.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/tasks/task_models.dart';

/// Fake platform service that records calls and reports success.
class FakeNotificationService implements NotificationService {
  final scheduled = <String, DateTime>{};
  final cancelled = <String>[];
  var cancelAllCount = 0;

  @override
  Future<void> init() async {}

  @override
  bool get isAvailable => true;

  @override
  Future<bool> scheduleTaskReminder({
    required String taskId,
    required String title,
    required String body,
    required DateTime triggerAt,
  }) async {
    scheduled[taskId] = triggerAt;
    return true;
  }

  @override
  Future<void> cancelTaskReminder(String taskId) async {
    cancelled.add(taskId);
  }

  @override
  Future<bool> scheduleFocusAlarm({
    required DateTime triggerAt,
    required String title,
    required String body,
    AlarmSound sound = AlarmSound.chime,
    String payload = 'focus_alarm:focus',
  }) async {
    scheduled['focus'] = triggerAt;
    return true;
  }

  @override
  Future<void> cancelFocusAlarm() async {
    cancelled.add('focus');
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
  }
}

TaskItem taskWithDue(DateTime dueAt, int notifyMinutesBefore) {
  final now = DateTime.now();
  return TaskItem(
    id: 'task-1',
    title: 'قرار',
    dueAt: dueAt,
    notifyMinutesBefore: notifyMinutesBefore,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('computeReminderTrigger', () {
    final now = DateTime(2026, 11, 11, 9, 0);
    final due = DateTime(2026, 11, 11, 11, 0);

    test('fires N minutes before the due time', () {
      expect(
        computeReminderTrigger(dueAt: due, notifyMinutesBefore: 30, now: now),
        DateTime(2026, 11, 11, 10, 30),
      );
    });

    test('0 minutes (no reminder) -> null', () {
      expect(
        computeReminderTrigger(dueAt: due, notifyMinutesBefore: 0, now: now),
        isNull,
      );
    });

    test('no due time -> null', () {
      expect(
        computeReminderTrigger(dueAt: null, notifyMinutesBefore: 30, now: now),
        isNull,
      );
    });

    test('trigger already past -> null', () {
      expect(
        computeReminderTrigger(
          dueAt: DateTime(2026, 11, 11, 9, 20),
          notifyMinutesBefore: 30,
          now: now,
        ),
        isNull,
      );
    });
  });

  test('reminder choices and labels', () {
    expect(reminderChoices, [0, 10, 30, 60]);
    expect(reminderLabel(0), 'بدون یادآوری');
    expect(reminderLabel(60), '۱ ساعت قبل');
  });

  test('notificationIdForTask is stable and non-negative', () {
    expect(notificationIdForTask('abc'), notificationIdForTask('abc'));
    expect(notificationIdForTask('abc'), isNot(notificationIdForTask('abd')));
    expect(notificationIdForTask('abc'), greaterThanOrEqualTo(0));
  });

  group('NotificationScheduler with a fake service', () {
    late AppDatabase db;
    late FakeNotificationService fake;
    late NotificationScheduler scheduler;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      // FK 787: scheduled_notifications.task_id REFERENCES tasks(id)
      // with PRAGMA foreign_keys = ON, so the parent task row must
      // exist before syncTaskReminder records a reminder for it.
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await db.customInsert(
        'INSERT INTO tasks (id, title, created_at, updated_at) '
        'VALUES (?, ?, ?, ?)',
        variables: [
          Variable.withString('task-1'),
          Variable.withString('قرار'),
          Variable.withInt(nowMs),
          Variable.withInt(nowMs),
        ],
      );
      fake = FakeNotificationService();
      // Explicit policy with an empty quiet window: these tests
      // pin trigger math, and must not defer at night (cap/quiet
      // enforcement itself is covered in
      // notification_policy_test.dart).
      scheduler = NotificationScheduler(
        fake,
        NotificationStore(db),
        policy: const NotificationPolicy(
          quietHours: QuietHours(startMinutes: 0, endMinutes: 0),
        ),
      );
    });

    test('schedules a future reminder and records it', () async {
      final due = DateTime.now().add(const Duration(hours: 2));
      final task = taskWithDue(due, 30);
      final accepted = await scheduler.syncTaskReminder(
        task,
        notificationsEnabled: true,
      );
      expect(accepted, isTrue);
      expect(
        fake.scheduled['task-1'],
        due.subtract(const Duration(minutes: 30)),
      );
      final rows = await NotificationStore(db).listAll();
      expect(rows.length, 1);
      expect(rows.first.read<String>('status'), 'scheduled');
    });

    test('disabled notifications cancel instead of scheduling', () async {
      final due = DateTime.now().add(const Duration(hours: 2));
      final task = taskWithDue(due, 30);
      await scheduler.syncTaskReminder(task, notificationsEnabled: true);
      final accepted = await scheduler.syncTaskReminder(
        task,
        notificationsEnabled: false,
      );
      expect(accepted, isFalse);
      expect(fake.cancelled, contains('task-1'));
      final rows = await NotificationStore(db).listAll();
      expect(rows.first.read<String>('status'), 'cancelled');
    });

    test('no reminder choice cancels instead of scheduling', () async {
      final due = DateTime.now().add(const Duration(hours: 2));
      final task = taskWithDue(due, 0);
      final accepted = await scheduler.syncTaskReminder(
        task,
        notificationsEnabled: true,
      );
      expect(accepted, isFalse);
      expect(fake.scheduled, isEmpty);
    });

    test('cancelAllReminders cancels the service and the store', () async {
      final due = DateTime.now().add(const Duration(hours: 2));
      await scheduler.syncTaskReminder(
        taskWithDue(due, 30),
        notificationsEnabled: true,
      );
      await scheduler.cancelAllReminders();
      expect(fake.cancelAllCount, 1);
      final rows = await NotificationStore(db).listAll();
      expect(rows.first.read<String>('status'), 'cancelled');
    });
  });
}
