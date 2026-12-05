import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../state/nutrition_controller.dart';
import '../theme/app_theme.dart';
import 'permissions_screen.dart';

class SettingsScreen extends StatefulWidget {
  final NutritionController controller;

  const SettingsScreen({super.key, required this.controller});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _weightCtrl = TextEditingController(text: '72');
  final _heightCtrl = TextEditingController(text: '174');
  final _ageCtrl = TextEditingController(text: '28');
  bool _isMale = true;
  double _activityFactor = 1.55;
  int _goalDelta = 0; // -400 خسارة، 0 ثبات، +300 زيادة

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _calculateAndSave() async {
    final w = double.tryParse(_weightCtrl.text) ?? 72;
    final h = double.tryParse(_heightCtrl.text) ?? 174;
    final a = double.tryParse(_ageCtrl.text) ?? 28;

    // معادلة Mifflin-St Jeor الدقيقة
    final bmr = (10 * w) + (6.25 * h) - (5 * a) + (_isMale ? 5 : -161);
    final tdee = (bmr * _activityFactor + _goalDelta).clamp(1200.0, 4500.0);

    final fatGrams = (tdee * 0.28) / 9.0;
    final satFatGrams = (tdee * 0.09) / 9.0;
    final proteinGrams = w * 1.6;
    final carbsGrams =
        ((tdee - (fatGrams * 9) - (proteinGrams * 4)) / 4).clamp(60.0, 500.0);

    await widget.controller.updateGoals(
      UserNutritionGoals(
        dailyCalories: tdee.roundToDouble(),
        dailyFatGrams: fatGrams.roundToDouble(),
        dailySaturatedFatGrams: satFatGrams.roundToDouble(),
        dailyProteinGrams: proteinGrams.roundToDouble(),
        dailyCarbsGrams: carbsGrams.roundToDouble(),
      ),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم تحديث أهدافك: ${tdee.round()} سعرة و ${fatGrams.round()} جم دهون يومياً',
          ),
          backgroundColor: AppColors.primaryGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.controller.goals;

    return Scaffold(
      appBar: AppBar(title: const Text('الأهداف والصلاحيات')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.mintChip,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.security_rounded,
                    color: AppColors.primaryGreen),
              ),
              title: const Text(
                'إدارة صلاحيات الكاميرا والصور',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('فحص وتفعيل صلاحيات أندرويد الحقيقية'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PermissionsScreen()),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'حاسبة السعرات والدهون الشخصية',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepEmerald,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'الهدف الحالي: ${g.dailyCalories.round()} سعرة • ${g.dailyFatGrams.round()} جم دهون',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('ذكر')),
                          selected: _isMale,
                          selectedColor: AppColors.mintChip,
                          onSelected: (_) => setState(() => _isMale = true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('أنثى')),
                          selected: !_isMale,
                          selectedColor: AppColors.mintChip,
                          onSelected: (_) => setState(() => _isMale = false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _weightCtrl,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'الوزن (كجم)'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _heightCtrl,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'الطول (سم)'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _ageCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'العمر'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<double>(
                    initialValue: _activityFactor,
                    decoration: const InputDecoration(labelText: 'مستوى النشاط'),
                    items: const [
                      DropdownMenuItem(value: 1.2, child: Text('خامل (مكتبي)')),
                      DropdownMenuItem(
                          value: 1.375, child: Text('نشاط خفيف (1-3 أيام)')),
                      DropdownMenuItem(
                          value: 1.55, child: Text('نشاط متوسط (3-5 أيام)')),
                      DropdownMenuItem(
                          value: 1.725, child: Text('نشاط عالٍ (6-7 أيام)')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _activityFactor = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('إنقاص الوزن'),
                        selected: _goalDelta == -400,
                        selectedColor: AppColors.mintChip,
                        onSelected: (_) => setState(() => _goalDelta = -400),
                      ),
                      ChoiceChip(
                        label: const Text('ثبات الوزن'),
                        selected: _goalDelta == 0,
                        selectedColor: AppColors.mintChip,
                        onSelected: (_) => setState(() => _goalDelta = 0),
                      ),
                      ChoiceChip(
                        label: const Text('زيادة الوزن'),
                        selected: _goalDelta == 300,
                        selectedColor: AppColors.mintChip,
                        onSelected: (_) => setState(() => _goalDelta = 300),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: _calculateAndSave,
                    icon: const Icon(Icons.calculate_rounded),
                    label: const Text('احسب واحفظ الأهداف'),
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
