import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/goals/goal_horizons.dart';
import '../../core/nutrition/nutrition_logic.dart' show parseFaDouble;
import '../../core/theme/garden_tokens.dart';
import '../tasks/program_garden_widgets.dart';
import 'goals_controller.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_remnants.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Bottom sheet for creating / editing one goal milestone
/// (نقطهٔ مسیر), in the Living Garden language and consistent
/// with [GoalEditorSheet]: title (required), a measurable target
/// amount, how much is already done, an optional Jalali due date
/// and a done toggle.
///
/// The schema has no done flag — done means current == target —
/// so the toggle writes exactly that (and un-toggling restores
/// the progress from before it was switched on). Delete is
/// immediate with SnackBar Undo, like every single-item delete.
class MilestoneEditorSheet extends ConsumerStatefulWidget {
  const MilestoneEditorSheet({
    super.key,
    required this.goalId,
    this.milestone,
    this.nextPosition = 0,
    this.onMutated,
  });

  final String goalId;

  /// Null = create mode.
  final GoalMilestone? milestone;

  /// Position for a newly created milestone (appended last).
  final int nextPosition;

  /// Called after a delete and after its Undo restore, so the
  /// page behind the sheet can re-read the database.
  final VoidCallback? onMutated;

  @override
  ConsumerState<MilestoneEditorSheet> createState() =>
      _MilestoneEditorSheetState();
}

class _MilestoneEditorSheetState extends ConsumerState<MilestoneEditorSheet> {
  AppStrings get s => ref.read(appStringsProvider);

  late final TextEditingController _titleController;
  late final TextEditingController _targetController;
  late final TextEditingController _currentController;
  DateTime? _dueDate;
  bool _done = false;

  /// Progress remembered when the done toggle is switched on, so
  /// switching it back off restores it instead of zeroing it.
  double _progressBeforeDone = 0;
  String? _error;
  bool _saving = false;

  bool get _isCreate => widget.milestone == null;

  @override
  void initState() {
    super.initState();
    final milestone = widget.milestone;
    _titleController = TextEditingController(text: milestone?.title ?? '');
    _targetController = TextEditingController(
      text: milestone == null ? '' : _formatNumber(milestone.targetValue),
    );
    _currentController = TextEditingController(
      text: milestone == null || milestone.currentValue == 0
          ? ''
          : _formatNumber(milestone.currentValue),
    );
    _dueDate = milestone?.dueDate;
    _done = milestone?.isComplete ?? false;
    _progressBeforeDone = milestone?.currentValue ?? 0;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _currentController.dispose();
    super.dispose();
  }

  /// Persian digits with the Persian decimal separator, e.g.
  /// 12.5 -> «۱۲٫۵» and 100 -> «۱۰۰».
  String _formatNumber(double value) {
    final text = value == value.roundToDouble()
        ? value.round().toString()
        : value.toString();
    return s.digits(text).replaceAll('.', s.smDecimalSeparator);
  }

  double? _parseNumber(String text) => parseFaDouble(
    text.replaceAll(s.smDecimalSeparator, '.').replaceAll('٫', '.'),
  );

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      locale: const Locale('fa', 'IR'),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _setDone(bool done) {
    setState(() {
      _done = done;
      if (done) {
        _progressBeforeDone = _parseNumber(_currentController.text) ?? 0;
        final target = _parseNumber(_targetController.text);
        if (target != null && target > 0) {
          _currentController.text = _formatNumber(target);
        }
      } else {
        _currentController.text = _progressBeforeDone == 0
            ? ''
            : _formatNumber(_progressBeforeDone);
      }
    });
  }

