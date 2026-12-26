import 'package:flutter_tts/flutter_tts.dart';

/// Narrator/cast read-aloud using the device TTS engine (fa-IR where
/// available), with word-boundary progress so the animated mouth can sync
/// to the actual voice.
///
/// Platform reality, stated plainly:
/// - Android: flutter_tts progress handler reports word boundaries on
///   most engines (UtteranceProgressListener.onRangeStart), so lip-sync
///   seeks to the spoken word.
/// - Web (Chrome): speechSynthesis boundary events usually fire; when
///   they do not, the letter-timed viseme sequence carries the sync.
/// - No Persian voice on the device: speak() returns false, the caption
///   and mouth still run on the timed sequence, and the UI says so.
/// No recorded voice is faked.
class NarratorVoice {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;
  bool _available = false;

  /// Speech rate handed to the engine; the lip-sync timing model in
  /// lipsync.dart is calibrated to this rate.
  static const double speechRate = 0.48;

  Future<bool> _ensure() async {
    if (_ready) return _available;
    _ready = true;
    try {
      final langs = await _tts.getLanguages;
      final list = (langs as List?)?.map((e) => e.toString()).toList() ?? [];
      final fa = list.where((l) => l.toLowerCase().startsWith('fa')).toList();
      if (fa.isEmpty) {
        _available = false;
        return false;
      }
      await _tts.setLanguage(fa.first);
      await _tts.setSpeechRate(speechRate);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
      _available = true;
    } catch (_) {
      _available = false;
    }
    return _available;
  }

  /// Whether a Persian TTS voice exists on this device.
  Future<bool> get available => _ensure();

  /// Speak [text] aloud. [onWord] receives the character index of each
  /// word as the engine starts speaking it (when the platform reports
  /// boundaries). Returns false when no Persian voice is available.
  Future<bool> speak(
    String text, {
    void Function(int charIndex)? onWord,
    void Function()? onDone,
  }) async {
    if (!await _ensure()) return false;
    try {
      await _tts.stop();
      _tts.setProgressHandler((spokenText, start, end, word) {
        onWord?.call(start);
      });
      _tts.setCompletionHandler(() => onDone?.call());
      await _tts.speak(text);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
