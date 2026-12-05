import 'package:flutter/material.dart';
import '../data/food_database.dart';
import '../models/food_item.dart';
import '../state/nutrition_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/add_meal_sheet.dart';

class FoodDatabaseScreen extends StatefulWidget {
  final NutritionController controller;

  const FoodDatabaseScreen({super.key, required this.controller});

  @override
  State<FoodDatabaseScreen> createState() => _FoodDatabaseScreenState();
}

class _FoodDatabaseScreenState extends State<FoodDatabaseScreen> {
  String _query = '';
  String _selectedCategory = 'الكل';

  void _openAddFoodSheet(FoodItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddMealSheet(
        food: item,
        controller: widget.controller,
      ),
    );
  }

  Future<void> _showCreateCustomFoodDialog() async {
    final nameCtrl = TextEditingController();
    final calCtrl = TextEditingController();
    final fatCtrl = TextEditingController();
    final satFatCtrl = TextEditingController();
    final proteinCtrl = TextEditingController();
    final carbsCtrl = TextEditingController();

    final created = await showDialog<FoodItem>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة صنف غذائي مخصص'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'اسم الطعام'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: calCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'السعرات لكل 100 جم'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: fatCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'الدهون الكلية (جم)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: satFatCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'الدهون المشبعة (جم)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: proteinCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'البروتين (جم)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: carbsCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'الكربوهيدرات (جم)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final cal = double.tryParse(calCtrl.text) ?? 0;
              if (name.isEmpty || cal <= 0) return;
              Navigator.pop(
                ctx,
                FoodItem(
                  id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                  nameAr: name,
                  nameEn: name,
                  category: 'أصنافي المخصصة',
                  caloriesPer100g: cal,
                  fatPer100g: double.tryParse(fatCtrl.text) ?? 0,
                  saturatedFatPer100g: double.tryParse(satFatCtrl.text) ?? 0,
                  proteinPer100g: double.tryParse(proteinCtrl.text) ?? 0,
                  carbsPer100g: double.tryParse(carbsCtrl.text) ?? 0,
                ),
              );
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (created != null) {
      await widget.controller.addCustomFood(created);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = widget.controller.allFoods.where((item) {
      final matchesCat =
          _selectedCategory == 'الكل' || item.category == _selectedCategory;
      if (!matchesCat) return false;
      if (q.isEmpty) return true;
      return item.nameAr.toLowerCase().contains(q) ||
          item.nameEn.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('دليل السعرات والدهون'),
        actions: [
          IconButton(
            tooltip: 'إضافة صنف مخصص',
            onPressed: _showCreateCustomFoodDialog,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'ابحث عن طعام (مثل: كبسة، سلمون، زيت زيتون...)',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemBuilder: (_, idx) {
                final cat = FoodDatabase.categories[idx];
                final selected = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  selectedColor: AppColors.primaryGreen,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: FoodDatabase.categories.length,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              itemCount: filtered.length,
              itemBuilder: (_, idx) {
                final item = filtered[idx];
                return _FoodListCard(
                  item: item,
                  onTap: () => _openAddFoodSheet(item),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodListCard extends StatelessWidget {
  final FoodItem item;
  final VoidCallback onTap;

  const _FoodListCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fatColor = switch (item.fatLevel) {
      FatLevel.low => AppColors.primaryGreen,
      FatLevel.moderate => AppColors.fatAmber,
      FatLevel.high => AppColors.fatHighRed,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nameAr,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.caloriesPer100g.round()} سعرة • دهون ${item.fatPer100g} جم (مشبعة ${item.saturatedFatPer100g} جم) • بروتين ${item.proteinPer100g} جم',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: fatColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.fatLevel.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: fatColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.add_circle_rounded,
                color: AppColors.primaryGreen,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
