import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/logic/dates.dart';
import '../../core/l10n/fa_strings.dart';
import '../../core/nutrition/nutrition_logic.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../coach/garden_presentation.dart';
import '../coach/v6_lane_widgets.dart';
import 'food_log_sheet.dart';
import 'nutrition_controller.dart';
import 'nutrition_repository.dart';

/// Nutrition tab — Living Garden «سلامت», v6 «Iconly style»: a
/// mesh hero carrying today's real kilocalories as the giant
/// number (frosted امروز / وزن و آب pill, like Sleep/Activity),
/// a clay food-category grid, white radius-32 BigCards for macros
/// and meals, gradient progress, black pill CTAs. Today's food
/// log + totals, weight trend and water, all from the real local
/// database; empty states are honest. The safety label (§0) is
/// always visible — this module is general information, never a
/// doctor. Presentation only; every entry flow (log food, weight,
/// water, targets, delete) is unchanged.
class NutritionPage extends ConsumerWidget {
  const NutritionPage({super.key});

  void _openLogSheet(BuildContext context) {
    showGardenChromeSheet<void>(
      context,
      useSafeArea: true,
      builder: (_) => const FoodLogSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = ref.watch(selectedNutritionSectionProvider);
    final async = ref.watch(nutritionControllerProvider);
    final tokens = context.garden;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GardenPageBackground(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            tokens.pageMargin,
            tokens.spacingLg,
            tokens.pageMargin,
            // + floating-dock clearance (see app_shell).
            tokens.spacingXxl + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            async.when(
              loading: () => const GardenSkeleton(),
              error: (e, _) => GardenEmptyState(
                title: 'خواندن اطلاعات نشد',
                message: Fa.loadError,
                actionLabel: 'تلاش دوباره',
                onAction: () =>
                    ref.read(nutritionControllerProvider.notifier).refresh(),
              ),
              data: (state) {
                final kcal = state.totals.kcal.round();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // v6 mesh hero: giant real kcal, frosted
                    // امروز / وزن و آب pill (Sleep/Activity), and
                    // the day's water as the quiet fact under it.
                    GardenEntrance(
                      child: MeshHero(
                        eyebrow: 'تغذیه',
                        segments: const [
                          Fa.nutritionSectionToday,
                          Fa.nutritionSectionWeightWater,
                        ],
                        selectedSegment: section,
                        onSegmentChanged: (value) =>
                            ref
                                    .read(
                                      selectedNutritionSectionProvider.notifier,
                                    )
                                    .state =
                                value,
                        value: '${gardenFaNum(kcal)} کیلوکالری',
                        // Water has its own ring below; hero
                        // carries one fact (v8).
                        label: 'انرژی امروز',
                      ),
                    ),
                    SizedBox(height: tokens.spacingMd),
                    GardenEntrance(
                      index: 1,
                      child: BigCard(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GardenIconDisc(
                              icon: GardenIcons.healthAndSafetyOutlined,
                              color: tokens.successText,
                            ),
                            SizedBox(width: tokens.spacingMd),
                            Expanded(
                              child: Text(
                                Fa.nutritionSafetyNote,
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(height: 1.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: tokens.spacingLg),
                    if (section == 1)
                      _WeightWaterSection(state: state)
                    else
                      _TodaySection(
                        state: state,
                        onLog: () => _openLogSheet(context),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TodaySection extends ConsumerWidget {
  const _TodaySection({required this.state, required this.onLog});

  final NutritionState state;
  final VoidCallback onLog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.garden;
    final totals = state.totals;
    final kcalProgress = state.kcalProgressValue;

    // Hero: water ring (the day's watering) beside the kcal
    // number — one glance answers «امروز باغم چقدر آب و غذا گرفت؟».
    // Stacks at 200%-class text instead of squeezing.
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final waterRing = GardenProgressRing(
      completed: state.waterMlToday,
      total: math.max(state.waterTargetMl, 1),
      label: 'میلی‌لیتر آب امروز',
      size: GardenSpace.s40 * 3,
    );
    final kcalBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GardenPillTag(
          label: 'انرژی امروز',
          icon: GardenIcons.localFireDepartmentOutlined,
        ),
        SizedBox(height: tokens.spacingSm),
        Semantics(
          label:
              '${gardenFaNum(totals.kcal.round())} کیلوکالری امروز'
              '${kcalProgress == null ? '' : '، ${gardenFaNum((kcalProgress * 100).round())} درصد از هدفت'}',
          child: ExcludeSemantics(
            child: Text(
              gardenFaNum(totals.kcal.round()),
              style: tokens.statStyle().copyWith(
                fontSize: GardenType.hero,
                height: 1.25,
              ),
            ),
          ),
        ),
        Text(
          'کیلوکالری امروز',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: tokens.mutedText,
            height: 1.7,
          ),
        ),
        SizedBox(height: tokens.spacingMd),
        if (kcalProgress != null) ...[
          GardenProgressLine(
            fraction: kcalProgress,
            color: tokens.warningText,
            semanticLabel:
                '${gardenFaNum((kcalProgress * 100).round())} درصد از '
                'هدف ${gardenFaNum(state.targets.kcal!)} کیلوکالری',
          ),
          SizedBox(height: tokens.spacingSm),
          Text(
            'از ${gardenFaNum(state.targets.kcal!)} کیلوکالری هدفت '
            '(${gardenFaNum((kcalProgress * 100).round())}٪)',
            style: theme.textTheme.bodySmall?.copyWith(
              color: tokens.mutedText,
              height: 1.7,
            ),
          ),
        ] else
          Text(
            Fa.nutritionNoTarget,
            style: theme.textTheme.bodySmall?.copyWith(
              color: tokens.mutedText,
              height: 1.8,
            ),
          ),
      ],
    );
    final hero = BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (textScale > 1.6) ...[
            Center(child: waterRing),
            SizedBox(height: tokens.spacingLg),
            kcalBlock,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                waterRing,
                SizedBox(width: tokens.spacingLg),
                Expanded(child: kcalBlock),
              ],
            ),
          SizedBox(height: tokens.spacingLg),
          BlackPillButton(
            label: Fa.nutritionAddFood,
            icon: GardenIcons.addRounded,
            onPressed: onLog,
          ),
        ],
      ),
    );

    final children = <Widget>[
      hero,
      SizedBox(height: tokens.cardGap),
      // Clay food-category grid (owner food card): every tile
      // opens the real food-log sheet; badges are real counts.
      BigCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'دسته‌های غذای امروز',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.6,
              ),
            ),
            SizedBox(height: tokens.spacingMd),
            V6ClayGrid(
              tiles: [
                V6ClayTileData(
                  label: 'سبزیجات',
                  asset: ClayAssets.broccoli,
                  semanticLabel: 'سبزیجات، ثبت غذا',
                  onTap: onLog,
                ),
                V6ClayTileData(
                  label: 'هویج و ریشه‌ها',
                  asset: ClayAssets.carrot,
                  semanticLabel: 'هویج و ریشه‌ها، ثبت غذا',
                  onTap: onLog,
                ),
                V6ClayTileData(
                  label: 'میوه',
                  asset: ClayAssets.apple,
                  badgeLabel: state.foodCount > 0
                      ? gardenFaNum(state.foodCount)
                      : null,
                  semanticLabel:
                      'میوه، ثبت غذا؛ ${gardenFaNum(state.foodCount)} '
                      'غذای ثبت‌شده امروز',
                  onTap: onLog,
                ),
                V6ClayTileData(
                  label: 'آب',
                  asset: ClayAssets.waterBottle,
                  badgeLabel:
                      '${gardenFaNum(state.waterTargetMl > 0 ? (state.waterMlToday / state.waterTargetMl * 100).round() : 0)}٪',
                  semanticLabel:
                      'آب، ثبت غذا؛ آب امروز '
                      '${gardenFaNum(state.waterMlToday)} میلی‌لیتر',
                  onTap: onLog,
                ),
              ],
            ),
          ],
        ),
      ),
      SizedBox(height: tokens.cardGap),
      GardenGlassSection(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const GardenSectionHeader(
              title: 'ترکیب غذای امروز',
              icon: GardenIcons.pieChartOutline,
            ),
            SizedBox(height: tokens.spacingMd),
            _MacroRow(
              label: 'پروتئین',
              grams: totals.protein,
              target: state.targets.proteinG,
              color: tokens.successText,
            ),
            _MacroRow(
              label: 'کربوهیدرات',
              grams: totals.carbs,
              target: state.targets.carbsG,
              color: tokens.warningText,
            ),
            _MacroRow(
              label: 'چربی',
              grams: totals.fat,
              target: state.targets.fatG,
              color: tokens.terracottaText,
            ),
            Text(
              '${Fa.nutritionFoodCount}: ${gardenFaNum(state.foodCount)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.7,
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: tokens.cardGap),
    ];
    if (state.today.isEmpty) {
      children.add(
        GardenEmptyState(
          title: 'خاک امروز هنوز خالیه',
          message: '${Fa.nutritionNoLogs}\n${Fa.nutritionNoLogsHint}',
          actionLabel: Fa.nutritionAddFood,
          onAction: onLog,
        ),
      );
    } else {
      for (final meal in mealNames) {
        final logs = state.today.where((l) => l.meal == meal).toList();
        if (logs.isEmpty) continue;
        final mealKcal = logs.fold<double>(0, (sum, l) => sum + l.macros.kcal);
        children.add(
          GardenGlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        meal,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.6,
                        ),
                      ),
                    ),
                    Text(
                      '${gardenFaNum(mealKcal)} کیلوکالری',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: tokens.mutedText,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: GardenSpace.s16),
                for (final log in logs) _FoodLogRow(log: log),
              ],
            ),
          ),
        );
        children.add(SizedBox(height: tokens.cardGap));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

