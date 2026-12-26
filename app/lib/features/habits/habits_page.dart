import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../premium/premium_gate.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/garden_tokens.dart';
import '../garden_growth/clay_art.dart';
import '../garden_growth/garden_plant_art.dart';
import '../hubs/garden_v2_kit.dart';
import 'habit_repository.dart';
import 'habits_controller.dart';

/// The existing create/edit habit flow, shared by the habits list
/// and the garden page's empty-state / add actions. Pass [habit]
/// to edit it, or null to plant a new one.
Future<void> showHabitEditorDialog(
  BuildContext context,
  WidgetRef ref, {
  HabitItem? habit,
}) async {
  final strings = ref.read(appStringsProvider);
  // Phase 2 free cap: planting a 6th active habit is the
  // moment-of-value paywall trigger. Editing an existing habit is
  // never gated, and over-cap habits stay fully usable.
  if (habit == null) {
    final known = ref.read(habitsControllerProvider).valueOrNull;
    final activeCount =
        known?.length ??
        (await ref.read(habitRepositoryProvider).listHabits()).length;
    if (!context.mounted) return;
    final allowed = await guardHabitCreation(
      context,
      ref,
      activeHabitCount: activeCount,
    );
    if (!allowed || !context.mounted) return;
  }
  final nameController = TextEditingController(text: habit?.title ?? '');
  var target = habit?.targetPerWeek ?? 7;
  await showDialog<void>(
    context: context,
    builder: (context) {
      final tokens = context.garden;
      final v6 = context.gardenV6;
      return StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: v6.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCard),
          ),
          title: Row(
            children: [
              const ClayArt(
                asset: GardenClay.sproutPot,
                fallbackIcon: GardenIcons.sprout,
                size: 44,
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Text(
                  habit == null ? strings.addHabit : strings.editHabit,
                  style: tokens.headlineStyle(color: v6.onCard),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VoiceOrTypeField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: strings.habitName,
                  hintText: strings.habitNameHint,
                ),
                autofocus: habit == null,
                textInputAction: TextInputAction.done,
                // UX: save enables the moment a name exists —
                // never a silent dead tap on an empty name.
                onChanged: (_) => setDialogState(() {}),
              ),
              const SizedBox(height: GardenSpace.s16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.targetPerWeek,
                      style: tokens.subtitleStyle(color: v6.onCard),
                    ),
                  ),
                  IconButton(
                    icon: const GardenIcon(GardenIcons.removeCircleOutline),
                    tooltip: strings.lessWord,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: target > 1
                        ? () => setDialogState(() => target--)
                        : null,
                  ),
                  Semantics(
                    label:
                        '${strings.targetPerWeek}: '
                        '${strings.number(target)}',
                    child: ExcludeSemantics(
                      child: SizedBox(
                        width: GardenSpace.s32,
                        child: Text(
                          strings.number(target),
                          textAlign: TextAlign.center,
                          style: v6.bigValueStyle(tokens),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const GardenIcon(GardenIcons.addCircleOutline),
                    tooltip: strings.moreWord,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: target < 7
                        ? () => setDialogState(() => target++)
                        : null,
                  ),
                ],
              ),
            ],
          ),
          actions: [
            GardenButton(
              label: strings.cancel,
              kind: GardenButtonKind.ghost,
              height: GardenV6Tokens.ctaHeight,
              onPressed: () => Navigator.of(context).pop(),
            ),
            BlackPillButton(
              label: strings.save,
              expand: false,
              onPressed: nameController.text.trim().isEmpty
                  ? null
                  : () async {
                      final name = nameController.text.trim();
                      final controller = ref.read(
                        habitsControllerProvider.notifier,
                      );
                      if (habit == null) {
                        await controller.createHabit(
                          title: name,
                          targetPerWeek: target,
                        );
                      } else {
                        await controller.updateHabit(
                          habit.copyWith(title: name, targetPerWeek: target),
                        );
                      }
                      if (context.mounted) Navigator.of(context).pop();
                    },
            ),
          ],
        ),
      );
    },
  );
}

