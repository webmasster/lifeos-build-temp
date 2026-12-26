import 'package:flutter/material.dart';

import '../theme/garden_tokens.dart';
import 'garden_controls.dart';
import 'garden_glass.dart';
import 'garden_motion.dart';
import 'garden_skeleton.dart';
import 'garden_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_locale.dart';
import '../l10n/strings_shell_misc.dart';

/// v2 showcase (DESIGN_SYSTEM.md 13): every v2 control/motion/
/// skeleton in one column. Used by the component gallery (light/
/// dark/RTL/large-text toggles there) and by the v2 golden tests,
/// so what is reviewed is exactly what is golden-locked.
class GardenV2Showcase extends ConsumerStatefulWidget {
  const GardenV2Showcase({super.key});

  @override
  ConsumerState<GardenV2Showcase> createState() => _GardenV2ShowcaseState();
}

class _GardenV2ShowcaseState extends ConsumerState<GardenV2Showcase> {
  AppStrings get s => ref.read(appStringsProvider);

  late final Set<String> _chips = {s.filterAll};
  bool _celebrate = false;
  int _streak = 12;

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;
    return GardenStagger(
      spacing: tokens.cardGap,
      children: [
        GardenGlassCard(
          elevation: GardenGlassElevation.raised,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.smGoodMorningGardener, style: tokens.displayStyle()),
              SizedBox(height: tokens.spacingSm),
              Text(
                s.smTodayYourGardenWantsJustOneGlass,
                style: tokens.bodyStyle(color: tokens.mutedText),
              ),
              SizedBox(height: tokens.spacingLg),
              Row(
                children: [
                  GardenAnimatedNumber(value: _streak, suffix: s.daysUnit),
                  SizedBox(width: tokens.spacingXl),
                  Text(s.smWateringStreak, style: tokens.bodySmallStyle()),
                ],
              ),
            ],
          ),
        ),
        GardenSectionHeader(
          title: s.smTodaySActions,
          subtitle: s.smThreeSmallStepsThatIsEnough,
          actionLabel: s.viewAll,
          onAction: () {},
        ),
        Wrap(
          spacing: tokens.spacingSm,
          runSpacing: tokens.spacingSm,
          children: [
            for (final label in [
              s.filterAll,
              s.habitsSegment,
              s.smTasks,
              s.focusWord,
            ])
              GardenChip(
                label: label,
                selected: _chips.contains(label),
                onSelected: (selected) => setState(() {
                  selected ? _chips.add(label) : _chips.remove(label);
                }),
              ),
          ],
        ),
        GardenGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GardenButton(
                label: s.wateringToday,
                icon: GardenIcons.waterDropRounded,
                expand: true,
                onPressed: () => setState(() {
                  _celebrate = true;
                  _streak++;
                }),
              ),
              SizedBox(height: tokens.spacingMd),
              Row(
                children: [
                  Expanded(
                    child: GardenButton(
                      label: s.smRemindMeLater,
                      kind: GardenButtonKind.secondary,
                      expand: true,
                      onPressed: () {},
                    ),
                  ),
                  SizedBox(width: tokens.spacingMd),
                  Expanded(
                    child: GardenButton(
                      label: s.smDeleteHabit,
                      kind: GardenButtonKind.danger,
                      expand: true,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              SizedBox(height: tokens.spacingMd),
              Row(
                children: [
                  GardenButton(
                    label: s.smSaving2,
                    loading: true,
                    onPressed: () {},
                  ),
                  SizedBox(width: tokens.spacingMd),
                  GardenButton(label: s.smDisabled, onPressed: null),
                  const Spacer(),
                  GardenIconButton(
                    icon: GardenIcons.settingsRounded,
                    semanticLabel: s.settings,
                    filled: true,
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
        GardenGlassCard(
          child: Row(
            children: [
              GardenCelebration(
                active: _celebrate,
                semanticLabel: s.smWellDoneTodaySWateringIsComplete,
              ),
              SizedBox(width: tokens.spacingLg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.smSuccessCelebration, style: tokens.subtitleStyle()),
                    Text(
                      s.smWithTheWaterButtonPetalsOpen,
                      style: tokens.bodySmallStyle(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        GardenGlassCard(
          child: Wrap(
            spacing: tokens.spacingSm,
            runSpacing: tokens.spacingSm,
            children: [
              GardenButton(
                label: s.smOpenSheet,
                kind: GardenButtonKind.secondary,
                onPressed: () => showGardenSheet<void>(
                  context,
                  title: s.smWateringReminder,
                  child: Text(
                    s.smEveryDayAtEightInTheMorning,
                    style: tokens.bodyStyle(),
                  ),
                ),
              ),
              GardenButton(
                label: s.smDialog,
                kind: GardenButtonKind.secondary,
                onPressed: () => showGardenDialog<void>(
                  context,
                  title: s.smLeavingTheGarden,
                  message: s.smYourPlantsStayHereWaitingForYou,
                  actions: [
                    GardenButton(
                      label: s.smIWillStay,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              GardenButton(
                label: s.smSnackbar,
                kind: GardenButtonKind.secondary,
                onPressed: () => showGardenSnackBar(
                  context,
                  message: s.smTodaySWateringWasRecorded,
                ),
              ),
            ],
          ),
        ),
        const GardenSkeletonRegion(
          child: Column(
            children: [
              GardenSkeletonBentoPair(),
              SizedBox(height: 12),
              GardenSkeletonTile(),
            ],
          ),
        ),
      ],
    );
  }
}
