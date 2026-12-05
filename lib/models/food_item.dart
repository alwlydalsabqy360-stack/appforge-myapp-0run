enum MealType {
  breakfast('الفطور'),
  lunch('الغداء'),
  dinner('العشاء'),
  snack('وجبة خفيفة');

  final String arabicLabel;
  const MealType(this.arabicLabel);
}

enum FatLevel {
  low('دهون منخفضة'),
  moderate('دهون متوسطة'),
  high('دهون عالية');

  final String label;
  const FatLevel(this.label);
}

class FoodItem {
  final String id;
  final String nameAr;
  final String nameEn;
  final String category;
  final double caloriesPer100g;
  final double fatPer100g;
  final double saturatedFatPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fiberPer100g;
  final double defaultServingGrams;
  final String servingDescription;

  const FoodItem({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.category,
    required this.caloriesPer100g,
    required this.fatPer100g,
    required this.saturatedFatPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    this.fiberPer100g = 0,
    this.defaultServingGrams = 100,
    this.servingDescription = '100 جم',
  });

  FatLevel get fatLevel {
    if (fatPer100g <= 3.0) return FatLevel.low;
    if (fatPer100g <= 17.5) return FatLevel.moderate;
    return FatLevel.high;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameAr': nameAr,
        'nameEn': nameEn,
        'category': category,
        'caloriesPer100g': caloriesPer100g,
        'fatPer100g': fatPer100g,
        'saturatedFatPer100g': saturatedFatPer100g,
        'proteinPer100g': proteinPer100g,
        'carbsPer100g': carbsPer100g,
        'fiberPer100g': fiberPer100g,
        'defaultServingGrams': defaultServingGrams,
        'servingDescription': servingDescription,
      };

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
        id: json['id'] as String,
        nameAr: json['nameAr'] as String,
        nameEn: json['nameEn'] as String? ?? '',
        category: json['category'] as String? ?? 'أخرى',
        caloriesPer100g: (json['caloriesPer100g'] as num).toDouble(),
        fatPer100g: (json['fatPer100g'] as num).toDouble(),
        saturatedFatPer100g: (json['saturatedFatPer100g'] as num?)?.toDouble() ?? 0,
        proteinPer100g: (json['proteinPer100g'] as num?)?.toDouble() ?? 0,
        carbsPer100g: (json['carbsPer100g'] as num?)?.toDouble() ?? 0,
        fiberPer100g: (json['fiberPer100g'] as num?)?.toDouble() ?? 0,
        defaultServingGrams: (json['defaultServingGrams'] as num?)?.toDouble() ?? 100,
        servingDescription: json['servingDescription'] as String? ?? '100 جم',
      );
}

class LoggedMeal {
  final String logId;
  final FoodItem food;
  final double grams;
  final MealType mealType;
  final DateTime loggedAt;
  final String? imagePath;

  const LoggedMeal({
    required this.logId,
    required this.food,
    required this.grams,
    required this.mealType,
    required this.loggedAt,
    this.imagePath,
  });

  double get calories => food.caloriesPer100g * grams / 100.0;
  double get fat => food.fatPer100g * grams / 100.0;
  double get saturatedFat => food.saturatedFatPer100g * grams / 100.0;
  double get protein => food.proteinPer100g * grams / 100.0;
  double get carbs => food.carbsPer100g * grams / 100.0;

  Map<String, dynamic> toJson() => {
        'logId': logId,
        'food': food.toJson(),
        'grams': grams,
        'mealType': mealType.name,
        'loggedAt': loggedAt.toIso8601String(),
        'imagePath': imagePath,
      };

  factory LoggedMeal.fromJson(Map<String, dynamic> json) => LoggedMeal(
        logId: json['logId'] as String,
        food: FoodItem.fromJson(json['food'] as Map<String, dynamic>),
        grams: (json['grams'] as num).toDouble(),
        mealType: MealType.values.firstWhere(
          (e) => e.name == json['mealType'],
          orElse: () => MealType.lunch,
        ),
        loggedAt: DateTime.parse(json['loggedAt'] as String),
        imagePath: json['imagePath'] as String?,
      );
}

class UserNutritionGoals {
  final double dailyCalories;
  final double dailyFatGrams;
  final double dailySaturatedFatGrams;
  final double dailyProteinGrams;
  final double dailyCarbsGrams;
  final int dailyWaterCups;

  const UserNutritionGoals({
    this.dailyCalories = 2100,
    this.dailyFatGrams = 65,
    this.dailySaturatedFatGrams = 20,
    this.dailyProteinGrams = 130,
    this.dailyCarbsGrams = 240,
    this.dailyWaterCups = 8,
  });

  Map<String, dynamic> toJson() => {
        'dailyCalories': dailyCalories,
        'dailyFatGrams': dailyFatGrams,
        'dailySaturatedFatGrams': dailySaturatedFatGrams,
        'dailyProteinGrams': dailyProteinGrams,
        'dailyCarbsGrams': dailyCarbsGrams,
        'dailyWaterCups': dailyWaterCups,
      };

  factory UserNutritionGoals.fromJson(Map<String, dynamic> json) =>
      UserNutritionGoals(
        dailyCalories: (json['dailyCalories'] as num?)?.toDouble() ?? 2100,
        dailyFatGrams: (json['dailyFatGrams'] as num?)?.toDouble() ?? 65,
        dailySaturatedFatGrams:
            (json['dailySaturatedFatGrams'] as num?)?.toDouble() ?? 20,
        dailyProteinGrams: (json['dailyProteinGrams'] as num?)?.toDouble() ?? 130,
        dailyCarbsGrams: (json['dailyCarbsGrams'] as num?)?.toDouble() ?? 240,
        dailyWaterCups: (json['dailyWaterCups'] as num?)?.toInt() ?? 8,
      );
}
