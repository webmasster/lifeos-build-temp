import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../garden_growth/garden_xp.dart';
import 'achievement_models.dart';

/// Achievement persistence: the high-water mark only.
///
/// Progress itself is always derived from real records
/// (achievement_models.dart); what persists is what must never
/// be taken back — unlocked stages, granted unlockables, bonus
/// XP high-water, shown celebrations and the chosen theme/frame.
/// SharedPreferences, no schema migration (same pattern as
/// challenges/mood). «Delete local data» clears every pref, so
/// this wipes with everything else; it is not in the encrypted
/// backup (after a restore, stages re-derive from the restored
/// records and re-unlock honestly).
const String achievementsPrefsKey = 'garden_achievements_v1';

/// Reads the persisted high-water mark without Riverpod, for
/// the garden level provider (level must include bonus XP even
/// before the achievements page is ever opened).
Future<AchievementProgress> loadAchievementProgress() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(achievementsPrefsKey);
    if (raw == null) return const AchievementProgress();
    return AchievementProgress.fromJson(jsonDecode(raw));
  } catch (_) {
    // Corrupt/unavailable prefs: derive from real records only.
    return const AchievementProgress();
  }
}

Future<void> saveAchievementProgress(AchievementProgress progress) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(achievementsPrefsKey, jsonEncode(progress.toJson()));
  } catch (_) {
    // Best-effort: in-memory state still drives this session,
    // and rewards re-derive from real records next launch.
  }
}

/// Holds the persisted [AchievementProgress] and merges real
/// stats into it. Every mutation only grows the high-water
/// mark; there is deliberately no API that removes an unlock,
/// lowers bonus XP or un-sees a celebration.
class AchievementController extends StateNotifier<AchievementProgress> {
  AchievementController({AchievementProgress? initial})
    : super(initial ?? const AchievementProgress()) {
    _ready = initial != null ? Future<void>.value() : _load();
  }

  late final Future<void> _ready;
  bool _loadedFromDisk = false;

  /// Completes when the persisted state has loaded.
  Future<void> get ready => _ready;

  Future<void> _load() async {
    final loaded = await loadAchievementProgress();
    _loadedFromDisk = true;
    if (mounted) state = loaded;
  }

  /// Merges real [stats] into the high-water mark and returns
  /// the resolved state (tracks, bonus XP, celebrations still
  /// owed). Persists only when something actually changed.
  Future<AchievementState> syncWith(GardenGrowthStats stats) async {
    await _ready;
    final resolved = resolveAchievements(stats, saved: state);
    if (jsonEncode(resolved.progress.toJson()) != jsonEncode(state.toJson())) {
      state = resolved.progress;
      await saveAchievementProgress(state);
    } else if (!_loadedFromDisk) {
      // Test/preview initial state: nothing to write.
    }
    return resolved;
  }

  /// Marks celebrations as shown so each stage celebrates once.
  Future<void> markCelebrationsSeen(Iterable<String> stageIds) async {
    await _ready;
    final seen = {...state.seenCelebrationIds, ...stageIds};
    if (seen.length == state.seenCelebrationIds.length) return;
    state = state.copyWith(seenCelebrationIds: seen);
    await saveAchievementProgress(state);
  }

  /// Selects a celebration theme. Returns false — and changes
  /// nothing — when the theme is still locked: unlock state is
  /// honest, a locked cosmetic can never be equipped.
  Future<bool> selectTheme(String unlockId) async {
    await _ready;
    final unlock = achievementUnlockById(unlockId);
    if (unlock == null ||
        unlock.kind != UnlockKind.celebrationTheme ||
        !state.isUnlocked(unlockId)) {
      return false;
    }
    state = state.copyWith(selectedThemeId: unlockId);
    await saveAchievementProgress(state);
    return true;
  }

  /// Selects a badge frame; same honesty rule as [selectTheme].
  Future<bool> selectFrame(String unlockId) async {
    await _ready;
    final unlock = achievementUnlockById(unlockId);
    if (unlock == null ||
        unlock.kind != UnlockKind.badgeFrame ||
        !state.isUnlocked(unlockId)) {
      return false;
    }
    state = state.copyWith(selectedFrameId: unlockId);
    await saveAchievementProgress(state);
    return true;
  }
}

final achievementControllerProvider =
    StateNotifierProvider<AchievementController, AchievementProgress>(
      (ref) => AchievementController(),
    );
