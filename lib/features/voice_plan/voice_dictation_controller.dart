/// Continuous-dictation controller for voice planning.
///
/// Android's `SpeechRecognizer` ends a session after every
/// pause, but the owner spec is one continuous dictation: tap,
/// list the whole plan back-to-back, tap stop. This controller
/// is the loop that makes that true — it accumulates final
/// segments, shows the live partial, and restarts the session
/// whenever it ends while the user has not pressed stop.
///
/// ## Real-device event shapes (speech_to_text 7.4.0, Android)
///
/// The idealized sequence (partial → final → ended) is not what
/// the phone delivers; every rule below exists because of a
/// sequence the plugin actually produces:
///
/// * **Every Android error is `permanent: true`**, including
///   `error_speech_timeout` / `error_no_match` on an ordinary
///   pause between plan items. Permanence is classified by
///   error code ([voiceErrorIsPermanent]), never by the flag —
///   otherwise the first pause kills the dictation mid-plan.
/// * **`stopListening()` reports `notListening`/`done` before
///   the final result arrives.** Committing the partial at
///   session-end and then appending the corrected final
///   duplicates the whole clause (day word included), which is
///   exactly how locked items appeared to jump days. So
///   [VoiceSessionEnding] only arms a watchdog; the session is
///   over at [VoiceSessionEnded] (plugin `done`, held until the
///   final) or when the watchdog expires.
/// * **Finals can be cumulative** — a restarted session may
///   re-emit everything heard so far plus the new tail, and a
///   late final may repeat the rescued partial with corrections.
///   Commits therefore overlap-merge instead of appending.
/// * **Partials can shrink** when the recognizer revises,
///   temporarily dropping the day word that locked the block.
///   The longest partial of the session is kept until a longer
///   or unrelated one replaces it, so locked items never move
///   mid-sentence.
/// * **Phrase-final intermediates** (`final_result` partial
///   bundles) commit like finals; the next partial may be only
///   the next phrase or the cumulative text — both merge.
///
/// * **A restart can be a silent no-op.** If the Android
///   recognizer still reports listening (its end-of-speech
///   pause timer has not fired), the plugin's `startListening`
///   returns success(false) and starts nothing — but its Dart
///   side has already reset the result state, so the later
///   `done` is swallowed and no event ever arrives again. The
///   UI said listening while the microphone was dead until the
///   owner toggled it. Two defences: restarts after a final /
///   watchdog first *cancel* the platform session to force it
///   released, and a liveness watchdog force-recycles any
///   session that produces no event at all (a live microphone
///   streams sound levels even in silence).
/// * **Silence is a pause, not a failure.** Speech-timeout /
///   no-match sessions while the owner thinks between plan
///   items restart indefinitely with capped backoff; they
///   never count toward the empty-session guard. Only
///   non-silence failures (network, server, client…) and
///   empty sessions before any words were heard can stop
///   dictation, honestly, with the typed fallback offered.
///
/// Failure honesty: transient errors restart like a pause.
/// Permanent errors (permission, unsupported language) stop
/// immediately. The page always offers the typed fallback.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'speech_service.dart';

enum VoiceDictationPhase {
  /// Not started yet (rationale / ready screen).
  idle,

  /// Asking permission / initialising the recognizer.
  starting,

  /// Listening (including the brief gaps between sessions).
  listening,

  /// Paused by the user; transcript kept, resume accumulates.
  paused,

  /// Stop pressed; collecting the final result.
  stopping,

  /// Stopped cleanly with a transcript to review.
  done,

  /// Microphone permission denied.
  permissionDenied,

  /// No recognizer on this device.
  unavailable,

  /// Recognition kept failing; typed fallback offered.
  error,
}

class VoiceDictationController extends ChangeNotifier {
  VoiceDictationController(
    this._service, {
    this.restartDelay = const Duration(milliseconds: 350),
    this.stopGrace = const Duration(milliseconds: 2600),
    this.sessionEndGrace = const Duration(milliseconds: 2600),
    this.finalRestartGrace = const Duration(milliseconds: 450),
    this.maxEmptySessions = 6,
    this.livenessTimeout = const Duration(seconds: 6),
  });

  final VoiceSpeechService _service;

