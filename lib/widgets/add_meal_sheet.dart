import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../state/nutrition_controller.dart';
import '../theme/app_theme.dart';

class AddMealSheet extends StatefulWidget {
  final FoodItem food;
  final NutritionController controller;
  final String? imagePath;

  const AddMealSheet({
    super.key,
    required this.food,
    required this.controller,
    this.imagePath,
  });

  @override
  State<AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends State<AddMealSheet> {
  late double _grams;
  MealType _mealType = MealType.lunch;

  @override
  void initState() {
    super.initState();
    _grams = widget.food.defaultServingGrams;
    final hour = DateTime.now().hour;
    if (hour < 11) {
      _mealType = MealType.breakfast;
    } else if (hour < 16) {
      _mealType = MealType.lunch;
    } else if (hour < 21) {
      _mealType = MealType.dinner;
    } else {
      _mealType = MealType.snack;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cal = widget.food.caloriesPer100g * _grams / 100.0;
    final fat = widget.food.fatPer100g * _grams / 100.0;
    final satFat = widget.food.saturatedFatPer100g * _grams / 100.0;
    final protein = widget.food.proteinPer100g * _grams / 100.0;
    final carbs = widget.food.carbsPer100g * _grams / 100.0;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.mintWhiteBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.mintBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.food.nameAr,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.deepEmerald,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.food.category} • الحصة الافتراضية: ${widget.food.servingDescription}',
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.mintCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.mintBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MacroTile(
                    label: 'السعرات',
                    value: '${cal.round()}',
                    unit: 'سعرة',
                    color: AppColors.primaryGreen,
                  ),
                  _MacroTile(
                    label: 'الدهون',
                    value: fat.toStringAsFixed(1),
                    unit: 'جم',
                    color: AppColors.fatAmber,
                  ),
                  _MacroTile(
                    label: 'مشبعة',
                    value: satFat.toStringAsFixed(1),
                    unit: 'جم',
                    color: AppColors.fatHighRed,
                  ),
                  _MacroTile(
                    label: 'بروتين',
                    value: protein.toStringAsFixed(1),
                    unit: 'جم',
                    color: AppColors.proteinBlue,
                  ),
                  _MacroTile(
                    label: 'كارب',
                    value: carbs.toStringAsFixed(1),
                    unit: 'جم',
                    color: AppColors.carbsTeal,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'الكمية بالجرام',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  '${_grams.round()} جم',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ],
            ),
            Slider(
              value: _grams.clamp(10, 600),
              min: 10,
              max: 600,
              divisions: 59,
              activeColor: AppColors.primaryGreen,
              inactiveColor: AppColors.mintChip,
              onChanged: (v) => setState(() => _grams = v),
            ),
            Wrap(
              spacing: 8,
              children: [50, 100, 150, 200, 300].map((g) {
                final selected = (_grams - g).abs() < 1;
                return ChoiceChip(
                  label: Text('$g جم'),
                  selected: selected,
                  selectedColor: AppColors.mintChip,
                  onSelected: (_) => setState(() => _grams = g.toDouble()),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'تصنيف الوجبة',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MealType.values.map((type) {
                return ChoiceChip(
                  label: Text(type.arabicLabel),
                  selected: _mealType == type,
                  selectedColor: AppColors.primaryGreen,
                  labelStyle: TextStyle(
                    color: _mealType == type
                        ? Colors.white
                        : AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _mealType = type),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () async {
                await widget.controller.addMeal(
                  food: widget.food,
                  grams: _grams,
                  mealType: _mealType,
                  imagePath: widget.imagePath,
                );
                if (context.mounted) Navigator.pop(context, true);
              },
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('إضافة إلى سجل اليوم'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroTile extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _MacroTile({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          unit,
          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }
}
