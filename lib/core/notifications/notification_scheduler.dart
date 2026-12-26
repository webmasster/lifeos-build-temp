import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logic/notification_logic.dart';
import '../../core/personalization/personalization.dart'
    show PersonalizationKeys;
import '../../data/database/app_database.dart';
import '../../features/tasks/task_models.dart';
import 'notification_policy.dart';
import 'notification_service.dart';

/// Persists intended reminders in `scheduled_notifications` so the app
/// always knows what was scheduled, cancelled, or unsupported — even
/// on web, where no platform plugin exists.
class NotificationStore {
  NotificationStore(this._db);

  final AppDatabase _db;

  Future<void> recordScheduled({
    required String taskId,
    required TaskItem task,
    required DateTime triggerAt,
    required String status,
    String? title,
    String? body,
  }) async {
    final now = DateTime.now();
    await _db.customInsert(
      'INSERT OR REPLACE INTO scheduled_notifications '
      '(id, task_id, title, body, trigger_at, status, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString('task_$taskId'),
        Variable.withString(taskId),
        // The exact garden-voice copy that will fire, so boot
        // re-scheduling replays it byte-for-byte.
        Variable.withString(title ?? task.title),
        Variable.withString(body ?? 'سررسید: ${task.title}'),
        Variable.withInt(triggerAt.millisecondsSinceEpoch),
        Variable.withString(status),
        Variable.withInt(now.millisecondsSinceEpoch),
      ],
    );
  }

  Future<void> markCancelled(String taskId) async {
    await _db.customUpdate(
      "UPDATE scheduled_notifications SET status = 'cancelled' "
      'WHERE task_id = ?',
      variables: [Variable.withString(taskId)],
    );
  }

  /// Marks a reminder 'unsupported': the platform refused it (no
  /// plugin, or the permission was denied). Unlike 'cancelled', this
  /// is a failure the UI must surface, not a user choice.
  Future<void> markUnsupported(String taskId) async {
    await _db.customUpdate(
      "UPDATE scheduled_notifications SET status = 'unsupported' "
      'WHERE task_id = ?',
      variables: [Variable.withString(taskId)],
    );
  }

  /// Marks a reminder 'scheduled' again after a successful
  /// re-schedule (Phase 1.6: an 'unsupported' reminder whose
  /// permission has since been granted must not stay dead).
  Future<void> markScheduled(String taskId) async {
    await _db.customUpdate(
      "UPDATE scheduled_notifications SET status = 'scheduled' "
      'WHERE task_id = ?',
      variables: [Variable.withString(taskId)],
    );
  }

  Future<void> cancelAll() async {
    await _db.customUpdate(
      "UPDATE scheduled_notifications SET status = 'cancelled' "
      "WHERE status = 'scheduled'",
    );
  }

  Future<List<QueryRow>> listAll() async {
    return _db
        .customSelect(
          'SELECT * FROM scheduled_notifications ORDER BY trigger_at ASC',
        )
        .get();
  }

  /// Marks a reminder 'capped': the daily cap (2/day) refused it.
  /// Honest, visible state — not a silent drop. Re-evaluated on
  /// the next app-start re-sync and whenever the task is edited,
  /// so a freed slot lets it schedule again.
  Future<void> markCapped(String taskId) async {
    await _db.customUpdate(
      "UPDATE scheduled_notifications SET status = 'capped' "
      'WHERE task_id = ?',
      variables: [Variable.withString(taskId)],
    );
  }

  /// Moves a stored reminder to its policy-effective trigger
  /// (quiet-hours deferral) with its final status.
  Future<void> updateTriggerAndStatus(
    String taskId,
    DateTime triggerAt,
    String status,
  ) async {
    await _db.customUpdate(
      'UPDATE scheduled_notifications SET trigger_at = ?, status = ? '
      'WHERE task_id = ?',
      variables: [
        Variable.withInt(triggerAt.millisecondsSinceEpoch),
        Variable.withString(status),
        Variable.withString(taskId),
      ],
    );
  }

  /// Profile wake/sleep (`HH:MM`) for quiet hours, or nulls when
  /// no profile exists yet (policy falls back to 23:00–07:00).
  Future<({String? wake, String? sleep})> profileTimes() async {
    try {
      final rows = await _db
          .customSelect('SELECT wake_time, sleep_time FROM profiles LIMIT 1')
          .get();
      if (rows.isEmpty) return (wake: null, sleep: null);
      return (
        wake: rows.first.read<String?>('wake_time'),
        sleep: rows.first.read<String?>('sleep_time'),
      );
    } catch (_) {
      return (wake: null, sleep: null);
    }
  }
}

