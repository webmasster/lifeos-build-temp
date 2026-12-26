import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/fitness/fitness_logic.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_fitness_focus.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import 'fitness_repository.dart';

/// Bottom sheet shown when the user ends a workout session.
///
/// Shows the real numbers of the finished (or to-be-finished)
/// session — duration, total working volume, working set count and
/// how many new PRs were set — then asks how the session felt and
/// takes an optional note. An empty workout (zero working sets) is
/// honest and still finishable; nothing here blocks it.
///
/// [onFinish] persists the finish (feedback + note) — the caller
/// owns that call. On success the sheet pops with `true`.
/// Living Garden presentation; logic unchanged.
class SessionSummarySheet extends ConsumerStatefulWidget {
  const SessionSummarySheet({
    super.key,
    required this.session,
    required this.newPrCount,
    required this.onFinish,
  });

  /// The session being finished. [WorkoutSession.durationSeconds]
  /// is null before the finish call, so the sheet falls back to
  /// the elapsed time since [WorkoutSession.startedAt].
  final WorkoutSession session;

  /// How many sets in this session set a new personal record
  /// (counted by the runner from the `logSet` return values).
  final int newPrCount;

  /// Called on confirm; must persist the finish.
  final Future<void> Function({String? feedback, String? note}) onFinish;

  @override
  ConsumerState<SessionSummarySheet> createState() =>
      _SessionSummarySheetState();
}

class _SessionSummarySheetState extends ConsumerState<SessionSummarySheet> {
  // Feedback values are the canonical stored strings (FfStored);
  // only their labels are localized.
  List<(String, String)> _feedbackOptions(AppStrings str) => [
    (str.ffFitnessFeedbackEasy, FfStored.feedbackEasy),
    (str.ffFitnessFeedbackOk, FfStored.feedbackOk),
    (str.ffFitnessFeedbackHard, FfStored.feedbackHard),
  ];

  String _feedback = FfStored.feedbackOk;
  final _noteController = TextEditingController();
  bool _finishing = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    try {
      await widget.onFinish(
        feedback: _feedback,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _finishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final str = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    final session = widget.session;
    final duration =
        session.durationSeconds ??
        DateTime.now().difference(session.startedAt).inSeconds;
    return Padding(
      padding: EdgeInsets.only(
        left: tokens.pageMargin,
        right: tokens.pageMargin,
        top: tokens.spacingLg,
        bottom: MediaQuery.of(context).viewInsets.bottom + tokens.spacingLg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GardenPillTag(
              label: str.ffSessionDoneTag,
              icon: GardenIcons.ecoOutlined,
            ),
            SizedBox(height: tokens.spacingSm),
            Text(str.ffFitnessSessionSummary, style: tokens.titleStyle()),
            SizedBox(height: tokens.spacingXs),
            Text(
              str.ffStoredLabel(session.routineNameSnapshot),
              style: textTheme.bodyMedium?.copyWith(
                color: tokens.mutedText,
                height: 1.7,
              ),
            ),
            SizedBox(height: tokens.spacingLg),
            GardenGlassSection(
              child: Column(
                children: [
                  _summaryRow(
                    context,
                    GardenIcons.timerOutlined,
                    str.ffFitnessDuration,
                    str.digits(formatRestSeconds(duration)),
                  ),
                  _summaryRow(
                    context,
                    GardenIcons.fitnessCenterOutlined,
                    str.ffFitnessVolume,
                    '${str.ffNum(session.volume)} ${str.ffFitnessKg}',
                  ),
                  _summaryRow(
                    context,
                    GardenIcons.repeatOutlined,
                    str.ffFitnessSetsLabel,
                    str.ffNum(session.workingSetCount),
                  ),
                  if (widget.newPrCount > 0)
                    _summaryRow(
                      context,
                      GardenIcons.emojiEventsOutlined,
                      str.ffFitnessNewPr,
                      str.ffNum(widget.newPrCount),
                    ),
                ],
              ),
            ),
            SizedBox(height: tokens.spacingLg),
            Text(
              str.ffFitnessFeedbackQuestion,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.6,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            Wrap(
              spacing: GardenSpace.s8,
              runSpacing: GardenSpace.s8,
              children: [
                for (final option in _feedbackOptions(str))
                  GardenChip(
                    label: option.$1,
                    selected: _feedback == option.$2,
                    onSelected: (_) => setState(() => _feedback = option.$2),
                  ),
              ],
            ),
            SizedBox(height: tokens.spacingLg),
            VoiceOrTypeField(
              controller: _noteController,
              decoration: InputDecoration(labelText: str.ffNotesLabel),
              maxLines: 3,
            ),
            SizedBox(height: tokens.spacingLg),
            GardenButton(
              label: str.ffFitnessFinishSession,
              icon: GardenIcons.checkRounded,
              loading: _finishing,
              expand: true,
              onPressed: _finishing ? null : _confirm,
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(
    BuildContext context,
    GardenIconData icon,
    String label,
    String value,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacingXs),
      child: Row(
        children: [
          GardenRowLeading(icon: icon, color: tokens.successText),
          const SizedBox(width: GardenSpace.s16),
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(height: 1.7),
            ),
          ),
          SizedBox(
            width: GardenSpace.s40 + GardenSpace.s40,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: tokens.subtitleStyle(),
            ),
          ),
        ],
      ),
    );
  }
}