/// Deletes one habit immediately with SnackBar Undo (the habit
/// and its exact check-in logs come back), shared by the habits
/// list and the garden page.
Future<void> deleteHabitWithUndo(
  BuildContext context,
  WidgetRef ref,
  HabitItem habit,
) async {
  final strings = ref.read(appStringsProvider);
  final messenger = ScaffoldMessenger.of(context);
  final controller = ref.read(habitsControllerProvider.notifier);
  final snapshot = await controller.deleteHabit(habit.id);
  showGardenUndoSnackBarOnMessenger(
    messenger,
    message: strings.habitDeletedMessage,
    onUndo: () => controller.restoreHabit(snapshot),
  );
}

/// Habits management list, v6: mesh hero with today's real
/// count, then one BigCard per habit — plant on a soft well,
/// short title, bold watering-days number, quiet stage/streak
/// line, gradient weekly progress, reserve drops, and a circular
/// check quick-action. Add / edit / delete and today toggle keep
/// their exact behaviour; the garden page is the playful face of
/// the same data.
class HabitsPage extends ConsumerWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final asyncState = ref.watch(habitsControllerProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;

    return Scaffold(
      backgroundColor: tokens.background,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: asyncState.when(
          loading: () => Padding(
            padding: EdgeInsets.all(tokens.pageMargin),
            child: const GardenV2Skeleton(rows: 5),
          ),
          error: (e, _) => Padding(
            padding: EdgeInsets.all(tokens.pageMargin),
            child: Center(
              child: GardenV2Error(
                onRetry: () =>
                    ref.read(habitsControllerProvider.notifier).refresh(),
              ),
            ),
          ),
          data: (progress) {
            if (progress.isEmpty) {
              return ListView(
                padding: EdgeInsets.fromLTRB(
                  GardenSpace.page,
                  GardenSpace.s16,
                  GardenSpace.page,
                  GardenSpace.s48 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  MeshHero(
                    eyebrow: strings.habits,
                    value: strings.number(0),
                    label:
                        '${strings.number(0)} ${strings.activeHabitFirstSeed}',
                    semanticLabel: strings.noHabitFirstSeedSemantic,
                    child: const Center(
                      child: ClayArt(
                        asset: GardenClay.sproutPot,
                        fallbackIcon: GardenIcons.sprout,
                        size: 112,
                      ),
                    ),
                  ),
                  const SizedBox(height: GardenSpace.cardGap),
                  BigCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          strings.noHabitsYet,
                          textAlign: TextAlign.center,
                          style: tokens
                              .titleStyle(color: v6.onCard)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: GardenSpace.s8),
                        Text(
                          strings.plantFirstSeedHint,
                          textAlign: TextAlign.center,
                          style: v6.quietLabelStyle(tokens),
                        ),
                        const SizedBox(height: GardenSpace.s20),
                        BlackPillButton(
                          label: strings.addHabit,
                          icon: GardenIcons.add,
                          onPressed: () => showHabitEditorDialog(context, ref),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            final doneToday = progress.where((p) => p.todayDone).length;
            return ListView(
              padding: EdgeInsets.fromLTRB(
                GardenSpace.page,
                GardenSpace.s16,
                GardenSpace.page,
                GardenSpace.s48 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                MeshHero(
                  eyebrow: strings.todayHabitsEyebrow,
                  value:
                      '${strings.number(doneToday)} ${strings.ofLabel} ${strings.number(progress.length)}',
                  label: doneToday == progress.length
                      ? strings.allDoneWellDone
                      : strings.restWaitingNoRush,
                  semanticLabel:
                      '${strings.todayWateredPlantsPrefix} ${strings.number(doneToday)} '
                      '${strings.ofLabel} ${strings.number(progress.length)} '
                      '${strings.habitsDoneTodaySuffix}',
                  child: GradientProgressBar(
                    value: progress.isEmpty ? 0 : doneToday / progress.length,
                    semanticLabel: strings.todayHabitsProgress,
                  ),
                ),
                const SizedBox(height: GardenSpace.sectionGap),
                for (final p in progress) ...[
                  _HabitCard(progress: p),
                  const SizedBox(height: GardenSpace.cardGap),
                ],
              ],
            );
          },
        ),
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: gardenFabBottomPadding(context)),
        child: Semantics(
          container: true,
          button: true,
          label: strings.addHabit,
          onTap: () => showHabitEditorDialog(context, ref),
          child: ExcludeSemantics(
            child: GardenPressable(
              child: Material(
                color: v6.cta,
                shape: const CircleBorder(),
                elevation: 4,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => showHabitEditorDialog(context, ref),
                  child: SizedBox.square(
                    dimension: GardenV6Tokens.quickAddSize,
                    child: Center(
                      child: GardenIcon(
                        GardenIcons.add,
                        size: GardenIcon.large,
                        color: v6.onCta,
                      ),
                    ),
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

class _HabitCard extends ConsumerWidget {
  const _HabitCard({required this.progress});

  final HabitProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final p = progress;
    final plant = resolvePlantState(
      checkedDays: p.checkedDays,
      targetPerWeek: p.habit.targetPerWeek,
      createdAt: p.habit.createdAt,
    );
    final thirsty = plant.thirsty && !p.reserve.protectsToday() && !p.todayDone;

    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 88,
                child: ClayWell(
                  height: 88,
                  warm: thirsty,
                  child: GardenPlantArt(
                    stage: plant.stage,
                    thirsty: thirsty,
                    size: 80,
                  ),
                ),
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.habit.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tokens
                          .subtitleStyle(color: v6.onCard)
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 17),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          strings.number(p.cumulativeWateringDays),
                          style: v6.bigValueStyle(tokens),
                        ),
                        const SizedBox(width: GardenSpace.s8),
                        Flexible(
                          child: Text(
                            strings.wateringDayWord,
                            style: v6.quietLabelStyle(tokens),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${plant.stage.localizedLabel(strings)} • '
                      '${strings.number(p.streak)} ${strings.streakSuffix}'
                      '${thirsty ? ' • ${strings.thirstyWaitingSuffix}' : ''}',
                      style: v6.quietLabelStyle(tokens),
                    ),
                    Row(
                      children: [
                        const ClayArt(
                          asset: GardenClay.waterDrop,
                          fallbackIcon: GardenIcons.waterDrop,
                          size: 22,
                        ),
                        const SizedBox(width: GardenSpace.s4),
                        Expanded(
                          child: Text(
                            '${strings.number(p.reserve.balance)} ${strings.reserveDropsSuffix}',
                            style: v6.quietLabelStyle(tokens),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: strings.edit,
                padding: const EdgeInsets.all(GardenSpace.s12),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onSelected: (value) {
                  if (value == 'edit') {
                    showHabitEditorDialog(context, ref, habit: p.habit);
                  } else if (value == 'delete') {
                    deleteHabitWithUndo(context, ref, p.habit);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'edit', child: Text(strings.edit)),
                  PopupMenuItem(value: 'delete', child: Text(strings.delete)),
                ],
              ),
            ],
          ),
          const SizedBox(height: GardenSpace.s16),
          Row(
            children: [
              Expanded(
                child: GradientProgressBar(
                  value: p.weeklyFraction,
                  semanticLabel: '${strings.weekProgressOf} ${p.habit.title}',
                ),
              ),
              const SizedBox(width: GardenSpace.s12),
              Text(
                '${strings.number(p.completedThisWeek)} '
                '${strings.ofLabel} ${strings.number(p.habit.targetPerWeek)} '
                '${strings.daysPerWeekSuffix}',
                style: v6.quietLabelStyle(tokens),
              ),
            ],
          ),
          const SizedBox(height: GardenSpace.s16),
          Row(
            children: [
              Expanded(
                child: Text(
                  p.todayDone ? strings.doneToday : strings.markDone,
                  style: v6
                      .quietLabelStyle(tokens, color: v6.onCard)
                      .copyWith(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
              Semantics(
                container: true,
                button: true,
                label:
                    '${p.todayDone ? strings.doneToday : strings.markDone}: ${p.habit.title}',
                onTap: () =>
                    ref.read(habitsControllerProvider.notifier).toggleToday(p),
                child: ExcludeSemantics(
                  child: GardenPressable(
                    child: Material(
                      color: p.todayDone ? v6.segmentTrack : v6.cta,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          if (!p.todayDone) gardenSuccessHaptic();
                          ref
                              .read(habitsControllerProvider.notifier)
                              .toggleToday(p);
                        },
                        child: SizedBox.square(
                          dimension: 56,
                          child: Center(
                            child: AnimatedGardenIcon(
                              icon: GardenIcons.checkCircleOutlined,
                              filledIcon: GardenIcons.checkCircle,
                              active: p.todayDone,
                              moment: GardenIconMoment.check,
                              size: GardenIcon.large,
                              color: p.todayDone ? v6.quietText : v6.onCta,
                              activeColor: p.todayDone
                                  ? v6.quietText
                                  : v6.onCta,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
