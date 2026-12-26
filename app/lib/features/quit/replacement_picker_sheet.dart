import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_remnants.dart';
import '../../core/quit/replacement_catalog.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../garden_growth/clay_art.dart';
import '../habits/habits_controller.dart';

/// Clay object for a catalog icon key (v6 category art).
(String, GardenIconData) replacementClayForKey(String key) {
  return switch (key) {
    'menu_book' => (GardenClay.book, GardenIcons.menuBookOutlined),
    'self_improvement' => (
      GardenClay.lotus,
      GardenIcons.selfImprovementOutlined,
    ),
    'fitness_center' => (
      GardenClay.runningShoe,
      GardenIcons.fitnessCenterOutlined,
    ),
    'directions_walk' => (
      GardenClay.runningShoe,
      GardenIcons.directionsWalkOutlined,
    ),
    'edit_note' => (GardenClay.book, GardenIcons.editNoteOutlined),
    'language' => (GardenClay.book, GardenIcons.languageOutlined),
    'shower' => (GardenClay.rainCloud, GardenIcons.showerOutlined),
    'bedtime' => (GardenClay.sun, GardenIcons.bedtimeOutlined),
    'water_drop' => (GardenClay.waterDrop, GardenIcons.waterDropOutlined),
    'accessibility_new' => (
      GardenClay.leaf,
      GardenIcons.accessibilityNewOutlined,
    ),
    'restaurant' => (GardenClay.apple, GardenIcons.restaurantOutlined),
    'call' => (GardenClay.heart, GardenIcons.callOutlined),
    _ => (GardenClay.flower, GardenIcons.starOutlined),
  };
}

/// Icon for a catalog icon key. The catalog itself stays pure Dart;
/// the Material mapping lives here in the UI layer.
GardenIconData replacementIconForKey(String key) {
  return switch (key) {
    'menu_book' => GardenIcons.menuBookOutlined,
    'self_improvement' => GardenIcons.selfImprovementOutlined,
    'fitness_center' => GardenIcons.fitnessCenterOutlined,
    'directions_walk' => GardenIcons.directionsWalkOutlined,
    'edit_note' => GardenIcons.editNoteOutlined,
    'language' => GardenIcons.languageOutlined,
    'shower' => GardenIcons.showerOutlined,
    'bedtime' => GardenIcons.bedtimeOutlined,
    'water_drop' => GardenIcons.waterDropOutlined,
    'accessibility_new' => GardenIcons.accessibilityNewOutlined,
    'restaurant' => GardenIcons.restaurantOutlined,
    'call' => GardenIcons.callOutlined,
    _ => GardenIcons.starOutlined,
  };
}

/// Opens the replacement picker and returns the user's choice, or
/// null when dismissed without picking. The caller applies the
/// choice (the sheet itself writes nothing).
Future<ReplacementChoice?> showReplacementPicker(
  BuildContext context, {
  String? currentHabitId,
}) {
  return showModalBottomSheet<ReplacementChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ReplacementPickerSheet(currentHabitId: currentHabitId),
  );
}

class ReplacementPickerSheet extends ConsumerStatefulWidget {
  const ReplacementPickerSheet({this.currentHabitId, super.key});

  final String? currentHabitId;

  @override
  ConsumerState<ReplacementPickerSheet> createState() =>
      _ReplacementPickerSheetState();
}

