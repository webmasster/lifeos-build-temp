import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Original synthesized music + SFX (tools/generate_audio.py).
/// Three switchable traditional-style loops; player choice, volume and
/// mute live in GameState and are applied here. Music ducks under the
/// narrator voice. Every call is failure-tolerant: on web, playback
/// before the first user gesture is blocked by the browser, so we
/// retry on the next interaction instead of erroring.
class SvAudio {
  SvAudio._();
  static final SvAudio instance = SvAudio._();

  static const tracks = <({String title, String asset})>[
    (title: 'کاروان صبح', asset: 'audio/music/caravan_morning.ogg'),
    (title: 'قصهٔ شب', asset: 'audio/music/night_story.ogg'),
    (title: 'بازار شلوغ', asset: 'audio/music/bazaar_day.ogg'),
  ];

  /// Track index meaning "music off".
  static const int offIndex = 3;

  final AudioPlayer _music = AudioPlayer(playerId: 'sv-music');
  final List<AudioPlayer> _sfxPool = [
    for (var i = 0; i < 4; i++) AudioPlayer(playerId: 'sv-sfx-$i'),
  ];
  int _sfxCursor = 0;

  int trackIndex = 0;
  double volume = 0.7;
  bool sfxOn = true;
  bool _ducked = false;
  bool _musicStarted = false;
  String? _currentAsset;

  double get _effectiveVolume =>
      volume * (_ducked ? 0.18 : 1.0) * 0.85;

  Future<void> applySettings({
    required int track,
    required double volume,
    required bool sfxOn,
  }) async {
    trackIndex = track;
    this.volume = volume.clamp(0, 1);
    this.sfxOn = sfxOn;
    await _syncMusic();
  }

  /// Start (or resume) music. Safe to call on every user interaction;
  /// browsers only allow audio after a gesture.
  Future<void> kick() async {
    if (!_musicStarted) await _syncMusic();
  }

  Future<void> _syncMusic() async {
    try {
      if (trackIndex >= offIndex || volume <= 0.01) {
        await _music.stop();
        _musicStarted = false;
        _currentAsset = null;
        return;
      }
      final asset = tracks[trackIndex.clamp(0, tracks.length - 1)].asset;
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(_effectiveVolume);
      if (_currentAsset != asset || !_musicStarted) {
        await _music
            .play(AssetSource(asset), volume: _effectiveVolume)
            .timeout(const Duration(seconds: 3));
        _currentAsset = asset;
        _musicStarted = true;
      }
    } catch (e) {
      debugPrint('SvAudio music unavailable: $e');
      _musicStarted = false;
    }
  }

  /// Lower music under narrator speech, restore afterwards.
  Future<void> duck(bool on) async {
    _ducked = on;
    try {
      await _music.setVolume(_effectiveVolume);
    } catch (_) {}
  }

  Future<void> sfx(String name, {double gain = 1.0}) async {
    if (!sfxOn) return;
    try {
      final player = _sfxPool[_sfxCursor++ % _sfxPool.length];
      await player.stop();
      await player.play(
        AssetSource('audio/sfx/$name.ogg'),
        volume: (0.55 + volume * 0.45) * gain,
      );
    } catch (e) {
      debugPrint('SvAudio sfx unavailable: $e');
    }
  }
}
