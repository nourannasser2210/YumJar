import 'package:hive_flutter/hive_flutter.dart';
import '../models/recipe_model.dart';

class MealPlanner {
  static const slots = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];
  static Box get box => Hive.box('mealPlannerBox');
  static DateTime offset(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);
  static DateTime saturday(DateTime date) =>
      offset(date, -((date.weekday + 1) % 7));
  static String day(DateTime date) =>
      offset(date, 0).toIso8601String().split('T').first;
  static String key(DateTime date, String slot) =>
      '${day(date)}_${slot.toLowerCase()}';
  static RecipeModel? read(DateTime date, String slot) {
    final record = box.get(key(date, slot));
    if (record is! Map) return null;
    return RecipeModel.parseMany([record['recipe']]).firstOrNull;
  }

  static Map<String, RecipeModel> getMealsForDate(DateTime date) => {
    for (final slot in slots)
      if (read(date, slot) case final RecipeModel r) slot: r,
  };
  static List<Map<String, RecipeModel>> getMealsForWeek(DateTime date) =>
      List.generate(7, (i) => getMealsForDate(offset(saturday(date), i)));
  static bool isSlotOccupied(DateTime date, String slot) =>
      box.containsKey(key(date, slot));
  static Future<void> addMeal(
    DateTime date,
    String slot,
    RecipeModel recipe, {
    bool replace = false,
  }) async {
    if (!slots.contains(slot) || !replace && isSlotOccupied(date, slot)) {
      throw StateError('Invalid or occupied meal slot');
    }
    await box.put(key(date, slot), {
      'date': day(date),
      'slot': slot,
      'recipe': recipe.toJson(),
      'created': DateTime.now().toUtc().toIso8601String(),
    });
  }

  static Future<void> updateMeal(
    DateTime date,
    String slot,
    RecipeModel recipe,
  ) => addMeal(date, slot, recipe, replace: true);
  static Future<void> removeMeal(DateTime date, String slot) =>
      box.delete(key(date, slot));
  static String getDailyCalories(DateTime date) {
    final meals = getMealsForDate(date).values;
    final known = meals
        .map((r) => r.caloriesPerServing)
        .whereType<int>()
        .toList();
    if (known.isEmpty) {
      return meals.isEmpty ? 'No meals planned' : 'Calories unavailable';
    }
    final total = known.reduce((a, b) => a + b);
    return '$total kcal${known.length == meals.length ? '' : ' • partial total'} · one serving each';
  }
}
