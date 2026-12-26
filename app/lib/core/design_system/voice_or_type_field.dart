/// Unified voice-or-type input: one field where the owner can
/// type, dictate, or mix both — journal, tasks, planning,
/// nutrition, exercise and every other management surface use
/// this same component instead of growing their own mic logic.
///
/// Behaviour contract:
///
/// * Typing is always available. The mic is an addition, never
///   a gate: permission denied / no recognizer / recognition
///   failure show a localized message and the field keeps
///   working exactly as a plain [TextField].
/// * Tap the mic to dictate (permission is asked by the
///   dictation controller's start, recognition locale follows
///   the app language). While listening the mic becomes a
///   pulsing red stop button and the live partial transcript
///   is appended into the field as ordinary editable text,
///   preserving whatever was already typed.
/// * Tap stop and the final transcript stays in the field,
///   fully editable. Nothing is auto-saved or auto-submitted —
///   saving is always the caller's explicit action, after the
///   owner has read and fixed the transcript. No transcription
///   is ever faked: text appears only from real recognizer
///   events delivered by [VoiceDictationController].
/// * Dictating again appends a fresh session after the current
///   text (space-separated, or a new line after a finished
///   sentence in a multiline field); it never re-appends the
///   previous session's words.
/// * Only one field dictates at a time: starting dictation in
///   one field cancels any other field's session (its heard
///   words stay in its field), because every field shares the
///   one app-wide speech service.
/// * Disposing the field cancels dictation and releases the
///   microphone. The [TextEditingController] stays the
///   caller's to dispose.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/voice_plan/speech_service.dart';
import '../../features/voice_plan/voice_dictation_controller.dart';
import '../l10n/app_locale.dart';
import '../l10n/strings_voice_type.dart';

class VoiceOrTypeField extends ConsumerStatefulWidget {
  const VoiceOrTypeField({
    super.key,
    required this.controller,
    this.decoration,
    this.minLines,
    this.maxLines = 1,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.autofocus = false,
    this.enabled = true,
    this.appendWithSpace = true,
    // Optional pass-throughs for surfaces with an established
    // field geometry (quick-add's fixed-height bar, the task
    // editor's token type style). The core API above is the
    // contract other surfaces code against.
    this.focusNode,
    this.style,
    this.expands = false,
    this.textAlignVertical,
  });

  final TextEditingController controller;

  /// Caller decoration (label, hint, borders…). The mic button
  /// is installed as its `suffixIcon`, replacing any suffix
  /// icon the caller set. Null = a plain field with the
  /// localized voice-or-type hint.
  final InputDecoration? decoration;
  final int? minLines;

  /// 1 for single-line fields; more (or null with [expands])
  /// for journal/notes composers.
  final int? maxLines;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  /// Called for typing and for every transcript update applied
  /// to the field, so live previews (quick-add parsing) track
  /// dictation exactly as they track keystrokes.
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final bool enabled;

  /// Separate dictated text from pre-existing typed text with a
  /// space (or a newline after a finished sentence in a
  /// multiline field). False appends verbatim.
  final bool appendWithSpace;

  final FocusNode? focusNode;
  final TextStyle? style;
  final bool expands;
  final TextAlignVertical? textAlignVertical;

  @override
  ConsumerState<VoiceOrTypeField> createState() => _VoiceOrTypeFieldState();
}

