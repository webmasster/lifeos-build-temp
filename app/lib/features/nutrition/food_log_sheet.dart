import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_foods.dart';
import '../../core/nutrition/nutrition_logic.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../coach/garden_presentation.dart';
import 'custom_food_sheet.dart';
import 'nutrition_controller.dart';
import 'nutrition_repository.dart';

/// Bottom sheet for logging a food: Persian search → pick a food →
/// amount in grams (or an Iranian unit, labelled approximate) →
/// meal → date/time (default now, editable). Amount is REQUIRED.
/// Custom foods can be created from here.
class FoodLogSheet extends ConsumerStatefulWidget {
  const FoodLogSheet({super.key});

  @override
  ConsumerState<FoodLogSheet> createState() => _FoodLogSheetState();
}

class _FoodLogSheetState extends ConsumerState<FoodLogSheet> {
  AppStrings get strings => ref.read(appStringsProvider);
  final _searchController = TextEditingController();
  final _amountController = TextEditingController();
  String _query = '';

  /// Cached search future keyed by query: creating it in build
  /// re-queried on every rebuild (amount typing, chip taps).
  Future<List<Food>>? _searchFuture;
  String? _searchFutureQuery;

  Future<List<Food>> _search() {
    if (_searchFuture == null || _searchFutureQuery != _query) {
      _searchFutureQuery = _query;
      _searchFuture = ref
          .read(nutritionControllerProvider.notifier)
          .searchFoods(_query);
    }
    return _searchFuture!;
  }

  Food? _selected;
  DateTime _eatenAt = DateTime.now();

  /// Set in initState from [_eatenAt] via [defaultMealForTime] —
  /// never a hardcoded ناهار. Recomputed when the date/time changes
  /// until the user picks a meal by hand ([_mealManuallySelected]).
  late String _meal;
  bool _mealManuallySelected = false;

  @override
  void initState() {
    super.initState();
    _meal = defaultMealForTime(_eatenAt);
  }

  /// Unit chip selected for the amount ('gram' = exact grams typed).
  String _unitLabel = 'gram';
  int _unitCount = 1;

  String? _error;