  /// Pause before restarting a session (lets the recognizer
  /// release the microphone; instant restarts error as busy).
  final Duration restartDelay;

  /// Longest [stop] waits for the late final result. The plugin
  /// itself delivers the last partial as final after its own
  /// 2-second final timeout, so the wait must exceed that; it
  /// ends early the moment the final (or session end) lands.
  final Duration stopGrace;

  /// How long a [VoiceSessionEnding] may hang without a final /
  /// [VoiceSessionEnded] before the partial is rescued and the
  /// session restarted anyway (recognizer died silently).
  final Duration sessionEndGrace;

  /// After a final result, Android may not report session-end
  /// for seconds (its pause timer), leaving a dead microphone
  /// while the owner keeps listing. If no end/partial follows
  /// within this grace, restart the session ourselves.
  final Duration finalRestartGrace;

  /// Consecutive *failed* sessions (non-silence errors, or
  /// empty sessions before any words) before giving up
  /// honestly instead of restart-looping forever. Silence
  /// timeouts never count: thinking between plan items is a
  /// pause, not a failure.
  final int maxEmptySessions;

  /// Longest a live session may produce no recognizer event at
  /// all before it is presumed dead and force-recycled. A live
  /// microphone streams sound levels even in silence, so six
  /// eventless seconds means the session is gone (swallowed
  /// `done`, no-op restart) while the UI still says listening.
  final Duration livenessTimeout;

  VoiceDictationPhase _phase = VoiceDictationPhase.idle;
  VoiceDictationPhase get phase => _phase;

  final _committed = <String>[];
  String _partial = '';

  /// The partial most recently rescued into [_committed] without
  /// a final. A late final for the same session replaces it
  /// instead of duplicating the clause.
  String? _rescuedPartial;

  /// Everything heard so far: committed segments + live partial.
  String get transcript =>
      [..._committed, if (_partial.isNotEmpty) _partial].join(' ').trim();

  bool get hasTranscript => transcript.isNotEmpty;

  /// Settled words (final segments), for the live-typing view:
  /// committed text renders solid, [partialText] quieter.
  String get committedText => _committed.join(' ').trim();

  /// Words still being heard in the current session.
  String get partialText => _partial.trim();

  /// Recent microphone levels (oldest first) for the waveform.
  final List<double> levels = List.filled(28, 0);

  bool _userWantsListening = false;
  bool _sessionActive = false;
  bool _heardInSession = false;

  /// A partial arrived whose final has not: stop must wait for
  /// it. After a final/intermediate nothing is outstanding.
  bool _awaitingFinal = false;
  bool _restartPending = false;
  int _emptySessions = 0;
  int _silenceSessions = 0;
  StreamSubscription<VoiceSpeechEvent>? _subscription;
  Timer? _restartTimer;
  Timer? _endingWatchdog;
  Timer? _finalWatchdog;
  Timer? _livenessTimer;

  /// True while dictation wants to listen but no session is
  /// actually live (restart in flight). The page shows an
  /// honest «در حال اتصال…» instead of claiming to listen.
  bool get reconnecting =>
      _phase == VoiceDictationPhase.listening &&
      _userWantsListening &&
      (!_sessionActive || _restartPending);
  Completer<void>? _stopCompleter;
  bool _disposed = false;

  void _setPhase(VoiceDictationPhase phase) {
    _phase = phase;
    if (!_disposed) notifyListeners();
  }

  /// Starts continuous dictation. Safe to call again after an
  /// error/denied state (the retry button).
  Future<void> start() async {
    if (_phase == VoiceDictationPhase.listening ||
        _phase == VoiceDictationPhase.starting) {
      return;
    }
    _setPhase(VoiceDictationPhase.starting);
    final availability = await _service.initialize();
    if (_disposed) return;
    switch (availability) {
      case VoiceSpeechAvailability.permissionDenied:
        _setPhase(VoiceDictationPhase.permissionDenied);
        return;
      case VoiceSpeechAvailability.unavailable:
        _setPhase(VoiceDictationPhase.unavailable);
        return;
      case VoiceSpeechAvailability.ready:
        break;
    }
    _userWantsListening = true;
    _emptySessions = 0;
    _subscription ??= _service.events.listen(_onEvent);
    _setPhase(VoiceDictationPhase.listening);
    await _startSession();
  }