class _VoiceOrTypeFieldState extends ConsumerState<VoiceOrTypeField>
    with SingleTickerProviderStateMixin {
  /// The one field currently dictating, if any (see library doc).
  static _VoiceOrTypeFieldState? _activeDictation;

  VoiceDictationController? _dictation;

  /// Field text as it was when this dictation session started;
  /// the transcript is appended after it, never over it.
  String _baseText = '';

  /// Separator between [_baseText] and the transcript.
  String _separator = '';

  /// Failure phase already reported for this session, so one
  /// failure shows one message, not one per controller notify.
  VoiceDictationPhase? _reportedFailure;

  // Created eagerly in initState: a lazy field would first be
  // touched by dispose() on surfaces where the mic was never
  // tapped, and creating a ticker while unmounting crashes.
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  VoiceDictationPhase get _phase =>
      _dictation?.phase ?? VoiceDictationPhase.idle;

  bool get _listening =>
      _phase == VoiceDictationPhase.listening ||
      _phase == VoiceDictationPhase.starting ||
      _phase == VoiceDictationPhase.stopping;

  @override
  void didUpdateWidget(VoiceOrTypeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _listening) {
      unawaited(_cancelDictation());
    }
  }

  @override
  void dispose() {
    if (identical(_activeDictation, this)) _activeDictation = null;
    final dictation = _dictation;
    _dictation = null;
    if (dictation != null) {
      dictation.removeListener(_onDictationChanged);
      // Cancel on dispose: the recognizer must not keep the mic
      // (or keep writing into a dead field) after the surface
      // is gone. Fire-and-forget; dispose() also force-cancels
      // a live platform session.
      unawaited(dictation.cancel().whenComplete(dictation.dispose));
    }
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _toggleMic() async {
    if (!widget.enabled) return;
    switch (_phase) {
      case VoiceDictationPhase.listening:
        // Collect the late final; the transcript stays in the
        // field, editable, nothing submitted.
        await _dictation?.stop();
      case VoiceDictationPhase.starting:
      case VoiceDictationPhase.stopping:
        await _cancelDictation();
      case VoiceDictationPhase.idle:
      case VoiceDictationPhase.paused:
      case VoiceDictationPhase.done:
      case VoiceDictationPhase.permissionDenied:
      case VoiceDictationPhase.unavailable:
      case VoiceDictationPhase.error:
        await _startDictation();
    }
  }

  Future<void> _startDictation() async {
    // One microphone, one field: end any other field's session
    // first (awaited, so its platform cancel cannot land after
    // our start and kill the new session).
    final other = _activeDictation;
    if (other != null && !identical(other, this)) {
      await other._cancelDictation();
    }
    if (!mounted) return;

    // A fresh controller per session: its transcript is only
    // this session's words, appended after the current text.
    // Reusing one would re-append earlier sessions.
    final previous = _dictation;
    if (previous != null) {
      previous.removeListener(_onDictationChanged);
      previous.dispose();
    }
    _baseText = widget.controller.text;
    _separator = _separatorFor(_baseText);
    _reportedFailure = null;
    final dictation = VoiceDictationController(
      ref.read(voiceSpeechServiceProvider),
    );
    _dictation = dictation;
    _activeDictation = this;
    dictation.addListener(_onDictationChanged);
    await dictation.start();
  }

  Future<void> _cancelDictation() async {
    final dictation = _dictation;
    if (dictation == null) return;
    // Heard words already written into the field stay there;
    // cancel only ends the session, it does not erase text.
    await dictation.cancel();
    if (identical(_activeDictation, this)) _activeDictation = null;
  }

  String _separatorFor(String base) {
    if (!widget.appendWithSpace || base.isEmpty) return '';
    if (base.endsWith(' ') || base.endsWith('\n')) return '';
    final multiline = widget.maxLines == null || widget.maxLines! > 1;
    if (multiline && RegExp(r'[.!?…؟۔]$').hasMatch(base)) return '\n';
    return ' ';
  }

  void _onDictationChanged() {
    if (!mounted) return;
    final dictation = _dictation;
    if (dictation == null) return;

    // Live partial (and the settled final) into the field as
    // editable text after the preserved base.
    final transcript = dictation.transcript;
    if (transcript.isNotEmpty) {
      final composed = '$_baseText$_separator$transcript';
      if (composed != widget.controller.text) {
        widget.controller.value = TextEditingValue(
          text: composed,
          selection: TextSelection.collapsed(offset: composed.length),
        );
        widget.onChanged?.call(composed);
      }
    }

    final phase = dictation.phase;
    if (phase == VoiceDictationPhase.permissionDenied ||
        phase == VoiceDictationPhase.unavailable ||
        phase == VoiceDictationPhase.error) {
      if (identical(_activeDictation, this)) _activeDictation = null;
      if (_reportedFailure != phase) {
        _reportedFailure = phase;
        _showFailure(phase);
      }
    }
    if (phase == VoiceDictationPhase.done &&
        identical(_activeDictation, this)) {
      _activeDictation = null;
    }

    _syncPulse();
    setState(() {});
  }

  void _showFailure(VoiceDictationPhase phase) {
    final strings = ref.read(appStringsProvider);
    final message = switch (phase) {
      VoiceDictationPhase.permissionDenied => strings.vtPermissionDenied,
      VoiceDictationPhase.unavailable => strings.vtUnavailable,
      _ => strings.vtError,
    };
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _syncPulse() {
    final shouldPulse =
        _phase == VoiceDictationPhase.listening &&
        !MediaQuery.disableAnimationsOf(context);
    if (shouldPulse && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!shouldPulse && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final listening = _listening;
    final errorColor = Theme.of(context).colorScheme.error;

    final micButton = Semantics(
      button: true,
      label: listening ? strings.vtStop : strings.vtSpeak,
      child: IconButton(
        tooltip: listening ? strings.vtStop : strings.vtSpeak,
        onPressed: widget.enabled ? _toggleMic : null,
        icon: listening
            ? ScaleTransition(
                scale: Tween<double>(begin: 1, end: 1.18).animate(
                  CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                ),
                child: Icon(Icons.stop_circle_rounded, color: errorColor),
              )
            : const Icon(Icons.mic_none_rounded),
      ),
    );

    final decoration =
        (widget.decoration ?? InputDecoration(hintText: strings.vtHint))
            .copyWith(suffixIcon: micButton);

    return TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      decoration: decoration,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      onChanged: widget.onChanged,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      expands: widget.expands,
      style: widget.style,
      textAlignVertical: widget.textAlignVertical,
    );
  }
}
