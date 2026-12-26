import 'package:shamsi_date/shamsi_date.dart';

/// A Jalali month view: a fixed grid of 7 columns (Saturday first)
/// and 5 or 6 rows. Cells before the 1st and after the last day of the
/// month are null. Every non-null cell is a [Jalali] date.
class JalaliMonthGrid {
  JalaliMonthGrid(this.year, this.month) : cells = _build(year, month);

  final int year;
  final int month;

  /// 35 or 42 cells, row-major, Saturday first.
  final List<Jalali?> cells;

  int get rowCount => cells.length ~/ 7;

  static List<Jalali?> _build(int year, int month) {
    final first = Jalali(year, month, 1);
    // Jalali weekDay: 1 = Saturday … 7 = Friday.
    final leadingBlanks = first.weekDay - 1;
    final daysInMonth = first.monthLength;
    final total = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;
    final result = <Jalali?>[];
    for (var i = 0; i < total; i++) {
      final dayNumber = i - leadingBlanks + 1;
      if (dayNumber < 1 || dayNumber > daysInMonth) {
        result.add(null);
      } else {
        result.add(Jalali(year, month, dayNumber));
      }
    }
    return result;
  }
}

/// The Jalali month that contains [date].
Jalali jalaliMonthOf(DateTime date) {
  final j = Jalali.fromDateTime(date);
  return Jalali(j.year, j.month, 1);
}

/// Next / previous Jalali month (year rolls over at Farvardin/Esfand).
Jalali nextJalaliMonth(int year, int month) {
  return month == 12 ? Jalali(year + 1, 1, 1) : Jalali(year, month + 1, 1);
}

Jalali previousJalaliMonth(int year, int month) {
  return month == 1 ? Jalali(year - 1, 12, 1) : Jalali(year, month - 1, 1);
}
