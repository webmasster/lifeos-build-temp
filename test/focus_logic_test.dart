import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/focus/focus_logic.dart';
import 'package:personal_life_os/core/logic/dates.dart';

void main() {
  group('localDayWindowMs (B-02)', () {
    test('window is local midnight to next local midnight', () {
      final day = dayEpoch(DateTime(2026, 11, 20, 15, 30));
      final window = localDayWindowMs(day);
      expect(
        window.startMs,
        DateTime(2026, 11, 20).millisecondsSinceEpoch,
      );
      expect(
        window.endMs,
        DateTime(2026, 11, 21).millisecondsSinceEpoch,
      );
      expect(window.endMs - window.startMs, 24 * 60 * 60 * 1000);
    });

    test('23:30 local is inside today, outside yesterday', () {
      final today = dayEpoch(DateTime(2026, 11, 20, 12));
      final late = DateTime(2026, 11, 20, 23, 30).millisecondsSinceEpoch;
      final todayWindow = localDayWindowMs(today);
      final yesterdayWindow = localDayWindowMs(today - 1);
      expect(late >= todayWindow.startMs && late < todayWindow.endMs,
          isTrue);
      expect(
        late >= yesterdayWindow.startMs && late < yesterdayWindow.endMs,
        isFalse,
      );
      // The old UTC arithmetic (day * 86400000) disagrees with the
      // local window whenever the local offset is not UTC — e.g. in
      // Asia/Tehran (+03:30) local midnight is 20:30 UTC the day
      // before, so the UTC window starts 3.5h late. Under UTC itself
      // the two windows coincide, so this assert is only meaningful
      // when the local offset is non-zero (CI runs in UTC).
      final utcStart = today * 86400000;
      if (DateTime(2026, 11, 20).timeZoneOffset != Duration.zero) {
        expect(utcStart, isNot(todayWindow.startMs));
      } else {
        expect(utcStart, todayWindow.startMs);
      }
    });

    test('midnight exactly belongs to the new day', () {
      final day = dayEpoch(DateTime(2026, 11, 20, 12));
      final window = localDayWindowMs(day);
      final midnight = DateTime(2026, 11, 20).millisecondsSinceEpoch;
      expect(midnight >= window.startMs && midnight < window.endMs,
          isTrue);
    });
  });

  group('estimatedPomodoros', () {
    test('30 min estimate at 25 min focus = 2 sessions', () {
      expect(
        estimatedPomodoros(estimatedMinutes: 30, focusMinutes: 25),
        2,
      );
    });

    test('exact division needs no extra session', () {
      expect(
        estimatedPomodoros(estimatedMinutes: 50, focusMinutes: 25),
        2,
      );
    });

    test('51 min at 25 min focus = 3 sessions', () {
      expect(
        estimatedPomodoros(estimatedMinutes: 51, focusMinutes: 25),
        3,
      );
    });

    test('null estimate uses the 30-minute default', () {
      expect(
        estimatedPomodoros(estimatedMinutes: null, focusMinutes: 25),
        2,
      );
    });

    test('a task always takes at least one session', () {
      expect(
        estimatedPomodoros(estimatedMinutes: 5, focusMinutes: 25),
        1,
      );
      expect(
        estimatedPomodoros(estimatedMinutes: 0, focusMinutes: 25),
        1,
      );
    });

    test('a longer focus interval lowers the estimate', () {
      expect(
        estimatedPomodoros(estimatedMinutes: 60, focusMinutes: 50),
        2,
      );
      expect(
        estimatedPomodoros(estimatedMinutes: 60, focusMinutes: 25),
        3,
      );
    });
  });

  group('nextPhaseAfterFocus', () {
    test('short break before the last session of the cycle', () {
      expect(
        nextPhaseAfterFocus(
          completedFocusInCycle: 1,
          sessionsBeforeLong: 4,
        ),
        FocusPhase.shortBreak,
      );
      expect(
        nextPhaseAfterFocus(
          completedFocusInCycle: 3,
          sessionsBeforeLong: 4,
        ),
        FocusPhase.shortBreak,
      );
    });

    test('long break after every Nth session', () {
      expect(
        nextPhaseAfterFocus(
          completedFocusInCycle: 4,
          sessionsBeforeLong: 4,
        ),
        FocusPhase.longBreak,
      );
      expect(
        nextPhaseAfterFocus(
          completedFocusInCycle: 2,
          sessionsBeforeLong: 2,
        ),
        FocusPhase.longBreak,
      );
    });
  });

  group('flowBreakBudgetMinutes', () {
    test('25 min focus earns 5 min at 25/5', () {
      expect(
        flowBreakBudgetMinutes(
          focusElapsedMinutes: 25,
          focusMinutes: 25,
          shortBreakMinutes: 5,
        ),
        5,
      );
    });

    test('50 min earns 10, 75 earns 15', () {
      expect(
        flowBreakBudgetMinutes(
          focusElapsedMinutes: 50,
          focusMinutes: 25,
          shortBreakMinutes: 5,
        ),
        10,
      );
      expect(
        flowBreakBudgetMinutes(
          focusElapsedMinutes: 75,
          focusMinutes: 25,
          shortBreakMinutes: 5,
        ),
        15,
      );
    });

    test('24 min earns nothing yet', () {
      expect(
        flowBreakBudgetMinutes(
          focusElapsedMinutes: 24,
          focusMinutes: 25,
          shortBreakMinutes: 5,
        ),
        0,
      );
    });

    test('zero or negative focus earns nothing', () {
      expect(
        flowBreakBudgetMinutes(
          focusElapsedMinutes: 0,
          focusMinutes: 25,
          shortBreakMinutes: 5,
        ),
        0,
      );
      expect(
        flowBreakBudgetMinutes(
          focusElapsedMinutes: -10,
          focusMinutes: 25,
          shortBreakMinutes: 5,
        ),
        0,
      );
    });

    test('budget follows the configured intervals', () {
      expect(
        flowBreakBudgetMinutes(
          focusElapsedMinutes: 100,
          focusMinutes: 50,
          shortBreakMinutes: 10,
        ),
        20,
      );
    });
  });

  group('remainingSeconds / elapsedSeconds', () {
    test('remaining is 0 once the end passed', () {
      final now = DateTime(2026, 11, 13, 10, 30);
      expect(
        remainingSeconds(
          endsAt: DateTime(2026, 11, 13, 10, 25),
          now: now,
        ),
        0,
      );
      expect(
        remainingSeconds(
          endsAt: DateTime(2026, 11, 13, 10, 31),
          now: now,
        ),
        60,
      );
    });

    test('elapsed is 0 before the start', () {
      final now = DateTime(2026, 11, 13, 10, 30);
      expect(
        elapsedSeconds(
          startedAt: DateTime(2026, 11, 13, 10, 31),
          now: now,
        ),
        0,
      );
      expect(
        elapsedSeconds(
          startedAt: DateTime(2026, 11, 13, 10, 0),
          now: now,
        ),
        1800,
      );
    });
  });

  group('formatTimerSeconds', () {
    test('90 seconds is 01:30', () {
      expect(formatTimerSeconds(90), '01:30');
    });

    test('zero and negatives are 00:00', () {
      expect(formatTimerSeconds(0), '00:00');
      expect(formatTimerSeconds(-30), '00:00');
    });

    test('minutes are not capped at 59 (Flow can run long)', () {
      expect(formatTimerSeconds(3600), '60:00');
      expect(formatTimerSeconds(4500), '75:00');
    });
  });

  group('estimatedFinishTime', () {
    test('one session ends after one focus interval', () {
      final now = DateTime(2026, 11, 13, 10, 0);
      expect(
        estimatedFinishTime(
          now: now,
          remainingSessions: 1,
          focusMinutes: 25,
          shortBreakMinutes: 5,
        ),
        DateTime(2026, 11, 13, 10, 25),
      );
    });

    test('breaks between sessions are counted, not after the last', () {
      final now = DateTime(2026, 11, 13, 10, 0);
      expect(
        estimatedFinishTime(
          now: now,
          remainingSessions: 3,
          focusMinutes: 25,
          shortBreakMinutes: 5,
        ),
        DateTime(2026, 11, 13, 11, 25),
      );
    });

    test('zero remaining sessions finishes now', () {
      final now = DateTime(2026, 11, 13, 10, 0);
      expect(
        estimatedFinishTime(
          now: now,
          remainingSessions: 0,
          focusMinutes: 25,
          shortBreakMinutes: 5,
        ),
        now,
      );
    });
  });

  group('clamps', () {
    test('focus minutes clamp to 5..90', () {
      expect(clampFocusMinutes(3), 5);
      expect(clampFocusMinutes(25), 25);
      expect(clampFocusMinutes(120), 90);
    });

    test('short break clamps to 1..30', () {
      expect(clampShortBreakMinutes(0), 1);
      expect(clampShortBreakMinutes(5), 5);
      expect(clampShortBreakMinutes(45), 30);
    });

    test('long break clamps to 5..60', () {
      expect(clampLongBreakMinutes(2), 5);
      expect(clampLongBreakMinutes(15), 15);
      expect(clampLongBreakMinutes(90), 60);
    });

    test('sessions before long clamps to 2..6', () {
      expect(clampSessionsBeforeLong(1), 2);
      expect(clampSessionsBeforeLong(4), 4);
      expect(clampSessionsBeforeLong(9), 6);
    });

    test('daily goal clamps to 1..12', () {
      expect(clampDailyGoalSessions(0), 1);
      expect(clampDailyGoalSessions(4), 4);
      expect(clampDailyGoalSessions(20), 12);
    });
  });
}
