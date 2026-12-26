import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Narrator/cast voice that works on every phone (owner order
/// 2026-12-26: his device has no fa-IR TTS voice — «صدای فارسی
/// شناسایی نشد»).
///
/// Primary: pre-generated Persian narration bundled in the app
/// (assets/audio/voice/, fa-IR neural voices per character, made by
/// tools/generate_voice.py). Word-boundary timings from generation
/// drive lip-sync + typewriter sync exactly.
/// Fallback: device TTS (fa-IR where available) for dynamic text
/// that has no bundled line. No voice is faked: if neither route
/// can speak, speak() returns false and the UI says so.
class NarratorVoice {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer(playerId: 'sv-voice');
  Map<String, dynamic>? _manifest;
  bool _manifestTried = false;
  bool _ttsReady = false;
  bool _ttsAvailable = false;
  final List<Timer> _wordTimers = [];

  static const double speechRate = 0.48;

  Future<Map<String, dynamic>?> _loadManifest() async {
    if (_manifestTried) return _manifest;
    _manifestTried = true;
    try {
      final raw = await rootBundle.loadString(
        'assets/audio/voice/manifest.json',
      );
      _manifest = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      _manifest = null;
    }
    return _manifest;
  }

  /// True when this exact line has bundled narration audio.
  Future<bool> hasBundled(String text) async =>
      (await _loadManifest())?.containsKey(text) ?? false;

  Future<bool> _ensureTts() async {
    if (_ttsReady) return _ttsAvailable;
    _ttsReady = true;
    try {
      final langs = await _tts.getLanguages;
      final list = (langs as List?)?.map((e) => e.toString()).toList() ?? [];
      final fa = list.where((l) => l.toLowerCase().startsWith('fa')).toList();
      if (fa.isEmpty) {
        _ttsAvailable = false;
        return false;
      }
      await _tts.setLanguage(fa.first);
      await _tts.setSpeechRate(speechRate);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
      _ttsAvailable = true;
    } catch (_) {
      _ttsAvailable = false;
    }
    return _ttsAvailable;
  }

  /// Voice always available for bundled story lines; device TTS
  /// availability only matters for dynamic text.
  Future<bool> get available async =>
      (await _loadManifest()) != null || await _ensureTts();

  Future<bool> speak(
    String text, {
    void Function(int charIndex)? onWord,
    void Function()? onDone,
  }) async {
    await stop();
    final manifest = await _loadManifest();
    final entry = manifest?[text] as Map<String, dynamic>?;
    if (entry != null) {
      try {
        final words = (entry['words'] as List? ?? const [])
            .map((w) => (w as List).cast<num>())
            .toList();
        for (final w in words) {
          _wordTimers.add(
            Timer(
              Duration(milliseconds: w[1].toInt()),
              () => onWord?.call(w[0].toInt()),
            ),
          );
        }
        final done = Completer<void>();
        final sub = _player.onPlayerComplete.listen((_) {
          if (!done.isCompleted) done.complete();
        });
        await _player.play(
          AssetSource('audio/voice/${entry['file']}'),
          volume: 1,
        );
        // Safety: never hang past the generated duration + slack.
        final durMs = (entry['duration_ms'] as num?)?.toInt() ?? 8000;
        await done.future.timeout(
          Duration(milliseconds: durMs + 2500),
          onTimeout: () {},
        );
        await sub.cancel();
        onDone?.call();
        return true;
      } catch (_) {
        _clearTimers();
        // Fall through to device TTS.
      }
    }
    if (!await _ensureTts()) return false;
    try {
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

  void _clearTimers() {
    for (final t in _wordTimers) {
      t.cancel();
    }
    _wordTimers.clear();
  }

  Future<void> stop() async {
    _clearTimers();
    try {
      await _player.stop();
    } catch (_) {}
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