class _MacroRow extends StatelessWidget {
  const _MacroRow({
    required this.label,
    required this.grams,
    required this.target,
    required this.color,
  });

  final String label;
  final double grams;
  final double? target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final theme = Theme.of(context);
    final progress = target != null && target! > 0
        ? (grams / target!).clamp(0.0, 1.0)
        : null;
    final valueLabel = target == null
        ? '${gardenFaNum(grams)} گرم'
        : '${gardenFaNum(grams)} از ${gardenFaNum(target!)} گرم';
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: GardenSpace.s12,
                height: GardenSpace.s12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              SizedBox(width: tokens.spacingSm),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.6,
                  ),
                ),
              ),
              // Fixed value column: macro rows align as a table.
              SizedBox(
                width: GardenSpace.s40 * 3,
                child: Text(
                  valueLabel,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tokens.mutedText,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
          if (progress != null) ...[
            SizedBox(height: tokens.spacingSm),
            GardenProgressLine(
              fraction: progress,
              color: color,
              semanticLabel: '$label: $valueLabel',
            ),
          ],
        ],
      ),
    );
  }
}

class _FoodLogRow extends ConsumerWidget {
  const _FoodLogRow({required this.log});

  final FoodLog log;

  Future<void> _deleteWithUndo(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(nutritionControllerProvider.notifier);
    await controller.deleteLog(log.id);
    showGardenUndoSnackBarOnMessenger(
      messenger,
      message: Fa.foodLogDeletedMessage,
      onUndo: () => controller.restoreLog(log.id),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final time = formatTimeOfDay(log.eatenAt.hour, log.eatenAt.minute);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: 56,
      title: Text(log.foodNameSnapshot),
      subtitle: Text('${gardenFaNum(log.amountGrams)} گرم • $time'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (log.food?.isEstimated == true)
            GardenPillTag(
              label: Fa.nutritionEstimatedLabel,
              color: tokens.warningText,
            ),
          if (log.food?.isCustom == true)
            GardenPillTag(
              label: Fa.nutritionCustomLabel,
              color: tokens.successText,
            ),
          const SizedBox(width: GardenSpace.s8),
          // Fixed kcal column: values align down the meal card.
          SizedBox(
            width: GardenSpace.s48,
            child: Text(
              gardenFaNum(log.macros.kcal),
              textAlign: TextAlign.end,
              style: tokens.subtitleStyle(),
            ),
          ),
          IconButton(
            icon: const GardenIcon(GardenIcons.deleteOutline),
            tooltip: Fa.delete,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: () => _deleteWithUndo(context, ref),
          ),
        ],
      ),
    );
  }
}

