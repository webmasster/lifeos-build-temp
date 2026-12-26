import 'package:shamsi_date/shamsi_date.dart';

const _persianDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

/// Converts Latin digits in [input] to Persian digits.
String toPersianDigits(String input) {
  final buffer = StringBuffer();
  for (final ch in input.split('')) {
    final d = int.tryParse(ch);
    buffer.write(d == null ? ch : _persianDigits[d]);
  }
  return buffer.toString();
}

const _jalaliMonths = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

const _jalaliWeekdays = [
  'شنبه',
  'یکشنبه',
  'دوشنبه',
  'سه‌شنبه',
  'چهارشنبه',
  'پنجشنبه',
  'جمعه',
];

const _gregorianMonths = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// shamsi_date weekDay: 1 = Saturday … 7 = Friday.
String jalaliWeekdayName(DateTime date) {
  final j = Jalali.fromDateTime(date);
  return _jalaliWeekdays[j.weekDay - 1];
}

/// e.g. «۲۰ آبان ۱۴۰۵».
String formatJalali(DateTime date) {
  final j = Jalali.fromDateTime(date);
  return '${toPersianDigits(j.day.toString())} '
      '${_jalaliMonths[j.month - 1]} '
      '${toPersianDigits(j.year.toString())}';
}

/// e.g. «November 11, 2026» — fully Latin digits and Latin order.
/// Phase 2 fix: the old format mixed Persian digits into the Latin
/// date («۱۱ November ۲۰۲۶»); Jalali stays in Persian digits.
String formatGregorian(DateTime date) {
  return '${_gregorianMonths[date.month - 1]} ${date.day}, ${date.year}';
}

String greetingFor(DateTime now) {
  final h = now.hour;
  if (h >= 5 && h < 12) return 'صبح بخیر';
  if (h >= 12 && h < 15) return 'ظهر بخیر';
  if (h >= 15 && h < 19) return 'عصر بخیر';
  return 'شب بخیر';
}

/// e.g. 6:05 -> «۰۶:۰۵».
String formatTimeOfDay(int hour, int minute) {
  final hh = hour.toString().padLeft(2, '0');
  final mm = minute.toString().padLeft(2, '0');
  return toPersianDigits('$hh:$mm');
}
