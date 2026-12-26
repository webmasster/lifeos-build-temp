import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/features/tasks/quick_add_parser.dart';
import 'package:personal_life_os/features/voice_plan/speech_service.dart';
import 'package:personal_life_os/features/voice_plan/voice_dictation_controller.dart';
import 'package:personal_life_os/features/voice_plan/voice_plan_parser.dart';

/// Real-device sequences (speech_to_text 7.4.0 Android source):
/// * every Android error arrives with permanent=true, even
///   speech_timeout / no_match on an ordinary pause;
/// * stopListening() fires notListening+done immediately, the
///   final result arrives afterwards, corrected;
/// * partials are cumulative per session and can shrink when
///   the recognizer revises; finals can repeat earlier text;
/// * Google fa-IR writes formal verbs (می‌شوم، می‌روم), digits
///   and punctuation.
final _now = DateTime(2026, 12, 12, 10, 0);
final _today = DateTime(2026, 12, 12);
final _tomorrow = DateTime(2026, 12, 13);
final _dayAfter = DateTime(2026, 12, 14);

VoicePlanResult _parse(String text) => VoicePlanParser.parse(text, now: _now);
List<DateTime> _days(VoicePlanResult r) => [for (final i in r.items) i.day];

void main() {
  group('parser: recognizer-style text', () {
    test('formal verbs, digits, punctuation, پس فردا spacing', () {
      final result = _parse(
        'امروز ساعت ۱۱ جلسه دارم. ساعت ۱۲ خرید می‌کنم. '
        'فردا ساعت ۸ صبح بیدار می‌شوم و صبحانه می‌خورم. '
        'ساعت ۹ و نیم کلاس دارم. '
        'پس فردا ساعت ۱۰ به باشگاه می‌روم و ساعت ۱۱ خرید می‌کنم.',
      );
      expect(_days(result), [
        _today, _today, //
        _tomorrow, _tomorrow, _tomorrow, //
        _dayAfter, _dayAfter,
      ]);
      expect(result.items, hasLength(7));
    });

    test('owner exact: «بعد ساعت نه» continuation keeps locked day', () {
      for (final (dayWord, day) in [('امروز', _today), ('فردا', _tomorrow)]) {
        for (final text in [
          '$dayWord ساعت هشت صبح صبحانه می‌خورم، بعد ساعت نه می‌رم جلسه کاری دارم',
          '$dayWord ساعت هشت صبح صبحانه می‌خورم بعد ساعت نه می‌رم جلسه کاری دارم',
          '$dayWord ساعت ۸ صبح صبحانه می‌خورم، بعد ساعت ۹ می‌رم جلسه کاری دارم',
          '$dayWord ساعت هشت صبح صبحانه می‌خورم بعدش ساعت نه می‌رم جلسه کاری دارم',
          '$dayWord ساعت هشت صبح صبحانه می‌خورم سپس ساعت نه می‌رم جلسه کاری دارم',
        ]) {
          final result = _parse(text);
          expect(result.items, hasLength(2), reason: text);
          expect(_days(result), [day, day], reason: text);
          expect(result.items[1].hour, 9, reason: text);
        }
      }
    });

    test('owner exact sentence, partial-stream growth never jumps', () {
      const steps = [
        'فردا ساعت هشت صبح صبحانه می‌خورم',
        'فردا ساعت هشت صبح صبحانه می‌خورم، بعد',
        'فردا ساعت هشت صبح صبحانه می‌خورم، بعد ساعت نه',
        'فردا ساعت هشت صبح صبحانه می‌خورم، بعد ساعت نه می‌رم',
        'فردا ساعت هشت صبح صبحانه می‌خورم، بعد ساعت نه می‌رم جلسه کاری دارم',
      ];
      for (final step in steps) {
        final live = VoicePlanParser.parse(step, now: _now, live: true);
        for (final item in live.items) {
          expect(item.day, _tomorrow, reason: step);
        }
      }
      final result = _parse(steps.last);
      expect(_days(result), [_tomorrow, _tomorrow]);
    });

    test('explicit Jalali date locks exactly that date', () {
      // ۱۳ اردیبهشت ۱۴۰۵ = 3 May 2026; without a year it is the
      // next occurrence, ۱۳ اردیبهشت ۱۴۰۶ = 3 May 2027.
      for (final (text, day) in [
        (
          '۱۳ اردیبهشت ۱۴۰۵ ساعت هشت صبح صبحانه می‌خورم، بعد ساعت نه '
              'می‌رم جلسه کاری دارم',
          DateTime(2026, 5, 3),
        ),
        (
          '۱۳ اردیبهشت ساعت هشت صبح صبحانه می‌خورم بعد ساعت نه جلسه دارم',
          DateTime(2027, 5, 3),
        ),
        (
          'سیزده اردیبهشت ساعت هشت صبح صبحانه می‌خورم سپس ساعت نه جلسه دارم',
          DateTime(2027, 5, 3),
        ),
        (
          '13 اردیبهشت 1405 ساعت ۸ صبحانه می‌خورم بعدش ساعت ۹ جلسه دارم',
          DateTime(2026, 5, 3),
        ),
      ]) {
        final result = _parse(text);
        expect(result.items, hasLength(2), reason: text);
        expect(_days(result), [day, day], reason: text);
      }
    });

    test('switch from explicit date back to فردا and امروز', () {
      final result = _parse(
        '۱۳ اردیبهشت ساعت هشت صبحانه می‌خورم بعد ساعت نه جلسه دارم '
        'فردا ساعت هشت بیدار می‌شوم بعد ساعت نه کلاس دارم '
        'امروز ساعت یازده خرید می‌کنم بعدش ساعت دوازده ورزش می‌کنم '
        'پس‌فردا ساعت ده مهمونی دارم سپس ساعت یازده خرید می‌کنم',
      );
      expect(result.items, hasLength(8));
      expect(_days(result), [
        DateTime(2027, 5, 3),
        DateTime(2027, 5, 3),
        _tomorrow,
        _tomorrow,
        _today,
        _today,
        _dayAfter,
        _dayAfter,
      ]);
    });

    test('latin digits and colon times', () {
      final result = _parse(
        'فردا ساعت 8:30 بیدار می‌شوم ساعت 9 کلاس دارم پسفردا ساعت 10 جلسه دارم',
      );
      expect(_days(result), [_tomorrow, _tomorrow, _dayAfter]);
      expect(result.items.first.hour, 8);
      expect(result.items.first.minute, 30);
    });
  });

  group('audit: time forms, titles, quick-add same class', () {
    test('daypart hours resolve exactly', () {
      final result = _parse(
        'فردا ساعت نه شب جلسه دارم ساعت دوازده ظهر ناهار دارم '
        'ساعت هشت صبح بیدار می‌شوم',
      );
      expect(result.items.map((i) => i.hour), [21, 12, 8]);
      expect(_days(result), [_tomorrow, _tomorrow, _tomorrow]);
    });

    test('owner sentence titles are tidy', () {
      final result = _parse(
        'فردا ساعت هشت صبح صبحانه می‌خورم، بعد ساعت نه می‌رم جلسه کاری دارم',
      );
      expect(result.items.map((i) => i.title), ['صبحانه', 'جلسه کاری']);
    });

    test('quick-add: بعد continuation is not a relative day', () {
      final result = QuickAddParser.parse(
        'فردا ساعت نه جلسه کاری دارم',
        now: _now,
      );
      expect(result.dueAt, DateTime(2026, 12, 13, 9));
      final after = QuickAddParser.parse('بعد ساعت نه جلسه دارم', now: _now);
      expect(after.dueAt?.hour, 9);
      expect(after.title, isNot(contains('بعد')));
    });
  });

  group('controller: real Android event sequences', () {
    late FakeSpeechService fake;
    late VoiceDictationController controller;

    setUp(() {
      fake = FakeSpeechService();
      controller = VoiceDictationController(
        fake,
        restartDelay: const Duration(milliseconds: 1),
        stopGrace: const Duration(milliseconds: 50),
      );
    });
    tearDown(() => controller.dispose());

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 30));

    test('pause error (permanent=true on Android) does not kill '
        'dictation or lose the day lock', () async {
      await controller.start();
      fake.emit(const VoicePartialResult('امروز ساعت یازده جلسه دارم'));
      // Owner pauses between days: Android ERROR_SPEECH_TIMEOUT,
      // plugin hardcodes permanent=true.
      fake.emit(
        const VoiceSpeechError('error_speech_timeout', permanent: true),
      );
      fake.emit(const VoiceSessionEnded());
      await settle();
      expect(controller.phase, VoiceDictationPhase.listening);
      fake.emit(const VoicePartialResult('فردا ساعت هشت صبح بیدار می‌شوم'));
      fake.emit(const VoiceFinalResult('فردا ساعت هشت صبح بیدار می‌شوم'));
      fake.emit(const VoiceSessionEnded());
      await settle();
      fake.emit(const VoicePartialResult('ساعت نه کلاس دارم'));
      await controller.stop();

      final result = _parse(controller.transcript);
      expect(_days(result), [_today, _tomorrow, _tomorrow]);
      expect(result.items, hasLength(3));
    });

    test('final arriving after session-ended replaces the rescued '
        'partial instead of duplicating it', () async {
      await controller.start();
      fake.emit(
        const VoicePartialResult('فردا ساعت هشت بیدار بشم ساعت نه کلاس'),
      );
      // stopListening(): notListening/done first, final after.
      fake.emit(const VoiceSessionEnded());
      await settle();
      fake.emit(
        const VoiceFinalResult('فردا ساعت ۸ صبح بیدار می‌شوم ساعت ۹ کلاس دارم'),
      );
      await settle();
      fake.emit(const VoicePartialResult('پس‌فردا ساعت ده جلسه دارم'));
      await controller.stop();

      final result = _parse(controller.transcript);
      expect(result.items, hasLength(3), reason: controller.transcript);
      expect(_days(result), [_tomorrow, _tomorrow, _dayAfter]);
    });

    test('cumulative final repeating earlier segments appends '
        'only the new tail', () async {
      await controller.start();
      fake.emit(const VoiceFinalResult('امروز ساعت یازده جلسه دارم'));
      fake.emit(const VoiceSessionEnded());
      await settle();
      // Restarted session re-emits the whole transcript so far.
      fake.emit(
        const VoiceFinalResult(
          'امروز ساعت یازده جلسه دارم فردا ساعت هشت صبح بیدار می‌شوم',
        ),
      );
      fake.emit(const VoiceSessionEnded());
      await settle();
      fake.emit(const VoicePartialResult('ساعت نه کلاس دارم'));
      await controller.stop();

      final result = _parse(controller.transcript);
      expect(result.items, hasLength(3), reason: controller.transcript);
      expect(_days(result), [_today, _tomorrow, _tomorrow]);
    });

    test('partial correction that temporarily drops the day word '
        'never moves locked items', () async {
      await controller.start();
      final steps = <String>[];
      void snap() => steps.add(controller.transcript);
      fake.emit(const VoicePartialResult('فردا ساعت هشت صبح بیدار می‌شوم'));
      snap();
      // Recognizer revises: partial shrinks, day word gone.
      fake.emit(const VoicePartialResult('ساعت هشت صبح'));
      snap();
      fake.emit(
        const VoicePartialResult('فردا ساعت هشت صبح بیدار می‌شوم ساعت نه'),
      );
      snap();
      fake.emit(
        const VoiceFinalResult(
          'فردا ساعت هشت صبح بیدار می‌شوم ساعت نه کلاس دارم',
        ),
      );
      await controller.stop();
      snap();

      for (final step in steps) {
        final live = VoicePlanParser.parse(step, now: _now, live: true);
        for (final item in live.items) {
          expect(item.day, _tomorrow, reason: 'step: $step');
        }
      }
      final result = _parse(controller.transcript);
      expect(
        _days(result),
        [_tomorrow, _tomorrow],
        reason: controller.transcript,
      );
    });

    test('stop waits for the late final instead of snapshotting '
        'the partial', () async {
      await controller.start();
      fake.emit(const VoicePartialResult('فردا ساعت هشت بیدار بشم'));
      final stopping = controller.stop();
      // Android stop: microphone-off status first, final after.
      fake.emit(const VoiceSessionEnding());
      Timer(const Duration(milliseconds: 20), () {
        fake.emit(
          const VoiceFinalResult(
            'فردا ساعت هشت صبح بیدار می‌شوم ساعت نه کلاس دارم',
          ),
        );
        fake.emit(const VoiceSessionEnded());
      });
      await stopping;

      final result = _parse(controller.transcript);
      expect(result.items, hasLength(2), reason: controller.transcript);
      expect(_days(result), [_tomorrow, _tomorrow]);
    });

    test('phrase-final intermediates commit; next partial may be '
        'only the next phrase or cumulative', () async {
      await controller.start();
      fake.emit(const VoicePartialResult('امروز ساعت یازده جلسه دارم'));
      fake.emit(const VoiceIntermediateResult('امروز ساعت یازده جلسه دارم'));
      // Next phrase only.
      fake.emit(const VoicePartialResult('فردا ساعت هشت صبح بیدار می‌شوم'));
      fake.emit(
        const VoiceIntermediateResult('فردا ساعت هشت صبح بیدار می‌شوم'),
      );
      // Cumulative again after the intermediate.
      fake.emit(
        const VoicePartialResult(
          'امروز ساعت یازده جلسه دارم فردا ساعت هشت صبح بیدار می‌شوم '
          'ساعت نه کلاس دارم',
        ),
      );
      await controller.stop();

      final result = _parse(controller.transcript);
      expect(result.items, hasLength(3), reason: controller.transcript);
      expect(_days(result), [_today, _tomorrow, _tomorrow]);
    });

    test('final without session-ended restarts promptly instead '
        'of leaving a dead-mic gap', () async {
      // Android: onResults final, but notListening/done only via
      // the pause timer (seconds later). Words spoken in that
      // gap are lost unless the controller restarts itself.
      await controller.start();
      expect(fake.sessionsStarted, 1);
      fake.emit(const VoiceFinalResult('فردا ساعت هشت صبح بیدار می‌شوم'));
      await Future<void>.delayed(const Duration(milliseconds: 900));
      expect(fake.sessionsStarted, greaterThanOrEqualTo(2));
      fake.emit(const VoicePartialResult('بعد ساعت نه جلسه کاری دارم'));
      await controller.stop();
      final result = _parse(controller.transcript);
      expect(_days(result), [_tomorrow, _tomorrow]);
    });

    test('empty finals do not mask a dead recognizer', () async {
      final dead = VoiceDictationController(
        fake,
        restartDelay: const Duration(milliseconds: 1),
        stopGrace: const Duration(milliseconds: 10),
        maxEmptySessions: 2,
      );
      addTearDown(dead.dispose);
      await dead.start();
      for (var i = 0; i < 4; i++) {
        fake.emit(const VoiceFinalResult(''));
        fake.emit(const VoiceSessionEnded());
        await settle();
      }
      expect(dead.phase, VoiceDictationPhase.error);
    });

    test('session-ending without final/done is rescued by the '
        'watchdog and dictation continues', () async {
      final watchdogController = VoiceDictationController(
        fake,
        restartDelay: const Duration(milliseconds: 1),
        stopGrace: const Duration(milliseconds: 50),
        sessionEndGrace: const Duration(milliseconds: 30),
      );
      addTearDown(watchdogController.dispose);
      await watchdogController.start();
      fake.emit(const VoicePartialResult('فردا ساعت هشت صبح بیدار می‌شوم'));
      fake.emit(const VoiceSessionEnding());
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(watchdogController.phase, VoiceDictationPhase.listening);
      fake.emit(const VoicePartialResult('ساعت نه کلاس دارم'));
      await watchdogController.stop();

      final result = _parse(watchdogController.transcript);
      expect(_days(result), [_tomorrow, _tomorrow]);
    });
  });
}

class FakeSpeechService implements VoiceSpeechService {
  final _events = StreamController<VoiceSpeechEvent>.broadcast();
  int sessionsStarted = 0;

  @override
  Stream<VoiceSpeechEvent> get events => _events.stream;

  void emit(VoiceSpeechEvent event) => _events.add(event);

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<VoiceSpeechAvailability> initialize() async =>
      VoiceSpeechAvailability.ready;

  @override
  Future<void> startListening() async => sessionsStarted++;

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> cancelListening() async {}
}