class _WeightWaterSection extends ConsumerWidget {
  const _WeightWaterSection({required this.state});

  final NutritionState state;

  Future<void> _logWeight(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final value = await showGardenChromeDialog<double>(
      context,
      title: Fa.nutritionWeightLog,
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: Fa.nutritionWeightLabel,
          hintText: Fa.nutritionWeightHint,
        ),
      ),
      actions: [
        GardenButton(
          label: Fa.cancel,
          kind: GardenButtonKind.ghost,
          onPressed: () => Navigator.of(context).pop(),
        ),
        GardenButton(
          label: Fa.save,
          onPressed: () {
            final v = parseFaDouble(controller.text);
            if (v != null) Navigator.of(context).pop(v);
          },
        ),
      ],
    );
    if (value == null) return;
    final error = validateWeightKg(value);
    if (error != null) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
      return;
    }
    await ref
        .read(nutritionControllerProvider.notifier)
        .logWeight(weightKg: value);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(Fa.nutritionWeightLogged)));
    }
  }

  Future<void> _addWater(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController(text: '۲۵۰');
    final value = await showGardenChromeDialog<int>(
      context,
      title: Fa.nutritionWaterAdd,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GardenButton(
            label: Fa.nutritionWaterGlass,
            kind: GardenButtonKind.secondary,
            expand: true,
            onPressed: () => Navigator.of(context).pop(250),
          ),
          const SizedBox(height: GardenSpace.s16),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: Fa.nutritionWaterCustomLabel,
            ),
          ),
        ],
      ),
      actions: [
        GardenButton(
          label: Fa.cancel,
          kind: GardenButtonKind.ghost,
          onPressed: () => Navigator.of(context).pop(),
        ),
        GardenButton(
          label: Fa.save,
          onPressed: () {
            final v = parseFaInt(controller.text);
            if (v != null) Navigator.of(context).pop(v);
          },
        ),
      ],
    );
    if (value == null) return;
    final error = validateWaterMl(value);
    if (error != null) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
      return;
    }
    await ref.read(nutritionControllerProvider.notifier).addWater(value);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(Fa.nutritionWaterLogged)));
    }
  }

  /// Weight trend as a soft area chart. Values are normalized to the
  /// observed min–max range (a weight axis never starts at zero);
  /// the semantic label carries the real kilograms, and fewer than
  /// two points shows an honest note instead of a fake line.
  Widget _weightTrendChart(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.garden;
    final points = state.weightTrend.length > 14
        ? state.weightTrend.sublist(state.weightTrend.length - 14)
        : state.weightTrend;
    if (points.length < 2) {
      return Text(
        'برای دیدن روند وزن، دست‌کم دو ثبت لازم داری؛ '
        'هر ثبت تازه، خاک باغت رو بهتر نشون می‌ده.',
        style: theme.textTheme.bodySmall?.copyWith(
          color: tokens.mutedText,
          height: 1.8,
        ),
      );
    }
    final averages = [for (final p in points) p.average];
    final minValue = averages.reduce(math.min);
    final maxValue = averages.reduce(math.max);
    final span = math.max(maxValue - minValue, 0.5);
    final values = [
      for (final v in averages) ((v - minValue) / span).clamp(0.05, 1.0),
    ];
    final labels = [
      for (final p in points)
        formatJalali(dateFromDayEpoch(p.dayEpoch)).split(' ').first,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'روند میانگین وزن (کیلوگرم)',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.6,
          ),
        ),
        SizedBox(height: tokens.spacingSm),
        GardenSoftAreaChart(
          values: values,
          labels: labels,
          highlightedIndex: values.length - 1,
          semanticLabel:
              'روند وزن: از ${gardenFaNum(averages.first)} تا '
              '${gardenFaNum(averages.last)} کیلوگرم در '
              '${gardenFaNum(points.length)} ثبت',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.garden;
    final trend = state.latestTrendAverage;
    final change = state.weightChangeThisWeek;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GardenGlassSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GardenSectionHeader(
                title: Fa.nutritionWeightTitle,
                icon: GardenIcons.monitorWeightOutlined,
                iconColor: tokens.successText,
              ),
              SizedBox(height: tokens.sectionHeaderGap),
              if (state.latestWeight == null)
                GardenEmptyState(
                  title: 'هنوز وزنی ثبت نکردی',
                  message: Fa.nutritionNoWeight,
                  actionLabel: Fa.nutritionWeightLog,
                  onAction: () => _logWeight(context, ref),
                )
              else ...[
                Text(
                  '${gardenFaNum(state.latestWeight!.weightKg)} کیلوگرم',
                  style: tokens.statStyle(),
                ),
                if (trend != null)
                  Text(
                    '${Fa.nutritionTrend7}: ${gardenFaNum(trend)} کیلوگرم',
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
                  ),
                if (change != null)
                  Text(
                    '${Fa.nutritionWeightChangeWeek}: '
                    '${change >= 0 ? '+' : ''}${gardenFaNum(change)} کیلوگرم',
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
                  ),
                SizedBox(height: tokens.spacingMd),
                _weightTrendChart(context),
                SizedBox(height: tokens.spacingMd),
                GardenPrimaryAction(
                  icon: GardenIcons.monitorWeightOutlined,
                  label: Fa.nutritionWeightLog,
                  onPressed: () => _logWeight(context, ref),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: tokens.cardGap),
        GardenGlassSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GardenSectionHeader(
                title: Fa.nutritionWaterTitle,
                icon: GardenIcons.waterDropOutlined,
                iconColor: tokens.infoText,
              ),
              SizedBox(height: tokens.sectionHeaderGap),
              Center(
                child: GardenProgressRing(
                  completed: state.waterMlToday,
                  total: math.max(state.waterTargetMl, 1),
                  label: 'میلی‌لیتر آب امروز',
                ),
              ),
              // Ring already shows the amount; one quiet line
              // with the target, no bar + duplicate texts (v8).
              SizedBox(height: tokens.spacingMd),
              Text(
                '${gardenFaNum(state.waterMlToday)} از '
                '${gardenFaNum(state.waterTargetMl)} میلی‌لیتر',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
              ),
              Text(
                Fa.nutritionWaterTargetNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tokens.mutedText,
                  height: 1.8,
                ),
              ),
              SizedBox(height: tokens.spacingMd),
              // Quiet pair: weight logging above owns this
              // section's one black pill.
              V6QuietPillButton(
                label: Fa.nutritionWaterAdd,
                icon: GardenIcons.localDrinkOutlined,
                onPressed: () => _addWater(context, ref),
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.cardGap),
        _TargetsCard(state: state),
      ],
    );
  }
}

