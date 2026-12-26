import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

// `crypto` is a transitive dependency pinned in pubspec.lock
// (3.1.2); pubspec.yaml itself is 0 bytes in this VM (truncated by
// the shell EPERM episode) and must not be edited here, so promoting
// it to a direct dependency is not possible in this change. No new
// package is introduced.
// ignore: depend_on_referenced_packages
import 'package:crypto/crypto.dart';

import '../logic/dates.dart';
import '../time/jalali.dart';

/// Pure quit-tracker logic (Quit Tracker module, sub-phases 4-الف/ب/ج).
///
/// Everything here is a pure function over explicit inputs — no
/// database, no clock hidden inside — so it is unit-testable.
/// A quit streak is the inverse of a positive habit streak: it grows
/// while the user does NOT do the thing, and a slip resets the
/// *current* streak while history, lessons and the personal best
/// are kept (never shamed, never deleted by a slip).

/// Quit types, matching the `quit_habits.type` column.
enum QuitType { substance, behavioral, screen }

extension QuitTypeX on QuitType {
  String get storageValue => name;

  static QuitType fromStorage(String value) {
    return QuitType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => QuitType.behavioral,
    );
  }
}

/// Fixed trigger list for slip journaling (REVIEW.md §9.3).
/// A fixed list is what makes trigger-pattern analysis possible.
const List<String> quitTriggers = [
  'استرس',
  'تنهایی',
  'بی‌حوصلگی',
  'خستگی',
  'شب/بی‌خوابی',
  'دیدن محرک',
  'جمع دوستان',
  'دیگر',
];

/// One milestone: a streak length and its Persian label.
class QuitMilestone {
  const QuitMilestone({required this.hours, required this.label});

  /// Streak length in hours.
  final int hours;
  final String label;
}

/// Milestones from 1 hour to 2 years (REVIEW.md §9.3). The gap to
/// the next milestone is always short at the start, which is the
/// point: the brain likes a near reward.
const List<QuitMilestone> quitMilestones = [
  QuitMilestone(hours: 1, label: '۱ ساعت'),
  QuitMilestone(hours: 6, label: '۶ ساعت'),
  QuitMilestone(hours: 12, label: '۱۲ ساعت'),
  QuitMilestone(hours: 24, label: '۱ روز'),
  QuitMilestone(hours: 72, label: '۳ روز'),
  QuitMilestone(hours: 168, label: '۷ روز'),
  QuitMilestone(hours: 336, label: '۱۴ روز'),
  QuitMilestone(hours: 720, label: '۳۰ روز'),
  QuitMilestone(hours: 1440, label: '۶۰ روز'),
  QuitMilestone(hours: 2160, label: '۹۰ روز'),
  QuitMilestone(hours: 4320, label: '۶ ماه'),
  QuitMilestone(hours: 8760, label: '۱ سال'),
  QuitMilestone(hours: 17520, label: '۲ سال'),
];

/// A milestone already reached, with when it was reached.
class ReachedMilestone {
  const ReachedMilestone({required this.milestone, required this.reachedAt});

  final QuitMilestone milestone;
  final DateTime reachedAt;
}

/// The moment the current streak started: the later of [startAt]
/// and the most recent slip. A slip resets the streak, nothing else.
DateTime streakStart(DateTime startAt, List<DateTime> slips) {
  var start = startAt;
  for (final slip in slips) {
    if (slip.isAfter(start)) start = slip;
  }
  return start;
}

/// Current abstinence streak at [now].
Duration currentStreak(
  DateTime startAt,
  List<DateTime> slips,
  DateTime now,
) {
  final start = streakStart(startAt, slips);
  if (now.isBefore(start)) return Duration.zero;
  return now.difference(start);
}

/// Longest streak ever: the longest segment between consecutive
/// boundaries (start, each slip, now). Slips before the start date
/// are ignored — the quit had not begun yet.
Duration bestStreak(
  DateTime startAt,
  List<DateTime> slips,
  DateTime now,
) {
  final boundaries = <DateTime>[
    startAt,
    ...slips.where((s) => !s.isBefore(startAt)),
    now,
  ]..sort();
  var best = Duration.zero;
  for (var i = 1; i < boundaries.length; i++) {
    final segment = boundaries[i].difference(boundaries[i - 1]);
    if (segment > best) best = segment;
  }
  return best;
}

/// Milestones reached by [streak], each with the moment it was
/// reached (streak start + milestone length).
List<ReachedMilestone> reachedMilestones(
  Duration streak,
  DateTime start,
  DateTime now,
) {
  final reached = <ReachedMilestone>[];
  for (final m in quitMilestones) {
    final at = start.add(Duration(hours: m.hours));
    if (streak >= Duration(hours: m.hours) && !at.isAfter(now)) {
      reached.add(ReachedMilestone(milestone: m, reachedAt: at));
    }
  }
  return reached;
}

