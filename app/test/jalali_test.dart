import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/time/jalali.dart';
import 'package:shamsi_date/shamsi_date.dart';

void main() {
  test('Norouz 1405 is 2026-03-21', () {
    expect(Jalali(1405, 1, 1).toDateTime(), DateTime(2026, 3, 21));
    expect(formatJalali(DateTime(2026, 3, 21)), '۱ فروردین ۱۴۰۵');
  });

  test('Leap year 1403: Esfand has 30 days', () {
    expect(Jalali(1403, 12, 1).monthLength, 30);
    expect(Jalali(1403, 12, 30).toDateTime(), DateTime(2025, 3, 20));
    expect(formatJalali(DateTime(2025, 3, 20)), '۳۰ اسفند ۱۴۰۳');
  });

  test('1404 is not a leap year: Esfand has 29 days', () {
    expect(Jalali(1404, 12, 1).monthLength, 29);
    expect(Jalali(1404, 12, 29).toDateTime(), DateTime(2026, 3, 20));
  });

  test('Round-trip Gregorian -> Jalali -> Gregorian', () {
    for (final d in [
      DateTime(2026, 11, 11),
      DateTime(2025, 3, 20),
      DateTime(2026, 3, 21),
      DateTime(2024, 2, 29),
      DateTime(2000, 1, 1),
    ]) {
      final back = Jalali.fromDateTime(d).toDateTime();
      expect(back, DateTime(d.year, d.month, d.day));
    }
  });

  test('Weekday of 2026-11-11 (Wednesday) is چهارشنبه', () {
    expect(jalaliWeekdayName(DateTime(2026, 11, 11)), 'چهارشنبه');
  });

  test('Weekday of Norouz 1405 (Saturday) is شنبه', () {
    expect(jalaliWeekdayName(DateTime(2026, 3, 21)), 'شنبه');
  });

  test('Persian digits', () {
    expect(toPersianDigits('2026-11-11'), '۲۰۲۶-۱۱-۱۱');
    expect(toPersianDigits('07:30'), '۰۷:۳۰');
  });

  test('Gregorian format is fully Latin (Phase 2 fix)', () {
    expect(formatGregorian(DateTime(2026, 11, 11)), 'November 11, 2026');
    // No Persian digits may leak into the Gregorian string.
    expect(formatGregorian(DateTime(2026, 11, 11)), isNot(contains('۱')));
    expect(formatGregorian(DateTime(2026, 11, 11)), isNot(contains('۲')));
  });

  test('Greeting follows the time of day', () {
    expect(greetingFor(DateTime(2026, 11, 11, 8)), 'صبح بخیر');
    expect(greetingFor(DateTime(2026, 11, 11, 13)), 'ظهر بخیر');
    expect(greetingFor(DateTime(2026, 11, 11, 17)), 'عصر بخیر');
    expect(greetingFor(DateTime(2026, 11, 11, 22)), 'شب بخیر');
  });
}