  Future<void> _save() async {
    final titleError = validateMilestoneTitle(_titleController.text);
    if (titleError != null) {
      setState(() => _error = s.rmText(titleError));
      return;
    }
    final target = _parseNumber(_targetController.text);
    if (target == null || target <= 0) {
      setState(() => _error = s.smMilestoneTargetInvalid);
      return;
    }
    var current = _parseNumber(_currentController.text) ?? 0;
    if (current < 0) {
      setState(() => _error = s.smMilestoneCurrentInvalid);
      return;
    }
    if (_done) current = target;
    setState(() {
      _error = null;
      _saving = true;
    });
    final repo = ref.read(goalRepositoryProvider);
    final due = _dueDate == null
        ? null
        : DateTime(_dueDate!.year, _dueDate!.month, _dueDate!.day);
    try {
      if (_isCreate) {
        final created = await repo.addMilestone(
          goalId: widget.goalId,
          title: _titleController.text,
          targetValue: target,
          dueDate: due,
          position: widget.nextPosition,
        );
        if (current > 0) {
          await repo.updateMilestoneValue(created.id, current);
        }
      } else {
        await repo.updateMilestone(
          widget.milestone!.copyWith(
            title: _titleController.text.trim(),
            targetValue: target,
            currentValue: current,
            dueDate: due,
            clearDueDate: due == null,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = s.loadError;
      });
      return;
    }
    await ref.read(goalsControllerProvider.notifier).refresh();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final milestone = widget.milestone!;
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(goalRepositoryProvider);
    final goalsController = ref.read(goalsControllerProvider.notifier);
    await repo.deleteMilestone(milestone.id);
    await goalsController.refresh();
    widget.onMutated?.call();
    if (!mounted) return;
    Navigator.of(context).pop();
    showGardenUndoSnackBarOnMessenger(
      messenger,
      message: s.smMilestoneDeletedMessage,
      onUndo: () async {
        await repo.restoreMilestone(milestone.id);
        await goalsController.refresh();
        widget.onMutated?.call();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;

    return GardenProgramSheet(
      title: _isCreate ? s.smAddMilestone : s.smEditMilestone,
      subtitle: _isCreate
          ? s.smSetAMarkerMidWayToSee
          : s.smSameMarkerYouAreJustRefiningIt,
      children: [
        VoiceOrTypeField(
          controller: _titleController,
          style: tokens.bodyStyle(),
          decoration: InputDecoration(
            labelText: s.smMilestoneTitleLabel,
            hintText: s.smMilestoneTitleHint,
          ),
          autofocus: _isCreate,
          textInputAction: TextInputAction.next,
        ),
        SizedBox(height: tokens.spacingLg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _targetController,
                style: tokens.bodyStyle().copyWith(
                  fontFeatures: GardenType.tabular,
                ),
                decoration: InputDecoration(
                  labelText: s.smMilestoneTargetLabel,
                  hintText: s.smMilestoneTargetHint,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(width: GardenSpace.s12),
            Expanded(
              child: TextField(
                controller: _currentController,
                style: tokens.bodyStyle().copyWith(
                  fontFeatures: GardenType.tabular,
                ),
                decoration: InputDecoration(
                  labelText: s.smMilestoneCurrentLabel,
                  hintText: s.smMilestoneCurrentHint,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) {
                  // Typing progress by hand re-derives the
                  // done toggle from the real numbers.
                  final target = _parseNumber(_targetController.text);
                  final current = _parseNumber(_currentController.text);
                  final done =
                      target != null &&
                      target > 0 &&
                      current != null &&
                      current >= target;
                  if (done != _done) setState(() => _done = done);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: GardenSpace.s16),
        _dueDateRow(context),
        const SizedBox(height: GardenSpace.s12),
        Semantics(
          container: true,
          label: s.smMilestoneDoneLabel,
          child: BigCard(
            padding: const EdgeInsets.symmetric(
              horizontal: GardenSpace.s16,
              vertical: GardenSpace.s8,
            ),
            child: SwitchListTile(
              activeThumbColor: context.gardenV6.onCta,
              activeTrackColor: context.gardenV6.cta,
              contentPadding: EdgeInsets.zero,
              title: Text(
                s.smMilestoneDoneLabel,
                style: tokens.bodyStyle(weight: FontWeight.w600),
              ),
              subtitle: Text(
                s.smMilestoneDoneHint,
                style: tokens.bodySmallStyle(color: tokens.mutedText),
              ),
              value: _done,
              onChanged: _saving ? null : _setDone,
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: GardenSpace.s12),
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                GardenIcon(
                  GardenIcons.errorOutlineRounded,
                  size: GardenIcon.small,
                  color: tokens.berryText,
                ),
                const SizedBox(width: GardenSpace.s8),
                Expanded(
                  child: Text(
                    _error!,
                    style: tokens.bodyStyle(color: tokens.berryText),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: GardenSpace.s20),
        Row(
          children: [
            Expanded(
              child: BlackPillButton(
                label: s.smSave,
                loading: _saving,
                onPressed: _save,
              ),
            ),
            if (!_isCreate) ...[
              const SizedBox(width: GardenSpace.s12),
              GardenButton(
                label: s.delete,
                icon: GardenIcons.deleteOutline,
                kind: GardenButtonKind.danger,
                height: GardenV6Tokens.ctaHeight,
                onPressed: _saving ? null : _delete,
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _dueDateRow(BuildContext context) {
    final tokens = context.garden;
    return Container(
      decoration: BoxDecoration(
        color: context.gardenV6.tileGround,
        borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
          splashColor: tokens.primary.withValues(alpha: 0.08),
          focusColor: tokens.primary.withValues(alpha: 0.12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: GardenSpace.s16,
                vertical: GardenSpace.s8,
              ),
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: GardenIcon(
                        GardenIcons.flagOutlined,
                        size: GardenIcon.small,
                        color: tokens.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: GardenSpace.s12),
                  Expanded(
                    child: Text(
                      _dueDate == null
                          ? '${s.smMilestoneDueDate}: ${s.smGoalNoTargetDate}'
                          : s.smPairComma.smArgs([
                              s.weekday(_dueDate!),
                              s.smDate(_dueDate!),
                            ]),
                      style: tokens.bodyStyle(weight: FontWeight.w600),
                    ),
                  ),
                  if (_dueDate == null)
                    GardenIcon(
                      GardenIcons.calendarMonthOutlined,
                      size: GardenIcon.small,
                      color: tokens.primary,
                      semanticLabel: s.smMilestoneDueDate,
                    )
                  else
                    IconButton(
                      icon: const GardenIcon(
                        GardenIcons.closeRounded,
                        size: GardenIcon.small,
                      ),
                      tooltip: s.smGoalNoTargetDate,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: () => setState(() => _dueDate = null),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
