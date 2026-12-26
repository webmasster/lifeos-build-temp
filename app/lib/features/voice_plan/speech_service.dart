/// Speech-recognition abstraction for voice planning
/// («برنامه‌ریزی با صدا»).
///
/// The page and the dictation controller only ever see
/// [VoiceSpeechService]; the real implementation wraps the
/// `speech_to_text` plugin (Android `SpeechRecognizer`, fa-IR),
/// and widget tests substitute a fake with scripted events. No
/// other file imports the plugin.
///
/// ## Privacy, honestly
///
/// Recognition is performed by the device's speech service —
/// on most Android phones that is Google's, which may process
/// the audio on its servers depending on the device's own
/// settings and whether an offline Persian model is installed.
/// This app receives only the transcript text, keeps it in
/// memory while the user reviews the parsed plan, and saves
/// nothing until the user taps «ثبت همه». The rationale screen
/// says exactly this before the microphone permission is asked.
/// See PRIVACY.md.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/l10n/app_locale.dart';

/// Whether recognition can start, and if not, why not — the UI
/// shows a different honest state (and always the typed-text
/// fallback) for each.
enum VoiceSpeechAvailability {
  /// Recognizer present and microphone permission granted.
  ready,

  /// The user said no to the microphone permission.
  permissionDenied,

  /// No recognition service on this device / browser, or it
  /// failed to initialise for another reason.
  unavailable,
}

/// One event from a recognition session.
sealed class VoiceSpeechEvent {
  const VoiceSpeechEvent();
}

/// Interim transcript of the current session; replaces the
/// previous partial.
class VoicePartialResult extends VoiceSpeechEvent {
  const VoicePartialResult(this.text);
  final String text;
}

/// Final transcript of one session. Long dictation is a chain of
/// sessions; the controller accumulates these.
class VoiceFinalResult extends VoiceSpeechEvent {
  const VoiceFinalResult(this.text);
  final String text;
}

/// Phrase-final result inside a session (Android
/// `final_result=true` in a partial bundle, plugin
/// `ResultType.intermediate`). The phrase is committed, but the
/// session keeps listening and the next partial may contain
/// only the next phrase — or the cumulative text again. The
/// controller overlap-merges either shape.
class VoiceIntermediateResult extends VoiceSpeechEvent {
  const VoiceIntermediateResult(this.text);
  final String text;
}

/// Microphone level, roughly -2..10 on Android (plugin scale);
/// used only to animate the waveform.
class VoiceSoundLevel extends VoiceSpeechEvent {
  const VoiceSoundLevel(this.level);
  final double level;
}

/// The microphone turned off (`notListening`) but the final
/// result may still be in flight. On Android, `stopListening()`
/// reports this *before* `onResults` delivers the corrected
/// final — treating it as "session over" commits the stale
/// partial and then appends the final as a duplicate. The
/// controller waits for [VoiceSessionEnded] (or a watchdog)
/// before restarting.
class VoiceSessionEnding extends VoiceSpeechEvent {
  const VoiceSessionEnding();
}

/// The session fully ended and every result has been delivered
/// (plugin `done`, which it holds back until the final result,
/// or `doneNoResult`). Continuous dictation restarts from here
/// while the user has not pressed stop.
class VoiceSessionEnded extends VoiceSpeechEvent {
  const VoiceSessionEnded();
}

/// True only for errors recognition cannot recover from by
/// simply starting a new session. The Android side of
/// `speech_to_text` hardcodes `permanent: true` for *every*
/// error — including `error_speech_timeout` / `error_no_match`
/// on an ordinary pause between plan items — so the plugin flag
/// must never be trusted; the code decides.
bool voiceErrorIsPermanent(String code) =>
    code.contains('permission') ||
    code.contains('language_not_supported') ||
    code.contains('language_unavailable');

/// A recognition error. [code] is the platform error string
/// (e.g. `error_speech_timeout`, `error_no_match`,
/// `error_insufficient_permissions`, `error_network`).
/// Transient errors end the session and continuous dictation
/// restarts; [permanent] errors stop it.
class VoiceSpeechError extends VoiceSpeechEvent {
  const VoiceSpeechError(this.code, {required this.permanent});
  final String code;
  final bool permanent;

  bool get isPermission => code.contains('permission');
}

