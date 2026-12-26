import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/design_system/garden_components.dart';

/// Today's mood check-in, persisted presentation state.
///
/// This is deliberately NOT database data: the mood is a
/// presentation-layer check-in, so it lives in SharedPreferences
/// under a per-day key (`garden_mood_2026-12-12`) and no schema
/// migration is involved. Yesterday's mood never leaks into today
/// because the key carries the local calendar date.
///
/// Failure is graceful by design: if SharedPreferences is
/// unavailable (tests without the plugin, a platform error), the
/// store simply behaves as in-memory state for the session and
/// never throws into the UI.
class MoodStore extends StateNotifier<GardenMood?> {
  MoodStore({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(null) {
    _load();
  }

  final DateTime Function() _clock;

  String get _todayKey {
    final now = _clock();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return 'garden_mood_${now.year}-$month-$day';
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_todayKey);
      if (saved == null || !mounted) return;
      for (final mood in GardenMood.values) {
        if (mood.name == saved) {
          // A tap that landed before the load finished wins.
          state ??= mood;
          return;
        }
      }
    } catch (_) {
      // Persistence unavailable: stay in-memory, show no mood yet.
    }
  }

  /// Records [mood] for today. The UI updates immediately; the
  /// write is best-effort and never blocks or errors the tap.
  Future<void> setMood(GardenMood mood) async {
    state = mood;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_todayKey, mood.name);
    } catch (_) {
      // In-memory only this session; the check-in still counts.
    }
  }
}

/// The mood selected for today, or null when not checked in yet.
final moodStoreProvider = StateNotifierProvider<MoodStore, GardenMood?>(
  (ref) => MoodStore(),
);
