import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/learning/spaced_repetition.dart';

void main() {
  group('review intervals', () {
    test('first review is due 1 day after completion', () {
      expect(nextReviewDay(100, 0), 101);
      expect(nextReviewDay(100, 1), 103);
      expect(nextReviewDay(100, 2), 107);
      expect(nextReviewDay(100, 3), 114);
      expect(nextReviewDay(100, 4), 130);
    });

    test('level above max clamps to the 30-day interval', () {
      expect(nextReviewDay(100, 99), 130);
      expect(nextReviewDay(100, -1), 101);
    });

    test('a review advances the level and the next interval', () {
      expect(advanceReviewLevel(0), 1);
      expect(advanceReviewLevel(3), 4);
      expect(advanceReviewLevel(4), 4);
      expect(advanceReviewLevel(99), 4);
      expect(nextReviewDayAfterReview(200, 0), 203);
      expect(nextReviewDayAfterReview(200, 1), 207);
      expect(nextReviewDayAfterReview(200, 4), 230);
    });
  });

  group('due checks', () {
    test('due today or overdue, never early', () {
      expect(isReviewDue(100, 100), isTrue);
      expect(isReviewDue(99, 100), isTrue);
      expect(isReviewDue(101, 100), isFalse);
      expect(isReviewDue(null, 100), isFalse);
    });
  });

  group('learning streak', () {
    test('counts back from today', () {
      expect(
        learningStreakDays(
          {100, 99, 98},
          DateTime(1970, 1, 1).add(const Duration(days: 100)),
        ),
        3,
      );
    });

    test('a streak survives until the first session today', () {
      expect(
        learningStreakDays(
          {99, 98},
          DateTime(1970, 1, 1).add(const Duration(days: 100)),
        ),
        2,
      );
    });

    test('a gap breaks the streak', () {
      expect(
        learningStreakDays(
          {100, 98, 97},
          DateTime(1970, 1, 1).add(const Duration(days: 100)),
        ),
        1,
      );
    });

    test('no activity means no streak', () {
      expect(
        learningStreakDays(
          <int>{},
          DateTime(1970, 1, 1).add(const Duration(days: 100)),
        ),
        0,
      );
    });
  });
}
