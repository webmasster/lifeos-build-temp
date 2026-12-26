/// Voice planning page («برنامه‌ریزی با صدا»).
///
/// One page, four phases:
/// * **rationale** — what to say, an example, and the honest
///   privacy copy, before the microphone permission is asked.
///   Returning users with permission already granted skip
///   straight to listening (tap button, speak).
/// * **listening** — chat-dictation model (owner order): words
///   type live on screen as spoken, nothing is arranged yet.
///   Pause/resume, tap the text to fix a word, then the big
///   «بررسی و چیدن» confirm parses and arranges the plan.
/// * **typing** — the always-available fallback: type or paste
///   the same free-form plan when there is no recognizer, the
///   permission was denied, or the user just prefers it.
/// * **review** — the arranged plan, still fully editable:
///   title/day/time per item, delete, add an item manually, or
///   go back to the transcript, fix words and re-arrange.
///   Only «ثبت همه» commits (one DB transaction, Undo-all).
///
/// v6 Iconly style throughout: big borderless cards, black pill
/// CTAs at 56dp, generous spacing, no hairline above any element
/// (owner rule), localized copy from the voice/assistant
/// string table (Persian «تو» in fa).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_voice_assistant.dart';
import '../../core/theme/garden_effects.dart';
import '../../core/theme/garden_tokens.dart';
import '../tasks/quick_add_parser.dart' show QuickAddRecurrenceKind;
import '../tasks/tasks_controller.dart';
import 'speech_service.dart';
import 'voice_dictation_controller.dart';
import 'voice_plan_parser.dart';

/// Debug-only seeded entry (screenshots): opens the page in a
/// phase with a sample transcript. Only reachable through the
/// kDebugMode-gated query parameter in the entry button; the
/// release path never seeds anything.
enum VoicePlanSeedPhase { listening, review }

enum _Phase { rationale, listening, typing, review }

class VoicePlanPage extends ConsumerStatefulWidget {
  const VoicePlanPage({
    super.key,
    this.now,
    this.seedTranscript,
    this.seedPhase,
  });

  /// Injectable clock for tests.
  final DateTime? now;

  /// Debug screenshot seed; null in the real flow.
  final String? seedTranscript;
  final VoicePlanSeedPhase? seedPhase;

  @override
  ConsumerState<VoicePlanPage> createState() => _VoicePlanPageState();
}

class _VoicePlanPageState extends ConsumerState<VoicePlanPage> {
  static const _rationaleSeenKey = 'voice_plan_rationale_seen';

  late final VoiceDictationController _dictation;
  _Phase _phase = _Phase.rationale;
  List<VoicePlanItem> _items = const [];
  final _titleControllers = <int, TextEditingController>{};
  final _typeController = TextEditingController();
  final _transcriptController = TextEditingController();
  final _scrollController = ScrollController();
  bool _saving = false;
  bool _showEmpty = false;

  /// Hologram working overlay after «بررسی و چیدن»: the
  /// the arranging overlay shows the parsed plan
  /// and orbiting task chips, then presents the review.
  bool _showHologram = false;
  Timer? _hologramTimer;

  /// Transcript is being edited by hand (dictation paused).
  bool _editingText = false;
  String _lastScrolledTranscript = '';

  /// Raw accumulated transcript behind the review items, shown
  /// collapsed («متن شنیده‌شده») so a wrong day-lock can be
  /// diagnosed from exactly what the recognizer delivered.
  String _reviewTranscript = '';
  bool _showHeardText = false;

  DateTime get _now => widget.now ?? DateTime.now();

  AppStrings get _s => ref.read(appStringsProvider);

