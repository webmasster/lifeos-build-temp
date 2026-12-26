import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/database/app_database.dart';
import '../../features/focus/focus_repository.dart';
import 'alarm_sound.dart';
import 'notification_policy.dart' show GardenNotificationCopy;
import 'notification_scheduler.dart';
import 'notification_service.dart';
import 'timezone_resolver.dart';

/// SharedPreferences key for the background callback handle, read by
/// the native `AlarmBootReceiver` from the `FlutterSharedPreferences`
/// file (keys are prefixed `flutter.` there; the receiver reads
/// `flutter.<this key>` as a Long).
const String bootRescheduleCallbackHandleKey =
    'boot_reschedule_callback_handle';

/// SharedPreferences keys the native receiver writes before running
/// [bootRescheduleAlarms] (as `flutter.<key>` in
/// `FlutterSharedPreferences`), so the reliability page can show
/// when alarms were last restored and why. The Dart side stamps
/// [lastAlarmRescheduleCompletedAtKey] after a successful run.
const String lastAlarmRescheduleReasonKey = 'last_alarm_reschedule_reason';
const String lastAlarmRescheduleAtKey = 'last_alarm_reschedule_at_ms';
const String lastAlarmRescheduleCompletedAtKey =
    'last_alarm_reschedule_completed_at_ms';

/// Why alarms are being re-scheduled (Phase 1.6). Every reason runs
/// the SAME full, idempotent re-schedule: notification ids are
/// stable per task (and fixed for the focus alarm), so re-arming
/// replaces the platform alarm instead of duplicating it.
///
/// - [boot]: the platform drops every scheduled alarm on reboot.
/// - [timeChanged] / [timezoneChanged]: alarm trigger instants are
///   stored as epoch milliseconds, so the absolute instant is
///   preserved; re-scheduling re-anchors them after the wall-clock
///   jump and re-resolves `tz.local` for the new zone.
/// - [appUpdated]: an update can drop scheduled alarms on some
///   OEMs, and the new build may schedule differently.
/// - [appLaunch]: the startup re-sync in main.dart (fallback).
enum AlarmRescheduleReason {
  boot,
  timeChanged,
  timezoneChanged,
  appUpdated,
  appLaunch,
  unknown,
}

/// Maps an Android broadcast action to its [AlarmRescheduleReason].
/// Mirrors the intent-filter in AndroidManifest.xml and the action
/// set in `AlarmBootReceiver.kt` — keep all three in sync.
/// Pure — unit-tested.
AlarmRescheduleReason alarmRescheduleReasonFromAction(String? action) {
  switch (action) {
    case 'android.intent.action.BOOT_COMPLETED':
    case 'android.intent.action.QUICKBOOT_POWERON':
    case 'com.htc.intent.action.QUICKBOOT_POWERON':
      return AlarmRescheduleReason.boot;
    case 'android.intent.action.TIME_SET':
      return AlarmRescheduleReason.timeChanged;
    case 'android.intent.action.TIMEZONE_CHANGED':
      return AlarmRescheduleReason.timezoneChanged;
    case 'android.intent.action.MY_PACKAGE_REPLACED':
      return AlarmRescheduleReason.appUpdated;
    default:
      return AlarmRescheduleReason.unknown;
  }
}

/// True when [action] is one of the broadcasts the native receiver
/// must re-schedule alarms for. Unknown actions never trigger the
/// headless engine. Pure — unit-tested.
bool shouldRescheduleForAction(String? action) =>
    alarmRescheduleReasonFromAction(action) != AlarmRescheduleReason.unknown;

