import 'package:shared_preferences/shared_preferences.dart';

import '../../core/l10n/app_locale.dart';
import '../../core/quit/replacement_catalog.dart';
import '../habits/habit_repository.dart';
import 'quit_repository.dart';

/// Resolves a [ReplacementChoice] into a real positive habit and
/// links it to a quit habit — or unlinks when the choice is null.
///
/// Safety (enforced here and covered by tests):
/// - Linking never deletes anything; unlinking never deletes the
///   positive habit, it only clears the link.
/// - Deleting a quit never deletes its replacement habit
///   (QuitRepository.deleteQuit touches quit tables only).
/// - Deleting a positive habit never deletes its quit; the link
///   simply dangles and the UI offers to pick again.
class ReplacementLinker {
  ReplacementLinker({
    required QuitRepository quitRepository,
    required HabitRepository habitRepository,
  }) : _quits = quitRepository,
       _habits = habitRepository;

  final QuitRepository _quits;
  final HabitRepository _habits;

  /// Links [choice] to the quit with [quitId] and returns the
  /// linked positive habit. Passing null unlinks (returns null).
  /// - existing: links the habit as-is (no new row).
  /// - catalog: creates a real positive habit from the preset
  ///   (title + suggested weekly target) and links the new row.
  /// - custom: creates a real positive habit with the user's own
  ///   title and target and links the new row.
  Future<HabitItem?> link({
    required String quitId,
    ReplacementChoice? choice,
  }) async {
    final quit = await _quits.getQuit(quitId);
    if (quit == null) {
      throw ArgumentError('rmQuitNotFound');
    }
    if (choice == null) {
      await _quits.updateQuit(quit.copyWith(clearReplacementHabit: true));
      return null;
    }
    final HabitItem habit;
    switch (choice.kind) {
      case ReplacementChoiceKind.existing:
        final id = choice.habitId;
        if (id == null) throw ArgumentError('rmReplacementNotSpecified');
        final existing = await _habits.listHabits();
        final found = existing.where((h) => h.id == id).toList();
        if (found.isEmpty) {
          throw ArgumentError('rmReplacementNotFound');
        }
        habit = found.first;
      case ReplacementChoiceKind.catalog:
        final preset = findReplacementPreset(choice.presetKey ?? '');
        if (preset == null) {
          throw ArgumentError('rmReplacementUnknown');
        }
        // Same fallback as QuitRepository._quitStrings: prefs may
        // be unavailable without a binding (plain unit tests) —
        // default to fa rather than failing the link.
        var strings = const AppStrings(AppLanguage.fa);
        try {
          final prefs = await SharedPreferences.getInstance();
          strings = AppStrings(
            AppLanguage.byCode(prefs.getString(appLanguagePrefsKey)),
          );
        } catch (_) {
          // Keep the fa default above.
        }
        habit = await _habits.createHabit(
          title: preset.localizedTitle(strings),
          targetPerWeek: preset.targetPerWeek,
        );
      case ReplacementChoiceKind.custom:
        final error = validateCustomReplacementTitle(choice.customTitle ?? '');
        if (error != null) throw ArgumentError(error);
        habit = await _habits.createHabit(
          title: choice.customTitle!.trim(),
          targetPerWeek: choice.targetPerWeek,
        );
    }
    await _quits.updateQuit(quit.copyWith(replacementHabitId: habit.id));
    return habit;
  }
}