  Future<void> _startSession() async {
    _restartPending = false;
    if (!_userWantsListening || _disposed) return;
    _sessionActive = true;
    _heardInSession = false;
    _awaitingFinal = false;
    // _partial is not cleared here: a partial for the new
    // session may already have arrived before the restart
    // timer fired, and clearing it would drop those words.
    // Every session-end path commits or clears it explicitly.
    try {
      await _service.startListening();
    } catch (_) {
      _sessionActive = false;
      _scheduleRestart(empty: true);
      return;
    }
    _armLiveness();
    if (!_disposed) notifyListeners();
  }

  /// (Re)arms the dead-microphone watchdog. Every recognizer
  /// event proves the session is alive; a live microphone
  /// streams sound levels even in silence.
  void _armLiveness() {
    _livenessTimer?.cancel();
    if (!_userWantsListening || _disposed) return;
    _livenessTimer = Timer(livenessTimeout, () {
      if (!_userWantsListening ||
          _phase != VoiceDictationPhase.listening ||
          _restartPending) {
        return;
      }
      // No event at all for a whole liveness window: the
      // session died silently (swallowed done / no-op restart
      // into a busy recognizer). Release it forcibly and start
      // fresh — the owner must never have to toggle the mic.
      _forceRecycle();
    });
  }

  /// Cancels the platform session (forcing the recognizer
  /// released even if it still reports listening, which would
  /// make the next start a silent no-op) and restarts.
  void _forceRecycle({bool silence = true}) {
    _sessionActive = false;
    _commitPartial();
    unawaited(_service.cancelListening().catchError((_) {}));
    _scheduleRestart(empty: !_heardInSession, silence: silence);
  }

  // --- Overlap merge -------------------------------------------------
  //
  // Recognizer text is compared word by word with punctuation,
  // ZWNJ and digit-script differences ignored, because the same
  // clause comes back as «ساعت نه کلاس» in the partial and
  // «ساعت ۹ کلاس دارم.» in the final.

  static List<String> _words(String text) => text
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll(RegExp(r'[‌ـ]'), ' ')
      .split(RegExp(r'[\s،,؛;.:؟?!…\-–—«»"()]+'))
      .map((w) => w.trim())
      .where((w) => w.isNotEmpty)
      .map(_foldDigits)
      .toList();

  static String _foldDigits(String word) {
    final buffer = StringBuffer();
    for (final unit in word.codeUnits) {
      if (unit >= 0x06F0 && unit <= 0x06F9) {
        buffer.write(unit - 0x06F0);
      } else if (unit >= 0x0660 && unit <= 0x0669) {
        buffer.write(unit - 0x0660);
      } else {
        buffer.writeCharCode(unit);
      }
    }
    return buffer.toString();
  }

  static bool _isPrefix(List<String> prefix, List<String> words) {
    if (prefix.length > words.length) return false;
    for (var i = 0; i < prefix.length; i++) {
      if (prefix[i] != words[i]) return false;
    }
    return true;
  }

  /// Commits [text] as a finished segment, overlap-merging with
  /// what is already committed:
  ///
  /// * cumulative re-emission (new text starts with everything
  ///   committed, or with the last segment) replaces it;
  /// * a replay of already-committed words is dropped;
  /// * a late final for a rescued partial replaces that partial;
  /// * a suffix/prefix word overlap appends only the new tail.
  void _commit(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final words = _words(trimmed);
    if (words.isEmpty) return;

    if (_committed.isNotEmpty) {
      final allWords = _words(_committed.join(' '));
      if (_isPrefix(allWords, words)) {
        // Whole-transcript replay plus new tail: the new text
        // is the transcript now.
        _committed
          ..clear()
          ..add(trimmed);
        _rescuedPartial = null;
        return;
      }
      if (_isPrefix(words, allWords)) return; // pure replay
    }

    if (_rescuedPartial != null &&
        _committed.isNotEmpty &&
        _committed.last == _rescuedPartial) {
      // Late final correcting the rescued partial of the same
      // session: same opening words, or mostly the same words.
      final rescued = _words(_rescuedPartial!);
      final shared = words.toSet().intersection(rescued.toSet()).length;
      final sameOpening =
          words.isNotEmpty &&
          rescued.isNotEmpty &&
          words.first == rescued.first;
      if (sameOpening || shared * 2 >= rescued.length) {
        _committed[_committed.length - 1] = trimmed;
        _rescuedPartial = null;
        return;
      }
    }
    _rescuedPartial = null;

    if (_committed.isNotEmpty) {
      final lastWords = _words(_committed.last);
      if (_isPrefix(lastWords, words)) {
        _committed[_committed.length - 1] = trimmed;
        return;
      }
      if (_isPrefix(words, lastWords)) return;
      // Suffix of the committed tail repeated at the head of the
      // new segment: append only what is actually new.
      final maxOverlap = lastWords.length < words.length
          ? lastWords.length
          : words.length - 1;
      for (var overlap = maxOverlap; overlap >= 2; overlap--) {
        if (_isPrefix(
          words.sublist(0, overlap),
          lastWords.sublist(lastWords.length - overlap),
        )) {
          final tail = trimmed
              .split(RegExp(r'\s+'))
              .skip(overlap)
              .join(' ')
              .trim();
          if (tail.isNotEmpty) _committed.add(tail);
          return;
        }
      }
    }
    _committed.add(trimmed);
  }