/// The next milestone not yet reached, or null when all are passed.
QuitMilestone? nextMilestone(Duration streak) {
  for (final m in quitMilestones) {
    if (streak < Duration(hours: m.hours)) return m;
  }
  return null;
}

/// Fraction of the way to the next milestone (0.0–1.0).
/// 1.0 when every milestone is passed.
double milestoneProgress(Duration streak) {
  final next = nextMilestone(streak);
  if (next == null) return 1.0;
  final idx = quitMilestones.indexOf(next);
  final prevHours = idx == 0 ? 0 : quitMilestones[idx - 1].hours;
  final span = next.hours - prevHours;
  final done = streak.inHours - prevHours;
  if (span <= 0) return 0.0;
  return (done / span).clamp(0.0, 1.0);
}

/// Money saved: fractional days of abstinence × daily cost.
/// A partial day counts proportionally (not 0/1). Zero cost means
/// the money section stays hidden — never an invented number.
double moneySaved(Duration streak, double costPerDay) {
  if (costPerDay <= 0) return 0.0;
  final days = streak.inMinutes / (24 * 60);
  return days * costPerDay;
}

/// Minutes of time saved: fractional days × daily minutes.
double timeSavedMinutes(Duration streak, int minutesPerDay) {
  if (minutesPerDay <= 0) return 0.0;
  final days = streak.inMinutes / (24 * 60);
  return days * minutesPerDay;
}

/// Full streak text for the live timer, e.g.
/// «۲۵ روز، ۴ ساعت، ۱۲ دقیقه، ۳۳ ثانیه».
String formatStreakFull(Duration streak) {
  final days = streak.inDays;
  final hours = streak.inHours % 24;
  final minutes = streak.inMinutes % 60;
  final seconds = streak.inSeconds % 60;
  String fa(int n) => toPersianDigits(n.toString());
  final parts = <String>[];
  if (days > 0) parts.add('${fa(days)} روز');
  if (hours > 0 || days > 0) parts.add('${fa(hours)} ساعت');
  if (minutes > 0 || hours > 0 || days > 0) {
    parts.add('${fa(minutes)} دقیقه');
  }
  parts.add('${fa(seconds)} ثانیه');
  return parts.join('، ');
}

/// Short streak text for list cards, e.g. «۲۵ روز» or «۵ ساعت».
String formatStreakShort(Duration streak) {
  final days = streak.inDays;
  final hours = streak.inHours % 24;
  final minutes = streak.inMinutes % 60;
  if (days > 0) return '${toPersianDigits(days.toString())} روز';
  if (hours > 0) return '${toPersianDigits(hours.toString())} ساعت';
  return '${toPersianDigits(minutes.toString())} دقیقه';
}

/// Money in Toman with ٬ separators and Persian digits, e.g.
/// «۱٬۲۵۰٬۰۰۰ تومان». No decimals — Toman has none in this app.
String formatTomanFa(double amount) {
  final whole = amount.round();
  final digits = whole.toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('٬');
    buf.write(digits[i]);
  }
  return '${toPersianDigits(buf.toString())} تومان';
}

/// Minutes as a human duration, e.g. «۲۲ ساعت، ۲۱ دقیقه».
String formatSavedTimeFa(double minutes) {
  final total = minutes.round();
  final hours = total ~/ 60;
  final mins = total % 60;
  String fa(int n) => toPersianDigits(n.toString());
  if (hours == 0) return '${fa(mins)} دقیقه';
  if (mins == 0) return '${fa(hours)} ساعت';
  return '${fa(hours)} ساعت، ${fa(mins)} دقیقه';
}

// ---------- Trigger-pattern analysis ----------

/// One slip journal entry, as the analysis needs it.
class SlipInput {
  const SlipInput({
    required this.happenedAt,
    this.trigger,
    this.moodBefore,
  });

  final DateTime happenedAt;

  /// Trigger from [quitTriggers], or null when not recorded.
  final String? trigger;

  /// Mood before the slip (1–5), or null.
  final int? moodBefore;
}

/// Trigger-pattern summary, computed only when there are at least
/// 3 slips — before that the UI says honestly «داده کافی نیست».
class TriggerSummary {
  const TriggerSummary({
    required this.slipCount,
    required this.byTrigger,
    required this.topTrigger,
    required this.topTriggerCount,
    required this.nightSlips,
    required this.averageMood,
  });

  final int slipCount;

  /// Slip counts per trigger (only triggers that occurred).
  final Map<String, int> byTrigger;

