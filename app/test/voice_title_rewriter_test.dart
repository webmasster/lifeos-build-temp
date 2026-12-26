import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/features/voice_plan/voice_plan_parser.dart';
import 'package:personal_life_os/features/voice_plan/voice_title_rewriter.dart';

/// Owner phone feedback (polish-v8 lane C): spoken plan titles
/// must become tidy professional titles, and a day said once
/// governs every following item until a new day is spoken.
/// Saturday 21 Azar 1405, 10:00 — tomorrow Sunday, Monday +2,
/// Tuesday +3.
final _now = DateTime(2026, 12, 12, 10, 0);
final _tomorrow = DateTime(2026, 12, 13);
final _monday = DateTime(2026, 12, 14);
final _tuesday = DateTime(2026, 12, 15);

String _rewrite(String spoken) => VoiceTitleRewriter.rewrite(spoken).title;
VoicePlanResult _parse(String text) => VoicePlanParser.parse(text, now: _now);

void main() {
  group('owner examples', () {
    test('می‌خوام صبح بیدار شم → بیداری', () {
      expect(_rewrite('می‌خوام صبح بیدار شم'), 'بیداری');
    });

    test('جلسه دارم با علی → جلسه با علی (person kept)', () {
      expect(_rewrite('جلسه دارم با علی'), 'جلسه با علی');
    });

    test('باید صبحانه بخورم → صبحانه', () {
      expect(_rewrite('باید صبحانه بخورم'), 'صبحانه');
    });

    test('full owner dictation through the parser', () {
      final result = _parse(
        'فردا ساعت هشت می‌خوام صبح بیدار شم '
        'ساعت نه جلسه دارم با علی '
        'ساعت ده باید صبحانه بخورم',
      );
      expect(result.items.map((i) => i.title), [
        'بیداری',
        'جلسه با علی',
        'صبحانه',
      ]);
      expect(result.items.every((i) => i.day == _tomorrow), isTrue);
      expect(result.items[0].originalTitle, 'می‌خوام صبح بیدار شم');
      expect(result.items[0].showOriginalTitle, isTrue);
    });
  });

  group('filler stripping', () {
    final cases = <String, String>{
      'لطفاً ورزش کنم': 'ورزش',
      'مثلاً خرید کنم': 'خرید',
      'خب ببین یه جلسه دارم': 'جلسه',
      'قراره برم باشگاه': 'باشگاه',
      'دوست دارم ورزش کنم': 'ورزش',
      'میخوام ورزش کنم': 'ورزش',
      'می خوام ورزش کنم': 'ورزش',
      'باید برم سر کار': 'سر کار',
      'یه تماس بگیرم با علی': 'تماس با علی',
      'جلسه هم دارم': 'جلسه',
    };
    cases.forEach((spoken, expected) {
      test('«$spoken» → «$expected»', () {
        expect(_rewrite(spoken), expected);
      });
    });

    test('quantities keep their یک', () {
      expect(_rewrite('یک کیلو سیب بخرم'), 'خرید یک کیلو سیب');
    });
  });

  group('verb phrase → noun title', () {
    final cases = <String, String>{
      'بیدار بشم': 'بیداری',
      'زود بیدار شم': 'بیداری',
      'بخوابم': 'خواب',
      'ورزش کنم': 'ورزش',
      'خرید کنم': 'خرید',
      'خرید می‌کنم': 'خرید',
      'برم باشگاه': 'باشگاه',
      'باشگاه می‌رم': 'باشگاه',
      'برم به باشگاه': 'باشگاه',
      'می‌رم خونه مامان': 'خونه مامان',
      'پیش علی برم': 'پیش علی',
      'سفر می‌رم': 'سفر',
      'کلاس دارم': 'کلاس',
      'مهمونی دارم': 'مهمونی',
      'امتحان دارم': 'امتحان',
      'این کار رو دارم': 'این کار',
      'خرید خونه دارم': 'خرید خونه',
      'تولد علی هست': 'تولد علی',
      'ناهار بخورم': 'ناهار',
      'شام می‌خورم': 'شام',
      'دارو بخورم': 'دارو',
      'قهوه بنوشم': 'قهوه',
      'تماس بگیرم با علی': 'تماس با علی',
      'با علی تماس بگیرم': 'تماس با علی',
      'زنگ بزنم به علی': 'تماس با علی',
      'به علی زنگ بزنم': 'تماس با علی',
      'تلفن بزنم به علی رضایی': 'تماس با علی رضایی',
      'پیام بدم به علی': 'پیام به علی',
      'ایمیل بفرستم به علی': 'ایمیل به علی',
      'صحبت کنم با علی': 'صحبت با علی',
      'ملاقات کنم با علی': 'ملاقات با علی',
      'شیر بخرم': 'خرید شیر',
      'شیر و نون بخرم': 'خرید شیر و نون',
      'قبض رو پرداخت کنم': 'پرداخت قبض',
      'پروژه رو تحویل بدم': 'تحویل پروژه',
      'غذا سفارش بدم': 'سفارش غذا',
      'بلیط رزرو کنم': 'رزرو بلیط',
      'ایمیل رو چک کنم': 'بررسی ایمیل',
      'خونه رو تمیز کنم': 'تمیزکاری خونه',
      'کار رو شروع کنم': 'شروع کار',
      'پروژه رو تموم کنم': 'اتمام پروژه',
      'درس رو ادامه بدم': 'ادامه درس',
      'گزارش بنویسم': 'نوشتن گزارش',
      'علی رو ببینم': 'دیدن علی',
      'غذا درست کنم': 'درست کردن غذا',
      'اتاق رو مرتب کنم': 'مرتب کردن اتاق',
      'درس بخونم': 'درس خواندن',
      'کتاب بخونم': 'کتاب خواندن',
      'فوتبال بازی کنم': 'فوتبال',
      'تصمیم بگیرم': 'تصمیم',
      'دوش بگیرم': 'دوش',
      'نوبت دکتر بگیرم': 'نوبت دکتر',
      'پیامک بزنم': 'پیامک',
      'آماده بشم': 'آماده شدن',
      'بدوم': 'دویدن',
      'پیاده‌روی برم': 'پیاده‌روی',
      'شنا کنم': 'شنا',
      'خرید خونه رو انجام بدم': 'خرید خونه',
      'یه جای دیگه برم': 'جای دیگه',
      'ثبت‌نام کنم': 'ثبت‌نام',
      'کار کنم': 'کار',
    };
    cases.forEach((spoken, expected) {
      test('«$spoken» → «$expected»', () {
        expect(_rewrite(spoken), expected);
      });
    });
  });

  group('already tidy titles stay verbatim', () {
    for (final title in [
      'شام خونه مامانم',
      'جلسه با علی',
      'خرید شیر و نون',
      'شب شعر',
      'چک بانک',
      'کار درست',
    ]) {
      test('«$title» unchanged, no original line needed', () {
        final rewrite = VoiceTitleRewriter.rewrite(title);
        expect(rewrite.title, title);
        expect(rewrite.changed, isFalse);
      });
    }
  });

  group('safety: never invent, never mangle', () {
    test('negation stays verbatim and unconfident', () {
      final rewrite = VoiceTitleRewriter.rewrite('نمی‌خوام برم باشگاه');
      expect(rewrite.title, 'نمی‌خوام برم باشگاه');
      expect(rewrite.confident, isFalse);
    });

    test('نباید / ندارم stay verbatim', () {
      expect(_rewrite('نباید جلسه رو عقب بندازم'), 'نباید جلسه رو عقب بندازم');
      expect(_rewrite('حوصله ندارم'), 'حوصله ندارم');
    });

    test('questions stay verbatim', () {
      expect(_rewrite('چرا جلسه عقب افتاد'), 'چرا جلسه عقب افتاد');
    });

    test('instrument keeps its verb', () {
      expect(_rewrite('گیتار بزنم'), 'گیتار بزنم');
    });

    test('doorbell is not a phone call', () {
      expect(_rewrite('زنگ خونه رو بزنم'), 'زنگ خونه رو بزنم');
    });

    test('دوست دارم / خبر دارم keep meaning', () {
      expect(_rewrite('علی رو دوست دارم'), 'علی رو دوست دارم');
      expect(_rewrite('خبر دارم'), 'خبر دارم');
    });

    test('unknown long sentence kept verbatim, unconfident', () {
      const spoken = 'فکری برای اون موضوعی که دیروز گفتی بکنیم';
      final rewrite = VoiceTitleRewriter.rewrite(spoken);
      expect(rewrite.confident, isFalse);
      expect(rewrite.title, contains('موضوعی'));
    });

    test('no person or place is invented', () {
      expect(_rewrite('جلسه دارم'), 'جلسه');
      expect(_rewrite('برم'), 'برم');
      expect(_rewrite('تماس بگیرم'), 'تماس');
    });
  });

  group('day inheritance strengthened', () {
    test('owner example: day once, time-only continuation', () {
      final result = _parse('فردا هشت صبح بیدار شم و ساعت نه صبحانه بخورم');
      expect(result.items, hasLength(2));
      expect(result.items.map((i) => i.title), ['بیداری', 'صبحانه']);
      expect(result.items.every((i) => i.day == _tomorrow), isTrue);
      expect(result.items[1].inheritedDay, isTrue);
      // One Jalali day header groups both.
      expect(result.byDay.keys, [_tomorrow]);
      expect(result.byDay[_tomorrow], hasLength(2));
    });

    test('long dictation: day switches mid-way, then inherits anew', () {
      final result = _parse(
        'فردا ساعت هشت بیدار شم ساعت نه صبحانه بخورم '
        'ساعت ده کلاس دارم بعدش خرید می‌کنم '
        'دوشنبه ساعت نه جلسه دارم با علی ساعت یازده ورزش کنم '
        'سپس برم باشگاه '
        'سه‌شنبه ساعت ده امتحان دارم ساعت دوازده ناهار بخورم',
      );
      expect(result.items.map((i) => i.title), [
        'بیداری',
        'صبحانه',
        'کلاس',
        'خرید',
        'جلسه با علی',
        'ورزش',
        'باشگاه',
        'امتحان',
        'ناهار',
      ]);
      expect(result.items.map((i) => i.day), [
        _tomorrow,
        _tomorrow,
        _tomorrow,
        _tomorrow,
        _monday,
        _monday,
        _monday,
        _tuesday,
        _tuesday,
      ]);
      expect(result.byDay.keys, [_tomorrow, _monday, _tuesday]);
    });

    test('بعد / بعدش / سپس continuations inherit the day', () {
      final result = _parse(
        'فردا ساعت نه کلاس دارم بعد خرید می‌کنم '
        'بعدش برم باشگاه سپس شام بخورم',
      );
      expect(result.items.map((i) => i.title), [
        'کلاس',
        'خرید',
        'باشگاه',
        'شام',
      ]);
      expect(result.items.every((i) => i.day == _tomorrow), isTrue);
    });

    test('bare بعد before a time still separates', () {
      final result = _parse('فردا کلاس دارم بعد ساعت پنج ورزش کنم');
      expect(result.items, hasLength(2));
      expect(result.items[1].title, 'ورزش');
      expect(result.items[1].hour, 17);
      expect(result.items[1].day, _tomorrow);
    });

    test('یک ساعت بعد is an offset, not a separator', () {
      final result = _parse('فردا یک ساعت بعد خرید کنم');
      expect(result.items, hasLength(1));
    });

    test('و continuation with no anchor inherits the day', () {
      final result = _parse('فردا ساعت هشت بیدار شم و صبحانه بخورم');
      expect(result.items.map((i) => i.title), ['بیداری', 'صبحانه']);
      expect(result.items.every((i) => i.day == _tomorrow), isTrue);
      expect(result.items[1].isAllDay, isTrue);
    });

    test('و inside a title never splits', () {
      final result = _parse('فردا خرید شیر و نون دارم');
      expect(result.items, hasLength(1));
      expect(result.items.single.title, 'خرید شیر و نون');
      final meeting = _parse('فردا جلسه با علی و رضا دارم');
      expect(meeting.items, hasLength(1));
      expect(meeting.items.single.title, 'جلسه با علی و رضا');
    });

    test('day at the end of a clause anchors it and the next', () {
      final result = _parse('بیدار شم ساعت هشت فردا و ساعت نه صبحانه بخورم');
      expect(result.items, hasLength(2));
      expect(result.items.map((i) => i.title), ['بیداری', 'صبحانه']);
      expect(result.items.every((i) => i.day == _tomorrow), isTrue);
      expect(result.items[0].hour, 8);
      expect(result.items[1].hour, 9);
    });

    test('multiple days back-to-back, each governing its items', () {
      final result = _parse(
        'فردا ساعت هشت بیدار شم دوشنبه ساعت نه کلاس دارم '
        'ساعت ده جلسه دارم سه‌شنبه ساعت یازده امتحان دارم '
        'پس‌فردا مهمونی دارم',
      );
      expect(result.items.map((i) => i.day), [
        _tomorrow,
        _monday,
        _monday,
        _tuesday,
        _monday, // پس‌فردا from Saturday
      ]);
      expect(result.items.map((i) => i.title), [
        'بیداری',
        'کلاس',
        'جلسه',
        'امتحان',
        'مهمونی',
      ]);
    });

    test('all-day continuation after a timed item inherits', () {
      final result = _parse(
        'دوشنبه ساعت نه کلاس دارم بعدش خرید خونه دارم '
        'ساعت پنج عصر ورزش کنم',
      );
      expect(result.items.map((i) => i.title), ['کلاس', 'خرید خونه', 'ورزش']);
      expect(result.items.every((i) => i.day == _monday), isTrue);
      expect(result.items[1].isAllDay, isTrue);
      expect(result.items[2].hour, 17);
    });

    test('unchanged title shows no original line', () {
      final result = _parse('فردا شب شام خونه مامانم');
      final item = result.items.single;
      expect(item.title, 'شام خونه مامانم');
      expect(item.showOriginalTitle, isFalse);
    });
  });
}