  @override
  void initState() {
    super.initState();
    _dictation = VoiceDictationController(ref.read(voiceSpeechServiceProvider));
    _dictation.addListener(_onDictationChanged);
    final seed = widget.seedTranscript;
    if (seed != null) {
      if (widget.seedPhase == VoicePlanSeedPhase.review) {
        _items = VoicePlanParser.parse(seed, now: _now).items;
        _reviewTranscript = seed;
        _phase = _Phase.review;
        _syncTitleControllers();
      } else {
        _phase = _Phase.listening;
      }
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Compile the parse grammar while the rationale shows, so
      // live items keep up with the voice from the first words.
      Future<void>(() => VoicePlanParser.warmUp(_now));
      _maybeAutoStart();
    });
  }

  @override
  void dispose() {
    _hologramTimer?.cancel();
    _dictation.removeListener(_onDictationChanged);
    _dictation.dispose();
    for (final controller in _titleControllers.values) {
      controller.dispose();
    }
    _typeController.dispose();
    _transcriptController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onDictationChanged() {
    if (!mounted) return;
    setState(() {});
    // Chat-dictation feel: keep the newest typed words in view.
    final transcript = _dictation.transcript;
    if (_phase == _Phase.listening && transcript != _lastScrolledTranscript) {
      _lastScrolledTranscript = transcript;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  /// Returning user, permission already granted, rationale seen:
  /// tap → speak, no intermediate screen.
  Future<void> _maybeAutoStart() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool(_rationaleSeenKey) ?? false;
    if (!seen || !mounted) return;
    final permitted = await ref
        .read(voiceSpeechServiceProvider)
        .hasPermission();
    if (!permitted || !mounted) return;
    setState(() => _phase = _Phase.listening);
    await _dictation.start();
  }

  Future<void> _startListening() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rationaleSeenKey, true);
    if (!mounted) return;
    setState(() {
      _phase = _Phase.listening;
      _showEmpty = false;
    });
    await _dictation.start();
  }

  /// «بررسی و چیدن»: only now is the typed transcript parsed
  /// and arranged (day-lock rules), then shown editable in
  /// review. Nothing is saved here.
  Future<void> _confirmAndArrange() async {
    final String text;
    if (_editingText) {
      text = _transcriptController.text.trim();
      _dictation.replaceTranscript(text);
    } else if (widget.seedTranscript != null) {
      text = widget.seedTranscript!;
    } else {
      await _dictation.stop();
      if (!mounted) return;
      text = _dictation.transcript;
    }
    final result = VoicePlanParser.parse(text, now: _now);
    if (result.items.isEmpty) {
      setState(() => _showEmpty = true);
      return;
    }
    // Re-arranging after «بیشتر می‌گم» / back-to-text: keep the
    // user's manual title/day/time edits on the items that were
    // already there (same position), new spoken items append.
    // Only for append-only growth («بیشتر می‌گم»): an edited
    // transcript must re-arrange freely, corrections included.
    final appendOnly =
        _reviewTranscript.isNotEmpty && text.startsWith(_reviewTranscript);
    final previous = appendOnly
        ? _items.where((item) => item.sourceText.isNotEmpty).toList()
        : const <VoicePlanItem>[];
    // Manually added items survive speaking more: they are not
    // in the transcript, so re-append them after the re-parse.
    final manual = appendOnly
        ? _items
              .where(
                (item) =>
                    item.sourceText.isEmpty && item.title.trim().isNotEmpty,
              )
              .toList()
        : const <VoicePlanItem>[];
    for (var i = 0; i < result.items.length && i < previous.length; i++) {
      final fresh = result.items[i];
      final old = previous[i];
      if (old.title.trim().isNotEmpty && old.title != fresh.title) {
        fresh.title = old.title;
      }
      fresh.day = old.day;
      fresh.hour = old.hour;
      fresh.minute = old.minute;
    }
    var nextId = result.items.isEmpty
        ? 0
        : result.items.map((item) => item.id).reduce(math.max) + 1;
    final arranged = [
      ...result.items,
      for (final item in manual)
        VoicePlanItem(
          id: nextId++,
          title: item.title,
          day: item.day,
          hour: item.hour,
          minute: item.minute,
          durationMinutes: item.durationMinutes,
        ),
    ];
    setState(() {
      _items = arranged;
      _reviewTranscript = text;
      _showHeardText = false;
      _editingText = false;
      _phase = _Phase.review;
      _showEmpty = false;
    });
    _syncTitleControllers();
    _presentWithHologram();
  }

  /// Arranging overlay over the
  /// freshly arranged plan, then presenting it. The parse is
  /// already done (chips are the real parsed titles); this is
  /// the arranging moment made visible, never fake progress
  /// gating real work. Reduce-motion shortens it to a beat.
  void _presentWithHologram() {
    final reduce = GardenEffects.of(context).reduceMotion;
    setState(() => _showHologram = true);
    _hologramTimer?.cancel();
    _hologramTimer = Timer(Duration(milliseconds: reduce ? 450 : 1700), () {
      if (mounted) setState(() => _showHologram = false);
    });
  }

  Future<void> _pauseToggle() async {
    if (_dictation.phase == VoiceDictationPhase.listening) {
      await _dictation.pause();
    } else {
      if (_editingText) {
        _dictation.replaceTranscript(_transcriptController.text);
        setState(() => _editingText = false);
      }
      await _dictation.resume();
    }
    if (mounted) setState(() {});
  }

  /// Tap the transcript (or «ویرایش متن»): pause and fix a word
  /// by hand before confirming.
  Future<void> _beginEditText() async {
    if (_dictation.phase == VoiceDictationPhase.listening) {
      await _dictation.pause();
    }
    if (!mounted) return;
    _transcriptController.text = widget.seedTranscript ?? _dictation.transcript;
    _transcriptController.selection = TextSelection.collapsed(
      offset: _transcriptController.text.length,
    );
    setState(() {
      _editingText = true;
      _showEmpty = false;
    });
  }

  /// From review back to the words: fix the transcript and
  /// re-arrange with «بررسی و چیدن». Items are rebuilt from the
  /// corrected text; nothing was saved yet.
  void _backToText() {
    _transcriptController.text = _reviewTranscript;
    _transcriptController.selection = TextSelection.collapsed(
      offset: _transcriptController.text.length,
    );
    setState(() {
      _phase = _Phase.listening;
      _editingText = true;
      _showEmpty = false;
    });
  }

  /// Speak more from review: dictation resumes appending to the
  /// same transcript; confirming re-arranges the whole plan, so
  /// existing items and their day-lock survive. Manual title /
  /// day / time edits are carried over positionally.
  Future<void> _speakMore() async {
    _dictation.replaceTranscript(_reviewTranscript);
    setState(() {
      _phase = _Phase.listening;
      _editingText = false;
      _showEmpty = false;
    });
    await _dictation.resume();
    if (mounted) setState(() {});
  }

  /// Manual item in review: same day as the last item (or
  /// today), all-day, empty title to type. Save stays blocked
  /// until it has a title.
  void _addItem() {
    final nextId = _items.isEmpty
        ? 0
        : _items.map((item) => item.id).reduce(math.max) + 1;
    final day = _items.isEmpty
        ? DateTime(_now.year, _now.month, _now.day)
        : _items.last.day;
    final item = VoicePlanItem(id: nextId, title: '', day: day);
    setState(() => _items = [..._items, item]);
    _titleControllers[nextId] = TextEditingController();
  }

  void _parseTyped() {
    final result = VoicePlanParser.parse(_typeController.text, now: _now);
    if (result.items.isEmpty) {
      setState(() => _showEmpty = true);
      return;
    }
    setState(() {
      _items = result.items;
      _reviewTranscript = _typeController.text.trim();
      _showHeardText = false;
      _phase = _Phase.review;
      _showEmpty = false;
    });
    _syncTitleControllers();
    _presentWithHologram();
  }

  void _syncTitleControllers() {
    // Item ids restart at 0 on every parse; reusing controllers
    // by id showed the previous dictation's titles. Rebuild.
    for (final controller in _titleControllers.values) {
      controller.dispose();
    }
    _titleControllers.clear();
    for (final item in _items) {
      _titleControllers[item.id] = TextEditingController(text: item.title);
    }
  }

  Future<void> _again() async {
    await _dictation.cancel();
    if (!mounted) return;
    setState(() {
      _items = const [];
      _showEmpty = false;
      _editingText = false;
      _phase = _Phase.listening;
    });
    await _dictation.start();
  }

  Future<void> _close() async {
    await _dictation.cancel();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;
    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(context),
            Expanded(
              child: Stack(
                children: [
                  switch (_phase) {
                    _Phase.rationale => _rationaleBody(context),
                    _Phase.listening => _listeningBody(context),
                    _Phase.typing => _typingBody(context),
                    _Phase.review => _reviewBody(context),
                  },
                  if (_showHologram) _hologramOverlay(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Arranging overlay (Phase 2: plain text + task chips;
  /// the visual character hologram was removed).
  Widget _hologramOverlay(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Positioned.fill(
      // Visual moment only: never blocks the plan underneath.
      child: IgnorePointer(
        child: Semantics(
          label: _s.vaArranging,
          child: Container(
            color: tokens.background.withValues(alpha: 0.94),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GardenIcon(
                  GardenIcons.autoAwesomeOutlined,
                  color: v6.onCard,
                  size: 72,
                ),
                const SizedBox(height: GardenSpace.s20),
                Text(
                  '${_s.vaArranging}…',
                  style: tokens.titleStyle(color: v6.onCard),
                ),
                const SizedBox(height: GardenSpace.s16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: GardenSpace.s8,
                  runSpacing: GardenSpace.s8,
                  children: [
                    for (final item in _items.take(6))
                      if (item.title.trim().isNotEmpty)
                        Chip(label: Text(item.title.trim())),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        GardenSpace.page,
        GardenSpace.s16,
        GardenSpace.page,
        GardenSpace.s8,
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: _s.vaBack,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: _close,
                borderRadius: BorderRadius.circular(
                  GardenV6Tokens.radiusCapsule,
                ),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: v6.tileGround,
                    shape: BoxShape.circle,
                  ),
                  child: GardenIcon(
                    GardenIcons.closeRounded,
                    size: GardenIcon.medium,
                    color: v6.onCard,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: GardenSpace.s16),
          Expanded(
            child: Text(
              _phase == _Phase.review ? _s.vaReviewTitle : _s.vaVoicePlanTitle,
              // Pinar bold, not the Leila display face: a working
              // page header must stay crisp and commercial.
              style: tokens
                  .titleStyle(color: v6.onCard)
                  .copyWith(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  // --- Rationale -------------------------------------------------------

  Widget _rationaleBody(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              GardenSpace.page,
              GardenSpace.s16,
              GardenSpace.page,
              GardenSpace.s24,
            ),
            children: [
              BigCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MicOrb(active: false, level: 0),
                    const SizedBox(height: GardenSpace.s24),
                    Text(
                      _s.vaRationaleTitle,
                      style: tokens.titleStyle(color: v6.onCard),
                    ),
                    const SizedBox(height: GardenSpace.s12),
                    Text(
                      _s.vaRationaleBody,
                      style: tokens.bodyStyle(color: v6.quietText),
                    ),
                    const SizedBox(height: GardenSpace.s20),
                    Text(
                      _s.vaPrivacy,
                      style: tokens.bodySmallStyle(color: v6.faintText),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            GardenSpace.page,
            GardenSpace.s8,
            GardenSpace.page,
            GardenSpace.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BlackPillButton(
                label: _s.vaStart,
                icon: GardenIcons.micOutlined,
                height: 56,
                onPressed: _startListening,
              ),
              const SizedBox(height: GardenSpace.s12),
              _GhostPillButton(
                label: _s.vaTypeInstead,
                onPressed: () => setState(() {
                  _phase = _Phase.typing;
                  _showEmpty = false;
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- Listening ---------------------------------------------------------

  Widget _listeningBody(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final phase = _dictation.phase;
    final blocked =
        phase == VoiceDictationPhase.permissionDenied ||
        phase == VoiceDictationPhase.unavailable ||
        phase == VoiceDictationPhase.error;
    final transcript = widget.seedTranscript ?? _dictation.transcript;
    // Debug seed renders the true listening state for screenshots.
    final seededListening = widget.seedPhase == VoicePlanSeedPhase.listening;
    final isListening =
        phase == VoiceDictationPhase.listening || seededListening;
    final isPaused = phase == VoiceDictationPhase.paused || _editingText;
    final hasText = _editingText
        ? _transcriptController.text.trim().isNotEmpty
        : transcript.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(
              GardenSpace.page,
              GardenSpace.s16,
              GardenSpace.page,
              GardenSpace.s24,
            ),
            children: [
              if (blocked)
                _blockedCard(context, phase)
              else ...[
                // Listening orb pulses with the live voice level,
                // synced with the typing transcript. (Phase 2:
                // no visual character beside it.)
                Center(
                  child: _MicOrb(
                    active: isListening,
                    level: seededListening ? 6 : _dictation.levels.last,
                  ),
                ),
                const SizedBox(height: GardenSpace.s16),
                _Waveform(
                  levels: seededListening
                      ? const [
                          1, 3, 5, 2, 6, 8, 4, 7, 9, 5, 3, 6, 8, 4, //
                          2, 5, 7, 9, 6, 3, 5, 8, 4, 6, 2, 4, 3, 1,
                        ].map((e) => e.toDouble()).toList()
                      : _dictation.levels,
                  active: isListening,
                ),
                const SizedBox(height: GardenSpace.s16),
                Text(
                  isPaused && !isListening
                      ? _s.vaPaused
                      : _dictation.reconnecting
                      ? _s.vaReconnecting
                      : _s.vaListening,
                  textAlign: TextAlign.center,
                  style: tokens.titleStyle(color: v6.onCard),
                ),
                const SizedBox(height: GardenSpace.s8),
                Text(
                  isPaused && !isListening
                      ? _s.vaPausedHint
                      : _s.vaListeningHint,
                  textAlign: TextAlign.center,
                  style: tokens.bodySmallStyle(color: v6.quietText),
                ),
              ],
              const SizedBox(height: GardenSpace.s24),
              // The transcript is the hero: words type live here,
              // like dictating a chat message. Nothing is arranged
              // until «بررسی و چیدن» — no jumping item cards.
              _TranscriptCard(
                strings: _s,
                committed: seededListening
                    ? transcript
                    : _dictation.committedText,
                partial: seededListening ? '' : _dictation.partialText,
                editing: _editingText,
                controller: _transcriptController,
                listening: isListening,
                onTap: blocked ? null : _beginEditText,
                onChanged: (_) => setState(() {}),
              ),
              if (!blocked && !_editingText && transcript.isNotEmpty) ...[
                const SizedBox(height: GardenSpace.s12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: _beginEditText,
                    icon: GardenIcon(
                      GardenIcons.editOutlined,
                      size: GardenIcon.small,
                      color: v6.quietText,
                    ),
                    label: Text(
                      _s.vaEditText,
                      style: tokens.bodySmallStyle(color: v6.quietText),
                    ),
                  ),
                ),
              ],
              if (_showEmpty) ...[
                const SizedBox(height: GardenSpace.s16),
                Text(
                  _s.vaEmpty,
                  style: tokens.bodyStyle(color: tokens.warningText),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            GardenSpace.page,
            GardenSpace.s8,
            GardenSpace.page,
            GardenSpace.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!blocked) ...[
                BlackPillButton(
                  label: _s.vaReviewArrange,
                  icon: GardenIcons.checkRounded,
                  height: 56,
                  loading: phase == VoiceDictationPhase.stopping,
                  onPressed: hasText ? _confirmAndArrange : null,
                ),
                const SizedBox(height: GardenSpace.s12),
                Row(
                  children: [
                    Expanded(
                      child: _GhostPillButton(
                        label: isListening ? _s.vaPause : _s.vaResume,
                        onPressed: _pauseToggle,
                      ),
                    ),
                    const SizedBox(width: GardenSpace.s12),
                    Expanded(
                      child: _GhostPillButton(
                        label: _s.vaTypeInstead,
                        onPressed: () async {
                          // Capture before cancel: cancel clears the
                          // transcript, and the heard words are the
                          // whole point of the typed fallback.
                          final heard = _editingText
                              ? _transcriptController.text
                              : _dictation.transcript;
                          await _dictation.cancel();
                          if (!mounted) return;
                          if (heard.isNotEmpty) {
                            _typeController.text = heard;
                          }
                          setState(() {
                            _phase = _Phase.typing;
                            _editingText = false;
                            _showEmpty = false;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ] else
                _GhostPillButton(
                  label: _s.vaTypeInstead,
                  onPressed: () => setState(() {
                    _phase = _Phase.typing;
                    _showEmpty = false;
                  }),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _blockedCard(BuildContext context, VoiceDictationPhase phase) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final (title, body) = switch (phase) {
      VoiceDictationPhase.permissionDenied => (
        _s.vaPermissionTitle,
        _s.vaPermissionBody,
      ),
      VoiceDictationPhase.unavailable => (
        _s.vaUnavailableTitle,
        _s.vaUnavailableBody,
      ),
      _ => (_s.vaErrorTitle, _s.vaErrorBody),
    };
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenIcon(
            GardenIcons.micOutlined,
            size: GardenIcon.large,
            color: tokens.warningText,
          ),
          const SizedBox(height: GardenSpace.s16),
          Text(title, style: tokens.titleStyle(color: v6.onCard)),
          const SizedBox(height: GardenSpace.s12),
          Text(body, style: tokens.bodyStyle(color: v6.quietText)),
          if (phase != VoiceDictationPhase.unavailable) ...[
            const SizedBox(height: GardenSpace.s20),
            BlackPillButton(
              label: _s.vaRetry,
              height: 56,
              onPressed: _startListening,
            ),
          ],
        ],
      ),
    );
  }

  // --- Typing fallback ---------------------------------------------------

  Widget _typingBody(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              GardenSpace.page,
              GardenSpace.s16,
              GardenSpace.page,
              GardenSpace.s24,
            ),
            children: [
              Text(_s.vaTypeTitle, style: tokens.titleStyle(color: v6.onCard)),
              const SizedBox(height: GardenSpace.s16),
              TextField(
                controller: _typeController,
                minLines: 5,
                maxLines: 10,
                autofocus: true,
                style: tokens.bodyStyle(color: v6.onCard),
                decoration: InputDecoration(
                  hintText: _s.vaTypeHint,
                  hintStyle: v6.quietLabelStyle(tokens),
                  filled: true,
                  fillColor: v6.tileGround,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      GardenV6Tokens.radiusTile,
                    ),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      GardenV6Tokens.radiusTile,
                    ),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      GardenV6Tokens.radiusTile,
                    ),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(GardenSpace.s20),
                ),
              ),
              if (_showEmpty) ...[
                const SizedBox(height: GardenSpace.s16),
                Text(
                  _s.vaEmpty,
                  style: tokens.bodyStyle(color: tokens.warningText),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            GardenSpace.page,
            GardenSpace.s8,
            GardenSpace.page,
            GardenSpace.s24,
          ),
          child: BlackPillButton(
            label: _s.vaTypeSubmit,
            height: 56,
            onPressed: _parseTyped,
          ),
        ),
      ],
    );
  }

  // --- Review --------------------------------------------------------------

  Set<int> get _overlapping {
    final existing =
        ref.watch(tasksControllerProvider).valueOrNull?.tasks ?? const [];
    return VoicePlanParser.overlappingIds(
      _items,
      existing: [
        for (final task in existing)
          if (!task.completed && task.dueAt != null)
            VoiceBusyInterval(
              day: DateTime(
                task.dueAt!.year,
                task.dueAt!.month,
                task.dueAt!.day,
              ),
              startMinute: task.dueAt!.hour * 60 + task.dueAt!.minute,
              endMinute:
                  task.dueAt!.hour * 60 +
                  task.dueAt!.minute +
                  (task.estimatedMinutes ?? 30),
              title: task.title,
            ),
      ],
    );
  }

  bool get _canSave =>
      !_saving &&
      _items.isNotEmpty &&
      _items.every((item) => item.title.trim().isNotEmpty);

  Future<void> _saveAll() async {
    if (!_canSave) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final controller = ref.read(tasksControllerProvider.notifier);
    try {
      final created = await controller.createTasksBatch([
        for (final item in _items)
          (
            title: item.title.trim(),
            notes: item.notes,
            dueAt: item.dueAt,
            priority: item.priority,
            estimatedMinutes: item.durationMinutes,
          ),
      ]);
      if (!mounted) return;
      navigator.pop();
      showGardenUndoSnackBarOnMessenger(
        messenger,
        message: _s.vaSaved,
        onUndo: () => controller.deleteTasksBatch(created),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(_s.vaSaveError)));
    }
  }

  Widget _reviewBody(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final overlapping = _overlapping;
    final result = VoicePlanResult(items: _items, transcript: '');
    final hasRecurrence = _items.any((item) => item.recurrence != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              GardenSpace.page,
              GardenSpace.s16,
              GardenSpace.page,
              GardenSpace.s24,
            ),
            children: [
              Text(
                _s.vaReviewHint,
                style: tokens.bodyStyle(color: v6.quietText),
              ),
              const SizedBox(height: GardenSpace.s24),
              if (_items.isEmpty)
                BigCard(
                  child: Text(
                    _s.vaEmpty,
                    style: tokens.bodyStyle(color: v6.quietText),
                  ),
                )
              else
                for (final entry in result.byDay.entries) ...[
                  _DayHeader(day: entry.key, now: _now, strings: _s),
                  const SizedBox(height: GardenSpace.s12),
                  for (final item in entry.value) ...[
                    _ReviewItemCard(
                      strings: _s,
                      item: item,
                      titleController: _titleControllers[item.id]!,
                      overlapping: overlapping.contains(item.id),
                      now: _now,
                      onTitleChanged: (value) =>
                          setState(() => item.title = value),
                      onPickDay: () => _pickDay(item),
                      onPickTime: () => _pickTime(item),
                      onDelete: () => setState(() {
                        _items = [
                          for (final other in _items)
                            if (other.id != item.id) other,
                        ];
                      }),
                    ),
                    const SizedBox(height: GardenSpace.s12),
                  ],
                  const SizedBox(height: GardenSpace.s12),
                ],
              if (hasRecurrence) ...[
                const SizedBox(height: GardenSpace.s8),
                Text(
                  _s.vaRecurrenceNote,
                  style: tokens.bodySmallStyle(color: v6.quietText),
                ),
              ],
              if (!_canSave && _items.isNotEmpty) ...[
                const SizedBox(height: GardenSpace.s12),
                Text(
                  _s.vaEmptyTitleHint,
                  style: tokens.bodySmallStyle(color: tokens.warningText),
                ),
              ],
              const SizedBox(height: GardenSpace.s8),
              Row(
                children: [
                  Expanded(
                    child: _GhostPillButton(
                      label: _s.vaAddItem,
                      onPressed: _addItem,
                    ),
                  ),
                  const SizedBox(width: GardenSpace.s12),
                  Expanded(
                    child: _GhostPillButton(
                      label: _s.vaSpeakMore,
                      onPressed: _speakMore,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: GardenSpace.s12),
              _GhostPillButton(label: _s.vaBackToText, onPressed: _backToText),
              if (_reviewTranscript.isNotEmpty) ...[
                const SizedBox(height: GardenSpace.s16),
                _HeardTextCard(
                  strings: _s,
                  transcript: _reviewTranscript,
                  expanded: _showHeardText,
                  onToggle: () =>
                      setState(() => _showHeardText = !_showHeardText),
                ),
              ],
              const SizedBox(height: GardenSpace.s16),
              _GhostPillButton(label: _s.vaAgain, onPressed: _again),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            GardenSpace.page,
            GardenSpace.s8,
            GardenSpace.page,
            GardenSpace.s24,
          ),
          child: BlackPillButton(
            label:
                '${_s.vaSaveAll} '
                '(${_s.digits(_items.length.toString())})',
            icon: GardenIcons.checkRounded,
            height: 56,
            loading: _saving,
            onPressed: _canSave ? _saveAll : null,
          ),
        ),
      ],
    );
  }

  Future<void> _pickDay(VoicePlanItem item) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: item.day,
      firstDate: DateTime(_now.year - 1),
      lastDate: DateTime(_now.year + 2),
      locale: _s.language.locale,
    );
    if (picked == null || !mounted) return;
    setState(() => item.day = DateTime(picked.year, picked.month, picked.day));
  }

  Future<void> _pickTime(VoicePlanItem item) async {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: v6.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(GardenV6Tokens.radiusCard),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(GardenSpace.page),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_s.vaEditTime, style: tokens.titleStyle(color: v6.onCard)),
              const SizedBox(height: GardenSpace.s20),
              BlackPillButton(
                label: _s.vaEditTime,
                icon: GardenIcons.scheduleOutlined,
                height: 56,
                onPressed: () => Navigator.of(sheetContext).pop('pick'),
              ),
              const SizedBox(height: GardenSpace.s12),
              _GhostPillButton(
                label: _s.vaAllDay,
                onPressed: () => Navigator.of(sheetContext).pop('allDay'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'allDay') {
      setState(() => item.hour = null);
      return;
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: item.hour ?? 9, minute: item.minute),
    );
    if (picked == null || !mounted) return;
    setState(() {
      item.hour = picked.hour;
      item.minute = picked.minute;
    });
  }
}

/// Fills `{key}` placeholders in a localized template.
String _fill(String template, Map<String, Object?> values) {
  var out = template;
  for (final e in values.entries) {
    out = out.replaceAll('{${e.key}}', '${e.value ?? ''}');
  }
  return out;
}

/// Localized review day label. Persian keeps the parser's
/// Jalali label verbatim; other languages use weekday + date.
String _dayLabel(AppStrings strings, DateTime day, {required DateTime now}) {
  if (strings.language == AppLanguage.fa) {
    return VoicePlanParser.dayLabelFa(day, now: now);
  }
  final today = DateTime(now.year, now.month, now.day);
  final diff = DateTime(day.year, day.month, day.day).difference(today).inDays;
  final base = '${strings.weekday(day)} ${strings.date(day)}';
  return switch (diff) {
    0 => '${strings.vaToday}, $base',
    1 => '${strings.vaTomorrow}, $base',
    2 => '${strings.vaDayAfterTomorrow}, $base',
    _ => base,
  };
}

/// Localized recurrence chip from the parsed kind (the parser's
/// Persian label stays its internal/display-fa form).
String _recurrenceLabel(AppStrings strings, VoicePlanItem item) {
  final recurrence = item.recurrence!;
  return switch (recurrence.kind) {
    QuickAddRecurrenceKind.daily => strings.vaRecurrenceDaily,
    QuickAddRecurrenceKind.weekly => strings.vaRecurrenceWeekly,
    QuickAddRecurrenceKind.monthly => strings.vaRecurrenceMonthly,
    QuickAddRecurrenceKind.yearly => strings.vaRecurrenceYearly,
    QuickAddRecurrenceKind.evenDays => strings.vaRecurrenceEvenDays,
    QuickAddRecurrenceKind.oddDays => strings.vaRecurrenceOddDays,
    QuickAddRecurrenceKind.everyOtherDay => strings.vaRecurrenceEveryOtherDay,
    QuickAddRecurrenceKind.weeklyWeekday => _fill(
      strings.vaRecurrenceEveryWeekday,
      {
        // Parser weekday is shamsi (1 = Saturday … 7 = Friday);
        // 2024-01-01 was a Monday.
        'day': strings.weekday(
          DateTime(2024, 1, 1 + ((recurrence.weekday ?? 3) + 4) % 7),
        ),
      },
    ),
  };
}

/// Localized review flag. The parser emits a fixed set of
/// Persian reasons (NLP-side); map each known one, pass any
/// future/unknown reason through unchanged rather than hiding it.
String _reviewReasonLabel(AppStrings strings, String reasonFa) {
  if (strings.language == AppLanguage.fa) return reasonFa;
  return switch (reasonFa) {
    'روز و ساعتش رو نگفتی؛ گذاشتمش برای امروز.' => strings.vaReasonNoDayTime,
    'فقط روزش رو گفتی؛ عنوانش رو کامل کن.' => strings.vaReasonOnlyDay,
    'عنوانش رو کامل کن.' => strings.vaReasonCompleteTitle,
    'ساعتش رو چک کن؛ صبحه یا عصر؟' => strings.vaReasonCheckTime,
    'این زمان گذشته؛ روز و ساعتش رو چک کن.' => strings.vaReasonPastTime,
    'این روز گذشته؛ چک کن.' => strings.vaReasonPastDay,
    'تاریخش خیلی دوره؛ چک کن درست شنیدم.' => strings.vaReasonFarDate,
    _ => reasonFa,
  };
}

// ---------------------------------------------------------------------------
// Pieces
// ---------------------------------------------------------------------------

/// Quiet 56dp pill on the tile ground — the secondary action,
/// aligned with the black pill it sits under.
class _GhostPillButton extends StatelessWidget {
  const _GhostPillButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCapsule),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color: v6.tileGround,
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCapsule),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: GardenSpace.s16,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens
                      .bodyStyle(color: v6.onCard)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The mic orb: gradient disc, animated outline→filled mic morph,
/// soft spring pulse with the voice level while listening.
class _MicOrb extends StatelessWidget {
  const _MicOrb({required this.active, required this.level});

  final bool active;
  final double level;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    final animate =
        GardenEffects.of(context).animationsEnabled &&
        !MediaQuery.disableAnimationsOf(context);
    // Android levels run roughly -2..10.
    final energy = ((level + 2) / 12).clamp(0.0, 1.0);
    final scale = active ? 1.0 + energy * 0.10 : 1.0;
    Widget orb = Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: v6.progressGradient,
        boxShadow: v6.softShadow,
      ),
      child: Center(
        child: AnimatedGardenIcon(
          icon: GardenIcons.micOutlined,
          filledIcon: GardenIcons.micFilled,
          active: active,
          moment: GardenIconMoment.focus,
          size: 44,
          color: v6.onMesh,
          activeColor: v6.onMesh,
        ),
      ),
    );
    if (animate) {
      orb = TweenAnimationBuilder<double>(
        tween: Tween(end: scale),
        duration: const Duration(milliseconds: 240),
        curve: GardenIconMotion.spring,
        builder: (context, value, child) =>
            Transform.scale(scale: value, child: child),
        child: orb,
      );
    }
    return orb;
  }
}

/// Soft waveform bars from recent mic levels, breathing gently
/// when the room is quiet. Static under reduce-motion.
class _Waveform extends StatefulWidget {
  const _Waveform({required this.levels, required this.active});

  final List<double> levels;
  final bool active;

  @override
  State<_Waveform> createState() => _WaveformState();
}

class _WaveformState extends State<_Waveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate =
        GardenEffects.of(context).animationsEnabled &&
        !MediaQuery.disableAnimationsOf(context);
    if (animate && widget.active && !_breath.isAnimating) {
      _breath.repeat(reverse: true);
    } else if (!animate || !widget.active) {
      _breath.stop();
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    return SizedBox(
      height: 44,
      child: AnimatedBuilder(
        animation: _breath,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.levels.length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                _bar(i, v6),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _bar(int i, GardenV6Tokens v6) {
    final energy = ((widget.levels[i] + 2) / 12).clamp(0.0, 1.0);
    final breath = 0.5 + 0.5 * math.sin(_breath.value * math.pi * 2 + i * 0.55);
    final height = widget.active
        ? 6 + energy * 34 + breath * 5
        : 6 + breath * 4;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: GardenIconMotion.fluid,
      width: 4,
      height: height.clamp(4.0, 44.0),
      decoration: BoxDecoration(
        color: Color.lerp(v6.progressStart, v6.progressEnd, energy),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

/// Live-typing transcript card, chat-dictation style: settled
/// words solid, words still being heard quieter, a soft caret
/// while listening. Tap to edit a word by hand (pauses first).
class _TranscriptCard extends StatelessWidget {
  const _TranscriptCard({
    required this.strings,
    required this.committed,
    required this.partial,
    required this.editing,
    required this.controller,
    required this.listening,
    required this.onTap,
    required this.onChanged,
  });

  final AppStrings strings;
  final String committed;
  final String partial;
  final bool editing;
  final TextEditingController controller;
  final bool listening;
  final VoidCallback? onTap;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final style = tokens
        .bodyStyle(color: v6.onCard)
        .copyWith(fontSize: 18, height: 1.7);
    if (editing) {
      return BigCard(
        padding: const EdgeInsets.all(GardenSpace.s20),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          autofocus: true,
          minLines: 4,
          maxLines: null,
          style: style,
          decoration: InputDecoration(
            hintText: strings.vaNothingYet,
            hintStyle: v6.quietLabelStyle(tokens),
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      );
    }
    final empty = committed.isEmpty && partial.isEmpty;
    return Semantics(
      button: onTap != null,
      label: strings.vaEditText,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCard),
        child: BigCard(
          padding: const EdgeInsets.all(GardenSpace.s20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 120),
            child: empty
                ? Text(
                    strings.vaNothingYet,
                    style: style.copyWith(color: v6.faintText),
                  )
                : Text.rich(
                    TextSpan(
                      children: [
                        if (committed.isNotEmpty) TextSpan(text: committed),
                        if (partial.isNotEmpty)
                          TextSpan(
                            text: '${committed.isEmpty ? '' : ' '}$partial',
                            style: TextStyle(color: v6.quietText),
                          ),
                        if (listening)
                          TextSpan(
                            text: ' |',
                            style: TextStyle(color: v6.progressEnd),
                          ),
                      ],
                    ),
                    style: style,
                  ),
          ),
        ),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.day,
    required this.now,
    required this.strings,
  });

  final DateTime day;
  final DateTime now;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Row(
      children: [
        GardenIcon(
          GardenIcons.calendarMonthOutlined,
          size: GardenIcon.small,
          color: v6.quietText,
        ),
        const SizedBox(width: GardenSpace.s8),
        // Long localized day labels (de/fr) must wrap, not
        // overflow the review card.
        Expanded(
          child: Text(
            _dayLabel(strings, day, now: now),
            style: tokens
                .bodyStyle(color: v6.onCard)
                .copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// Collapsed raw transcript («متن شنیده‌شده») on the review
/// screen: exactly what the recognizer delivered, selectable
/// and copyable, so a wrong day-lock is diagnosable from a
/// screenshot instead of guesswork. Quiet by default.
class _HeardTextCard extends StatelessWidget {
  const _HeardTextCard({
    required this.strings,
    required this.transcript,
    required this.expanded,
    required this.onToggle,
  });

  final AppStrings strings;
  final String transcript;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: expanded,
            label: strings.vaHeardText,
            child: InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.vaHeardText,
                        style: tokens
                            .bodyStyle(color: v6.quietText)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    GardenIcon(
                      expanded
                          ? GardenIcons.expandLess
                          : GardenIcons.expandMore,
                      size: GardenIcon.medium,
                      color: v6.quietText,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (expanded) ...[
            const SizedBox(height: GardenSpace.s12),
            SelectableText(
              transcript,
              style: tokens.bodySmallStyle(color: v6.quietText),
            ),
            const SizedBox(height: GardenSpace.s12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: transcript));
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(strings.vaCopied)));
                  }
                },
                child: Text(strings.vaCopyHeard),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The small spoken-original line under a rewritten title:
/// «گفتی: می‌خوام صبح بیدار شم». Quiet, one line, never a card
/// of its own.
class _OriginalLine extends StatelessWidget {
  const _OriginalLine({required this.item, required this.strings});

  final VoicePlanItem item;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Text(
      '${strings.vaSaidPrefix} ${item.originalTitle}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: tokens.bodySmallStyle(color: v6.faintText),
    );
  }
}

/// One editable review card: title field, day/time chips,
/// delete, and gentle flags. No hairlines anywhere.
class _ReviewItemCard extends StatelessWidget {
  const _ReviewItemCard({
    required this.strings,
    required this.item,
    required this.titleController,
    required this.overlapping,
    required this.now,
    required this.onTitleChanged,
    required this.onPickDay,
    required this.onPickTime,
    required this.onDelete,
  });

  final AppStrings strings;
  final VoicePlanItem item;
  final TextEditingController titleController;
  final bool overlapping;
  final DateTime now;
  final ValueChanged<String> onTitleChanged;
  final VoidCallback onPickDay;
  final VoidCallback onPickTime;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: TextField(
                  controller: titleController,
                  onChanged: onTitleChanged,
                  style: tokens
                      .bodyStyle(color: v6.onCard)
                      .copyWith(fontSize: 17, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    hintText: strings.vaTaskTitleHint,
                    hintStyle: v6.quietLabelStyle(tokens),
                    filled: true,
                    fillColor: v6.tileGround,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        GardenV6Tokens.radiusCapsule,
                      ),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        GardenV6Tokens.radiusCapsule,
                      ),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        GardenV6Tokens.radiusCapsule,
                      ),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: GardenSpace.s16,
                      vertical: GardenSpace.s12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: GardenSpace.s8),
              Semantics(
                button: true,
                label: strings.vaDeleteItem,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: onDelete,
                    borderRadius: BorderRadius.circular(
                      GardenV6Tokens.radiusCapsule,
                    ),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: v6.tileGround,
                        shape: BoxShape.circle,
                      ),
                      child: GardenIcon(
                        GardenIcons.deleteOutlined,
                        size: GardenIcon.small,
                        color: tokens.errorText,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (item.showOriginalTitle) ...[
            const SizedBox(height: GardenSpace.s8),
            _OriginalLine(item: item, strings: strings),
          ],
          const SizedBox(height: GardenSpace.s16),
          Wrap(
            spacing: GardenSpace.s8,
            runSpacing: GardenSpace.s8,
            children: [
              _EditChip(
                icon: GardenIcons.calendarMonthOutlined,
                label: _dayLabel(strings, item.day, now: now),
                semanticLabel: strings.vaEditDay,
                onTap: onPickDay,
              ),
              _EditChip(
                icon: GardenIcons.scheduleOutlined,
                label: item.isAllDay
                    ? strings.vaAllDay
                    : strings.digits(
                        '${item.hour!.toString().padLeft(2, '0')}:'
                        '${item.minute.toString().padLeft(2, '0')}',
                      ),
                semanticLabel: strings.vaEditTime,
                onTap: onPickTime,
              ),
              if (item.durationMinutes != null)
                _EditChip(
                  icon: GardenIcons.timerOutlined,
                  label: _fill(strings.vaMinutes, {
                    'n': strings.digits('${item.durationMinutes}'),
                  }),
                  onTap: null,
                ),
              if (item.recurrence != null)
                _EditChip(
                  icon: GardenIcons.repeatOutlined,
                  label: _recurrenceLabel(strings, item),
                  onTap: null,
                ),
            ],
          ),
          for (final reason in item.reviewReasonsFa) ...[
            const SizedBox(height: GardenSpace.s12),
            _FlagLine(text: _reviewReasonLabel(strings, reason)),
          ],
          if (overlapping) ...[
            const SizedBox(height: GardenSpace.s12),
            _FlagLine(text: strings.vaOverlap),
          ],
        ],
      ),
    );
  }
}

class _FlagLine extends StatelessWidget {
  const _FlagLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GardenIcon(
          GardenIcons.warningAmberOutlined,
          size: GardenIcon.small,
          color: tokens.warningText,
        ),
        const SizedBox(width: GardenSpace.s8),
        Expanded(
          child: Text(
            text,
            style: tokens.bodySmallStyle(color: tokens.warningText),
          ),
        ),
      ],
    );
  }
}

/// Tappable schedule chip, 48dp tall, capsule on tile ground.
class _EditChip extends StatelessWidget {
  const _EditChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.semanticLabel,
  });

  final GardenIconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Semantics(
      button: onTap != null,
      label: semanticLabel == null ? label : '$semanticLabel: $label',
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCapsule),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48, maxWidth: 300),
            padding: const EdgeInsets.symmetric(
              horizontal: GardenSpace.s16,
              vertical: GardenSpace.s8,
            ),
            decoration: BoxDecoration(
              color: v6.tileGround,
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCapsule),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GardenIcon(icon, size: GardenIcon.small, color: v6.quietText),
                const SizedBox(width: GardenSpace.s8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens
                        .labelStyle(color: v6.onCard)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