  @override
  void dispose() {
    _searchController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  double get _selectedUnitGrams {
    if (_unitLabel == 'gram') return 1;
    if (_unitLabel == 'piece' && _selected?.pieceGrams != null) {
      return _selected!.pieceGrams!;
    }
    return iranianUnits.firstWhere((u) => u.label == _unitLabel).grams;
  }

  void _applyUnit(String label) {
    setState(() {
      _unitLabel = label;
      _unitCount = 1;
      if (label != 'gram') {
        _amountController.text = strings.decimalNumber(
          _selectedUnitGrams * _unitCount,
        );
      }
    });
  }

  void _applyUnitCount(int count) {
    setState(() {
      _unitCount = count;
      _amountController.text = strings.decimalNumber(
        _selectedUnitGrams * count,
      );
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _eatenAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked == null) return;
    setState(() {
      _eatenAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _eatenAt.hour,
        _eatenAt.minute,
      );
      if (!_mealManuallySelected) {
        _meal = defaultMealForTime(_eatenAt);
      }
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_eatenAt),
    );
    if (picked == null) return;
    setState(() {
      _eatenAt = DateTime(
        _eatenAt.year,
        _eatenAt.month,
        _eatenAt.day,
        picked.hour,
        picked.minute,
      );
      if (!_mealManuallySelected) {
        _meal = defaultMealForTime(_eatenAt);
      }
    });
  }

  Future<void> _save() async {
    final food = _selected;
    if (food == null) {
      setState(() => _error = strings.nutritionNoFoodFound);
      return;
    }
    final grams = parseFaDouble(_amountController.text);
    final error = validateAmountGrams(grams, strings.language);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    await ref
        .read(nutritionControllerProvider.notifier)
        .logFood(
          foodId: food.id,
          amountGrams: grams!,
          meal: _meal,
          eatenAt: _eatenAt,
        );
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(strings.nutritionFoodLogged)));
  }

  Future<void> _openCustomFood() async {
    // Sheet over sheet: opaque chrome, no second live blur.
    final food = await showGardenChromeSheet<Food>(
      context,
      useSafeArea: true,
      liveBlur: false,
      builder: (_) => const CustomFoodSheet(),
    );
    if (food == null) return;
    setState(() {
      _selected = food;
      _query = food.name;
      _searchController.text = food.name;
    });
  }

  @override
  Widget build(BuildContext context) {
    final food = _selected;
    final tokens = context.garden;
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
              label: strings.yourGardenSoilLabel,
              icon: GardenIcons.restaurantOutlined,
            ),
            SizedBox(height: tokens.spacingSm),
            Text(strings.nutritionAddFood, style: tokens.titleStyle()),
            SizedBox(height: tokens.spacingLg),
            // The mic owns the field's suffix slot, so the
            // clear-selection button sits beside the field
            // (same 48dp target, same action) instead of in it.
            Row(
              children: [
                Expanded(
                  child: VoiceOrTypeField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: strings.nutritionSearchHint,
                      prefixIcon: const GardenIcon(GardenIcons.search),
                    ),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ),
                if (food != null)
                  IconButton(
                    icon: const GardenIcon(GardenIcons.clear),
                    tooltip: strings.clearSelectionTooltip,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: () {
                      setState(() {
                        _selected = null;
                        _query = '';
                        _searchController.clear();
                      });
                    },
                  ),
              ],
            ),
            SizedBox(height: tokens.spacingSm),
            if (food == null) ...[
              FutureBuilder<List<Food>>(
                future: _search(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const GardenSkeleton(rows: 2, hero: false);
                  }
                  if (snapshot.hasError) {
                    return GardenEmptyState(
                      title: strings.infoLoadFailedTitle,
                      message: strings.loadError,
                      actionLabel: strings.todayRetry,
                      onAction: () => setState(() => _searchFuture = null),
                    );
                  }
                  final results = snapshot.data ?? const [];
                  if (results.isEmpty) {
                    return Text(strings.nutritionNoFoodFound);
                  }
                  return ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final item = results[index];
                        return ListTile(
                          minTileHeight: 56,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: GardenSpace.s16,
                            vertical: GardenSpace.s8,
                          ),
                          title: Text(strings.foodName(item.name)),
                          subtitle: Text(
                            '${strings.foodCategory(item.category)} • '
                            '${strings.decimalNumber(item.kcalPer100g)} ${strings.kcalPer100gSuffix}'
                            '${item.isEstimated ? ' • ${strings.nutritionEstimatedLabel}' : ''}',
                          ),
                          onTap: () => setState(() => _selected = item),
                        );
                      },
                    ),
                  );
                },
              ),
              SizedBox(height: tokens.spacingSm),
              GardenButton(
                label: strings.nutritionAddCustomFood,
                icon: GardenIcons.add,
                kind: GardenButtonKind.secondary,
                expand: true,
                onPressed: _openCustomFood,
              ),
            ] else ...[
              _SelectedFoodCard(food: food),
              SizedBox(height: tokens.spacingLg),
              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: strings.nutritionAmountLabel,
                  hintText: strings.nutritionAmountHint,
                ),
                onChanged: (_) {
                  if (_unitLabel != 'gram') {
                    setState(() => _unitLabel = 'gram');
                  }
                },
              ),
              SizedBox(height: tokens.spacingSm),
              Wrap(
                spacing: GardenSpace.s8,
                runSpacing: GardenSpace.s8,
                children: [
                  GardenChip(
                    label: strings.gramUnit,
                    selected: _unitLabel == 'gram',
                    onSelected: (_) => _applyUnit('gram'),
                  ),
                  for (final unit in iranianUnits)
                    GardenChip(
                      label: strings.foodUnit(unit.label),
                      selected: _unitLabel == unit.label,
                      onSelected: (_) => _applyUnit(unit.label),
                    ),
                  if (_selected?.pieceGrams != null)
                    GardenChip(
                      label: strings.pieceUnitLabel,
                      selected: _unitLabel == 'piece',
                      onSelected: (_) => _applyUnit('piece'),
                    ),
                ],
              ),
              if (_unitLabel != 'gram') ...[
                SizedBox(height: tokens.spacingSm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${strings.nutritionUnitApproximate}: '
                        '${strings.decimalNumber(1)} '
                        '${_unitLabel == 'gram'
                            ? strings.gramUnit
                            : _unitLabel == 'piece'
                            ? strings.pieceUnitLabel
                            : _unitLabel} ≈ '
                        '${strings.decimalNumber(_selectedUnitGrams)} ${strings.gramUnit}',
                      ),
                    ),
                    IconButton(
                      icon: const GardenIcon(GardenIcons.remove),
                      tooltip: strings.decreaseCountTooltip,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: _unitCount > 1
                          ? () => _applyUnitCount(_unitCount - 1)
                          : null,
                    ),
                    SizedBox(
                      width: GardenSpace.s48,
                      child: Semantics(
                        label:
                            '${strings.countLabelPrefix} ${strings.decimalNumber(_unitCount)}',
                        child: ExcludeSemantics(
                          child: Text(
                            strings.decimalNumber(_unitCount),
                            textAlign: TextAlign.center,
                            style: tokens.subtitleStyle(),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const GardenIcon(GardenIcons.add),
                      tooltip: strings.increaseCountTooltip,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: () => _applyUnitCount(_unitCount + 1),
                    ),
                  ],
                ),
              ],
              SizedBox(height: tokens.sectionGap),
              GardenSectionHeader(
                title: strings.nutritionMealLabel,
                icon: GardenIcons.restaurantOutlined,
              ),
              SizedBox(height: tokens.sectionHeaderGap),
              Wrap(
                spacing: GardenSpace.s8,
                runSpacing: GardenSpace.s8,
                children: [
                  for (final meal in mealNames)
                    GardenChip(
                      label: strings.mealLabel(meal),
                      selected: _meal == meal,
                      onSelected: (_) => setState(() {
                        _meal = meal;
                        _mealManuallySelected = true;
                      }),
                    ),
                ],
              ),
              SizedBox(height: tokens.spacingLg),
              Row(
                children: [
                  Expanded(
                    child: GardenButton(
                      label: strings.date(_eatenAt),
                      icon: GardenIcons.calendarMonthOutlined,
                      kind: GardenButtonKind.secondary,
                      expand: true,
                      onPressed: _pickDate,
                    ),
                  ),
                  const SizedBox(width: GardenSpace.s12),
                  Expanded(
                    child: GardenButton(
                      label: strings.digits(
                        formatTimeOfDay(_eatenAt.hour, _eatenAt.minute),
                      ),
                      icon: GardenIcons.accessTime,
                      kind: GardenButtonKind.secondary,
                      expand: true,
                      onPressed: _pickTime,
                    ),
                  ),
                ],
              ),
              if (_error != null) ...[
                SizedBox(height: tokens.spacingSm),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              SizedBox(height: tokens.spacingLg),
              GardenButton(
                label: strings.save,
                icon: GardenIcons.checkRounded,
                expand: true,
                onPressed: _save,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SelectedFoodCard extends ConsumerWidget {
  const _SelectedFoodCard({required this.food});

  final Food food;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    return GardenGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(strings.foodName(food.name), style: tokens.subtitleStyle()),
          SizedBox(height: tokens.spacingXs),
          Text(
            '${strings.foodCategory(food.category)} • ${strings.decimalNumber(food.kcalPer100g)} '
            '${strings.kilocalorieUnit}, ${strings.proteinLabel} '
            '${strings.decimalNumber(food.proteinPer100g)}, ${strings.carbsLabel} '
            '${strings.decimalNumber(food.carbsPer100g)}, ${strings.fatLabel} '
            '${strings.decimalNumber(food.fatPer100g)} ${strings.per100gSuffix}',
            style: textTheme.bodyMedium?.copyWith(
              color: tokens.mutedText,
              height: 1.8,
            ),
          ),
          if (food.isEstimated || food.isCustom) ...[
            SizedBox(height: tokens.spacingSm),
            Wrap(
              spacing: tokens.spacingSm,
              children: [
                if (food.isEstimated)
                  GardenPillTag(
                    label: strings.nutritionEstimatedLabel,
                    color: tokens.warningText,
                  ),
                if (food.isCustom)
                  GardenPillTag(
                    label: strings.nutritionCustomLabel,
                    color: tokens.successText,
                  ),
              ],
            ),
          ],
          if (food.source != null && !food.isEstimated)
            Text(
              // Stored source stays canonical («سفارشی»/USDA);
              // only its display is localized.
              '${strings.sourcePrefix} '
              '${food.source == 'سفارشی' ? strings.nutritionCustomLabel : food.source}',
              style: textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
        ],
      ),
    );
  }
}
