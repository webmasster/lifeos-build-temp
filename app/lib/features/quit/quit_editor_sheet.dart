import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_remnants.dart';
import '../../core/quit/quit_logic.dart';
import '../../core/quit/replacement_catalog.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../garden_growth/clay_art.dart';
import '../habits/habits_controller.dart';
import '../learning/learning_controller.dart';
import 'quit_controller.dart';
import 'quit_repository.dart';
import 'replacement_picker_sheet.dart';

/// Create / edit a quit habit (bottom sheet). All fields are real:
/// cost and time stay zero until the user enters them — never
/// invented. Start date is editable (for manual migration from
/// Quitzilla).
class QuitEditorSheet extends ConsumerStatefulWidget {
  const QuitEditorSheet({this.quit, super.key});

  final QuitHabit? quit;

  @override
  ConsumerState<QuitEditorSheet> createState() => _QuitEditorSheetState();
}

class _QuitEditorSheetState extends ConsumerState<QuitEditorSheet> {
  AppStrings get strings => ref.read(appStringsProvider);
  late final TextEditingController _title;
  late final TextEditingController _cost;
  late final TextEditingController _minutes;
  late final TextEditingController _cap;
  late final TextEditingController _reasons;
  late QuitType _type;
  late DateTime _startAt;
  String? _replacementHabitId;
  String? _replacementPathId;

  /// Pending replacement choice from the picker (applied on save).
  /// Null means "unchanged" when editing, "none" when creating.
  ReplacementChoice? _replacementChoice;
  String? _replacementLabel;
  String? _error;

  bool get _editing => widget.quit != null;

  @override
  void initState() {
    super.initState();
    final q = widget.quit;
    _title = TextEditingController(text: q?.title ?? '');
    _cost = TextEditingController(
      text: q == null || q.costPerDay <= 0
          ? ''
          : q.costPerDay.toStringAsFixed(0),
    );
    _minutes = TextEditingController(
      text: q == null || q.minutesPerDay <= 0 ? '' : q.minutesPerDay.toString(),
    );
    _cap = TextEditingController(
      text: q == null || q.dailyCapMinutes <= 0
          ? ''
          : q.dailyCapMinutes.toString(),
    );
    _reasons = TextEditingController(text: q?.reasons ?? '');
    _type = q?.type ?? QuitType.behavioral;
    _startAt = q?.startAt ?? DateTime.now();
    _replacementHabitId = q?.replacementHabitId;
    _replacementPathId = q?.replacementPathId;
  }

  @override
  void dispose() {
    _title.dispose();
    _cost.dispose();
    _minutes.dispose();
    _cap.dispose();
    _reasons.dispose();
    super.dispose();
  }

  double _parseCost() {
    return double.tryParse(_cost.text.trim().replaceAll('\u066c', '')) ?? 0;
  }

