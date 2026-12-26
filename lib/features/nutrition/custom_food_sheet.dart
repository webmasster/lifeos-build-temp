import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/fa_strings.dart';
import '../../core/nutrition/nutrition_logic.dart';
import '../../core/theme/garden_tokens.dart';
import 'nutrition_controller.dart';

/// Sheet for adding a user-defined food (name + per-100g values).
/// Values are the user's own — the food is labelled «سفارشی» so
/// its numbers are never mistaken for a measured database value.
class CustomFoodSheet extends ConsumerStatefulWidget {
  const CustomFoodSheet({super.key});

  @override
  ConsumerState<CustomFoodSheet> createState() => _CustomFoodSheetState();
}

class _CustomFoodSheetState extends ConsumerState<CustomFoodSheet> {
  final _nameController = TextEditingController();
  final _kcalController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  final _fiberController = TextEditingController();
  final _pieceController = TextEditingController();
  String _category = foodCategories.first;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _kcalController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _fiberController.dispose();
    _pieceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final kcal = parseFaDouble(_kcalController.text);
    final protein = parseFaDouble(_proteinController.text);
    final carbs = parseFaDouble(_carbsController.text);
    final fat = parseFaDouble(_fatController.text);
    final fiber = parseFaDouble(_fiberController.text);
    final piece = parseFaDouble(_pieceController.text);
    final nameError = validateFoodName(_nameController.text);
    if (nameError != null) {
      setState(() => _error = nameError);
      return;
    }
    if (kcal == null || protein == null || carbs == null || fat == null) {
      setState(
        () => _error =
            'مقادیر به‌ازای ۱۰۰ گرم (کالری، پروتئین، '
            'کربوهیدرات، چربی) را وارد کن.',
      );
      return;
    }
    final valueError = validatePer100g(
      kcal: kcal,
      protein: protein,
      carbs: carbs,
      fat: fat,
    );
    if (valueError != null) {
      setState(() => _error = valueError);
      return;
    }
    try {
      final food = await ref
          .read(nutritionControllerProvider.notifier)
          .addCustomFood(
            name: _nameController.text.trim(),
            category: _category,
            kcalPer100g: kcal,
            proteinPer100g: protein,
            carbsPer100g: carbs,
            fatPer100g: fat,
            fiberPer100g: fiber,
            pieceGrams: piece,
          );
      if (!mounted) return;
      Navigator.of(context).pop(food);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(Fa.nutritionCustomFoodSaved)),
      );
    } on ArgumentError catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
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
            const GardenPillTag(
              label: 'غذای سفارشی تو',
              icon: GardenIcons.restaurantOutlined,
            ),
            SizedBox(height: tokens.spacingSm),
            Text(Fa.nutritionCustomFoodTitle, style: tokens.titleStyle()),
            SizedBox(height: tokens.spacingSm),
            Text(
              Fa.nutritionCustomFoodNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
            SizedBox(height: tokens.spacingLg),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: Fa.nutritionFoodNameLabel,
                hintText: Fa.nutritionFoodNameHint,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: Fa.nutritionCategoryLabel,
              ),
              items: [
                for (final c in foodCategories)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            SizedBox(height: tokens.spacingSm),
            TextField(
              controller: _kcalController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: Fa.nutritionKcalLabel,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            TextField(
              controller: _proteinController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: Fa.nutritionProteinLabel,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            TextField(
              controller: _carbsController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: Fa.nutritionCarbsLabel,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            TextField(
              controller: _fatController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: Fa.nutritionFatLabel,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            TextField(
              controller: _fiberController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: Fa.nutritionFiberLabel,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            TextField(
              controller: _pieceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: Fa.nutritionPieceLabel,
              ),
            ),
            if (_error != null) ...[
              SizedBox(height: tokens.spacingSm),
              Text(
                _error!,
                style: TextStyle(color: tokens.errorText, height: 1.8),
              ),
            ],
            SizedBox(height: tokens.spacingLg),
            GardenButton(
              label: Fa.save,
              icon: GardenIcons.checkRounded,
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
