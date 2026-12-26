import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_locale.dart';
import '../l10n/strings_remnants.dart';
import 'alarm_sound.dart';
import 'reminder_reliability.dart';
import 'timezone_resolver.dart';

/// Stable 32-bit FNV-1a hash of a task id. Used as the plugin
/// notification id so the same task always maps to the same id —
/// including after an app restart (Dart's String.hashCode is not
/// guaranteed stable across runs, so it must not be used here).
int notificationIdForTask(String taskId) {
  var hash = 0x811c9dc5;
  for (final code in taskId.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash & 0x7fffffff;
}

/// Extracts the phase key ('focus' | 'break' | 'snooze') from a
/// focus-alarm payload (`focus_alarm:<phase>`). Returns null for
/// anything that is not a focus alarm (task reminders carry no
/// payload). Pure — unit-tested in test/alarm_logic_test.dart.
String? alarmPhaseKeyFromPayload(String? payload) {
  if (payload == null || !payload.startsWith('focus_alarm')) return null;
  final parts = payload.split(':');
  if (parts.length > 1 && parts[1].isNotEmpty) return parts[1];
  return 'focus';
}

/// Platform notification scheduling for task reminders.
///
/// The plugin only exists on Android (the app's mobile target).
/// On web and Windows there is no plugin in v18: [isAvailable] is
/// false and every call is a safe no-op, so the UI never crashes —
/// the scheduler records the intended reminder in the local database
/// instead (see NotificationStore) and the settings page says so
/// honestly. (Windows support was dropped from the main plugin in
/// flutter_local_notifications v18; it lives in a separate package.)
///
/// Permission state (T-01) lives on [LocalNotificationService]
/// (concrete members: `exactAlarmsDenied`, `notificationsDenied`,
/// `remindersOff`, `ensureReminderPermissions`), NOT on this
/// interface: the interface must stay stable so existing fakes (see
/// test/notifications_test.dart) keep compiling. A `false` from a
/// schedule call is never swallowed silently: the scheduler records
/// it as 'unsupported' in the local database and the settings
/// surface can read the concrete service's state to show a visible
/// "reminders off" state.
abstract class NotificationService {
  /// Prepares the plugin. Never throws.
  Future<void> init();

  /// True when the plugin is ready on this platform.
  bool get isAvailable;

  /// Schedules a reminder. Returns true when the platform accepted it.
  Future<bool> scheduleTaskReminder({
    required String taskId,
    required String title,
    required String body,
    required DateTime triggerAt,
  });

  /// Cancels a previously scheduled reminder for [taskId].
  Future<void> cancelTaskReminder(String taskId);

  /// Schedules the end-of-phase alarm for a focus session.
  /// Returns true when the platform accepted it. Only one focus
  /// alarm exists at a time (a fixed notification id).
  ///
  /// Phase 2 (F-00): this is a real alarm, not a plain
  /// notification — the channel is `Importance.max` + category
  /// `alarm` + `fullScreenIntent`, and tapping it (or the
  /// full-screen launch) opens the ringing page. [sound] picks
  /// the channel (chime = bundled `alarm_chime.ogg`, ringing =
  /// the device's alarm tone); [payload] is
  /// `focus_alarm:focus|break|snooze` and tells the ringing page
  /// which phase ended.
  Future<bool> scheduleFocusAlarm({
    required DateTime triggerAt,
    required String title,
    required String body,
    AlarmSound sound = AlarmSound.chime,
    String payload = 'focus_alarm:focus',
  });

  /// Cancels the focus alarm (pause / stop / early finish).
  Future<void> cancelFocusAlarm();

  /// Cancels every reminder scheduled by this app.
  Future<void> cancelAll();
}

/// No-op implementation: web and any platform where the plugin fails.
class NoOpNotificationService implements NotificationService {
  @override
  Future<void> init() async {}

  @override
  bool get isAvailable => false;

  @override
  Future<bool> scheduleTaskReminder({
    required String taskId,
    required String title,
    required String body,
    required DateTime triggerAt,
  }) async => false;

  @override
  Future<void> cancelTaskReminder(String taskId) async {}

  @override
  Future<bool> scheduleFocusAlarm({
    required DateTime triggerAt,
    required String title,
    required String body,
    AlarmSound sound = AlarmSound.chime,
    String payload = 'focus_alarm:focus',
  }) async => false;

  @override
  Future<void> cancelFocusAlarm() async {}

  @override
  Future<void> cancelAll() async {}
}

/// Real implementation on top of flutter_local_notifications.
///
/// Real firing can only be tested on a real device (user's A52s /
/// Windows PC): exact alarms need the SCHEDULE_EXACT_ALARM permission
/// on Android 12+, and Doze/battery optimisation can delay delivery.
/// Every failure degrades to unavailable instead of crashing the app.
///
/// Timezone (B-01): [init] sets `tz.local` from the device zone
/// (fallback Asia/Tehran) BEFORE any scheduling, so a 09:00 Tehran
/// reminder fires at 05:30 UTC, not at 09:00 UTC (~3.5h early).
///
/// Permissions (T-01): the exact-alarm + notification permissions
/// are requested once, at first use (first reminder / first focus
/// alarm). When exact alarms are denied, scheduling falls back to
/// [AndroidScheduleMode.inexactAllowWhileIdle] instead of failing —
/// the alarm still fires, just possibly late — and
/// [exactAlarmsDenied] stays true so the UI can say so honestly.
///
/// Alarm (Phase 2, F-00): the focus alarm is a real alarm — channel
/// `Importance.max`, category `alarm`, `fullScreenIntent`, and the
/// ringing page. The audible ring itself comes from the native
/// `AlarmRingingService` (ALARM audio stream, bypasses silent mode),
/// started by the ringing page; the notification sound is only the
/// backup signal for the moment before the page opens.
class LocalNotificationService implements NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _available = false;

  /// Whether the permission prompt has already been shown once.
  bool _permissionsRequested = false;

  /// Last known exact-alarm state; null = never checked.
  bool? _canScheduleExact;

  /// Last known notification-permission state; null = never checked.
  bool? _notificationsGranted;

  /// Last known full-screen-intent state (Android 14+ special
  /// access); null = never checked / not applicable. Phase 1.6.
  bool? _canUseFullScreenIntent;

  /// True when the most recent schedule used the inexact fallback
  /// because exact alarms were off. The UI surfaces
  /// [inexactFallbackNoticeFa] from this — the fallback must never
  /// be silent. Phase 1.6.
  bool _lastScheduleWasInexact = false;

  final ReminderReliabilityClient _reliability =
      const ReminderReliabilityClient();

  /// Called when a focus-alarm notification is tapped (or its
  /// full-screen intent launches the app), with the phase key from
  /// [alarmPhaseKeyFromPayload]. Wired in main.dart to open the
  /// ringing page; null until then.
  void Function(String phaseKey)? _onFocusAlarmTap;

  @override
  bool get isAvailable => _available;

  /// True when exact alarms are known to be denied on Android
  /// (SCHEDULE_EXACT_ALARM off). Reminders then fall back to
  /// inexact scheduling and may arrive late — the UI must say so.
  /// (Concrete member, not on the NotificationService interface —
  /// see the class doc above.)
  bool get exactAlarmsDenied => _canScheduleExact == false;

  /// True when the notification permission itself was denied.
  /// Reminders cannot fire at all in this state.
  bool get notificationsDenied => _notificationsGranted == false;

  /// True when reminders cannot fire: no plugin, or the
  /// notification permission was denied. The settings page shows
  /// the "reminders off" state from this (see Fa.remindersOffTitle).
  bool get remindersOff => !isAvailable || notificationsDenied;

  /// True when the Android 14+ full-screen-intent special access
  /// is known to be off: the focus alarm then demotes to a
  /// heads-up notification instead of opening the ringing page
  /// over the lock screen. The UI shows
  /// [fullScreenIntentNoticeFa]. (Concrete member, like the
  /// getters above.)
  bool get fullScreenIntentDenied => _canUseFullScreenIntent == false;

  /// True when the last successful schedule used inexact timing
  /// because exact alarms are off (see [inexactFallbackNoticeFa]).
  bool get lastScheduleWasInexact => _lastScheduleWasInexact;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Exact scheduling when allowed, inexact otherwise. Inexact is a
  /// deliberate fallback, not a silent failure: callers see
  /// [exactAlarmsDenied] and the UI shows Fa.remindersInexactBody.
  AndroidScheduleMode get _scheduleMode => _canScheduleExact == true
      ? AndroidScheduleMode.exactAllowWhileIdle
      : AndroidScheduleMode.inexactAllowWhileIdle;

  @override
  Future<void> init({void Function(String phaseKey)? onFocusAlarmTap}) async {
    _onFocusAlarmTap = onFocusAlarmTap;
    if (kIsWeb) return; // No plugin on web — stays unavailable.
    // B-01: set tz.local FIRST — every zonedSchedule below reads it.
    initializeLocalTimezone();
    try {
      final ok = await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (details) {
          final phaseKey = alarmPhaseKeyFromPayload(details.payload);
          if (phaseKey != null) _onFocusAlarmTap?.call(phaseKey);
        },
      );
      _available = ok ?? false;
      if (_available) await refreshPermissionState();
    } catch (_) {
      _available = false;
    }
  }

  /// Re-reads the permission state from the platform: exact alarms
  /// (`canScheduleExactNotifications`, Android 12+), notifications
  /// enabled, and full-screen intent (Android 14+, via the native
  /// reliability channel). Called at init, before every schedule,
  /// and by the reliability page on resume — the user can flip any
  /// of these in system settings at any time, so a cached value
  /// from first use is not trustworthy (Phase 1.6).
  Future<void> refreshPermissionState() async {
    final android = _android;
    if (android == null) return;
    try {
      _canScheduleExact = await android.canScheduleExactNotifications();
    } catch (_) {
      // Unknown: keep the previous value; scheduling falls back to
      // inexact rather than failing.
    }
    try {
      final enabled = await android.areNotificationsEnabled();
      if (enabled != null) _notificationsGranted = enabled;
    } catch (_) {
      // Keep the previous value.
    }
    // Full-screen intent has no plugin API in v18; the native
    // channel answers it. In the headless boot engine the channel
    // is not registered and this returns null — state stays
    // unknown there, which is fine (nothing renders UI at boot).
    final status = await _reliability.fetchStatus();
    if (status != null) {
      _canUseFullScreenIntent = status.canUseFullScreenIntent;
      // The native exact-alarm answer is the same platform truth;
      // prefer it when the plugin could not report.
      _canScheduleExact ??= status.canScheduleExact;
    }
  }

  /// Opens the Android 12+ «زنگ دقیق» special-access settings for
  /// this app. Returns false when the screen could not be opened
  /// (non-Android, OEM without the screen) — the caller then shows
  /// the manual steps instead of pretending.
  Future<bool> openExactAlarmSettings() =>
      _reliability.openExactAlarmSettings();

  /// Opens the Android 14+ «نمایش تمام‌صفحه» special-access
  /// settings for this app. Same false contract as above.
  Future<bool> openFullScreenIntentSettings() =>
      _reliability.openFullScreenIntentSettings();

  /// Runs [schedule] with the exact mode when allowed. If the
  /// platform refuses an exact schedule anyway (permission revoked
  /// between the check and the call — a real race on Android 12+),
  /// records exact alarms as denied and retries ONCE inexactly, so
  /// the reminder still fires, possibly late, instead of being
  /// lost. Returns true when either attempt was accepted.
  Future<bool> _scheduleWithInexactFallback(
    Future<void> Function(AndroidScheduleMode mode) schedule,
  ) async {
    final mode = _scheduleMode;
    try {
      await schedule(mode);
      _lastScheduleWasInexact =
          mode == AndroidScheduleMode.inexactAllowWhileIdle;
      return true;
    } catch (_) {
      if (mode != AndroidScheduleMode.exactAllowWhileIdle) {
        return false;
      }
      _canScheduleExact = false;
      try {
        await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
        _lastScheduleWasInexact = true;
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  /// Asks for the notification permission and the exact-alarm
  /// permission, at first use (first reminder / first focus alarm).
  /// Returns true when notifications are granted (exactly or
  /// inexactly); false when the notification permission was denied.
  Future<bool> ensureReminderPermissions() async {
    final android = _android;
    // No Android plugin (web/Windows): nothing to request.
    if (android == null) return _available;
    _permissionsRequested = true;
    try {
      final granted = await android.requestNotificationsPermission();
      if (granted != null) _notificationsGranted = granted;
    } catch (_) {
      // Permission request failed: leave the previous state; the
      // schedule call below will report the real outcome.
    }
    try {
      await android.requestExactAlarmsPermission();
    } catch (_) {
      // Same: the exact-alarm state is re-read below.
    }
    await refreshPermissionState();
    // Notifications granted (or unknown — the plugin may not report
    // on older Android) means reminders can fire, exactly or not.
    return _notificationsGranted != false;
  }

  /// Priming gate (workstream 5): scheduling NEVER fires the
  /// system permission dialog on its own. The dialog is shown
  /// only from the pre-permission priming screen's «فعال کن»
  /// (onboarding, or the user-initiated reliability page) via
  /// [ensureReminderPermissions]. If permission was never granted,
  /// the schedule attempt simply fails and the scheduler records
  /// the reminder 'unsupported' — honest state the reliability
  /// page can fix — instead of ambushing the user mid-task.
  Future<void> _ensurePermissionsOnce() async {
    if (_permissionsRequested) return;
    _permissionsRequested = true;
    await refreshPermissionState();
  }

  /// Strings in the user's chosen language (persisted by
  /// [AppLanguageController]); channel names/descriptions are
  /// shown in Android system settings, so they follow it too.
  Future<AppStrings> _strings() async {
    final prefs = await SharedPreferences.getInstance();
    return AppStrings(AppLanguage.byCode(prefs.getString(appLanguagePrefsKey)));
  }

  @override
  Future<bool> scheduleTaskReminder({
    required String taskId,
    required String title,
    required String body,
    required DateTime triggerAt,
  }) async {
    if (!_available) return false;
    final strings = await _strings();
    await _ensurePermissionsOnce();
    // Phase 1.6: re-check before every schedule — the user may
    // have revoked exact alarms in system settings since first
    // use, and an exact schedule would then throw instead of
    // degrading to the announced inexact fallback.
    await refreshPermissionState();
    return _scheduleWithInexactFallback(
      (mode) => _plugin.zonedSchedule(
        notificationIdForTask(taskId),
        title,
        body,
        tz.TZDateTime.from(triggerAt, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'task_reminders',
            strings.rmChannelRemindersName,
            channelDescription: strings.rmChannelRemindersDesc,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: mode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      ),
    );
  }

  @override
  Future<void> cancelTaskReminder(String taskId) async {
    if (!_available) return;
    try {
      await _plugin.cancel(notificationIdForTask(taskId));
    } catch (_) {
      // Cancelling is best-effort; a stale reminder is harmless.
    }
  }

  /// Fixed notification id for the focus alarm: at most one focus
  /// phase runs at a time, so one id is enough (and rescheduling
  /// replaces the previous alarm).
  static const int focusAlarmNotificationId = 900001;

  @override
  Future<bool> scheduleFocusAlarm({
    required DateTime triggerAt,
    required String title,
    required String body,
    AlarmSound sound = AlarmSound.chime,
    String payload = 'focus_alarm:focus',
  }) async {
    if (!_available) return false;
    final strings = await _strings();
    await _ensurePermissionsOnce();
    // Phase 1.6: same re-check as task reminders (exact-alarm
    // revocation race + full-screen-intent state for the UI). The
    // fullScreenIntent flag stays set even when the special access
    // is off: the platform then demotes to a heads-up notification
    // instead of failing, and fullScreenIntentDenied tells the UI
    // to guide the user to the settings screen.
    await refreshPermissionState();
    // Phase 2 (F-00): a real alarm channel, not the old plain
    // 'focus_timer' one. Importance.max + category alarm +
    // fullScreenIntent so the phone shows the ringing page even
    // locked; ongoing so the notification cannot be swiped away
    // without opening it. Two channels because a channel's sound
    // is immutable once created: chime = bundled alarm_chime.ogg,
    // ringing = the device's own alarm tone. The audible ring
    // itself comes from the native AlarmRingingService (ALARM
    // stream) once the ringing page opens; this channel sound is
    // the backup signal for the moment before that.
    final details = sound == AlarmSound.ringing
        ? AndroidNotificationDetails(
            'focus_alarm_ringing',
            strings.rmChannelFocusRingingName,
            channelDescription: strings.rmChannelFocusRingingDesc,
            importance: Importance.max,
            priority: Priority.max,
            category: AndroidNotificationCategory.alarm,
            visibility: NotificationVisibility.public,
            fullScreenIntent: true,
            playSound: true,
            sound: const UriAndroidNotificationSound(
              'content://settings/system/alarm_alert',
            ),
            enableVibration: true,
            vibrationPattern: Int64List.fromList(<int>[
              0,
              1000,
              500,
              1000,
              500,
              1000,
            ]),
            ongoing: true,
          )
        : AndroidNotificationDetails(
            'focus_alarm_chime',
            strings.rmChannelFocusChimeName,
            channelDescription: strings.rmChannelFocusChimeDesc,
            importance: Importance.max,
            priority: Priority.max,
            category: AndroidNotificationCategory.alarm,
            visibility: NotificationVisibility.public,
            fullScreenIntent: true,
            playSound: true,
            sound: const RawResourceAndroidNotificationSound('alarm_chime'),
            enableVibration: true,
            vibrationPattern: Int64List.fromList(<int>[
              0,
              1000,
              500,
              1000,
              500,
              1000,
            ]),
            ongoing: true,
          );
    return _scheduleWithInexactFallback(
      (mode) => _plugin.zonedSchedule(
        focusAlarmNotificationId,
        title,
        body,
        tz.TZDateTime.from(triggerAt, tz.local),
        NotificationDetails(android: details),
        androidScheduleMode: mode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      ),
    );
  }

  @override
  Future<void> cancelFocusAlarm() async {
    if (!_available) return;
    try {
      await _plugin.cancel(focusAlarmNotificationId);
    } catch (_) {}
  }

  @override
  Future<void> cancelAll() async {
    if (!_available) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