  int _parseInt(TextEditingController c) {
    return int.tryParse(c.text.trim().replaceAll('\u066c', '')) ?? 0;
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      _startAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _startAt.hour,
        _startAt.minute,
      );
    });
  }

  Future<void> _openReplacementPicker() async {
    final choice = await showReplacementPicker(
      context,
      currentHabitId: _replacementHabitId,
    );
    if (choice == null || !mounted) return;
    var label = choice.localizedDisplayTitle(strings);
    if (choice.kind == ReplacementChoiceKind.existing) {
      final habits = ref.read(habitsControllerProvider).valueOrNull ?? const [];
      final found = habits.where((p) => p.habit.id == choice.habitId).toList();
      label = found.isEmpty ? '' : found.first.habit.title;
    }
    setState(() {
      _replacementChoice = choice;
      _replacementLabel = label;
      if (choice.kind == ReplacementChoiceKind.existing) {
        _replacementHabitId = choice.habitId;
      }
    });
  }

  Future<void> _save() async {
    final titleError = validateQuitTitle(_title.text);
    final costError = validateQuitCost(_cost.text);
    final minutesError = validateQuitMinutes(_minutes.text);
    final capError = _type == QuitType.screen
        ? validateQuitMinutes(_cap.text)
        : null;
    final error = titleError ?? costError ?? minutesError ?? capError;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final notifier = ref.read(quitControllerProvider.notifier);
    if (_editing) {
      await notifier.updateQuit(
        widget.quit!.copyWith(
          title: _title.text,
          type: _type,
          startAt: _startAt,
          costPerDay: _parseCost(),
          minutesPerDay: _parseInt(_minutes),
          dailyCapMinutes: _type == QuitType.screen ? _parseInt(_cap) : 0,
          reasons: _reasons.text,
          replacementHabitId: _replacementHabitId,
          replacementPathId: _replacementPathId,
          clearReplacementHabit: _replacementHabitId == null,
          clearReplacementPath: _replacementPathId == null,
        ),
      );
      if (_replacementChoice != null) {
        await notifier.setReplacement(
          quitId: widget.quit!.id,
          choice: _replacementChoice,
        );
      }
    } else {
      await notifier.createQuitWithReplacement(
        title: _title.text,
        type: _type,
        startAt: _startAt,
        costPerDay: _parseCost(),
        minutesPerDay: _parseInt(_minutes),
        dailyCapMinutes: _type == QuitType.screen ? _parseInt(_cap) : 0,
        reasons: _reasons.text,
        replacementPathId: _replacementPathId,
        replacement: _replacementChoice,
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final textTheme = Theme.of(context).textTheme;
    final habitsAsync = ref.watch(habitsControllerProvider);
    final learningAsync = ref.watch(learningControllerProvider);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(
          left: tokens.pageMargin,
          right: tokens.pageMargin,
          top: tokens.spacingLg,
          bottom: MediaQuery.of(context).viewInsets.bottom + tokens.spacingLg,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const ClayArt(
                    asset: GardenClay.quitShield,
                    fallbackIcon: GardenIcons.ecoOutlined,
                    size: 52,
                  ),
                  const SizedBox(width: GardenSpace.s12),
                  Expanded(
                    child: Text(
                      _editing ? strings.editQuit : strings.addQuit,
                      style: tokens.headlineStyle(color: v6.onCard),
                    ),
                  ),
                ],
              ),
              if (widget.quit?.isTemplate == true) ...[
                SizedBox(height: tokens.spacingSm),
                Text(strings.quitTemplateNote, style: v6.quietLabelStyle(tokens)),
              ],
              SizedBox(height: tokens.spacingLg),
              VoiceOrTypeField(
                controller: _title,
                decoration: InputDecoration(
                  labelText: strings.quitTitleLabel,
                  hintText: strings.quitTitleHint,
                ),
              ),
              SizedBox(height: tokens.spacingLg),
              Text(
                strings.quitTypeLabel,
                style: textTheme.titleSmall?.copyWith(
                  color: tokens.onSurface,
                  height: 1.6,
                ),
              ),
              SizedBox(height: tokens.spacingSm),
              SegmentedPillToggle<QuitType>(
                values: const [
                  QuitType.substance,
                  QuitType.behavioral,
                  QuitType.screen,
                ],
                labels: [strings.quitTypeSubstanceShort, strings.quitTypeBehavioralShort, strings.quitTypeScreenShort],
                selected: _type,
                onChanged: (value) => setState(() => _type = value),
              ),
              const SizedBox(height: GardenSpace.s8),
              Text(switch (_type) {
                QuitType.substance => strings.quitTypeSubstance,
                QuitType.behavioral => strings.quitTypeBehavioral,
                QuitType.screen => strings.quitTypeScreen,
              }, style: v6.quietLabelStyle(tokens)),
              SizedBox(height: tokens.spacingSm),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  strings.quitStartLabel,
                  style: textTheme.titleSmall?.copyWith(
                    color: tokens.onSurface,
                    height: 1.6,
                  ),
                ),
                subtitle: Text(
                  formatJalali(_startAt),
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.mutedText,
                    height: 1.6,
                  ),
                ),
                trailing: GardenIcon(
                  GardenIcons.calendarMonthOutlined,
                  color: tokens.primary,
                ),
                onTap: _pickStartDate,
              ),
              TextField(
                controller: _cost,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: strings.quitCostLabel,
                  hintText: strings.quitCostHint,
                ),
              ),
              SizedBox(height: tokens.spacingMd),
              TextField(
                controller: _minutes,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: strings.quitMinutesLabel,
                  hintText: strings.quitMinutesHint,
                ),
              ),
              if (_type == QuitType.screen) ...[
                SizedBox(height: tokens.spacingMd),
                TextField(
                  controller: _cap,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: strings.quitCapLabel),
                ),
              ],
              SizedBox(height: tokens.spacingMd),
              VoiceOrTypeField(
                controller: _reasons,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: strings.quitReasonsLabel,
                  hintText: strings.quitReasonsHint,
                ),
              ),
              SizedBox(height: tokens.spacingSm),
              habitsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (habits) {
                  var label = _replacementLabel;
                  if (label == null && _replacementHabitId != null) {
                    final found = habits
                        .where((p) => p.habit.id == _replacementHabitId)
                        .toList();
                    label = found.isEmpty
                        ? strings.quitReplacementNone
                        : found.first.habit.title;
                  }
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      strings.quitReplacementHabitLabel,
                      style: textTheme.titleSmall?.copyWith(
                        color: tokens.onSurface,
                        height: 1.6,
                      ),
                    ),
                    subtitle: Text(
                      label ?? strings.quitReplacementNone,
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.mutedText,
                        height: 1.6,
                      ),
                    ),
                    trailing: TextButton(
                      onPressed: _openReplacementPicker,
                      child: Text(strings.quitReplacementPick),
                    ),
                    onTap: _openReplacementPicker,
                  );
                },
              ),
              SizedBox(height: tokens.spacingSm),
              learningAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (state) {
                  return DropdownButtonFormField<String?>(
                    initialValue: _replacementPathId,
                    decoration: InputDecoration(
                      labelText: strings.quitReplacementPathLabel,
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(strings.quitReplacementNone),
                      ),
                      for (final p in state.paths)
                        DropdownMenuItem<String?>(
                          value: p.id,
                          child: Text(p.title),
                        ),
                    ],
                    onChanged: (v) => setState(() => _replacementPathId = v),
                  );
                },
              ),
              if (_error != null) ...[
                SizedBox(height: tokens.spacingSm),
                Text(
                  strings.rmText(_error!),
                  style: textTheme.bodyMedium?.copyWith(
                    color: tokens.errorText,
                    height: 1.7,
                  ),
                ),
              ],
              const SizedBox(height: GardenSpace.s24),
              BlackPillButton(label: strings.save, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
