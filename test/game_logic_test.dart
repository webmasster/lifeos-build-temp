import 'package:flutter_test/flutter_test.dart';
import 'package:safar_vazheha/game_logic.dart';
import 'package:safar_vazheha/services/monetization.dart';

void main() {
  group('normalizeFa', () {
    test('unifies Arabic variants', () {
      expect(normalizeFa('كتاب'), 'کتاب');
      expect(normalizeFa('ياد'), 'یاد');
      expect(normalizeFa('مدرسة'), 'مدرسه');
    });

    test('removes ZWNJ and tatweel', () {
      expect(normalizeFa('می‌خواهم'), 'میخواهم');
      expect(normalizeFa('کتــاب'), 'کتاب');
    });
  });

  group('isConstructible', () {
    test('respects letter counts', () {
      expect(isConstructible('کتاب', 'کتابخانه'), isTrue);
      expect(isConstructible('بابا', 'کتاب'), isFalse); // needs two ب and two ا
      expect(isConstructible('خانه', 'کتابخانه'), isTrue);
    });

    test('works across normalized variants', () {
      expect(isConstructible('كتاب', 'کتاب'), isTrue);
    });
  });

  group('scoring', () {
    test('longer words pay more', () {
      expect(coinsForWord('باد'), lessThan(coinsForWord('دریا')));
      expect(coinsForWord('دریا'), lessThan(coinsForWord('کتابخانه')));
    });

    test('stars by hints', () {
      expect(starsForHints(0), 3);
      expect(starsForHints(1), 3);
      expect(starsForHints(3), 2);
      expect(starsForHints(9), 1);
    });
  });

  group('faNum', () {
    test('Persian digits with separator', () {
      expect(faNum(0), '۰');
      expect(faNum(123), '۱۲۳');
      expect(faNum(1500), '۱٬۵۰۰');
      expect(faNum(1000000), '۱٬۰۰۰٬۰۰۰');
    });
  });

  group('daily', () {
    test('same day same letters, deterministic', () {
      final pool = ['کتابخانه', 'آشپزخانه', 'مهربانی', 'رودخانه'];
      final a = dailyLetters(DateTime(2026, 12, 26), pool);
      final b = dailyLetters(DateTime(2026, 12, 26, 23, 59), pool);
      expect(a, b);
      expect(pool.contains(a), isTrue);
    });

    test('streak logic', () {
      final today = DateTime(2026, 12, 26);
      expect(nextStreak(today: today, lastPlayed: null, currentStreak: 0), 1);
      expect(
        nextStreak(
          today: today,
          lastPlayed: DateTime(2026, 12, 25),
          currentStreak: 4,
        ),
        5,
      );
      expect(
        nextStreak(
          today: today,
          lastPlayed: DateTime(2026, 12, 26),
          currentStreak: 4,
        ),
        4,
      );
      expect(
        nextStreak(
          today: today,
          lastPlayed: DateTime(2026, 12, 20),
          currentStreak: 4,
        ),
        1,
      );
    });
  });

  group('monetization honesty', () {
    test('not-configured services never fake success', () async {
      const ads = NotConfiguredAdService();
      const billing = NotConfiguredBillingService();
      expect(ads.status, MonetizationStatus.notConfigured);
      expect(await ads.showRewarded(), isFalse);
      expect(billing.status, MonetizationStatus.notConfigured);
      expect(await billing.purchase(kShopProducts.first), isFalse);
    });

    test('interstitial policy caps and respects remove-ads', () {
      const policy = InterstitialPolicy();
      expect(
        policy.shouldShow(
          levelsCompletedSinceLastAd: 5,
          adsShownToday: 0,
          adsRemoved: true,
          totalLevelsCompleted: 20,
        ),
        isFalse,
      );
      expect(
        policy.shouldShow(
          levelsCompletedSinceLastAd: 1,
          adsShownToday: 0,
          adsRemoved: false,
          totalLevelsCompleted: 20,
        ),
        isFalse,
      );
      expect(
        policy.shouldShow(
          levelsCompletedSinceLastAd: 3,
          adsShownToday: 0,
          adsRemoved: false,
          totalLevelsCompleted: 20,
        ),
        isTrue,
      );
      expect(
        policy.shouldShow(
          levelsCompletedSinceLastAd: 9,
          adsShownToday: 6,
          adsRemoved: false,
          totalLevelsCompleted: 20,
        ),
        isFalse,
      );
    });

    test('shop SKUs are unique and complete', () {
      final skus = kShopProducts.map((p) => p.sku).toSet();
      expect(skus.length, kShopProducts.length);
      expect(kShopProducts.any((p) => p.removeAds), isTrue);
      expect(kShopProducts.where((p) => p.coins > 0).length, 3);
    });
  });
}
