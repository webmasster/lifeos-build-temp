import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/garden_effects.dart';
import '../../core/theme/garden_tokens.dart';
import '../voice_plan/voice_plan_button.dart';
import 'quick_add_parser.dart';
import 'tasks_controller.dart';

/// Persian natural-language quick-add bar (Todoist / راهمون pattern).
///
/// One field: type «فردا ساعت ۵ عصر جلسه با علی» and the parsed date,
/// time, recurrence, priority and #tags appear as preview chips
/// under the field. Tapping a chip removes that piece — its token
/// goes back into the title, so a wrong parse is one tap to correct
/// and nothing is ever silently swallowed. Submitting creates the
/// task through the existing [TasksController] (reminder sync and
/// list refresh included); the full editor sheet stays available
/// everywhere it was before.
///
/// Model gaps, handled honestly: the task table has no recurrence or
/// tag columns yet. When either is parsed, a note under the chips
/// says so in plain Persian, only the first occurrence is created,
/// and the recurrence/tag text is preserved in the task notes
/// ([QuickAddResult.preservationNoteFa]) instead of being dropped or
/// faked. This is a free feature — no premium gate.
class QuickAddBar extends ConsumerStatefulWidget {
  const QuickAddBar({super.key, this.now, this.onCreated});

  /// Injectable clock for tests; defaults to the real now, re-read
  /// on every keystroke so «ساعت ۹» never resolves against a stale
  /// moment while the page sits open.
  final DateTime? now;

  /// Called after a task is created (e.g. to scroll it into view).
  final VoidCallback? onCreated;

  @override
  ConsumerState<QuickAddBar> createState() => _QuickAddBarState();
}

class _QuickAddBarState extends ConsumerState<QuickAddBar> {
  AppStrings get strings => ref.read(appStringsProvider);
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _clearedFields = <QuickAddField>{};
  final _clearedTags = <String>{};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  /// Keyboard fix (v6 phone bug): when the field gains focus,
  /// scroll it fully into view above the keyboard instead of
  /// leaving it clipped at the top over a black void. Delayed
  /// so the keyboard inset has settled before measuring.
  Timer? _ensureVisibleTimer;