  /// A session that ends without a final result (speech
  /// timeout, no-match, watchdog) still heard the live partial.
  /// Rescue it before restarting — otherwise the next session's
  /// partial replaces it and those words (and their day lock)
  /// silently vanish. A late final still replaces it via
  /// [_rescuedPartial].
  void _commitPartial() {
    if (_partial.isEmpty) return;
    final partial = _partial;
    _partial = '';
    _commit(partial);
    if (_committed.isNotEmpty && _committed.last == partial.trim()) {
      _rescuedPartial = _committed.last;
    }
  }

  /// Accepts a live partial. Partials are cumulative per
  /// session, but a revision can shrink the text and drop the
  /// day word that locked the current block; the longest
  /// related partial wins until the final settles it. A partial
  /// that repeats already-committed text (cumulative after an
  /// intermediate) is shown with the committed head stripped.
  void _acceptPartial(String text) {
    var incoming = text.trim();
    if (incoming.isEmpty) return;
    if (_committed.isNotEmpty) {
      final committedWords = _words(_committed.join(' '));
      final incomingWords = _words(incoming);
      if (_isPrefix(committedWords, incomingWords)) {
        incoming = incoming
            .split(RegExp(r'\s+'))
            .skip(committedWords.length)
            .join(' ')
            .trim();
        if (incoming.isEmpty) return;
      }
    }
    if (_partial.isNotEmpty) {
      final oldWords = _words(_partial);
      final newWords = _words(incoming);
      if (newWords.length < oldWords.length) {
        var common = 0;
        while (common < newWords.length &&
            common < oldWords.length &&
            newWords[common] == oldWords[common]) {
          common++;
        }
        // Related revision that shrank (day word dropped):
        // keep the longer hearing; the final will settle it.
        if (common * 2 >= newWords.length) return;
      }
    }
    _partial = incoming;
  }

  void _completeStopWait() {
    final completer = _stopCompleter;
    if (completer != null && !completer.isCompleted) completer.complete();
  }

