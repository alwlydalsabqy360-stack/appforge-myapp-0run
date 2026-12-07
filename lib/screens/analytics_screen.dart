import 'package:flutter/material.dart';
import '../state/nutrition_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/calorie_ring_painter.dart';

class AnalyticsScreen extends StatelessWidget {
  final NutritionController controller;

  const AnalyticsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i)),
    );

    final dailyCals = days.map((d) {
      return controller
          .mealsForDate(d)
          .fold<double>(0.0, (s, m) => s + m.calories);
    }).toList();

    final dailyFats = days.map((d) {
      return controller.mealsForDate(d).fold<double>(0.0, (s, m) => s + m.fat);
    }).toList();

    const weekDayShort = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
    final labels = days.map((d) => weekDayShort[d.weekday - 1]).toList();

    final avgCal = dailyCals.reduce((a, b) => a + b) / 7;
    final avgFat = dailyFats.reduce((a, b) => a + b) / 7;

    return Scaffold(
      appBar: AppBar(title: const Text('التحليلات والدهون الأسبوعية')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryMetricCard(
                  title: 'متوسط السعرات',
                  value: '${avgCal.round()}',
                  unit: 'سعرة / يوم',
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryMetricCard(
                  title: 'متوسط الدهون',
                  value: avgFat.toStringAsFixed(1),
                  unit: 'جم / يوم',
                  color: AppColors.fatAmber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'مؤشر السعرات خلال 7 أيام',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15.5,
                      color: AppColors.deepEmerald,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'الخط المتقطع يوضح هدفك (${controller.goals.dailyCalories.round()} سعرة)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: WeeklyChartPainter(
                        values: dailyCals,
                        labels: labels,
                        targetValue: controller.goals.dailyCalories,
                        barColor: AppColors.primaryGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تتبع الدهون خلال 7 أيام (جم)',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15.5,
                      color: AppColors.deepEmerald,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'الحد اليومي المستهدف: ${controller.goals.dailyFatGrams.round()} جم دهون',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 170,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: WeeklyChartPainter(
                        values: dailyFats,
                        labels: labels,
                        targetValue: controller.goals.dailyFatGrams,
                        barColor: AppColors.softMint,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final Color color;

  const _SummaryMetricCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              unit,
              style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
