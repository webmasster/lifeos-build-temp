import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/core/logic/habit_logic.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/habits/habit_repository.dart';

Future<HabitRepository> openRepo() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await db.ensureReady();
  return HabitRepository(db);
}

void main() {
  test('check-in is idempotent: twice = one row', () async {
    final repo = await openRepo();
    final habit = await repo.createHabit(title: 'ورزش');
    await repo.checkIn(habit.id);
    await repo.checkIn(habit.id);
    final days = await repo.checkedDays(habit.id);
    expect(days.length, 1);
    expect(await repo.isChecked(habit.id), isTrue);
  });

  test('uncheck removes today', () async {
    final repo = await openRepo();
    final habit = await repo.createHabit(title: 'مطالعه');
    await repo.checkIn(habit.id);
    await repo.uncheck(habit.id);
    expect(await repo.isChecked(habit.id), isFalse);
  });

  test('streak from real check-ins: yesterday + today = 2', () async {
    final repo = await openRepo();
    final habit = await repo.createHabit(title: 'مدیتیشن');
    final yesterday =
        DateTime.now().subtract(const Duration(days: 1));
    await repo.checkIn(habit.id, day: yesterday);
    await repo.checkIn(habit.id);
    final days = await repo.checkedDays(habit.id);
    expect(currentStreak(days), 2);
  });

  test('streak breaks after a missed day', () async {
    final repo = await openRepo();
    final habit = await repo.createHabit(title: 'پیاده‌روی');
    final threeDaysAgo =
        DateTime.now().subtract(const Duration(days: 3));
    await repo.checkIn(habit.id, day: threeDaysAgo);
    await repo.checkIn(habit.id);
    final days = await repo.checkedDays(habit.id);
    expect(currentStreak(days), 1);
  });

  test('empty title is rejected', () async {
    final repo = await openRepo();
    await expectLater(
      repo.createHabit(title: '  '),
      throwsArgumentError,
    );
  });

  test('updateHabit changes title and target', () async {
    final repo = await openRepo();
    final habit = await repo.createHabit(title: 'ورزش', targetPerWeek: 3);
    await repo.updateHabit(
      habit.copyWith(title: 'ورزش صبحگاهی', targetPerWeek: 5),
    );
    final habits = await repo.listHabits();
    expect(habits.single.title, 'ورزش صبحگاهی');
    expect(habits.single.targetPerWeek, 5);
  });

  test('deleteHabit removes the habit and its logs', () async {
    final repo = await openRepo();
    final habit = await repo.createHabit(title: 'موقت');
    await repo.checkIn(habit.id);
    await repo.deleteHabit(habit.id);
    expect(await repo.listHabits(), isEmpty);
    expect(await repo.checkedDays(habit.id), isEmpty);
  });

  test('dayEpoch is stable across a DST boundary day', () {
    // Two midnights a week apart differ by exactly 7 day epochs.
    final a = DateTime(2026, 3, 20);
    final b = DateTime(2026, 3, 27);
    expect(dayEpoch(b) - dayEpoch(a), 7);
  });
}
