import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/notifications/timezone_resolver.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// B-01: reminders must fire in the device's local zone, not UTC.
/// A 09:00 Tehran reminder is 05:30 UTC — the old code (tz.local
/// never set, default UTC) fired it at 09:00 UTC, ~3.5h early.
///
/// Pure-Dart logic (no flutter imports in timezone_resolver.dart),
/// so the same assertions are also runnable with plain `dart run`
/// (see the /tmp assert script in the fix report).
void main() {
  test('Tehran 09:00 local == 05:30 UTC (the B-01 regression)', () {
    tzdata.initializeTimeZones();
    final tehran = tz.getLocation('Asia/Tehran');
    final local = tz.TZDateTime(tehran, 2026, 11, 20, 9, 0);
    // NOTE: compare millisecondsSinceEpoch, not == : TZDateTime
    // overrides == and is never equal to a plain DateTime, even for
    // the same instant (verified: same epoch, same isUtc, == false).
    expect(
      local.toUtc().millisecondsSinceEpoch,
      DateTime.utc(2026, 11, 20, 5, 30).millisecondsSinceEpoch,
    );
    // And the reverse: the UTC instant renders back as 09:00 Tehran.
    expect(local.hour, 9);
    // Measured: this tz database reports the abbreviation as '+0330',
    // not 'IRST' — which is exactly why the resolver must also match
    // on the +03:30 offset, not only on the name.
    expect(local.timeZoneOffset, const Duration(hours: 3, minutes: 30));
  });

  test('IRST / +03:30 resolves to Asia/Tehran', () {
    expect(
      resolveTimezoneLocationName(
        timeZoneName: 'IRST',
        timeZoneOffset: const Duration(hours: 3, minutes: 30),
      ),
      'Asia/Tehran',
    );
    expect(
      resolveTimezoneLocationName(
        timeZoneName: 'IRDT',
        timeZoneOffset: const Duration(hours: 4, minutes: 30),
      ),
      'Asia/Tehran',
    );
    // Bare offset with an unknown name still lands on Tehran:
    // +03:30 exists only in Iran.
    expect(
      resolveTimezoneLocationName(
        timeZoneName: '+0330',
        timeZoneOffset: const Duration(hours: 3, minutes: 30),
      ),
      'Asia/Tehran',
    );
  });

  test('known zones resolve by name and by offset', () {
    expect(
      resolveTimezoneLocationName(
        timeZoneName: 'UTC',
        timeZoneOffset: Duration.zero,
      ),
      'UTC',
    );
    expect(
      resolveTimezoneLocationName(
        timeZoneName: 'JST',
        timeZoneOffset: const Duration(hours: 9),
      ),
      'Asia/Tokyo',
    );
    expect(
      resolveTimezoneLocationName(
        timeZoneName: '???',
        timeZoneOffset: const Duration(hours: 5, minutes: 30),
      ),
      'Asia/Kolkata',
    );
  });

  test('unknown name + unknown offset falls back to Asia/Tehran', () {
    expect(
      resolveTimezoneLocationName(
        timeZoneName: 'XYZ',
        timeZoneOffset: const Duration(hours: 7, minutes: 45),
      ),
      'Asia/Tehran',
    );
  });

  test('initializeLocalTimezone sets tz.local (IRST simulation)', () {
    initializeLocalTimezone(
      timeZoneName: 'IRST',
      timeZoneOffset: const Duration(hours: 3, minutes: 30),
    );
    expect(tz.local.name, 'Asia/Tehran');
    final local = tz.TZDateTime.from(
      DateTime.utc(2026, 11, 20, 5, 30),
      tz.local,
    );
    expect(local.hour, 9);
    expect(local.minute, 0);
  });
}