class _ReplacementPickerSheetState
    extends ConsumerState<ReplacementPickerSheet> {
  AppStrings get strings => ref.read(appStringsProvider);
  final _customTitle = TextEditingController();
  int _customTarget = 7;
  String? _customError;

  @override
  void dispose() {
    _customTitle.dispose();
    super.dispose();
  }

  void _pick(ReplacementChoice choice) {
    Navigator.of(context).pop(choice);
  }

  void _pickCustom() {
    final error = validateCustomReplacementTitle(_customTitle.text);
    if (error != null) {
      setState(() => _customError = error);
      return;
    }
    _pick(
      ReplacementChoice.custom(
        customTitle: _customTitle.text.trim(),
        targetPerWeek: _customTarget,
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Text(
      title,
      style: tokens
          .subtitleStyle(color: v6.onCard)
          .copyWith(fontWeight: FontWeight.w700, fontSize: 17),
    );
  }

  Widget _choiceCard(
    BuildContext context, {
    required String clayAsset,
    required GardenIconData icon,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Padding(
      padding: const EdgeInsets.only(bottom: GardenSpace.cardGap),
      child: BigCard(
        onTap: onTap,
        semanticLabel: '$title, $subtitle${selected ? ', ${strings.selectedSuffix}' : ''}',
        padding: const EdgeInsets.all(GardenSpace.s16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                child: ClayWell(
                  height: 64,
                  child: ClayArt(
                    asset: clayAsset,
                    fallbackIcon: icon,
                    size: 56,
                  ),
                ),
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: tokens
                          .subtitleStyle(color: v6.onCard)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(subtitle, style: v6.quietLabelStyle(tokens)),
                  ],
                ),
              ),
              AnimatedGardenIcon(
                icon: GardenIcons.checkCircleOutlined,
                filledIcon: GardenIcons.checkCircle,
                active: selected,
                moment: GardenIconMoment.check,
                color: v6.faintText,
                activeColor: v6.onCard,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final textTheme = Theme.of(context).textTheme;
    final habitsAsync = ref.watch(habitsControllerProvider);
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
                    asset: GardenClay.sproutPot,
                    fallbackIcon: GardenIcons.sprout,
                    size: 52,
                  ),
                  const SizedBox(width: GardenSpace.s12),
                  Expanded(
                    child: Text(
                      strings.quitReplacementTitle,
                      style: tokens.headlineStyle(color: v6.onCard),
                    ),
                  ),
                ],
              ),
              SizedBox(height: tokens.spacingLg),
              _sectionTitle(context, strings.quitReplacementCatalogTitle),
              SizedBox(height: tokens.spacingSm),
              for (final preset in replacementCatalog)
                _choiceCard(
                  context,
                  clayAsset: replacementClayForKey(preset.iconKey).$1,
                  icon: replacementClayForKey(preset.iconKey).$2,
                  title: preset.localizedTitle(strings),
                  subtitle:
                      '${preset.localizedBlurb(strings)} — '
                      '${toPersianDigits(preset.targetPerWeek.toString())} '
                      '${strings.daysPerWeekSuffix}',
                  selected: false,
                  onTap: () =>
                      _pick(ReplacementChoice.catalog(presetKey: preset.key)),
                ),
              SizedBox(height: tokens.spacingMd),
              _sectionTitle(context, strings.quitReplacementMyHabitsTitle),
              SizedBox(height: tokens.spacingSm),
              habitsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (habits) {
                  if (habits.isEmpty) {
                    return Text(
                      strings.quitReplacementNoHabits,
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.mutedText,
                        height: 1.7,
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final p in habits)
                        _choiceCard(
                          context,
                          clayAsset: GardenClay.sproutPot,
                          icon: GardenIcons.checkCircleOutlined,
                          title: p.habit.title,
                          subtitle:
                              '${strings.quitReplacementStreak}: '
                              '${strings.number(p.streak)} ${strings.dayUnit}',
                          selected: p.habit.id == widget.currentHabitId,
                          onTap: () => _pick(
                            ReplacementChoice.existing(habitId: p.habit.id),
                          ),
                        ),
                    ],
                  );
                },
              ),
              SizedBox(height: tokens.spacingMd),
              _sectionTitle(context, strings.quitReplacementCustomTitle),
              SizedBox(height: tokens.spacingSm),
              VoiceOrTypeField(
                controller: _customTitle,
                decoration: InputDecoration(
                  labelText: strings.quitReplacementCustomTitle,
                  hintText: strings.quitReplacementCustomHint,
                ),
              ),
              SizedBox(height: tokens.spacingMd),
              DropdownButtonFormField<int>(
                initialValue: _customTarget,
                decoration: InputDecoration(
                  labelText: strings.quitReplacementTargetLabel,
                ),
                items: [
                  for (var d = 1; d <= 7; d++)
                    DropdownMenuItem<int>(
                      value: d,
                      child: Text(
                        '${strings.number(d)} ${strings.daysPerWeekSuffix}',
                      ),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _customTarget = v);
                },
              ),
              if (_customError != null) ...[
                SizedBox(height: tokens.spacingSm),
                Text(
                  strings.rmText(_customError!),
                  style: textTheme.bodyMedium?.copyWith(
                    color: tokens.errorText,
                    height: 1.7,
                  ),
                ),
              ],
              const SizedBox(height: GardenSpace.s16),
              BlackPillButton(label: strings.save, onPressed: _pickCustom),
            ],
          ),
        ),
      ),
    );
  }
}
