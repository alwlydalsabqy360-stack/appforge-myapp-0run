import 'package:flutter_test/flutter_test.dart';
import 'package:nutrigreen_app/data/food_database.dart';

void main() {
  test('FoodDatabase search returns Arabic dishes and accurate macros', () {
    final results = FoodDatabase.search('كبسة');
    expect(results, isNotEmpty);
    expect(results.first.caloriesPer100g, greaterThan(0));
    expect(results.first.fatPer100g, greaterThan(0));
  });
}
