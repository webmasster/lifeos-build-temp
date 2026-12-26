import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/notifications/alarm_ringing.dart';
import 'package:personal_life_os/core/notifications/alarm_sound.dart';
import 'package:personal_life_os/core/notifications/boot_reschedule.dart';
import 'package:personal_life_os/core/notifications/notification_service.dart';

/// Phase 2 (F-00) alarm logic — pure functions only, no plugin, no
/// database, no device. These tests are written to run under
/// `flutter test` on a healthy machine.
///
/// NOT RUN in this VM (`flutter test` is dead here — EPERM shell
/// writes + Java-TCP interception). Never claim them as passed
/// until a real run goes green.
void main() {
  group('AlarmSound storage round-trip', () {
    test('both values survive storage', () {
      for (final sound in AlarmSound.values) {
        expect(
          AlarmSound.fromStorage(sound.storageValue),
          sound,
        );
      }
    });

    test('unknown or null storage falls back to chime', () {
      expect(AlarmSound.fromStorage('nope'), AlarmSound.chime);
      expect(AlarmSound.fromStorage(null), AlarmSound.chime);
      expect(AlarmSound.fromStorage(''), AlarmSound.chime);
    });
  });

  group('alarmPhaseKeyFromPayload', () {
    test('focus / break / snooze payloads parse', () {
      expect(alarmPhaseKeyFromPayload('focus_alarm:focus'), 'focus');
      expect(alarmPhaseKeyFromPayload('focus_alarm:break'), 'break');
      expect(alarmPhaseKeyFromPayload('focus_alarm:snooze'), 'snooze');
    });

    test('bare focus_alarm payload defaults to focus', () {
      expect(alarmPhaseKeyFromPayload('focus_alarm'), 'focus');
    });

    test('anything else is not a focus alarm', () {
      expect(alarmPhaseKeyFromPayload(null), isNull);
      expect(alarmPhaseKeyFromPayload(''), isNull);
      expect(alarmPhaseKeyFromPayload('task_reminder'), isNull);
      expect(alarmPhaseKeyFromPayload('focus'), isNull);
    });
  });

  group('snoozeTriggerAt', () {
    test('5 minutes after now by default', () {
      final now = DateTime(2026, 11, 20, 15, 0);
      expect(
        snoozeTriggerAt(now),
        DateTime(2026, 11, 20, 15, 5),
      );
    });

    test('custom minutes respected', () {
      final now = DateTime(2026, 11, 20, 15, 0);
      expect(
        snoozeTriggerAt(now, minutes: 10),
        DateTime(2026, 11, 20, 15, 10),
      );
    });
  });

  group('shouldRearmFocusAlarm (boot re-arm decision)', () {
    final now = DateTime(2026, 11, 20, 15, 0);
    final future = DateTime(2026, 11, 20, 15, 25);
    final past = DateTime(2026, 11, 20, 14, 30);

    test('running countdown phase in the future re-arms', () {
      for (final phase in ['focus', 'shortBreak', 'longBreak', 'flowBreak']) {
        expect(
          shouldRearmFocusAlarm(
            status: 'running',
            phase: phase,
            endsAt: future,
            now: now,
          ),
          isTrue,
          reason: phase,
        );
      }
    });

    test('paused session never re-arms (no end time)', () {
      expect(
        shouldRearmFocusAlarm(
          status: 'paused',
          phase: 'focus',
          endsAt: future,
          now: now,
        ),
        isFalse,
      );
      expect(
        shouldRearmFocusAlarm(
          status: 'paused',
          phase: 'focus',
          endsAt: null,
          now: now,
        ),
        isFalse,
      );
    });

    test('ended phase never re-arms', () {
      expect(
        shouldRearmFocusAlarm(
          status: 'running',
          phase: 'focus',
          endsAt: past,
          now: now,
        ),
        isFalse,
      );
    });

    test('Flow focus never re-arms (counts up, no alarm)', () {
      expect(
        shouldRearmFocusAlarm(
          status: 'running',
          phase: 'flowFocus',
          endsAt: future,
          now: now,
        ),
        isFalse,
      );
    });

    test('unknown phase / missing end never re-arms', () {
      expect(
        shouldRearmFocusAlarm(
          status: 'running',
          phase: 'idle',
          endsAt: future,
          now: now,
        ),
        isFalse,
      );
      expect(
        shouldRearmFocusAlarm(
          status: 'running',
          phase: null,
          endsAt: future,
          now: now,
        ),
        isFalse,
      );
      expect(
        shouldRearmFocusAlarm(
          status: 'running',
          phase: 'focus',
          endsAt: null,
          now: now,
        ),
        isFalse,
      );
    });

    test('non-running status never re-arms', () {
      expect(
        shouldRearmFocusAlarm(
          status: 'complete',
          phase: 'focus',
          endsAt: future,
          now: now,
        ),
        isFalse,
      );
    });
  });
}
