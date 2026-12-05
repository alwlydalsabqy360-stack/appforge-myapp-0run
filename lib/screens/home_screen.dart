import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../state/nutrition_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/calorie_ring_painter.dart';

class HomeScreen extends StatelessWidget {
  final NutritionController controller;
  final VoidCallback onOpenCamera;
  final VoidCallback onOpenDatabase;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenCamera,
    required this.onOpenDatabase,
  });

  @override
  Widget build(BuildContext context) {
    final goals = controller.goals;
    final todayCal = controller.todayCalories;
    final remainingCal = (goals.dailyCalories - todayCal).clamp(0, 99999);
    final calProgress =
        goals.dailyCalories > 0 ? todayCal / goals.dailyCalories : 0.0;

    final todayFat = controller.todayFat;
    final todaySatFat = controller.todaySaturatedFat;
    final todayProtein = controller.todayProtein;
    final todayCarbs = controller.todayCarbs;
    final meals = controller.todayMeals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NutriGreen • يومي الصحي'),
        actions: [
          IconButton(
            tooltip: 'مسح وجبة بالكاميرا',
            onPressed: onOpenCamera,
            icon: const Icon(Icons.camera_alt_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.init,
        color: AppColors.primaryGreen,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            // بطاقة السعرات الرئيسية
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.mintCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.mintBorder),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryGreen.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 132,
                        height: 132,
                        child: CustomPaint(
                          painter: CalorieRingPainter(
                            progress: calProgress,
                            progressColor: calProgress > 1.0
                                ? AppColors.fatAmber
                                : AppColors.primaryGreen,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${remainingCal.round()}',
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.deepEmerald,
                                  ),
                                ),
                                const Text(
                                  'سعرة متبقية',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _StatLine(
                              label: 'الهدف اليومي',
                              value: '${goals.dailyCalories.round()} سعرة',
                              icon: Icons.flag_outlined,
                              color: AppColors.deepEmerald,
                            ),
                            const SizedBox(height: 10),
                            _StatLine(
                              label: 'المستهلك اليوم',
                              value: '${todayCal.round()} سعرة',
                              icon: Icons.local_fire_department_outlined,
                              color: AppColors.primaryGreen,
                            ),
                            const SizedBox(height: 10),
                            _StatLine(
                              label: 'إجمالي الدهون',
                              value:
                                  '${todayFat.toStringAsFixed(1)} / ${goals.dailyFatGrams.round()} جم',
                              icon: Icons.water_drop_outlined,
                              color: AppColors.fatAmber,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(color: AppColors.mintBorder, height: 1),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _MacroBar(
                          title: 'الدهون الكلية',
                          current: todayFat,
                          target: goals.dailyFatGrams,
                          color: AppColors.fatAmber,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MacroBar(
                          title: 'دهون مشبعة',
                          current: todaySatFat,
                          target: goals.dailySaturatedFatGrams,
                          color: AppColors.fatHighRed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MacroBar(
                          title: 'البروتين',
                          current: todayProtein,
                          target: goals.dailyProteinGrams,
                          color: AppColors.proteinBlue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MacroBar(
                          title: 'الكربوهيدرات',
                          current: todayCarbs,
                          target: goals.dailyCarbsGrams,
                          color: AppColors.carbsTeal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // أزرار الوصول السريع
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onOpenCamera,
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: const Text('تصوير وجبة'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onOpenDatabase,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.deepEmerald,
                      backgroundColor: AppColors.mintSurface,
                      side: const BorderSide(color: AppColors.mintBorder),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.search_rounded),
                    label: const Text('إضافة من القائمة'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // متتبع شرب الماء
            Card(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.mintChip,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_drink_rounded,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'شرب الماء اليومي',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            '${controller.waterCups} من ${goals.dailyWaterCups} أكواب',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: controller.decrementWater,
                      icon: const Icon(Icons.remove_circle_outline,
                          color: AppColors.textMuted),
                    ),
                    IconButton(
                      onPressed: controller.incrementWater,
                      icon: const Icon(Icons.add_circle,
                          color: AppColors.primaryGreen),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'وجبات اليوم المسجلة',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepEmerald,
                  ),
                ),
                Text(
                  '${meals.length} وجبات',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (meals.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.mintSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.mintBorder),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.eco_outlined,
                        size: 42, color: AppColors.primaryGreen),
                    SizedBox(height: 10),
                    Text(
                      'لم تسجل أي وجبة اليوم بعد',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepEmerald,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'اضغط على "تصوير وجبة" أو اختر من قاعدة البيانات الغذائية.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...meals.map((m) => _MealCard(
                    meal: m,
                    onDelete: () => controller.removeMeal(m.logId),
                  )),
          ],
        ),
      ),
    );
  }
}

class _StatLine extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatLine({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style:
                    const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MacroBar extends StatelessWidget {
  final String title;
  final double current;
  final double target;
  final Color color;

  const _MacroBar({
    required this.title,
    required this.current,
    required this.target,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
            Text(
              '${current.toStringAsFixed(0)}/${target.round()}ج',
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: AppColors.mintSurface,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  final LoggedMeal meal;
  final VoidCallback onDelete;

  const _MealCard({required this.meal, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.mintChip,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.restaurant_rounded,
              color: AppColors.primaryGreen),
        ),
        title: Text(
          meal.food.nameAr,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        subtitle: Text(
          '${meal.mealType.arabicLabel} • ${meal.grams.round()} جم • دهون ${meal.fat.toStringAsFixed(1)} جم',
          style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${meal.calories.round()} س',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.primaryGreen,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  size: 20, color: AppColors.textMuted),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