  void _onFocusChanged() {
    _ensureVisibleTimer?.cancel();
    if (!_focusNode.hasFocus) return;
    _ensureVisibleTimer = Timer(const Duration(milliseconds: 380), () {
      if (!mounted || !_focusNode.hasFocus) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.08,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _ensureVisibleTimer?.cancel();
    _focusNode.removeListener(_onFocusChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  QuickAddResult get _result => QuickAddParser.parse(
    _controller.text,
    now: widget.now ?? DateTime.now(),
    ignored: _clearedFields,
    ignoredTags: _clearedTags,
  );

  void _onTextChanged(String _) {
    // A fresh sentence deserves a fresh parse: chip corrections
    // belong to the text they corrected. Clearing the field (or
    // deleting back to empty) resets them.
    if (_controller.text.trim().isEmpty) {
      _clearedFields.clear();
      _clearedTags.clear();
    }
    setState(() {});
  }

  void _clearField(QuickAddField field) {
    setState(() => _clearedFields.add(field));
  }

  void _clearTag(String tag) {
    setState(() => _clearedTags.add(tag));
  }

  Future<void> _submit() async {
    final result = _result;
    if (_saving || result.title.trim().isEmpty) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(tasksControllerProvider.notifier)
          .createTask(
            title: result.title,
            notes: result.preservationNoteFa,
            dueAt: result.dueAt,
            priority: result.priority ?? 1,
          );
      if (!mounted) return;
      _controller.clear();
      _clearedFields.clear();
      _clearedTags.clear();
      setState(() => _saving = false);
      // Keep the keyboard up for the next stone on the path.
      _focusNode.requestFocus();
      messenger.showSnackBar(SnackBar(content: Text(strings.quickAddAdded)));
      widget.onCreated?.call();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(strings.quickAddError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final result = _result;
    final canSubmit = !_saving && result.title.trim().isNotEmpty;
    final animate =
        GardenEffects.of(context).animationsEnabled &&
        !MediaQuery.disableAnimationsOf(context);

    return Column(
      // min: this bar lives inside scrolling lists (unbounded height).
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Alignment law (v7): field and submit are one matched
        // pair — both exactly 56dp, both radius 20 (a short
        // 88x56 stadium submit read as a fat oval/egg in the
        // owner shot), 12dp separation, label optically centred.
        // NO IntrinsicHeight/stretch, single line so the full
        // hint stays visible at 390dp.
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Semantics(
                textField: true,
                label: strings.quickAddLabel,
                child: SizedBox(
                  height: GardenV6Tokens.ctaHeight,
                  // Voice-or-type: dictate the task title into
                  // the same field; transcript stays editable
                  // and parses live, submitting stays explicit.
                  child: VoiceOrTypeField(
                    controller: _controller,
                    focusNode: _focusNode,
                    onChanged: _onTextChanged,
                    onSubmitted: (_) => _submit(),
                    textInputAction: TextInputAction.done,
                    // expands + centre: the one line sits in
                    // the middle of the fixed 56dp surface at
                    // any text scale (padding math cannot).
                    expands: true,
                    maxLines: null,
                    textAlignVertical: TextAlignVertical.center,
                    style: tokens
                        .bodyStyle(color: context.gardenV6.onCard)
                        .copyWith(
                          height: 1.25,
                          leadingDistribution: TextLeadingDistribution.even,
                        ),
                    decoration: InputDecoration(
                      hintText: strings.quickAddHint,
                      hintStyle: context.gardenV6
                          .quietLabelStyle(tokens)
                          .copyWith(
                            fontSize: 14,
                            height: 1.25,
                            leadingDistribution: TextLeadingDistribution.even,
                          ),
                      hintMaxLines: 1,
                      isDense: true,
                      // Root cause of the owner shot («افزودن»
                      // taller than the bar): a SizedBox(56)
                      // around a TextField only sizes the
                      // widget box — InputDecorator paints its
                      // filled surface at intrinsic height
                      // (contentPadding + one line ≈ 47dp),
                      // top-aligned inside the 56dp box, while
                      // BlackPillButton paints its full 56dp.
                      // The decoration constraint forces the
                      // painted surface itself to 56dp, so the
                      // pair is pixel-equal top/bottom/height.
                      constraints: const BoxConstraints(
                        minHeight: GardenV6Tokens.ctaHeight,
                      ),
                      filled: true,
                      fillColor: context.gardenV6.tileGround,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          GardenV6Tokens.radiusButton,
                        ),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          GardenV6Tokens.radiusButton,
                        ),
                        borderSide: BorderSide.none,
                      ),
                      // No focused hairline either (owner rule);
                      // focus reads from the keyboard + caret.
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          GardenV6Tokens.radiusButton,
                        ),
                        borderSide: BorderSide.none,
                      ),
                      // No vertical padding: the 56dp
                      // constraint centres the one line;
                      // symmetric padding top-aligned it and
                      // left the slack at the bottom.
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: GardenSpace.s20,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: GardenSpace.s12),
            // Submit: exactly the field's 56dp height, 96dp
            // wide, radius 20 by the button law — a clean
            // rounded rectangle, never an oval. Disabled stays
            // the same clean shape on the quiet ground.
            SizedBox(
              width: GardenV6Tokens.quickAddSubmitWidth,
              child: BlackPillButton(
                label: strings.quickAddSubmit,
                loading: _saving,
                height: GardenV6Tokens.ctaHeight,
                radius: GardenV6Tokens.radiusButton,
                onPressed: canSubmit ? _submit : null,
              ),
            ),
          ],
        ),
        // Reduce motion / performance mode: the preview appears
        // instantly, no AnimatedSize in the tree at all (a zero
        // duration AnimatedSize also asserts when its child resizes
        // mid-layout).
        if (animate)
          AnimatedSize(
            duration: tokens.motionBase,
            curve: tokens.motionCurve,
            alignment: Alignment.topCenter,
            child: result.hasChips
                ? _preview(context, result)
                : const SizedBox.shrink(),
          )
        else if (result.hasChips)
          _preview(context, result),
        // Voice planning entry: full-width 56dp pill aligned with
        // the quick-add row, thumb zone on امروز and برنامه.
        const SizedBox(height: GardenSpace.s12),
        const VoicePlanButton(),
      ],
    );
  }