/// Persian label for the reliability page («آخرین بازیابی یادآورها»).
String alarmRescheduleReasonLabelFa(AlarmRescheduleReason reason) {
  switch (reason) {
    case AlarmRescheduleReason.boot:
      return 'بعد از روشن شدن گوشی';
    case AlarmRescheduleReason.timeChanged:
      return 'بعد از تغییر ساعت گوشی';
    case AlarmRescheduleReason.timezoneChanged:
      return 'بعد از تغییر منطقهٔ زمانی';
    case AlarmRescheduleReason.appUpdated:
      return 'بعد از به‌روزرسانی برنامه';
    case AlarmRescheduleReason.appLaunch:
      return 'هنگام باز شدن برنامه';
    case AlarmRescheduleReason.unknown:
      return 'نامشخص';
  }
}

/// Countdown phases that carry an end time and therefore an alarm.
/// `flowFocus` counts up and has no end time; `idle` is not a
/// running phase.
const Set<String> _countdownPhases = <String>{
  'focus',
  'shortBreak',
  'longBreak',
  'flowBreak',
};

/// Pure decision for the boot re-arm (unit-tested in
/// test/alarm_logic_test.dart): re-arm only a *running* countdown
/// phase whose end is still in the future. A paused session has no
/// end time, an ended phase is already in the past, and a Flow
/// focus phase never had an alarm.
bool shouldRearmFocusAlarm({
  required String? status,
  required String? phase,
  required DateTime? endsAt,
  required DateTime now,
}) {
  if (status != 'running') return false;
  if (phase == null || !_countdownPhases.contains(phase)) return false;
  if (endsAt == null) return false;
  return endsAt.isAfter(now);
}

/// Background entrypoint run by the native receiver
/// (`AlarmBootReceiver`) in a headless FlutterEngine after boot,
/// a clock/timezone change, or an app update (Phase 1.6 — see
/// [AlarmRescheduleReason]). Re-schedules every reminder the local
/// database still marks 'scheduled' (plus future 'unsupported'
/// ones, which may succeed now that permissions changed) and
/// re-arms the focus alarm from the running session, so alarms
/// survive without the user opening the app first.
///
/// `initializeLocalTimezone()` runs first on every invocation, so
/// a timezone change is picked up before anything is re-scheduled.
/// Trigger instants are epoch-based, so a clock change never moves
/// a reminder to a different absolute moment.
///
/// Best-effort by design: every failure is swallowed, never thrown
/// — a boot receiver must never crash boot. The startup re-sync in
/// main.dart remains the fallback on the next app launch.
///
/// NOT proven on a real device (no device in this VM): the receiver
/// wiring, the callback-handle round-trip, and the headless engine
/// start are all untested until the user reboots with the new APK.
@pragma('vm:entry-point')
Future<void> bootRescheduleAlarms() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    initializeLocalTimezone();
    final db = AppDatabase();
    await db.ensureReady();
    final service = LocalNotificationService();
    await service.init();
    final scheduler = NotificationScheduler(service, NotificationStore(db));
    await scheduler.reschedulePendingReminders();

    // Re-arm the focus alarm from the running session, if any.
    final prefs = await SharedPreferences.getInstance();
    final sound = AlarmSound.fromStorage(prefs.getString('alarm_sound'));
    final repo = FocusRepository(db);
    final running = await repo.getRunningSession();
    final now = DateTime.now();
    if (running != null &&
        shouldRearmFocusAlarm(
          status: running.status,
          phase: running.phase,
          endsAt: running.endsAt,
          now: now,
        )) {
      final isFocus = running.phase == 'focus';
      await service.scheduleFocusAlarm(
        triggerAt: running.endsAt!,
        title: isFocus
            ? GardenNotificationCopy.focusDone.title
            : GardenNotificationCopy.breakDone.title,
        body: isFocus
            ? GardenNotificationCopy.focusDone.body
            : GardenNotificationCopy.breakDone.body,
        sound: sound,
        payload: isFocus ? 'focus_alarm:focus' : 'focus_alarm:break',
      );
    }
    await prefs.setInt(
      lastAlarmRescheduleCompletedAtKey,
      DateTime.now().millisecondsSinceEpoch,
    );
    await db.close();
  } catch (_) {
    // Best-effort only; never crash boot.
  }
}
