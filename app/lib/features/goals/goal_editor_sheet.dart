import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/theme/garden_tokens.dart';
import '../premium/premium_gate.dart';
import '../tasks/program_garden_widgets.dart';
import 'goal_repository.dart';
import 'goals_controller.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Bottom sheet for creating / editing a goal, in the Living Garden
/// language. Title (required) and an optional target date. Delete
/// is offered when editing: immediate, with SnackBar Undo (the
/// sheet pops with `true` so a detail page behind it can close).
class GoalEditorSheet extends ConsumerStatefulWidget {
  const GoalEditorSheet({super.key, this.goal});

  /// Null = create mode.
  final GoalItem? goal;

  @override
  ConsumerState<GoalEditorSheet> createState() => _GoalEditorSheetState();
}

class _GoalEditorSheetState extends ConsumerState<GoalEditorSheet> {
  AppStrings get s => ref.read(appStringsProvider);

  late final TextEditingController _titleController;
  DateTime? _targetDate;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.goal?.title ?? '');
    _targetDate = widget.goal?.targetDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      locale: const Locale('fa', 'IR'),
    );
    if (picked != null) setState(() => _targetDate = picked);
  }

  Future<void> _save() async {
    final error = validateGoalTitle(_titleController.text, s);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    // Phase 2 free cap: a 2nd active goal is the moment-of-value
    // paywall trigger. Completed goals do not count, editing is
    // never gated, and the typed title survives the paywall trip.
    if (widget.goal == null) {
      final known = ref.read(goalsControllerProvider).valueOrNull;
      final goals =
          known ?? await ref.read(goalRepositoryProvider).listWithProgress();
      if (!mounted) return;
      final allowed = await guardGoalCreation(
        context,
        ref,
        activeGoalCount: goals.where((g) => !g.isComplete).length,
      );
      if (!allowed || !mounted) return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    final controller = ref.read(goalsControllerProvider.notifier);
    final target = _targetDate == null
        ? null
        : DateTime(_targetDate!.year, _targetDate!.month, _targetDate!.day);
    if (widget.goal == null) {
      await controller.createGoal(
        title: _titleController.text,
        targetDate: target,
      );
    } else {
      await controller.updateGoal(
        widget.goal!.copyWith(
          title: _titleController.text.trim(),
          targetDate: target,
          clearTargetDate: target == null,
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final goal = widget.goal!;
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(goalsControllerProvider.notifier);
    await controller.deleteGoal(goal.id);
    if (!mounted) return;
    Navigator.of(context).pop(true);
    showGardenUndoSnackBarOnMessenger(
      messenger,
      message: s.smGoalDeletedMessage,
      onUndo: () => controller.restoreGoal(goal.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;

    return GardenProgramSheet(
      title: widget.goal == null ? s.smAddGoal : s.smEditGoal,
      subtitle: widget.goal == null
          ? s.smNameYourPeakYouBuildItsPath
          : s.smSamePeakYouAreJustRefiningIts,
      children: [
        VoiceOrTypeField(
          controller: _titleController,
          style: tokens.bodyStyle(),
          decoration: InputDecoration(
            labelText: s.smGoalTitleLabel,
            hintText: s.smGoalTitleHint,
          ),
          autofocus: widget.goal == null,
        ),
        const SizedBox(height: GardenSpace.s16),
        Container(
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
                            GardenIcons.terrainOutlined,
                            size: GardenIcon.small,
                            color: tokens.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: GardenSpace.s12),
                      Expanded(
                        child: Text(
                          _targetDate == null
                              ? s.smGoalNoTargetDate
                              : s.smPairComma.smArgs([
                                  s.weekday(_targetDate!),
                                  s.smDate(_targetDate!),
                                ]),
                          style: tokens.bodyStyle(weight: FontWeight.w600),
                        ),
                      ),
                      if (_targetDate == null)
                        Text(
                          s.smGoalTargetDate,
                          style: tokens
                              .labelStyle(color: tokens.primary)
                              .copyWith(fontWeight: FontWeight.w700),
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
                          onPressed: () => setState(() => _targetDate = null),
                        ),
                    ],
                  ),
                ),
              ),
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
            if (widget.goal != null) ...[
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
}
