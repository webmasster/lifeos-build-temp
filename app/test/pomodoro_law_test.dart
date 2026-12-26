import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/focus/focus_logic.dart';
import 'package:personal_life_os/features/focus/focus_repository.dart';

/// Pomodoro law (owner order 2026-12-25): classic 25/5 ×4 → 15
/// long break, auto-sequence defaults, dynamic per-purpose
/// rhythm, deadline-based remaining/overtime (drift-free,
/// kill-restore honest).
void main() {
  test('classic law defaults are exact 25/5/15 after 4', () {
    final s = FocusSettings.defaults();
    expect(s.focusMinutes, 25);
    expect(s.shortBreakMinutes, 5);
    expect(s.longBreakMinutes, 15);
    expect(s.sessionsBeforeLong, 4);
    expect(s.autoStartBreak, isTrue);
    expect(s.autoStartFocus, isTrue);
  });

  test('cycle sequence is focus/break ×4 ending in long break', () {
    expect(pomodoroCycleSequence(sessionsBeforeLong: 4), [
      FocusPhase.focus,
      FocusPhase.shortBreak,
      FocusPhase.focus,
      FocusPhase.shortBreak,
      FocusPhase.focus,
      FocusPhase.shortBreak,
      FocusPhase.focus,
      FocusPhase.longBreak,
    ]);
  });

  test('next phase law: long break only after the 4th focus', () {
    for (var done = 0; done < 3; done++) {
      expect(
        nextPhaseInCycle(
          current: FocusPhase.focus,
          completedFocusInCycle: done,
          sessionsBeforeLong: 4,
        ),
        FocusPhase.shortBreak,
      );
    }
    expect(
      nextPhaseInCycle(
        current: FocusPhase.focus,
        completedFocusInCycle: 3,
        sessionsBeforeLong: 4,
      ),
      FocusPhase.longBreak,
    );
    expect(
      nextPhaseInCycle(
        current: FocusPhase.longBreak,
        completedFocusInCycle: 4,
        sessionsBeforeLong: 4,
      ),
      FocusPhase.focus,
    );
    expect(
      nextPhaseInCycle(
        current: FocusPhase.shortBreak,
        completedFocusInCycle: 1,
        sessionsBeforeLong: 4,
      ),
      FocusPhase.focus,
    );
  });

  test('dynamic purpose rhythm keeps classic for study/work/exercise', () {
    for (final purpose in [
      PomodoroPurpose.focus,
      PomodoroPurpose.study,
      PomodoroPurpose.work,
      PomodoroPurpose.exercise,
      PomodoroPurpose.reading,
      PomodoroPurpose.language,
      PomodoroPurpose.music,
      PomodoroPurpose.custom,
    ]) {
      final preset = purposePreset(purpose);
      expect(preset.focusMinutes, 25, reason: '$purpose');
      expect(preset.shortBreakMinutes, 5, reason: '$purpose');
      expect(preset.longBreakMinutes, 15, reason: '$purpose');
      expect(preset.sessionsBeforeLong, 4, reason: '$purpose');
    }
    expect(purposePreset(PomodoroPurpose.meditation).focusMinutes, 15);
    expect(purposePreset(PomodoroPurpose.writing).focusMinutes, 50);
  });

  test('deadline remaining/overtime are wall-clock exact', () {
    final start = DateTime(2026, 12, 25, 19, 0);
    final endsAt = start.add(const Duration(minutes: 25));
    // 10 minutes in (e.g. after background/kill restore).
    final mid = start.add(const Duration(minutes: 10));
    expect(remainingSeconds(endsAt: endsAt, now: mid), 15 * 60);
    expect(overtimeSeconds(endsAt: endsAt, now: mid), 0);
    // 90 seconds past the ring.
    final late = endsAt.add(const Duration(seconds: 90));
    expect(remainingSeconds(endsAt: endsAt, now: late), 0);
    expect(overtimeSeconds(endsAt: endsAt, now: late), 90);
  });
}