/// Mockable speech service. One instance per app is enough;
/// [events] is a broadcast stream that outlives sessions.
abstract interface class VoiceSpeechService {
  Stream<VoiceSpeechEvent> get events;

  /// True when the microphone permission is already granted
  /// (no prompt shown). Lets the UI skip the rationale screen
  /// for returning users.
  Future<bool> hasPermission();

  /// Initialises the recognizer, asking for the microphone
  /// permission if needed. Call only after the rationale.
  Future<VoiceSpeechAvailability> initialize();

  /// Starts one recognition session (app language, partial
  /// results).
  /// Sessions end on their own after a pause; the dictation
  /// controller restarts them for continuous dictation.
  Future<void> startListening();

  /// Stops the current session, delivering a final result.
  Future<void> stopListening();

  /// Cancels the current session without a final result.
  Future<void> cancelListening();
}

/// The real service, backed by `speech_to_text`.
class SpeechToTextVoiceService implements VoiceSpeechService {
  SpeechToTextVoiceService([SpeechToText? speech, this.localeId = 'fa_IR'])
    : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;

  /// Recognition locale, following the app language. The plan
  /// parser grammar itself stays Persian (see parser docs).
  final String localeId;
  final _events = StreamController<VoiceSpeechEvent>.broadcast();
  bool _initialized = false;

  @override
  Stream<VoiceSpeechEvent> get events => _events.stream;

  @override
  Future<bool> hasPermission() async {
    try {
      return await _speech.hasPermission;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<VoiceSpeechAvailability> initialize() async {
    if (_initialized) return VoiceSpeechAvailability.ready;
    try {
      final ok = await _speech.initialize(
        onError: (error) => _events.add(
          VoiceSpeechError(
            error.errorMsg,
            // Android reports every error as permanent; classify
            // by code so a pause timeout stays transient.
            permanent: voiceErrorIsPermanent(error.errorMsg),
          ),
        ),
        onStatus: (status) {
          if (status == 'done') {
            _events.add(const VoiceSessionEnded());
          } else if (status == 'notListening') {
            _events.add(const VoiceSessionEnding());
          }
        },
      );
      if (ok) {
        _initialized = true;
        return VoiceSpeechAvailability.ready;
      }
      // initialize() returning false means either no recognizer
      // or no permission; hasPermission tells them apart.
      final permitted = await hasPermission();
      return permitted
          ? VoiceSpeechAvailability.unavailable
          : VoiceSpeechAvailability.permissionDenied;
    } catch (_) {
      return VoiceSpeechAvailability.unavailable;
    }
  }

  @override
  Future<void> startListening() async {
    await _speech.listen(
      onResult: (result) {
        final text = result.recognizedWords.trim();
        if (result.finalResult) {
          _events.add(VoiceFinalResult(text));
        } else if (result.resultType == 1) {
          // ResultType.intermediate (not exported by the plugin).
          if (text.isNotEmpty) _events.add(VoiceIntermediateResult(text));
        } else if (text.isNotEmpty) {
          _events.add(VoicePartialResult(text));
        }
      },
      onSoundLevelChange: (level) => _events.add(VoiceSoundLevel(level)),
      listenOptions: SpeechListenOptions(
        localeId: localeId,
        partialResults: true,
        // Dictation: longer utterances, punctuation where the
        // platform supports it. Android sessions still end after
        // a pause — the controller restarts them.
        listenMode: ListenMode.dictation,
        cancelOnError: false,
        autoPunctuation: true,
        // Short pause window: pauseFor also becomes Android's
        // complete-silence length and the plugin's end-of-speech
        // timer, so 8s left a dead microphone between plan
        // items. The restart loop + rescued partials make a
        // short window safe; continuity is the controller's job.
        pauseFor: const Duration(seconds: 3),
        listenFor: const Duration(minutes: 5),
      ),
    );
  }

  @override
  Future<void> stopListening() => _speech.stop();

  @override
  Future<void> cancelListening() => _speech.cancel();
}

/// The app-wide speech service. Tests override this with a fake.
/// Recognition locale follows the app language.
final voiceSpeechServiceProvider = Provider<VoiceSpeechService>((ref) {
  final language = ref.watch(appLanguageProvider);
  return SpeechToTextVoiceService(null, '${language.code}_${language.country}');
});