class _TargetsCard extends ConsumerStatefulWidget {
  const _TargetsCard({required this.state});

  final NutritionState state;

  @override
  ConsumerState<_TargetsCard> createState() => _TargetsCardState();
}

class _TargetsCardState extends ConsumerState<_TargetsCard> {
  late final TextEditingController _kcalController;
  late final TextEditingController _proteinController;
  late final TextEditingController _carbsController;
  late final TextEditingController _fatController;
  late final TextEditingController _waterController;

  @override
  void initState() {
    super.initState();
    final t = widget.state.targets;
    _kcalController = TextEditingController(
      text: t.kcal == null ? '' : gardenFaNum(t.kcal!),
    );
    _proteinController = TextEditingController(
      text: t.proteinG == null ? '' : gardenFaNum(t.proteinG!),
    );
    _carbsController = TextEditingController(
      text: t.carbsG == null ? '' : gardenFaNum(t.carbsG!),
    );
    _fatController = TextEditingController(
      text: t.fatG == null ? '' : gardenFaNum(t.fatG!),
    );
    _waterController = TextEditingController(
      text: t.waterMl == null ? '' : gardenFaNum(t.waterMl!),
    );
  }

  @override
  void dispose() {
    _kcalController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _waterController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final kcal = parseFaDouble(_kcalController.text);
    final protein = parseFaDouble(_proteinController.text);
    final carbs = parseFaDouble(_carbsController.text);
    final fat = parseFaDouble(_fatController.text);
    final water = parseFaInt(_waterController.text);
    try {
      await ref
          .read(nutritionControllerProvider.notifier)
          .setTargets(
            kcal: kcal,
            proteinG: protein,
            carbsG: carbs,
            fatG: fat,
            waterMl: water,
          );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(Fa.nutritionTargetsSaved)));
      }
    } on ArgumentError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return GardenGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GardenSectionHeader(
            title: Fa.nutritionTargetsTitle,
            icon: GardenIcons.flagOutlined,
            caption: Fa.nutritionTargetsSubtitle,
          ),
          SizedBox(height: tokens.sectionHeaderGap),
          TextField(
            controller: _kcalController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: Fa.nutritionTargetKcalLabel,
            ),
          ),
          SizedBox(height: tokens.spacingSm),
          TextField(
            controller: _proteinController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: Fa.nutritionTargetProteinLabel,
            ),
          ),
          SizedBox(height: tokens.spacingSm),
          TextField(
            controller: _carbsController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: Fa.nutritionTargetCarbsLabel,
            ),
          ),
          SizedBox(height: tokens.spacingSm),
          TextField(
            controller: _fatController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: Fa.nutritionTargetFatLabel,
            ),
          ),
          SizedBox(height: tokens.spacingSm),
          TextField(
            controller: _waterController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: Fa.nutritionTargetWaterLabel,
            ),
          ),
          SizedBox(height: tokens.spacingMd),
          BlackPillButton(label: Fa.save, onPressed: _save),
        ],
      ),
    );
  }
}