  /// Most frequent trigger, or null when no trigger was recorded.
  final String? topTrigger;
  final int topTriggerCount;

  /// Slips between 22:00 and 06:00 (night / sleeplessness window).
  final int nightSlips;

  /// Average mood before a slip (1–5), or null when no mood recorded.
  final double? averageMood;
}

/// Returns null when fewer than 3 slips exist (not enough data).
TriggerSummary? analyzeTriggers(List<SlipInput> slips) {
  if (slips.length < 3) return null;
  final byTrigger = <String, int>{};
  var night = 0;
  var moodSum = 0;
  var moodCount = 0;
  for (final s in slips) {
    if (s.trigger != null && s.trigger!.isNotEmpty) {
      byTrigger[s.trigger!] = (byTrigger[s.trigger!] ?? 0) + 1;
    }
    if (s.happenedAt.hour >= 22 || s.happenedAt.hour < 6) night++;
    if (s.moodBefore != null) {
      moodSum += s.moodBefore!;
      moodCount++;
    }
  }
  String? top;
  var topCount = 0;
  for (final e in byTrigger.entries) {
    if (e.value > topCount) {
      top = e.key;
      topCount = e.value;
    }
  }
  return TriggerSummary(
    slipCount: slips.length,
    byTrigger: byTrigger,
    topTrigger: top,
    topTriggerCount: topCount,
    nightSlips: night,
    averageMood: moodCount == 0 ? null : moodSum / moodCount,
  );
}

// ---------- Screen-time logging ----------

/// One manual screen-time log day.
class ScreenLogInput {
  const ScreenLogInput({
    required this.dayEpochValue,
    required this.phoneMinutes,
    required this.socialMinutes,
    required this.opens,
  });

  final int dayEpochValue;
  final int phoneMinutes;
  final int socialMinutes;
  final int opens;
}

/// Totals over a set of logged days. Empty logs give honest zeros.
({int phoneMinutes, int socialMinutes, int opens, int days})
screenTotals(List<ScreenLogInput> logs) {
  var phone = 0;
  var social = 0;
  var opens = 0;
  final days = <int>{};
  for (final l in logs) {
    phone += l.phoneMinutes;
    social += l.socialMinutes;
    opens += l.opens;
    days.add(l.dayEpochValue);
  }
  return (
    phoneMinutes: phone,
    socialMinutes: social,
    opens: opens,
    days: days.length,
  );
}

/// Days in [logs] where social minutes exceeded [dailyCapMinutes].
/// Only meaningful when a cap is set (cap > 0).
int overCapDays(List<ScreenLogInput> logs, int dailyCapMinutes) {
  if (dailyCapMinutes <= 0) return 0;
  return logs.where((l) => l.socialMinutes > dailyCapMinutes).length;
}

// ---------- PIN lock (local module lock, not encryption) ----------
//
// The PIN is a local app lock: it keeps a casual onlooker out of the
// quit module, it is NOT encryption of the database and it does NOT
// protect the data from anyone who can read the app's files. The PIN
// itself is never stored — only a salted, iterated hash. A wrong PIN
// simply does not match. 5 wrong attempts lock the module for 5
// minutes (enforced by the controller, not here).
//
// Hashing (B-06): PBKDF2-HMAC-SHA256, 100,000 iterations, per-PIN
// random 16-byte salt, 32-byte output — pure Dart, no new
// dependency: SHA-256/HMAC come from `package:crypto`, already a
// transitive dependency in pubspec.lock (3.1.2) — `dart:convert`
// has no SHA-256, despite the audit's wording. Stored form:
//   `v2:<iterations>:<saltHex>:<hashHex>`
// with all parameters alongside the hash, so verification never
// depends on a hardcoded constant. The old FNV-1a form (a bare
// 16-hex-digit hash, 10,000 rounds, 4-digit PIN = 10k possibilities,
// brute-forceable in milliseconds) is still VERIFIED during the
// transition, and a successful unlock with the old form re-hashes
// to PBKDF2 (see QuitRepository.verifyPinAttempt). New PINs are
// always stored in the v2 form. A full SQLCipher migration (real
// at-rest encryption) is a separate, larger change — out of scope
// here; the PIN remains a lock, not encryption.

/// PBKDF2 iterations for newly stored PINs.
const int pbkdf2Iterations = 100000;

/// PBKDF2 output length in bytes.
const int _pbkdf2KeyLength = 32;

