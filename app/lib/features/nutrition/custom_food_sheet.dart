import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_foods.dart';
import '../../core/l10n/strings_remnants.dart';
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
    final strings = ref.read(appStringsProvider);
    final kcal = parseFaDouble(_kcalController.text);
    final protein = parseFaDouble(_proteinController.text);
    final carbs = parseFaDouble(_carbsController.text);
    final fat = parseFaDouble(_fatController.text);
    final fiber = parseFaDouble(_fiberController.text);
    final piece = parseFaDouble(_pieceController.text);
    final nameError = validateFoodName(_nameController.text, strings.language);
    if (nameError != null) {
      setState(() => _error = nameError);
      return;
    }
    if (kcal == null || protein == null || carbs == null || fat == null) {
      setState(() => _error = strings.customFoodValuesMissing);
      return;
    }
    final valueError = validatePer100g(
      kcal: kcal,
      protein: protein,
      carbs: carbs,
      fat: fat,
      language: strings.language,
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.customFoodSaved)));
    } on ArgumentError catch (e) {
      setState(() => _error = strings.rmText(e.message));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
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
              label: strings.customFoodPill,
              icon: GardenIcons.restaurantOutlined,
            ),
            SizedBox(height: tokens.spacingSm),
            Text(strings.customFoodTitle, style: tokens.titleStyle()),
            SizedBox(height: tokens.spacingSm),
            Text(
              strings.customFoodNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
            SizedBox(height: tokens.spacingLg),
            VoiceOrTypeField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: strings.customFoodNameLabel,
                hintText: strings.customFoodNameHint,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: InputDecoration(
                labelText: strings.customFoodCategoryLabel,
              ),
              items: [
                for (final c in foodCategories)
                  // Value stays the stored Persian category; only
                  // the visible label localizes.
                  DropdownMenuItem(
                    value: c,
                    child: Text(strings.foodCategory(c)),
                  ),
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
              decoration: InputDecoration(
                labelText: strings.customFoodKcalLabel,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            TextField(
              controller: _proteinController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: strings.customFoodProteinLabel,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            TextField(
              controller: _carbsController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: strings.customFoodCarbsLabel,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            TextField(
              controller: _fatController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: strings.customFoodFatLabel,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            TextField(
              controller: _fiberController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: strings.customFoodFiberLabel,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            TextField(
              controller: _pieceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: strings.customFoodPieceLabel,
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
              label: strings.customFoodSave,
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