/// Decides what happens to a task's reminder and keeps the plugin
/// and the store in sync. Pure orchestration — testable with a fake
/// [NotificationService].
///
/// Policy (workstream 5, see notification_policy.dart): garden
/// reminders obey the 2/day cap and quiet hours (profile
/// wake/sleep, else 23:00–07:00; a quiet trigger defers to the
/// wake edge, a third same-day reminder is recorded `capped` and
/// not scheduled). Focus/break alarms never pass through here —
/// they are user-started alarms and exempt by design.
class NotificationScheduler {
  NotificationScheduler(
    this._service,
    this._store, {
    NotificationPolicy? policy,
  }) : _injectedPolicy = policy;

  final NotificationService _service;
  final NotificationStore _store;

  /// Test seam; production derives quiet hours from the profile.
  final NotificationPolicy? _injectedPolicy;

  Future<NotificationPolicy> _policy() async {
    final injected = _injectedPolicy;
    if (injected != null) return injected;
    final times = await _store.profileTimes();
    return NotificationPolicy(
      quietHours: QuietHours.fromWakeSleep(
        wakeTime: times.wake,
        sleepTime: times.sleep,
      ),
    );
  }

  Future<String?> _gardenName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString(PersonalizationKeys.gardenName)?.trim();
      return (name == null || name.isEmpty) ? null : name;
    } catch (_) {
      return null;
    }
  }

  /// Triggers of reminders that will actually fire, excluding
  /// [excludeTaskId] (the one being re-synced must not count
  /// against itself).
  Future<List<DateTime>> _scheduledTriggers({String? excludeTaskId}) async {
    final triggers = <DateTime>[];
    for (final row in await _store.listAll()) {
      if (row.read<String>('status') != 'scheduled') continue;
      if (row.read<String?>('task_id') == excludeTaskId) continue;
      triggers.add(
        DateTime.fromMillisecondsSinceEpoch(row.read<int>('trigger_at')),
      );
    }
    return triggers;
  }

  /// (Re)schedules the reminder for [task] when reminders are
  /// enabled and a future trigger exists; otherwise cancels it.
  /// Returns true when a platform reminder is actually scheduled.
  /// A capped reminder returns false and is recorded `capped`.
  Future<bool> syncTaskReminder(
    TaskItem task, {
    required bool notificationsEnabled,
    DateTime? now,
  }) async {
    final trigger = computeReminderTrigger(
      dueAt: task.dueAt,
      notifyMinutesBefore: task.notifyMinutesBefore,
      now: now ?? DateTime.now(),
    );
    if (!notificationsEnabled || trigger == null) {
      await _service.cancelTaskReminder(task.id);
      await _store.markCancelled(task.id);
      return false;
    }
    final decision = decideNotification(
      trigger: trigger,
      existingTriggers: await _scheduledTriggers(excludeTaskId: task.id),
      policy: await _policy(),
    );
    final copy = GardenNotificationCopy.taskReminder(
      taskTitle: task.title,
      gardenName: await _gardenName(),
    );
    if (!decision.allowed) {
      await _service.cancelTaskReminder(task.id);
      await _store.recordScheduled(
        taskId: task.id,
        task: task,
        triggerAt: decision.effectiveTrigger,
        status: 'capped',
        title: copy.title,
        body: copy.body,
      );
      return false;
    }
    final accepted = await _service.scheduleTaskReminder(
      taskId: task.id,
      title: copy.title,
      body: copy.body,
      triggerAt: decision.effectiveTrigger,
    );
    await _store.recordScheduled(
      taskId: task.id,
      task: task,
      triggerAt: decision.effectiveTrigger,
      status: accepted ? 'scheduled' : 'unsupported',
      title: copy.title,
      body: copy.body,
    );
    return accepted;
  }

  Future<void> cancelTaskReminder(String taskId) async {
    await _service.cancelTaskReminder(taskId);
    await _store.markCancelled(taskId);
  }

  /// Re-schedules every reminder the store still marks 'scheduled'
  /// — plus future 'unsupported' ones (Phase 1.6) — whose trigger
  /// is still in the future (T-01c).
  ///
  /// Called on every app start from main.dart and by the native
  /// receiver after boot / clock change / timezone change / app
  /// update: the platform drops all scheduled notifications on
  /// reboot, and flutter_local_notifications ships no receiver of
  /// its own. Reminders whose trigger already passed are left
  /// alone (they fired, or expired while the phone was off) and
  /// counted as [skippedPast]. A reminder the platform now refuses
  /// is marked 'unsupported' in the store instead of being
  /// silently dropped; one that succeeds again (permission granted
  /// since) is marked back 'scheduled'. Re-scheduling is
  /// idempotent: the notification id is stable per task, so the
  /// platform alarm is replaced, never duplicated.
  ///
  /// The startup re-sync remains the fallback on the next app
  /// launch — and the only path until the user has launched the
  /// app once with the new APK (the receiver needs the callback
  /// handle registered by main.dart).
  Future<({int rescheduled, int skippedPast, int failed})>
  reschedulePendingReminders({DateTime? now}) async {
    final current = now ?? DateTime.now();
    var rescheduled = 0;
    var skippedPast = 0;
    var failed = 0;
    // Policy re-applies in trigger order (listAll is sorted): the
    // first two same-day reminders win, later ones become
    // 'capped'; quiet triggers defer to the wake edge. 'capped'
    // rows are re-evaluated too, so a slot freed since (a cancel,
    // a new day) lets them schedule again on app start.
    final policy = await _policy();
    final acceptedTriggers = <DateTime>[];
    for (final row in await _store.listAll()) {
      final status = row.read<String>('status');
      if (status != 'scheduled' &&
          status != 'unsupported' &&
          status != 'capped') {
        continue;
      }
      final trigger = DateTime.fromMillisecondsSinceEpoch(
        row.read<int>('trigger_at'),
      );
      if (!trigger.isAfter(current)) {
        skippedPast++;
        continue;
      }
      final taskId = row.read<String?>('task_id') ?? '';
      if (taskId.isEmpty) {
        failed++;
        continue;
      }
      final decision = decideNotification(
        trigger: trigger,
        existingTriggers: acceptedTriggers,
        policy: policy,
      );
      if (!decision.allowed) {
        await _service.cancelTaskReminder(taskId);
        await _store.updateTriggerAndStatus(
          taskId,
          decision.effectiveTrigger,
          'capped',
        );
        continue;
      }
      final accepted = await _service.scheduleTaskReminder(
        taskId: taskId,
        title: row.read<String>('title'),
        body: row.read<String>('body'),
        triggerAt: decision.effectiveTrigger,
      );
      if (accepted) {
        rescheduled++;
        acceptedTriggers.add(decision.effectiveTrigger);
        if (status != 'scheduled' || decision.effectiveTrigger != trigger) {
          await _store.updateTriggerAndStatus(
            taskId,
            decision.effectiveTrigger,
            'scheduled',
          );
        }
      } else {
        failed++;
        await _store.markUnsupported(taskId);
      }
    }
    return (rescheduled: rescheduled, skippedPast: skippedPast, failed: failed);
  }

  Future<void> cancelAllReminders() async {
    await _service.cancelAll();
    await _store.cancelAll();
  }
}