String generatePinSalt() {
  final r = Random.secure();
  final bytes = List<int>.generate(16, (_) => r.nextInt(256));
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

Uint8List _saltBytes(String salt) {
  // Salt is stored as hex (see generatePinSalt). Fall back to the
  // raw UTF-8 bytes when the stored value is not hex, so a legacy
  // salt never breaks verification.
  final hex = RegExp(r'^[0-9a-fA-F]+$');
  if (salt.length.isEven && hex.hasMatch(salt)) {
    final out = Uint8List(salt.length ~/ 2);
    for (var i = 0; i < out.length; i++) {
      out[i] = int.parse(salt.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return out;
  }
  return Uint8List.fromList(utf8.encode(salt));
}

String _bytesToHex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

/// PBKDF2-HMAC-SHA256 (RFC 2898 §5.2), single block (dkLen 32).
/// Extracted as its own function so it can be checked against the
/// RFC 6070 test vectors (see test/pin_pbkdf2_test.dart).
Uint8List pbkdf2HmacSha256({
  required List<int> password,
  required List<int> salt,
  required int iterations,
  int keyLength = _pbkdf2KeyLength,
}) {
  final hmac = Hmac(sha256, password);
  // U1 = HMAC(password, salt || INT32BE(1)); U_n = HMAC(password, U_{n-1}).
  final block = Uint8List.fromList([...salt, 0, 0, 0, 1]);
  var u = Uint8List.fromList(hmac.convert(block).bytes);
  final t = Uint8List.fromList(u);
  for (var i = 1; i < iterations; i++) {
    u = Uint8List.fromList(hmac.convert(u).bytes);
    for (var j = 0; j < t.length; j++) {
      t[j] ^= u[j];
    }
  }
  return Uint8List.fromList(t.sublist(0, keyLength));
}

/// Hashes [pin] with PBKDF2 and returns the stored v2 form
/// `v2:<iterations>:<saltHex>:<hashHex>`.
String hashPinPbkdf2(String pin, String saltHex, {int? iterations}) {
  final iters = iterations ?? pbkdf2Iterations;
  final dk = pbkdf2HmacSha256(
    password: utf8.encode(pin),
    salt: _saltBytes(saltHex),
    iterations: iters,
  );
  return 'v2:$iters:$saltHex:${_bytesToHex(dk)}';
}

/// The stored form for a newly set PIN (always PBKDF2 v2).
String hashPinStored(String pin, String salt) => hashPinPbkdf2(pin, salt);

/// True when [stored] is the PBKDF2 v2 form.
bool isPbkdf2StoredHash(String stored) => stored.startsWith('v2:');

/// Verifies [pin] against a stored hash of EITHER form: PBKDF2 v2
/// (`v2:iterations:salt:hash`) or the legacy FNV-1a bare hash.
/// Comparison of the derived bytes is done in fixed time over the
/// full length so a wrong PIN does not leak how many bytes matched.
bool verifyPinStored(String pin, String salt, String stored) {
  if (pin.isEmpty || salt.isEmpty || stored.isEmpty) return false;
  if (isPbkdf2StoredHash(stored)) {
    final parts = stored.split(':');
    if (parts.length != 4) return false;
    final iterations = int.tryParse(parts[1]);
    if (iterations == null || iterations <= 0) return false;
    final expected = hashPinPbkdf2(pin, parts[2], iterations: iterations);
    return _constantTimeEqual(expected, stored);
  }
  return verifyPin(pin, salt, stored);
}

bool _constantTimeEqual(String a, String b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return diff == 0;
}

/// Legacy FNV-1a 64-bit hash (10,000 rounds). WEAK — kept only so
/// PINs stored before the PBKDF2 migration still verify once and
/// can be re-hashed on unlock. Never store new PINs with this.
String hashPin(String pin, String salt) {
  // FNV-1a 64-bit, iterated. BigInt keeps the arithmetic exact
  // (the offset basis exceeds signed int64).
  var h = BigInt.parse('14695981039346656037');
  const prime = 1099511628211;
  final primeBig = BigInt.from(prime);
  final mask = (BigInt.one << 64) - BigInt.one;
  var input = utf8.encode('$salt:$pin');
  for (var round = 0; round < 10000; round++) {
    for (final b in input) {
      h = (h ^ BigInt.from(b)) * primeBig & mask;
    }
    input = utf8.encode('${h.toRadixString(16)}:$salt');
  }
  return h.toRadixString(16).padLeft(16, '0');
}

bool verifyPin(String pin, String salt, String expectedHash) {
  if (pin.isEmpty || salt.isEmpty || expectedHash.isEmpty) return false;
  return hashPin(pin, salt) == expectedHash;
}

bool isValidPin(String pin) {
  return pin.length == 4 && pin.codeUnits.every((c) => c >= 48 && c <= 57);
}

/// Day epoch helper re-exported for quit callers.
int quitDayEpoch(DateTime date) => dayEpoch(date);
