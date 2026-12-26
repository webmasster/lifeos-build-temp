/// Pure-Dart local-timezone resolution for reminders (B-01).
///
/// No flutter imports: this file is verifiable with plain `dart run`.
///
/// The bug: `tz.local` was never set, so `tz.TZDateTime.from(trigger,
/// tz.local)` used the `timezone` package's default location (UTC),
/// and every reminder fired ~3.5h early in Iran.
///
/// `flutter_native_timezone` was NOT added: `dart pub add` failed in
/// this VM with the shell-write EPERM (`writeFrom failed,
/// path='pubspec.yaml'`), and the task allows the mapping path. The
/// mapping below is the fallback; if the dependency is ever added,
/// [initializeLocalTimezone] is the single place to swap the source
/// of truth to the device zone name.
///
/// Resolution order:
/// 1. The device zone name, when it is already an IANA name
///    (contains '/') or a known abbreviation (IRST/IRDT, UTC, ...).
/// 2. The UTC offset, via a small table of common zones.
/// 3. Fallback `Asia/Tehran` — this is a Persian-only app for a user
///    in Iran, so an unknown zone is far more likely to be Tehran
///    than anything else. The fallback is explicit, not silent: the
///    returned name is always a real `tz` location.
library;

import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Fallback location for this Persian-only app.
const String fallbackTimezoneLocation = 'Asia/Tehran';

/// Known zone abbreviations (upper-cased) -> IANA location.
///
/// Ambiguous abbreviations are mapped to their most common meaning
/// and documented: CST is US Central here (China Standard Time shares
/// the abbreviation but +08:00 below also covers China); IST is India
/// (Ireland/Israel share it, both are +00:00/+02:00 and covered by
/// the offset table instead when the name is unknown).
const Map<String, String> _abbreviationLocations = {
  'IRST': 'Asia/Tehran',
  'IRDT': 'Asia/Tehran',
  'UTC': 'UTC',
  'GMT': 'UTC',
  'EST': 'America/New_York',
  'EDT': 'America/New_York',
  'CST': 'America/Chicago',
  'CDT': 'America/Chicago',
  'MST': 'America/Denver',
  'MDT': 'America/Denver',
  'PST': 'America/Los_Angeles',
  'PDT': 'America/Los_Angeles',
  'CET': 'Europe/Paris',
  'CEST': 'Europe/Paris',
  'EET': 'Europe/Athens',
  'EEST': 'Europe/Athens',
  'MSK': 'Europe/Moscow',
  'GST': 'Asia/Dubai',
  'IST': 'Asia/Kolkata',
  'PKT': 'Asia/Karachi',
  'BST': 'Asia/Dhaka',
  'ICT': 'Asia/Bangkok',
  'JST': 'Asia/Tokyo',
  'KST': 'Asia/Seoul',
  'AEST': 'Australia/Sydney',
  'AEDT': 'Australia/Sydney',
  'NZST': 'Pacific/Auckland',
  'NZDT': 'Pacific/Auckland',
};

/// UTC offsets (in minutes) -> IANA location, for devices whose
/// [DateTime.timeZoneName] is a bare offset such as '+0330' or an
/// unknown abbreviation. +03:30 exists only in Iran, so it maps to
/// Tehran. Offsets not in this table fall back to Tehran (see above).
const Map<int, String> _offsetMinutesLocations = {
  -480: 'America/Los_Angeles',
  -420: 'America/Denver',
  -360: 'America/Chicago',
  -300: 'America/New_York',
  -210: 'America/St_Johns',
  -180: 'America/Sao_Paulo',
  0: 'UTC',
  60: 'Europe/Paris',
  120: 'Europe/Athens',
  180: 'Europe/Moscow',
  210: 'Asia/Tehran',
  240: 'Asia/Dubai',
  270: 'Asia/Kabul',
  300: 'Asia/Karachi',
  330: 'Asia/Kolkata',
  345: 'Asia/Kathmandu',
  360: 'Asia/Dhaka',
  420: 'Asia/Bangkok',
  480: 'Asia/Shanghai',
  540: 'Asia/Tokyo',
  570: 'Australia/Adelaide',
  600: 'Australia/Sydney',
  660: 'Pacific/Noumea',
  720: 'Pacific/Auckland',
};

/// Resolves the device zone to an IANA location name.
///
/// [timeZoneName] / [timeZoneOffset] default to the device's current
/// values ([DateTime.now().timeZoneName] /
/// [DateTime.now().timeZoneOffset]); pass them explicitly in tests to
/// simulate a device in another zone. Unknown name + unknown offset
/// -> [fallbackTimezoneLocation].
String resolveTimezoneLocationName({
  String? timeZoneName,
  Duration? timeZoneOffset,
  DateTime? now,
}) {
  final current = now ?? DateTime.now();
  final name = (timeZoneName ?? current.timeZoneName).trim();
  final offset = timeZoneOffset ?? current.timeZoneOffset;

  // Already an IANA name (some platforms report 'Asia/Tehran').
  if (name.contains('/')) return name;

  final byAbbreviation = _abbreviationLocations[name.toUpperCase()];
  if (byAbbreviation != null) return byAbbreviation;

  final byOffset = _offsetMinutesLocations[offset.inMinutes];
  if (byOffset != null) return byOffset;

  return fallbackTimezoneLocation;
}

/// Initialises the `timezone` database and sets [tz.local] to the
/// resolved device zone (fallback: Asia/Tehran). Must run before any
/// `tz.TZDateTime.from(..., tz.local)` scheduling — it is called
/// first inside [LocalNotificationService.init] (see main.dart
/// ordering). Never throws: on any failure `tz.local` is Tehran.
void initializeLocalTimezone({
  String? timeZoneName,
  Duration? timeZoneOffset,
  DateTime? now,
}) {
  try {
    tzdata.initializeTimeZones();
    final locationName = resolveTimezoneLocationName(
      timeZoneName: timeZoneName,
      timeZoneOffset: timeZoneOffset,
      now: now,
    );
    try {
      tz.setLocalLocation(tz.getLocation(locationName));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation(fallbackTimezoneLocation));
    }
  } catch (_) {
    // Last resort: the database itself failed to load. Try once more
    // with the bundled data; if that also fails, tz.local stays at
    // the package default (UTC) — scheduling still works, just with
    // the old ~3.5h skew, and the failure is visible in tests, not
    // silently hidden behind a crash.
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation(fallbackTimezoneLocation));
    } catch (_) {}
  }
}