  void _onEvent(VoiceSpeechEvent event) {
    // Stray results after pause/done must not mutate the settled
    // transcript the user is reading or editing.
    if ((_phase == VoiceDictationPhase.paused ||
            _phase == VoiceDictationPhase.done) &&
        event is! VoiceSoundLevel) {
      return;
    }
    // Any recognizer event proves the session is alive.
    if (_phase == VoiceDictationPhase.listening) _armLiveness();
    switch (event) {
      case VoicePartialResult(:final text):
        _finalWatchdog?.cancel();
        if (text.trim().isNotEmpty) {
          _heardInSession = true;
          _awaitingFinal = true;
        }
        _acceptPartial(text);
        if (!_disposed) notifyListeners();
      case VoiceIntermediateResult(:final text):
        _finalWatchdog?.cancel();
        _awaitingFinal = false;
        if (text.trim().isNotEmpty) {
          _heardInSession = true;
          _emptySessions = 0;
        }
        _partial = '';
        _commit(text);
        if (!_disposed) notifyListeners();
      case VoiceFinalResult(:final text):
        _awaitingFinal = false;
        _partial = '';
        _commit(text);
        if (text.trim().isNotEmpty) {
          _heardInSession = true;
          _emptySessions = 0;
        }
        _completeStopWait();
        if (_userWantsListening) {
          // Session-end may lag seconds behind the final on
          // Android (end-of-speech pause timer). Restarting
          // blindly into a recognizer that still reports
          // listening is a silent no-op and the later done is
          // swallowed — the dead-mic bug. Force-release the
          // platform session first, then restart.
          _finalWatchdog?.cancel();
          _finalWatchdog = Timer(finalRestartGrace, _forceRecycle);
        }
        if (!_disposed) notifyListeners();
      case VoiceSoundLevel(:final level):
        levels
          ..removeAt(0)
          ..add(level);
        if (_phase == VoiceDictationPhase.listening && !_disposed) {
          notifyListeners();
        }
      case VoiceSessionEnding():
        // Microphone off, final may still arrive. Do not commit
        // the partial or restart yet — that is what duplicated
        // clauses on device. The watchdog covers a recognizer
        // that never delivers the final/done pair.
        if (_userWantsListening) {
          _endingWatchdog?.cancel();
          _endingWatchdog = Timer(sessionEndGrace, _forceRecycle);
        }
      // Deliberately not completing a stop wait: on Android
      // this status precedes the final result, and the review
      // must parse the final, not the stale partial.
      case VoiceSessionEnded():
        _endingWatchdog?.cancel();
        _finalWatchdog?.cancel();
        _sessionActive = false;
        _commitPartial();
        _completeStopWait();
        if (_userWantsListening) {
          // An empty end after words were heard is a thinking
          // pause; before any words it counts toward the
          // dead-recognizer guard.
          _scheduleRestart(empty: !_heardInSession, silence: hasTranscript);
        }
      case VoiceSpeechError(:final code, :final isPermission):
        _endingWatchdog?.cancel();
        _finalWatchdog?.cancel();
        _sessionActive = false;
        _commitPartial();
        _completeStopWait();
        // Classify by code: Android marks every error permanent,
        // including the pause timeouts continuous dictation
        // restarts through.
        if (isPermission) {
          _userWantsListening = false;
          _restartTimer?.cancel();
          _restartPending = false;
          _setPhase(VoiceDictationPhase.permissionDenied);
        } else if (voiceErrorIsPermanent(code)) {
          _userWantsListening = false;
          _restartTimer?.cancel();
          _restartPending = false;
          _setPhase(VoiceDictationPhase.error);
        } else if (_userWantsListening) {
          // Speech timeout / no match is the owner thinking
          // between plan items — a pause, never a failure, and
          // it must auto-resume however long the pause lasts.
          // Busy means the recognizer is still releasing; retry
          // likewise. Other transient errors count toward the
          // dead-recognizer guard.
          final silence =
              code.contains('speech_timeout') ||
              code.contains('no_match') ||
              code.contains('busy');
          _scheduleRestart(empty: !_heardInSession, silence: silence);
        }
    }
  }

  void _scheduleRestart({required bool empty, bool silence = false}) {
    if (!_userWantsListening || _disposed || _restartPending) return;
    if (!empty) {
      _emptySessions = 0;
      _silenceSessions = 0;
    } else if (silence) {
      // Thinking pause: back off gently, never give up.
      _silenceSessions++;
    } else {
      _emptySessions++;
      if (_emptySessions > maxEmptySessions) {
        _userWantsListening = false;
        _livenessTimer?.cancel();
        _setPhase(VoiceDictationPhase.error);
        return;
      }
    }
    _restartPending = true;
    final backoff = silence
        ? _silenceSessions.clamp(1, 4)
        : empty
        ? _emptySessions.clamp(1, 4)
        : 1;
    _restartTimer?.cancel();
    _restartTimer = Timer(restartDelay * backoff, _startSession);
    if (!_disposed) notifyListeners();
  }

