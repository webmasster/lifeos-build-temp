import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/features/voice_plan/speech_service.dart';
import 'package:personal_life_os/features/voice_plan/voice_dictation_controller.dart';
import 'package:personal_life_os/features/voice_plan/voice_plan_parser.dart';

/// Saturday 21 Azar 1405, 10:00. Today Sat 12 Dec 2026,
/// tomorrow Sun 13, پس‌فردا Mon 14, شنبه (next) Sat 19.
final _now = DateTime(2026, 12, 12, 10, 0);
final _today = DateTime(2026, 12, 12);
final _tomorrow = DateTime(2026, 12, 13);
final _dayAfter = DateTime(2026, 12, 14);
final _nextSaturday = DateTime(2026, 12, 19);

VoicePlanResult _parse(String text) => VoicePlanParser.parse(text, now: _now);

List<DateTime> _days(VoicePlanResult r) => [for (final i in r.items) i.day];

void main() {
  group('day lock: explicit day governs until a new day is spoken', () {
    test('long multi-day dictation, day named once per block', () {
      final result = _parse(
        'امروز ساعت یازده جلسه دارم ساعت دوازده خرید می‌کنم '
        'ساعت یک ظهر ناهار دارم '
        'فردا ساعت هشت صبح بیدار بشم ساعت نه کلاس دارم '
        'ساعت ده ورزش می‌کنم '
        'پس‌فردا ساعت نه جلسه دارم ساعت یازده خرید می‌کنم '
        'شنبه آینده ساعت ده مهمونی دارم',
      );
      expect(result.items, hasLength(9));
      expect(_days(result), [
        _today, _today, _today, //
        _tomorrow, _tomorrow, _tomorrow, //
        _dayAfter, _dayAfter, //
        _nextSaturday,
      ]);
    });

    test('day spoken alone as the switch, then time-only items', () {
      // Owner pattern: finish today, say «فردا» alone, list on.
      final result = _parse(
        'امروز ساعت یازده جلسه دارم ساعت دوازده خرید می‌کنم '
        'فردا ساعت هشت صبح بیدار بشم ساعت نه کلاس دارم',
      );
      expect(result.items, hasLength(4));
      expect(_days(result), [_today, _today, _tomorrow, _tomorrow]);
      expect(result.items[2].hour, 8);
      expect(result.items[3].hour, 9);
    });

    test('untimed items, then a new day with untimed item', () {
      final result = _parse(
        'امروز خرید می‌کنم ورزش می‌کنم فردا جلسه دارم خرید می‌کنم',
      );
      expect(result.items, hasLength(4));
      expect(_days(result), [_today, _today, _tomorrow, _tomorrow]);
    });

    test('no day on first item, day named on second item', () {
      final result = _parse('خرید می‌کنم فردا جلسه دارم ساعت نه کلاس دارم');
      expect(result.items, hasLength(3));
      expect(_days(result), [_today, _tomorrow, _tomorrow]);
      expect(result.items[0].needsReview, isTrue, reason: 'no day said yet');
    });

    test('explicit امروز after فردا switches back and locks', () {
      final result = _parse(
        'فردا ساعت هشت بیدار بشم ساعت نه کلاس دارم '
        'امروز ساعت یازده جلسه دارم ساعت دوازده خرید می‌کنم',
      );
      expect(result.items, hasLength(4));
      expect(_days(result), [_tomorrow, _tomorrow, _today, _today]);
      // Spoken order grouping: فردا group first, then امروز.
      expect(result.byDay.keys.toList(), [_tomorrow, _today]);
    });

    test('day mid-sentence switches the lock for following items', () {
      // Owner law: saying «فردا» locks the following items to
      // tomorrow; the item before it keeps its own day.
      final result = _parse(
        'ساعت نه کلاس دارم فردا ساعت ده ورزش می‌کنم ساعت یازده خرید می‌کنم',
      );
      expect(result.items, hasLength(3));
      expect(_days(result), [_today, _tomorrow, _tomorrow]);
      expect(result.items[0].needsReview, isTrue, reason: 'no day said yet');
    });

    test('verb-only tail keeps the day on its own item', () {
      final result = _parse('جلسه فردا دارم ساعت ده ورزش می‌کنم');
      expect(result.items, hasLength(2));
      expect(_days(result), [_tomorrow, _tomorrow]);
    });

    test('separator continuations stay on the locked day', () {
      final result = _parse(
        'فردا ساعت نه کلاس دارم بعدش خرید می‌کنم سپس ورزش می‌کنم '
        'پس‌فردا ساعت ده جلسه دارم بعدش ناهار می‌خورم',
      );
      expect(result.items, hasLength(5));
      expect(_days(result), [
        _tomorrow,
        _tomorrow,
        _tomorrow,
        _dayAfter,
        _dayAfter,
      ]);
    });

    test('weekday and Jalali date locks', () {
      final result = _parse(
        'دوشنبه ساعت نه جلسه دارم ساعت یازده کلاس دارم '
        '۲۵ آذر تولد علی هست ساعت هشت شب مهمونی دارم',
      );
      expect(result.items, hasLength(4));
      expect(_days(result), [
        _dayAfter, _dayAfter, //
        DateTime(2026, 12, 16), DateTime(2026, 12, 16),
      ]);
    });
  });

  group('streaming: partial growth never moves earlier items', () {
    // Transcript prefixes exactly as a live partial grows.
    const steps = [
      'امروز ساعت یازده جلسه دارم',
      'امروز ساعت یازده جلسه دارم ساعت دوازده خرید می‌کنم',
      'امروز ساعت یازده جلسه دارم ساعت دوازده خرید می‌کنم فردا',
      'امروز ساعت یازده جلسه دارم ساعت دوازده خرید می‌کنم فردا ساعت هشت',
      'امروز ساعت یازده جلسه دارم ساعت دوازده خرید می‌کنم فردا ساعت هشت '
          'صبح بیدار بشم',
      'امروز ساعت یازده جلسه دارم ساعت دوازده خرید می‌کنم فردا ساعت هشت '
          'صبح بیدار بشم ساعت نه کلاس دارم',
      'امروز ساعت یازده جلسه دارم ساعت دوازده خرید می‌کنم فردا ساعت هشت '
          'صبح بیدار بشم ساعت نه کلاس دارم پس‌فردا ساعت ده جلسه دارم',
    ];

    test('earlier items keep title/day/time at every step', () {
      List<(String, DateTime, int?)>? previous;
      for (final step in steps) {
        // The listening screen parses the growing partial live.
        final items = VoicePlanParser.parse(step, now: _now, live: true).items;
        final snapshot = [for (final i in items) (i.title, i.day, i.hour)];
        if (previous != null) {
          // Every previously complete item (all but the growing
          // tail) must be byte-identical now: no jump, no dup.
          final stableCount = previous.length - 1;
          expect(
            snapshot.take(stableCount).toList(),
            previous.take(stableCount).toList(),
            reason: 'prefix changed at step: $step',
          );
          expect(items.length, greaterThanOrEqualTo(previous.length - 1));
        }
        previous = snapshot;
      }
      final last = _parse(steps.last);
      expect(_days(last), [_today, _today, _tomorrow, _tomorrow, _dayAfter]);
    });

    test('saying «فردا» alone does not move the previous item', () {
      final before = _parse(
        'امروز ساعت یازده جلسه دارم ساعت دوازده خرید می‌کنم',
      );
      final during = _parse(
        'امروز ساعت یازده جلسه دارم ساعت دوازده خرید می‌کنم فردا',
      );
      expect(during.items[1].day, _today);
      expect(during.items[1].title, before.items[1].title);
      // The bare day is its own flagged placeholder, not merged.
      expect(during.items, hasLength(3));
      expect(during.items[2].day, _tomorrow);
      expect(during.items[2].title, isEmpty);
      // Live, the bare trailing day is held back entirely.
      final live = VoicePlanParser.parse(
        'امروز ساعت یازده جلسه دارم ساعت دوازده خرید می‌کنم فردا',
        now: _now,
        live: true,
      );
      expect(live.items, hasLength(2));
      expect(_days(live), [_today, _today]);
    });
  });

  group('dictation controller: segment accumulation', () {
    late FakeSpeechService fake;
    late VoiceDictationController controller;

    setUp(() {
      fake = FakeSpeechService();
      controller = VoiceDictationController(
        fake,
        restartDelay: const Duration(milliseconds: 1),
        stopGrace: const Duration(milliseconds: 1),
      );
    });
    tearDown(() => controller.dispose());

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 20));

    test('final segments accumulate across restarts, day lock holds', () async {
      await controller.start();
      fake.emit(const VoicePartialResult('امروز ساعت یازده'));
      fake.emit(const VoicePartialResult('امروز ساعت یازده جلسه دارم'));
      fake.emit(const VoiceFinalResult('امروز ساعت یازده جلسه دارم'));
      fake.emit(const VoiceSessionEnded());
      await settle();
      fake.emit(const VoicePartialResult('ساعت دوازده خرید می‌کنم'));
      fake.emit(const VoiceFinalResult('ساعت دوازده خرید می‌کنم'));
      fake.emit(const VoiceSessionEnded());
      await settle();
      fake.emit(const VoicePartialResult('فردا ساعت هشت صبح بیدار بشم'));
      fake.emit(const VoiceFinalResult('فردا ساعت هشت صبح بیدار بشم'));
      fake.emit(const VoiceSessionEnded());
      await settle();
      fake.emit(const VoicePartialResult('ساعت نه کلاس دارم'));
      await controller.stop();

      final result = _parse(controller.transcript);
      expect(result.items, hasLength(4));
      expect(_days(result), [_today, _today, _tomorrow, _tomorrow]);
    });

    test('unfinalised partial survives a session timeout restart', () async {
      await controller.start();
      fake.emit(const VoicePartialResult('امروز ساعت یازده جلسه دارم'));
      // Session dies with no final (speech timeout): the words
      // heard so far must not vanish when the next session's
      // partial replaces the live partial.
      fake.emit(
        const VoiceSpeechError('error_speech_timeout', permanent: false),
      );
      await settle();
      fake.emit(const VoicePartialResult('فردا ساعت هشت صبح بیدار بشم'));
      fake.emit(const VoiceFinalResult('فردا ساعت هشت صبح بیدار بشم'));
      await controller.stop();

      expect(controller.transcript, contains('امروز ساعت یازده جلسه دارم'));
      final result = _parse(controller.transcript);
      expect(result.items, hasLength(2));
      expect(_days(result), [_today, _tomorrow]);
    });

    test('repeated identical final is not duplicated', () async {
      await controller.start();
      fake.emit(const VoicePartialResult('فردا ساعت هشت صبح بیدار بشم'));
      fake.emit(const VoiceFinalResult('فردا ساعت هشت صبح بیدار بشم'));
      // Some recognizers re-deliver the same final after restart.
      fake.emit(const VoiceSessionEnded());
      await settle();
      fake.emit(const VoiceFinalResult('فردا ساعت هشت صبح بیدار بشم'));
      fake.emit(const VoicePartialResult('ساعت نه کلاس دارم'));
      await controller.stop();

      final result = _parse(controller.transcript);
      expect(result.items, hasLength(2));
      expect(_days(result), [_tomorrow, _tomorrow]);
    });
  });
}

class FakeSpeechService implements VoiceSpeechService {
  final _events = StreamController<VoiceSpeechEvent>.broadcast();

  @override
  Stream<VoiceSpeechEvent> get events => _events.stream;

  void emit(VoiceSpeechEvent event) => _events.add(event);

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<VoiceSpeechAvailability> initialize() async =>
      VoiceSpeechAvailability.ready;

  @override
  Future<void> startListening() async {}

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> cancelListening() async {}
}
