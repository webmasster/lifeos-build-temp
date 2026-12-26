import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Persian voice for the character («صدای شخصیت»).
///
/// Honest by design: many Android devices ship without a
/// Persian (fa-IR) TTS voice, and `speak()` then fails
/// silently. So availability is checked first
/// (`isLanguageAvailable('fa-IR')`, then `'fa'`); when no
/// Persian voice exists nothing is spoken in the wrong
/// language — the dialogue text carries the tutorial and the
/// UI says so plainly. Mute is always one tap away.
abstract interface class CharacterTts {
  /// Whether a Persian voice is actually available.
  Future<bool> get persianAvailable;

  Future<void> speak(String text);
  Future<void> stop();
}

class FlutterCharacterTts implements CharacterTts {
  FlutterCharacterTts([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool? _available;
  String? _language;

  @override
  Future<bool> get persianAvailable async {
    if (_available != null) return _available!;
    if (kIsWeb) return _available = false;
    try {
      for (final lang in const ['fa-IR', 'fa']) {
        final ok = await _tts.isLanguageAvailable(lang);
        if (ok == true) {
          _language = lang;
          return _available = true;
        }
      }
    } catch (_) {
      // Engine missing/broken: text-only, honestly.
    }
    return _available = false;
  }

  @override
  Future<void> speak(String text) async {
    if (!await persianAvailable) return;
    try {
      await _tts.stop();
      await _tts.setLanguage(_language ?? 'fa-IR');
      await _tts.setSpeechRate(0.52);
      await _tts.setPitch(1.08);
      await _tts.speak(text);
    } catch (_) {
      // Voice is an enhancement; never break the tutorial.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

/// Silent TTS for tests/previews.
class NoopCharacterTts implements CharacterTts {
  const NoopCharacterTts({this.available = false});

  final bool available;
  static final List<String> spoken = [];

  @override
  Future<bool> get persianAvailable async => available;

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

final characterTtsProvider = Provider<CharacterTts>(
  (ref) => FlutterCharacterTts(),
);
