import 'package:flutter/foundation.dart';
import '../data/food_database.dart';
import '../models/food_item.dart';
import '../services/storage_service.dart';

class NutritionController extends ChangeNotifier {
  final StorageService _storage = StorageService();

  List<LoggedMeal> _meals = [];
  List<FoodItem> _customFoods = [];
  UserNutritionGoals _goals = const UserNutritionGoals();
  int _waterCups = 0;
  bool _isLoading = true;

  List<LoggedMeal> get meals => _meals;
  List<FoodItem> get allFoods => [..._customFoods, ...FoodDatabase.items];
  UserNutritionGoals get goals => _goals;
  int get waterCups => _waterCups;
  bool get isLoading => _isLoading;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    _meals = await _storage.loadMeals();
    _goals = await _storage.loadGoals();
    _customFoods = await _storage.loadCustomFoods();
    _waterCups = await _storage.loadWaterCups(DateTime.now());

    _isLoading = false;
    notifyListeners();
  }

  List<LoggedMeal> mealsForDate(DateTime date) {
    return _meals.where((m) {
      return m.loggedAt.year == date.year &&
          m.loggedAt.month == date.month &&
          m.loggedAt.day == date.day;
    }).toList();
  }

  List<LoggedMeal> get todayMeals => mealsForDate(DateTime.now());

  double get todayCalories =>
      todayMeals.fold(0.0, (sum, m) => sum + m.calories);

  double get todayFat => todayMeals.fold(0.0, (sum, m) => sum + m.fat);

  double get todaySaturatedFat =>
      todayMeals.fold(0.0, (sum, m) => sum + m.saturatedFat);

  double get todayProtein => todayMeals.fold(0.0, (sum, m) => sum + m.protein);

  double get todayCarbs => todayMeals.fold(0.0, (sum, m) => sum + m.carbs);

  Future<void> addMeal({
    required FoodItem food,
    required double grams,
    required MealType mealType,
    String? imagePath,
  }) async {
    final meal = LoggedMeal(
      logId: DateTime.now().microsecondsSinceEpoch.toString(),
      food: food,
      grams: grams,
      mealType: mealType,
      loggedAt: DateTime.now(),
      imagePath: imagePath,
    );
    _meals = [meal, ..._meals];
    notifyListeners();
    await _storage.saveMeals(_meals);
  }

  Future<void> removeMeal(String logId) async {
    _meals = _meals.where((m) => m.logId != logId).toList();
    notifyListeners();
    await _storage.saveMeals(_meals);
  }

  Future<void> addCustomFood(FoodItem item) async {
    _customFoods = [item, ..._customFoods];
    notifyListeners();
    await _storage.saveCustomFoods(_customFoods);
  }

  Future<void> updateGoals(UserNutritionGoals newGoals) async {
    _goals = newGoals;
    notifyListeners();
    await _storage.saveGoals(_goals);
  }

  Future<void> incrementWater() async {
    _waterCups += 1;
    notifyListeners();
    await _storage.saveWaterCups(DateTime.now(), _waterCups);
  }

  Future<void> decrementWater() async {
    if (_waterCups <= 0) return;
    _waterCups -= 1;
    notifyListeners();
    await _storage.saveWaterCups(DateTime.now(), _waterCups);
  }
}
