import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/notifications/alarm_sound.dart';
import 'package:personal_life_os/core/notifications/boot_reschedule.dart';
import 'package:personal_life_os/core/notifications/notification_scheduler.dart';
import 'package:personal_life_os/core/notifications/notification_service.dart';
import 'package:personal_life_os/core/notifications/reminder_reliability.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/settings/reminder_reliability_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phase 1.6: brand detection, guidance completeness, status
/// parsing/issues, reschedule-action mapping, unsupported-reminder
/// retry, and the reliability page against a mocked native channel.
/// Real-device behaviour (OEM screens, broadcasts) cannot be proven
/// here — see the Phase 1.6 report's unverified list.

class _RecordingService implements NotificationService {
  final scheduled = <String>[];
  bool accept = true;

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
    scheduled.add(taskId);
    return accept;
  }

  @override
  Future<void> cancelTaskReminder(String taskId) async {}

  @override
  Future<bool> scheduleFocusAlarm({
    required DateTime triggerAt,
    required String title,
    required String body,
    AlarmSound sound = AlarmSound.chime,
    String payload = 'focus_alarm:focus',
  }) async => accept;

  @override
  Future<void> cancelFocusAlarm() async {}

  @override
  Future<void> cancelAll() async {}
}

void main() {
  group('detectDeviceBrand', () {
    test('manufacturer/brand families', () {
      expect(
        detectDeviceBrand(manufacturer: 'Xiaomi', brand: 'Redmi'),
        DeviceBrand.xiaomi,
      );
      expect(
        detectDeviceBrand(manufacturer: 'samsung', brand: 'samsung'),
        DeviceBrand.samsung,
      );
      expect(
        detectDeviceBrand(manufacturer: 'HUAWEI', brand: 'honor'),
        DeviceBrand.huawei,
      );
      expect(
        detectDeviceBrand(manufacturer: 'OPPO', brand: 'realme'),
        DeviceBrand.oppo,
      );
      expect(
        detectDeviceBrand(manufacturer: 'vivo', brand: 'iQOO'),
        DeviceBrand.vivo,
      );
      expect(
        detectDeviceBrand(manufacturer: 'Google', brand: 'google'),
        DeviceBrand.other,
      );
      expect(detectDeviceBrand(), DeviceBrand.other);
    });

    test('ROM property hints win over a generic manufacturer', () {
      expect(
        detectDeviceBrand(
          manufacturer: 'unknown',
          properties: {'miuiVersion': 'V816'},
        ),
        DeviceBrand.xiaomi,
      );
      expect(
        detectDeviceBrand(properties: {'emuiVersion': 'EmotionUI_14'}),
        DeviceBrand.huawei,
      );
      expect(
        detectDeviceBrand(properties: {'oplusRomVersion': 'V14.0'}),
        DeviceBrand.oppo,
      );
      // Empty property values are not a hint.
      expect(
        detectDeviceBrand(
          manufacturer: 'samsung',
          properties: {'miuiVersion': '  '},
        ),
        DeviceBrand.samsung,
      );
    });
  });

  group('brandGuidance', () {
    test('every brand has battery + autostart steps', () {
      for (final brand in DeviceBrand.values) {
        final guidance = brandGuidance(brand);
        expect(guidance.brand, brand);
        expect(guidance.displayNameFa, isNotEmpty);
        expect(guidance.batteryStepsFa, isNotEmpty, reason: '$brand');
        expect(guidance.autostartStepsFa, isNotEmpty, reason: '$brand');
        for (final step in [
          ...guidance.batteryStepsFa,
          ...guidance.autostartStepsFa,
        ]) {
          expect(step.trim(), isNotEmpty);
        }
      }
    });
  });

  group('ReminderReliabilityStatus.fromMap', () {
    test('parses a full native map and computes issues', () {
      final status = ReminderReliabilityStatus.fromMap({
        'sdkInt': 35,
        'manufacturer': 'Xiaomi',
        'brand': 'Redmi',
        'model': 'Redmi Note 13',
        'properties': {'miuiVersion': 'V816'},
        'notificationsEnabled': true,
        'canScheduleExact': false,
        'canUseFullScreenIntent': false,
        'ignoringBatteryOptimizations': false,
      });
      expect(status.deviceBrand, DeviceBrand.xiaomi);
      expect(status.exactAlarmOff, isTrue);
      expect(status.fullScreenIntentOff, isTrue);
      expect(status.issues, [
        ReminderIssue.exactAlarmOff,
        ReminderIssue.fullScreenIntentOff,
        ReminderIssue.batteryOptimised,
      ]);
      expect(status.allClear, isFalse);
    });

    test('special accesses do not apply below their API levels', () {
      final old = ReminderReliabilityStatus.fromMap({
        'sdkInt': 30,
        'manufacturer': 'samsung',
        'brand': 'samsung',
        'model': 'Galaxy A52s',
        'notificationsEnabled': true,
        'canScheduleExact': false,
        'canUseFullScreenIntent': false,
        'ignoringBatteryOptimizations': true,
      });
      expect(old.exactAlarmApplies, isFalse);
      expect(old.fullScreenIntentApplies, isFalse);
      expect(old.allClear, isTrue);
    });

    test('missing/wrong-typed values degrade to unknown, no throw', () {
      final status = ReminderReliabilityStatus.fromMap({
        'sdkInt': 'oops',
        'notificationsEnabled': 'yes',
      });
      expect(status.sdkInt, 0);
      expect(status.notificationsEnabled, isNull);
      expect(status.deviceBrand, DeviceBrand.other);
      // Unknown is not reported as an issue (no false alarm).
      expect(status.issues, isEmpty);
    });

    test('notifications off is the worst issue, listed first', () {
      final status = ReminderReliabilityStatus.fromMap({
        'sdkInt': 34,
        'notificationsEnabled': false,
        'canScheduleExact': false,
        'canUseFullScreenIntent': true,
        'ignoringBatteryOptimizations': true,
      });
      expect(status.issues.first, ReminderIssue.notificationsOff);
    });
  });

  group('alarm reschedule actions (boot/time/timezone/update)', () {
    test('every manifest action maps to a reason', () {
      expect(
        alarmRescheduleReasonFromAction('android.intent.action.BOOT_COMPLETED'),
        AlarmRescheduleReason.boot,
      );
      expect(
        alarmRescheduleReasonFromAction(
          'android.intent.action.QUICKBOOT_POWERON',
        ),
        AlarmRescheduleReason.boot,
      );
      expect(
        alarmRescheduleReasonFromAction('android.intent.action.TIME_SET'),
        AlarmRescheduleReason.timeChanged,
      );
      expect(
        alarmRescheduleReasonFromAction(
          'android.intent.action.TIMEZONE_CHANGED',
        ),
        AlarmRescheduleReason.timezoneChanged,
      );
      expect(
        alarmRescheduleReasonFromAction(
          'android.intent.action.MY_PACKAGE_REPLACED',
        ),
        AlarmRescheduleReason.appUpdated,
      );
    });

    test('unknown actions never trigger a reschedule', () {
      expect(shouldRescheduleForAction(null), isFalse);
      expect(
        shouldRescheduleForAction('android.intent.action.TIME_TICK'),
        isFalse,
      );
      expect(
        shouldRescheduleForAction('android.intent.action.BOOT_COMPLETED'),
        isTrue,
      );
    });

    test('every reason has a Persian label', () {
      for (final reason in AlarmRescheduleReason.values) {
        expect(alarmRescheduleReasonLabelFa(reason), isNotEmpty);
      }
    });
  });

  group('reschedulePendingReminders retries unsupported (Phase 1.6)', () {
    late AppDatabase db;
    late _RecordingService service;
    late NotificationScheduler scheduler;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      service = _RecordingService();
      scheduler = NotificationScheduler(service, NotificationStore(db));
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
    });

    Future<void> insertReminder({
      required String status,
      required DateTime triggerAt,
    }) async {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await db.customInsert(
        'INSERT INTO scheduled_notifications '
        '(id, task_id, title, body, trigger_at, status, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        variables: [
          Variable.withString('task_task-1'),
          Variable.withString('task-1'),
          Variable.withString('یادآوری وظیفه'),
          Variable.withString('قرار'),
          Variable.withInt(triggerAt.millisecondsSinceEpoch),
          Variable.withString(status),
          Variable.withInt(nowMs),
        ],
      );
    }

    test('future unsupported reminder is retried and healed', () async {
      await insertReminder(
        status: 'unsupported',
        triggerAt: DateTime.now().add(const Duration(hours: 2)),
      );
      final result = await scheduler.reschedulePendingReminders();
      expect(result.rescheduled, 1);
      expect(service.scheduled, ['task-1']);
      final rows = await NotificationStore(db).listAll();
      expect(rows.single.read<String>('status'), 'scheduled');
    });

    test('past unsupported reminder is skipped, not fired late', () async {
      await insertReminder(
        status: 'unsupported',
        triggerAt: DateTime.now().subtract(const Duration(hours: 1)),
      );
      final result = await scheduler.reschedulePendingReminders();
      expect(result.rescheduled, 0);
      expect(result.skippedPast, 1);
      expect(service.scheduled, isEmpty);
    });

    test('cancelled reminder is never resurrected', () async {
      await insertReminder(
        status: 'cancelled',
        triggerAt: DateTime.now().add(const Duration(hours: 2)),
      );
      final result = await scheduler.reschedulePendingReminders();
      expect(result.rescheduled, 0);
      expect(service.scheduled, isEmpty);
    });

    test(
      'still-refused reminder stays unsupported and counts failed',
      () async {
        service.accept = false;
        await insertReminder(
          status: 'unsupported',
          triggerAt: DateTime.now().add(const Duration(hours: 2)),
        );
        final result = await scheduler.reschedulePendingReminders();
        expect(result.failed, 1);
        final rows = await NotificationStore(db).listAll();
        expect(rows.single.read<String>('status'), 'unsupported');
      },
    );
  });

  group('ReminderReliabilityPage (mocked native channel)', () {
    const channel = MethodChannel(ReminderReliabilityClient.channelName);
    final calls = <String>[];

    setUp(() {
      calls.clear();
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            if (call.method == 'getStatus') {
              return <String, Object?>{
                'sdkInt': 35,
                'manufacturer': 'Xiaomi',
                'brand': 'Redmi',
                'model': 'Redmi Note 13',
                'properties': {'miuiVersion': 'V816'},
                'notificationsEnabled': true,
                'canScheduleExact': false,
                'canUseFullScreenIntent': false,
                'ignoringBatteryOptimizations': false,
              };
            }
            return true;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    testWidgets('shows issues, inexact notice, brand guidance; '
        'buttons open the right settings', (tester) async {
      await tester.pumpWidget(
        // Page is a Consumer (localized strings): it needs a
        // ProviderScope, and fa locale pins Persian/RTL.
        const ProviderScope(
          child: MaterialApp(
            locale: Locale('fa', 'IR'),
            supportedLocales: [Locale('fa', 'IR')],
            localizationsDelegates: [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: ReminderReliabilityPage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('قابلیت اطمینان یادآورها'), findsOneWidget);
      // Transparent inexact-fallback notice (exact alarm off).
      expect(find.textContaining('زمان‌بندی تقریبی'), findsOneWidget);
      // Full-screen-intent notice (Android 14+ access off).
      expect(find.textContaining('نمایش تمام‌صفحه خاموش است'), findsOneWidget);
      // Detected brand guidance is on the page.
      expect(find.textContaining('شیائومی'), findsWidgets);

      // The page is a lazy ListView: scroll each button into the
      // tree before tapping it.
      final exactButton = find.text('روشن کردن «زنگ دقیق»');
      await tester.scrollUntilVisible(exactButton, 200);
      await tester.tap(exactButton);
      await tester.pumpAndSettle();
      expect(calls, contains('openExactAlarmSettings'));

      final autostartButton = find.text('باز کردن تنظیمات شروع خودکار');
      await tester.scrollUntilVisible(autostartButton, 200);
      await tester.ensureVisible(autostartButton);
      await tester.pumpAndSettle();
      await tester.tap(autostartButton);
      await tester.pumpAndSettle();
      expect(calls, contains('openAutostartSettings'));
    });
  });
}