  /// The user pressed confirm («بررسی و چیدن»): end the
  /// session, collect the final result (it lands after the
  /// microphone-off status on Android), and settle in
  /// [VoiceDictationPhase.done]. Waits up to [stopGrace],
  /// ending early when the final lands, so the review parse
  /// never snapshots a stale partial. From [paused] there is
  /// nothing to collect — the transcript is already settled.
  Future<void> stop() async {
    if (_phase == VoiceDictationPhase.paused) {
      _setPhase(VoiceDictationPhase.done);
      return;
    }
    if (_phase != VoiceDictationPhase.listening) return;
    await _endSession();
    _setPhase(VoiceDictationPhase.done);
  }

  /// Pause dictation, keeping every heard word. The session is
  /// ended cleanly (late final collected, partial rescued) so
  /// [resume] accumulates onto exactly this transcript.
  Future<void> pause() async {
    if (_phase != VoiceDictationPhase.listening) return;
    await _endSession();
    _setPhase(VoiceDictationPhase.paused);
  }

  /// Resume after [pause]: new sessions append to the kept
  /// transcript through the same overlap-merge commit path.
  Future<void> resume() async {
    // Also from done: back-from-review («برگرد به متن») keeps
    // the transcript and may continue speaking onto it.
    if (_phase != VoiceDictationPhase.paused &&
        _phase != VoiceDictationPhase.done) {
      return;
    }
    _userWantsListening = true;
    _emptySessions = 0;
    _subscription ??= _service.events.listen(_onEvent);
    _setPhase(VoiceDictationPhase.listening);
    await _startSession();
  }

  /// Replace the transcript with the user's edited text (tap to
  /// fix a word before confirming). Only while not listening —
  /// live partials would fight the edit.
  void replaceTranscript(String text) {
    if (_phase == VoiceDictationPhase.listening ||
        _phase == VoiceDictationPhase.stopping) {
      return;
    }
    final trimmed = text.trim();
    _committed
      ..clear()
      ..addAll([if (trimmed.isNotEmpty) trimmed]);
    _partial = '';
    _rescuedPartial = null;
    if (!_disposed) notifyListeners();
  }

  /// Shared session teardown for stop/pause: collect the late
  /// final, rescue any unfinalised partial, microphone off.
  Future<void> _endSession() async {
    // Drain recognizer events already in flight before deciding
    // whether a final is outstanding.
    await Future<void>.delayed(Duration.zero);
    if (_phase != VoiceDictationPhase.listening) return;
    _userWantsListening = false;
    _restartTimer?.cancel();
    _restartPending = false;
    _endingWatchdog?.cancel();
    _finalWatchdog?.cancel();
    _livenessTimer?.cancel();
    _setPhase(VoiceDictationPhase.stopping);
    // Nothing heard in the current session (fresh restart after
    // a final): no late final is coming, do not make the owner
    // wait out the grace before review.
    if (_sessionActive && (_awaitingFinal || _partial.isNotEmpty)) {
      _stopCompleter = Completer<void>();
      try {
        await _service.stopListening();
      } catch (_) {
        // The transcript we already have is what matters.
      }
      await _stopCompleter!.future.timeout(stopGrace, onTimeout: () {});
      _stopCompleter = null;
    }
    // Any partial that never finalised is still the user's
    // words — keep it rather than dropping the tail.
    _commitPartial();
    _sessionActive = false;
  }

  /// Discards everything and returns to idle (leaving the page,
  /// or starting over). Nothing was ever saved.
  Future<void> cancel() async {
    _userWantsListening = false;
    _restartTimer?.cancel();
    _restartPending = false;
    _endingWatchdog?.cancel();
    _finalWatchdog?.cancel();
    _livenessTimer?.cancel();
    _completeStopWait();
    if (_sessionActive) {
      try {
        await _service.cancelListening();
      } catch (_) {}
    }
    _sessionActive = false;
    _committed.clear();
    _partial = '';
    _rescuedPartial = null;
    _setPhase(VoiceDictationPhase.idle);
  }

  @override
  void dispose() {
    _disposed = true;
    _userWantsListening = false;
    _restartTimer?.cancel();
    _endingWatchdog?.cancel();
    _finalWatchdog?.cancel();
    _livenessTimer?.cancel();
    _completeStopWait();
    _subscription?.cancel();
    if (_sessionActive) {
      // Fire-and-forget: the recognizer must not keep the mic.
      _service.cancelListening().catchError((_) {});
    }
    super.dispose();
  }
}
