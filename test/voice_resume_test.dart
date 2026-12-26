import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/features/voice_plan/speech_service.dart';
import 'package:personal_life_os/features/voice_plan/voice_dictation_controller.dart';
import 'package:personal_life_os/features/voice_plan/voice_plan_parser.dart';

/// Owner phone bug (v12): pausing mid-dictation kills typing;
/// nothing resumes until the voice button is toggled off/on.
///
/// Real plugin sequences behind it (speech_to_text 7.4.0):
/// * A restart issued while the Android recognizer still
///   reports listening is a silent no-op (`startListening`
///   returns success(false)); the Dart side has already reset
///   its result state, so the later `done` is swallowed
///   (`_latestResultType == partial` early-return) and no
///   further event ever arrives — UI says listening, mic dead.
/// * Silence between plan items ends sessions with
///   error_speech_timeout / error_no_match (permanent=true).
///   Counting those as failed empty sessions eventually stops
///   dictation while the owner is only thinking.
final _now = DateTime(2026, 12, 12, 10, 0);
final _tomorrow = DateTime(2026, 12, 13);

void main() {
  late FakeSpeechService fake;
  late VoiceDictationController controller;

  VoiceDictationController make({
    Duration livenessTimeout = const Duration(milliseconds: 120),
  }) {
    final c = VoiceDictationController(
      fake,
      restartDelay: const Duration(milliseconds: 5),
      stopGrace: const Duration(milliseconds: 30),
      sessionEndGrace: const Duration(milliseconds: 40),
      finalRestartGrace: const Duration(milliseconds: 30),
      livenessTimeout: livenessTimeout,
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> settle([int ms = 30]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  setUp(() {
    fake = FakeSpeechService();
    controller = make();
  });

  test('dead microphone (no events at all) is force-recycled '
      'instead of silently dying', () async {
    await controller.start();
    expect(fake.sessionsStarted, 1);
    fake.emit(const VoicePartialResult('فردا ساعت هشت صبح بیدار می‌شوم'));
    await settle();
    // Recognizer dies silently: no partial, final, error, status
    // or sound level ever again (swallowed done / no-op restart).
    await settle(400);
    expect(controller.phase, VoiceDictationPhase.listening);
    expect(
      fake.cancels,
      greaterThanOrEqualTo(1),
      reason: 'stuck recognizer must be released',
    );
    expect(
      fake.sessionsStarted,
      greaterThanOrEqualTo(2),
      reason: 'a fresh session must start without user toggle',
    );
    // Typing continues where it left off.
    fake.emit(const VoicePartialResult('بعد ساعت نه جلسه کاری دارم'));
    await settle();
    await controller.stop();
    final result = VoicePlanParser.parse(controller.transcript, now: _now);
    expect(result.items, hasLength(2), reason: controller.transcript);
    expect([for (final i in result.items) i.day], [_tomorrow, _tomorrow]);
  });

  test('final with swallowed done: restart no-op does not leave '
      'a dead mic', () async {
    await controller.start();
    fake.emit(const VoiceFinalResult('فردا ساعت هشت صبح بیدار می‌شوم'));
    // No VoiceSessionEnded ever (plugin swallowed it after the
    // early restart reset its state); restarted session is a
    // no-op and emits nothing.
    await settle(500);
    expect(controller.phase, VoiceDictationPhase.listening);
    expect(fake.cancels, greaterThanOrEqualTo(1));
    expect(fake.sessionsStarted, greaterThanOrEqualTo(3));
    fake.emit(const VoicePartialResult('بعد ساعت نه جلسه کاری دارم'));
    await settle();
    await controller.stop();
    final result = VoicePlanParser.parse(controller.transcript, now: _now);
    expect([for (final i in result.items) i.day], [_tomorrow, _tomorrow]);
  });

  test('five thinking pauses: silence timeouts never kill '
      'dictation, day-lock intact', () async {
    await controller.start();
    const clauses = [
      'فردا ساعت هشت صبح بیدار می‌شوم',
      'ساعت نه صبحانه می‌خورم',
      'ساعت ده جلسه کاری دارم',
      'ساعت یازده خرید می‌کنم',
      'ساعت دوازده ورزش می‌کنم',
      'ساعت یک ناهار می‌خورم',
    ];
    for (var i = 0; i < clauses.length; i++) {
      fake.emit(VoiceFinalResult(clauses[i]));
      fake.emit(const VoiceSessionEnded());
      await settle();
      if (i < clauses.length - 1) {
        // Owner thinks: several silent sessions time out.
        for (var s = 0; s < 3; s++) {
          fake.emit(
            const VoiceSpeechError('error_speech_timeout', permanent: true),
          );
          fake.emit(const VoiceSessionEnding());
          fake.emit(const VoiceSessionEnded());
          await settle();
        }
        expect(
          controller.phase,
          VoiceDictationPhase.listening,
          reason: 'pause ${i + 1} must auto-resume',
        );
      }
    }
    await controller.stop();
    final result = VoicePlanParser.parse(controller.transcript, now: _now);
    expect(result.items, hasLength(6), reason: controller.transcript);
    expect(
      [for (final i in result.items) i.day],
      List.filled(6, _tomorrow),
      reason: controller.transcript,
    );
  });

  test('no-match silence before first words still auto-resumes '
      'for a long thinking pause', () async {
    await controller.start();
    for (var s = 0; s < 10; s++) {
      fake.emit(const VoiceSpeechError('error_no_match', permanent: true));
      fake.emit(const VoiceSessionEnded());
      await settle();
    }
    expect(controller.phase, VoiceDictationPhase.listening);
    fake.emit(const VoicePartialResult('فردا ساعت هشت بیدار می‌شوم'));
    await settle();
    expect(controller.transcript, contains('فردا'));
    await controller.stop();
  });

  test('user pause stays paused: watchdog never restarts it', () async {
    await controller.start();
    fake.emit(const VoicePartialResult('فردا ساعت هشت بیدار می‌شوم'));
    await settle();
    await controller.pause();
    final startedAtPause = fake.sessionsStarted;
    // Stray recognizer noise after pause.
    fake.emit(const VoiceSpeechError('error_speech_timeout', permanent: true));
    fake.emit(const VoiceSessionEnded());
    await settle(400);
    expect(controller.phase, VoiceDictationPhase.paused);
    expect(fake.sessionsStarted, startedAtPause);
    // Resume accumulates onto the kept transcript.
    await controller.resume();
    fake.emit(const VoicePartialResult('بعد ساعت نه جلسه دارم'));
    await settle();
    await controller.stop();
    final result = VoicePlanParser.parse(controller.transcript, now: _now);
    expect([for (final i in result.items) i.day], [_tomorrow, _tomorrow]);
  });

  test('reconnecting is honest while a restart is in flight', () async {
    final slow = VoiceDictationController(
      fake,
      restartDelay: const Duration(milliseconds: 200),
      stopGrace: const Duration(milliseconds: 30),
      livenessTimeout: const Duration(seconds: 5),
    );
    addTearDown(slow.dispose);
    await slow.start();
    expect(slow.reconnecting, isFalse);
    fake.emit(const VoiceSpeechError('error_speech_timeout', permanent: true));
    await settle();
    expect(slow.phase, VoiceDictationPhase.listening);
    expect(slow.reconnecting, isTrue);
    await settle(300);
    expect(slow.reconnecting, isFalse);
    await slow.stop();
  });
}

class FakeSpeechService implements VoiceSpeechService {
  final _events = StreamController<VoiceSpeechEvent>.broadcast();
  int sessionsStarted = 0;
  int cancels = 0;
  int stops = 0;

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
  Future<void> stopListening() async => stops++;

  @override
  Future<void> cancelListening() async => cancels++;
}