  Widget _preview(BuildContext context, QuickAddResult result) {
    final tokens = context.garden;
    return Padding(
      padding: const EdgeInsets.only(top: GardenSpace.s12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // What will actually be created, title first — no surprises.
          Text(
            '${strings.quickAddTitlePreview}: «${result.title}»',
            style: tokens.bodyStyle(color: tokens.mutedText),
          ),
          const SizedBox(height: GardenSpace.s8),
          Wrap(
            spacing: GardenSpace.s12,
            runSpacing: GardenSpace.s4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (result.dateLabelFa != null)
                _PreviewChip(
                  icon: GardenIcons.calendarMonthOutlined,
                  label: result.dateLabelFa!,
                  color: tokens.primary,
                  onRemove: () => _clearField(QuickAddField.date),
                ),
              if (result.timeLabelFa != null)
                _PreviewChip(
                  icon: GardenIcons.scheduleOutlined,
                  label: result.timeLabelFa!,
                  color: tokens.riverText,
                  onRemove: () => _clearField(QuickAddField.time),
                ),
              if (result.recurrence != null)
                _PreviewChip(
                  icon: GardenIcons.repeatOutlined,
                  label: result.recurrence!.labelFa,
                  color: tokens.mossText,
                  onRemove: () => _clearField(QuickAddField.recurrence),
                ),
              if (result.priority != null)
                _PreviewChip(
                  icon: GardenIcons.flagOutlined,
                  label: switch (result.priority) {
                    2 => strings.quickAddPriorityHigh,
                    0 => strings.quickAddPriorityLow,
                    _ => strings.quickAddPriorityMedium,
                  },
                  color: tokens.berryText,
                  onRemove: () => _clearField(QuickAddField.priority),
                ),
              for (final tag in result.tags)
                _PreviewChip(
                  icon: GardenIcons.localOfferOutlined,
                  label: '#$tag',
                  color: tokens.terracottaText,
                  onRemove: () => _clearTag(tag),
                ),
            ],
          ),
          if (result.recurrence != null || result.tags.isNotEmpty) ...[
            const SizedBox(height: GardenSpace.s8),
            Text(
              [
                if (result.recurrence != null) strings.quickAddRecurrenceNote,
                if (result.tags.isNotEmpty) strings.quickAddTagNote,
              ].join(' '),
              style: tokens.bodySmallStyle(color: tokens.mutedText),
            ),
          ],
        ],
      ),
    );
  }
}

/// One parsed piece as a removable capsule. The whole chip is the
/// tap target (>= 48dp tall), announced as a button that removes
/// that piece; the × is the visual affordance.
class _PreviewChip extends ConsumerWidget {
  const _PreviewChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onRemove,
  });

  final GardenIconData icon;
  final String label;

  /// A text-safe token colour (`primary`, `riverText`, `mossText`,
  /// `berryText`, `terracottaText`) — never a raw display fill.
  final Color color;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    return Semantics(
      container: true,
      button: true,
      label: '${strings.quickAddRemoveChip} $label',
      onTap: onRemove,
      // Alignment law: 40dp visual chip centred in a 48dp
      // touch box, radius 20, 16dp side padding — every chip
      // in a row the same height. Quiet ground with a whisper
      // of the piece's colour; label carries the token colour.
      child: SizedBox(
        height: GardenV6Tokens.secondaryHeight,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            height: GardenV6Tokens.chipHeight,
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                color.withValues(alpha: 0.10),
                context.gardenV6.tileGround,
              ),
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusButton),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onRemove,
                borderRadius: BorderRadius.circular(
                  GardenV6Tokens.radiusButton,
                ),
                splashColor: color.withValues(alpha: 0.10),
                focusColor: tokens.focusRing.withValues(alpha: 0.14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: GardenSpace.s16,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GardenIcon(icon, size: GardenIcon.small, color: color),
                      const SizedBox(width: GardenSpace.s8),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tokens
                              .labelStyle(color: color)
                              .copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                height: 1.25,
                                leadingDistribution:
                                    TextLeadingDistribution.even,
                              ),
                        ),
                      ),
                      const SizedBox(width: GardenSpace.s8),
                      GardenIcon(
                        GardenIcons.closeRounded,
                        size: GardenIcon.small,
                        color: color,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
