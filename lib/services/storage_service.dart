import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/food_item.dart';

class StorageService {
  static const _mealsKey = 'nutrigreen_logged_meals_v1';
  static const _goalsKey = 'nutrigreen_goals_v1';
  static const _customFoodsKey = 'nutrigreen_custom_foods_v1';
  static const _waterKeyPrefix = 'nutrigreen_water_';

  Future<List<LoggedMeal>> loadMeals() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_mealsKey);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => LoggedMeal.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
  }

  Future<void> saveMeals(List<LoggedMeal> meals) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(meals.map((e) => e.toJson()).toList());
    await prefs.setString(_mealsKey, encoded);
  }

  Future<UserNutritionGoals> loadGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_goalsKey);
    if (raw == null || raw.isEmpty) return const UserNutritionGoals();
    return UserNutritionGoals.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveGoals(UserNutritionGoals goals) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_goalsKey, jsonEncode(goals.toJson()));
  }

  Future<List<FoodItem>> loadCustomFoods() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_customFoodsKey);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveCustomFoods(List<FoodItem> foods) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _customFoodsKey,
      jsonEncode(foods.map((e) => e.toJson()).toList()),
    );
  }

  Future<int> loadWaterCups(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_waterKeyPrefix${date.year}_${date.month}_${date.day}';
    return prefs.getInt(key) ?? 0;
  }

  Future<void> saveWaterCups(DateTime date, int cups) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_waterKeyPrefix${date.year}_${date.month}_${date.day}';
    await prefs.setInt(key, cups);
  }
}
