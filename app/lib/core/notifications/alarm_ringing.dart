import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'alarm_sound.dart';

/// Native ringing sound for the focus alarm (Phase 2, F-00).
///
/// A notification channel sound is muted when the phone is silent,
/// so the audible ring cannot come from the notification alone.
/// When the ringing page opens (via `fullScreenIntent` or a tap),
/// it calls [start] and the native `AlarmRingingService` plays the
/// chosen sound in a loop on the ALARM audio stream
/// (`AudioAttributes.USAGE_ALARM`), which bypasses silent/vibrate
/// mode. [stop] silences it (dismiss / snooze / page closed).
///
/// Safe no-op on non-Android platforms and when the native channel
/// is absent: the notification + ringing page still show even if
/// the native sound fails to start.
///
/// Pure helper [snoozeTriggerAt] is unit-tested
/// (test/alarm_logic_test.dart).
class AlarmRinging {
  static const MethodChannel _channel =
      MethodChannel('ir.misan.lifeos/alarm');

  static Future<void> start(AlarmSound sound) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<void>('startRinging', <String, Object>{
        'sound': sound.storageValue,
      });
    } catch (_) {
      // Ringing is best-effort: the notification + ringing page
      // still show even if the native sound fails to start.
    }
  }

  static Future<void> stop() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<void>('stopRinging');
    } catch (_) {}
  }
}

/// When a snoozed alarm should fire again: 5 minutes after [now].
/// Kept pure (no clock read) so tests can pin it.
DateTime snoozeTriggerAt(DateTime now, {int minutes = 5}) {
  return now.add(Duration(minutes: minutes));
}
