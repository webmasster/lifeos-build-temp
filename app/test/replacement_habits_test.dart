import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/core/logic/habit_logic.dart';
import 'package:personal_life_os/core/quit/quit_logic.dart'
    hide currentStreak;
import 'package:personal_life_os/core/quit/replacement_catalog.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/habits/habit_repository.dart';
import 'package:personal_life_os/features/quit/quit_repository.dart';
import 'package:personal_life_os/features/quit/replacement_linker.dart';

Future<
    (
      AppDatabase,
      QuitRepository,
      HabitRepository,
      ReplacementLinker,
    )> openLinkerRepos() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await db.ensureReady();
  final quits = QuitRepository(db);
  final habits = HabitRepository(db);
  return (
    db,
    quits,
    habits,
    ReplacementLinker(
      quitRepository: quits,
      habitRepository: habits,
    ),
  );
}

void main() {
  group('replacement catalog (pure)', () {
    test('has 12 presets with unique keys', () {
      expect(replacementCatalog.length, 12);
      final keys = replacementCatalog.map((p) => p.key).toSet();
      expect(keys.length, 12);
    });

    test('every preset has a title, icon key and target 1..7', () {
      for (final preset in replacementCatalog) {
        expect(preset.title.trim().isNotEmpty, isTrue,
            reason: 'preset ${preset.key} has no title');
        expect(preset.iconKey.trim().isNotEmpty, isTrue,
            reason: 'preset ${preset.key} has no icon key');
        expect(preset.targetPerWeek, inInclusiveRange(1, 7),
            reason: 'preset ${preset.key} target out of range');
        expect(preset.blurb.trim().isNotEmpty, isTrue,
            reason: 'preset ${preset.key} has no blurb');
      }
    });

    test('findReplacementPreset resolves known keys, null otherwise',
        () {
      expect(findReplacementPreset('reading')?.title, 'کتاب خواندن');
      expect(
        findReplacementPreset('japanese')?.title,
        'یادگیری ژاپنی با دولینگو',
      );
      expect(findReplacementPreset('no-such-key'), isNull);
    });

    test('choice display titles resolve from the catalog', () {
      expect(
        const ReplacementChoice.catalog(presetKey: 'walking')
            .displayTitle,
        'پیاده‌روی',
      );
      expect(
        const ReplacementChoice.custom(customTitle: 'شنا')
            .displayTitle,
        'شنا',
      );
    });

    test('custom title validation', () {
      expect(validateCustomReplacementTitle('  '), isNotNull);
      expect(validateCustomReplacementTitle('شنا'), isNull);
    });
  });

  group('custom quit habits (unlimited)', () {
    test('the user can add any number of quits with any names',
        () async {
      final (_, quits, _, _) = await openLinkerRepos();
      for (final title in [
        'قهوه',
        'شب‌بیداری',
        'غیبت کردن',
        'خرید اضافه',
        'ناخن جویدن',
      ]) {
        await quits.createQuit(
          title: title,
          type: QuitType.behavioral,
        );
      }
      final all = await quits.listQuits();
      expect(all.length, 5);
      expect(
        all.map((q) => q.title).toSet(),
        {'قهوه', 'شب‌بیداری', 'غیبت کردن', 'خرید اضافه', 'ناخن جویدن'},
      );
    });
  });

  group('linking a replacement good habit', () {
    test('catalog pick creates a REAL positive habit and links it',
        () async {
      final (_, quits, habits, linker) = await openLinkerRepos();
      final quit = await quits.createQuit(
        title: 'پورن',
        type: QuitType.behavioral,
      );
      final linked = await linker.link(
        quitId: quit.id,
        choice: const ReplacementChoice.catalog(presetKey: 'reading'),
      );
      expect(linked, isNotNull);
      expect(linked!.title, 'کتاب خواندن');
      expect(linked.targetPerWeek, 7);
      final updated = await quits.getQuit(quit.id);
      expect(updated?.replacementHabitId, linked.id);
      // The habit is a real row in the habits system.
      final allHabits = await habits.listHabits();
      expect(allHabits.map((h) => h.id), contains(linked.id));
    });

    test('existing pick links without creating a duplicate habit',
        () async {
      final (_, quits, habits, linker) = await openLinkerRepos();
      final habit = await habits.createHabit(
        title: 'ورزش',
        targetPerWeek: 4,
      );
      final quit = await quits.createQuit(
        title: 'سیگار',
        type: QuitType.substance,
      );
      final linked = await linker.link(
        quitId: quit.id,
        choice: ReplacementChoice.existing(habitId: habit.id),
      );
      expect(linked?.id, habit.id);
      expect((await habits.listHabits()).length, 1);
      expect(
        (await quits.getQuit(quit.id))?.replacementHabitId,
        habit.id,
      );
    });

    test('custom pick creates a habit with the user\'s title/target',
        () async {
      final (_, quits, _, linker) = await openLinkerRepos();
      final quit = await quits.createQuit(
        title: 'موبایل و سوشیال‌مدیا',
        type: QuitType.screen,
      );
      final linked = await linker.link(
        quitId: quit.id,
        choice: const ReplacementChoice.custom(
          customTitle: 'شنا',
          targetPerWeek: 3,
        ),
      );
      expect(linked?.title, 'شنا');
      expect(linked?.targetPerWeek, 3);
    });

    test('unknown catalog key and unknown habit id are rejected',
        () async {
      final (_, quits, _, linker) = await openLinkerRepos();
      final quit = await quits.createQuit(
        title: 'پورن',
        type: QuitType.behavioral,
      );
      expect(
        () => linker.link(
          quitId: quit.id,
          choice:
              const ReplacementChoice.catalog(presetKey: 'nope'),
        ),
        throwsArgumentError,
      );
      expect(
        () => linker.link(
          quitId: quit.id,
          choice: const ReplacementChoice.existing(habitId: 'nope'),
        ),
        throwsArgumentError,
      );
    });

    test('check-in grows the replacement streak (real tracking)',
        () async {
      final (_, quits, habits, linker) = await openLinkerRepos();
      final quit = await quits.createQuit(
        title: 'پورن',
        type: QuitType.behavioral,
      );
      final linked = await linker.link(
        quitId: quit.id,
        choice:
            const ReplacementChoice.catalog(presetKey: 'meditation'),
      );
      await habits.checkIn(linked!.id);
      final days = await habits.checkedDays(linked.id);
      expect(days.contains(dayEpoch(DateTime.now())), isTrue);
      expect(currentStreak(days, now: DateTime.now()), 1);
      expect(await habits.isChecked(linked.id), isTrue);
    });

    test('unlinking keeps both the quit and the good habit',
        () async {
      final (_, quits, habits, linker) = await openLinkerRepos();
      final quit = await quits.createQuit(
        title: 'پورن',
        type: QuitType.behavioral,
      );
      final linked = await linker.link(
        quitId: quit.id,
        choice: const ReplacementChoice.catalog(presetKey: 'walking'),
      );
      final unlinked = await linker.link(quitId: quit.id);
      expect(unlinked, isNull);
      expect(
        (await quits.getQuit(quit.id))?.replacementHabitId,
        isNull,
      );
      expect(
        (await habits.listHabits()).map((h) => h.id),
        contains(linked!.id),
      );
    });

    test('deleting a quit never deletes its replacement habit',
        () async {
      final (_, quits, habits, linker) = await openLinkerRepos();
      final quit = await quits.createQuit(
        title: 'پورن',
        type: QuitType.behavioral,
      );
      final linked = await linker.link(
        quitId: quit.id,
        choice:
            const ReplacementChoice.catalog(presetKey: 'journaling'),
      );
      await habits.checkIn(linked!.id);
      await quits.deleteQuit(quit.id);
      expect(await quits.listQuits(), isEmpty);
      final remaining = await habits.listHabits();
      expect(remaining.map((h) => h.id), contains(linked.id));
      expect(await habits.isChecked(linked.id), isTrue);
    });

    test('deleting the good habit keeps the quit (dangling link)',
        () async {
      final (_, quits, habits, linker) = await openLinkerRepos();
      final quit = await quits.createQuit(
        title: 'پورن',
        type: QuitType.behavioral,
      );
      final linked = await linker.link(
        quitId: quit.id,
        choice: const ReplacementChoice.catalog(presetKey: 'exercise'),
      );
      await habits.deleteHabit(linked!.id);
      final kept = await quits.getQuit(quit.id);
      expect(kept, isNotNull);
      expect(kept!.replacementHabitId, linked.id);
    });

    test('discreet mode shows the neutral name, never the real one',
        () async {
      final (_, quits, _, _) = await openLinkerRepos();
      final quit = await quits.createQuit(
        title: 'پورن',
        type: QuitType.behavioral,
      );
      expect(quit.shownName(true), 'عادت ۱');
      expect(quit.shownName(false), 'پورن');
      expect(quit.shownName(true), isNot(contains('پورن')));
    });
  });
}
