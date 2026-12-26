import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/logic/calendar_logic.dart';
import 'package:shamsi_date/shamsi_date.dart';

void main() {
  test('Esfand 1403 (leap year) has 30 days', () {
    final grid = JalaliMonthGrid(1403, 12);
    final days = grid.cells.whereType<Jalali>().toList();
    expect(days.length, 30);
    expect(days.last.day, 30);
    expect(days.last.toDateTime(), DateTime(2025, 3, 20));
  });

  test('Esfand 1404 (non-leap year) has 29 days', () {
    final grid = JalaliMonthGrid(1404, 12);
    final days = grid.cells.whereType<Jalali>().toList();
    expect(days.length, 29);
    expect(days.last.day, 29);
    expect(days.last.toDateTime(), DateTime(2026, 3, 20));
  });

  test('Farvardin 1405 starts on a Saturday: no leading blanks', () {
    // 1 Farvardin 1405 = Saturday 2026-03-21.
    final grid = JalaliMonthGrid(1405, 1);
    expect(grid.cells.first, Jalali(1405, 1, 1));
    expect(grid.cells.whereType<Jalali>().length, 31);
    expect(grid.rowCount, 5);
  });

  test('every cell sits on the correct weekday (Saturday first)', () {
    for (final (year, month) in [
      (1405, 8),
      (1405, 12),
      (1404, 12),
      (1406, 1),
    ]) {
      final grid = JalaliMonthGrid(year, month);
      expect(grid.cells.length % 7, 0);
      for (var i = 0; i < grid.cells.length; i++) {
        final cell = grid.cells[i];
        if (cell == null) continue;
        // Jalali weekDay: 1 = Saturday … 7 = Friday.
        expect(cell.weekDay - 1, i % 7);
      }
      expect(
        grid.cells.whereType<Jalali>().length,
        Jalali(year, month, 1).monthLength,
      );
    }
  });

  test('next / previous month roll over the year', () {
    expect(nextJalaliMonth(1405, 12), Jalali(1406, 1, 1));
    expect(previousJalaliMonth(1405, 1), Jalali(1404, 12, 1));
    expect(nextJalaliMonth(1405, 8), Jalali(1405, 9, 1));
    expect(previousJalaliMonth(1405, 8), Jalali(1405, 7, 1));
  });

  test('jalaliMonthOf returns the 1st of the containing month', () {
    expect(jalaliMonthOf(DateTime(2026, 11, 11)), Jalali(1405, 8, 1));
  });
}
