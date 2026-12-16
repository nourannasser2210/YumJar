import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import '../models/recipe_model.dart';
import 'recipe_api.dart';

const categories = [
  'Surprise Me',
  'Savory',
  'Sweet',
  'Breakfast',
  'Lunch',
  'Dinner',
  'Snacks',
];
bool matchesMeal(RecipeModel r, String choice) {
  if (choice == categories.first || choice == 'All') return true;
  final labels = [
    ...r.mealType,
    ...r.tags,
    r.category,
  ].map((s) => s.trim().toLowerCase()).toSet();
  bool has(String s) => labels.contains(s);
  final sweet =
      has('dessert') ||
      has('sweet') ||
      has('desserts') ||
      RegExp(
        r'\b(brownies?|chocolate cake|cheesecake|ice cream|tiramisu|cupcakes?|chocolate chip cookies)\b',
        caseSensitive: false,
      ).hasMatch(r.name);
  final main =
      labels.any(
        [
          'chicken',
          'beef',
          'lamb',
          'goat',
          'pork',
          'seafood',
          'pasta',
          'pizza',
          'soup',
          'salad',
          'savory',
          'savoury',
        ].contains,
      ) ||
      RegExp(
        r'\b(chicken|pizza|soup|salad|omelette|beef|burger|curry|stew|tacos|biryani|salmon)\b',
        caseSensitive: false,
      ).hasMatch(r.name);
  return switch (choice) {
    'Sweet' || 'Dessert' => sweet,
    'Savory' => !sweet && main,
    'Snack' || 'Snacks' => has('snack') || has('snacks'),
    'Lunch' || 'Dinner' =>
      has(choice.toLowerCase()) ||
          (r.source == 'themealdb' && main && !sweet && !has('breakfast')),
    _ => has(choice.toLowerCase()),
  };
}

class RecipeRepository {
  RecipeRepository({
    this.client,
    this.fetch = RecipeApi.fetchRecipes,
    this.includeMeals = true,
  });
  final http.Client? client;
  final Future<List<RecipeModel>> Function() fetch;
  final bool includeMeals;
  static final shared = RecipeRepository();
  final _memory = <String, List<RecipeModel>>{};
  final _pending = <String, Future<List<RecipeModel>>>{};
  Box get cache => Hive.box('recipesBox');
  static RecipeModel fromMeal(Map data, {String category = ''}) {
    String field(String key) =>
        data[key] is String ? (data[key] as String).trim() : '';
    final ingredients = <String>[];
    for (int i = 1; i <= 20; i++) {
      final item = field('strIngredient$i');
      if (item.isNotEmpty) {
        ingredients.add(
          [field('strMeasure$i'), item].where((s) => s.isNotEmpty).join(' '),
        );
      }
    }
    final steps = field('strInstructions')
        .split(RegExp(r'\r?\n+|(?=\bStep\s+\d+\b)', caseSensitive: false))
        .map((v) => v.trim())
        .where((v) => v.isNotEmpty)
        .toList();
    return RecipeModel.fromJson({
      'id': field('idMeal'),
      'source': 'themealdb',
      'name': field('strMeal'),
      'image': field('strMealThumb'),
      'category': field('strCategory').isEmpty
          ? category
          : field('strCategory'),
      'cuisine': field('strArea'),
      'tags': field('strTags').split(',').map((s) => s.trim()).toList(),
      'instructions': steps,
      'ingredients': ingredients,
    });
  }

  Future<List<RecipeModel>> meals(
    String path,
    String param,
    String value,
  ) async {
    final uri = Uri.https('www.themealdb.com', '/api/json/v1/1/$path.php', {
      param: value,
    });
    final response = await (client?.get(uri) ?? http.get(uri)).timeout(
      const Duration(seconds: 9),
    );
    if (response.statusCode != 200) {
      throw http.ClientException('Recipe request failed', uri);
    }
    final json = jsonDecode(utf8.decode(response.bodyBytes));
    if (json is! Map || !json.containsKey('meals')) {
      throw const FormatException();
    }
    final list = json['meals'];
    if (list == null) return [];
    if (list is! List) throw const FormatException();
    final results = <RecipeModel>[];
    for (final item in list.whereType<Map>()) {
      try {
        results.add(fromMeal(item, category: param == 'c' ? value : ''));
      } on FormatException {
        continue;
      }
    }
    if (list.isNotEmpty && results.isEmpty) throw const FormatException();
    return results;
  }

  // Share requests and bound cache size.
  Future<List<RecipeModel>> load(
    String key,
    Future<List<RecipeModel>> Function() request,
  ) async {
    if (_memory.containsKey(key)) return _memory[key]!;
    return _pending.putIfAbsent(key, () async {
      try {
        final rows = await Future.sync(request);
        if (_memory.length >= 40) _memory.remove(_memory.keys.first);
        if (rows.isNotEmpty) {
          _memory[key] = rows;
          try {
            await cache.put(key, rows.map((r) => r.toJson()).toList());
            final keys = cache.keys
                .where((k) => k.toString().startsWith('meal:'))
                .toList();
            if (keys.length > 60) {
              await cache.delete(keys.firstWhere((k) => k != key));
            }
          } catch (_) {
            /* Cache writes must not block discovery. */
          }
        }
        return rows;
      } finally {
        _pending.remove(key);
      }
    });
  }

  Future<RecipeModel> full(RecipeModel r) async {
    if (r.source != 'themealdb' ||
        r.instructions.isNotEmpty ||
        r.ingredients.isNotEmpty) {
      return r;
    }
    final id = r.id;
    final key = 'meal:detail:$id';
    final saved = RecipeModel.parseMany(cache.get(key));
    if (saved.isNotEmpty) return saved.first;
    final result = await load(key, () => meals('lookup', 'i', id.toString()));
    return result.firstWhere((v) => v.id == id);
  }

  Future<({List<RecipeModel> rows, bool offline, bool partial})> find({
    String category = 'Surprise Me',
    String query = '',
  }) async {
    final q = query.trim().toLowerCase();
    final jobs = <String, Future<List<RecipeModel>> Function()>{
      'recipes': fetch,
    };
    if (includeMeals) {
      if (q.isNotEmpty) {
        jobs['meal:name:$q'] = () => meals('search', 's', q);
        jobs['meal:item:$q'] = () =>
            meals('filter', 'i', q.replaceAll(' ', '_'));
      } else {
        final groups = switch (category) {
          'Sweet' => ['Dessert'],
          'Breakfast' => ['Breakfast'],
          'Snacks' => <String>[],
          'Surprise Me' => ['Chicken', 'Dessert', 'Breakfast', 'Pasta'],
          _ => ['Chicken', 'Beef', 'Pasta', 'Seafood'],
        };
        for (final group in groups) {
          jobs['meal:group:$group'] = () => meals('filter', 'c', group);
        }
      }
    }
    int failures = 0;
    final batches = await Future.wait(
      jobs.entries.map((entry) async {
        try {
          return await load(entry.key, entry.value);
        } catch (_) {
          failures++;
          return RecipeModel.parseMany(cache.get(entry.key));
        }
      }),
    );
    final byName = <String, RecipeModel>{};
    for (final r in batches.expand((v) => v)) {
      if (!matchesMeal(r, category)) continue;
      final name = r.name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
      if (q.isNotEmpty &&
          r.source == 'dummyjson' &&
          !name.contains(q) &&
          !r.ingredients.any((i) => i.toLowerCase().contains(q))) {
        continue;
      }
      byName.putIfAbsent(name, () => r);
    }
    if (byName.isEmpty && failures > 0) {
      throw const FormatException('Incomplete search');
    }
    return (
      rows: byName.values.toList(),
      offline: failures == jobs.length,
      partial: failures > 0,
    );
  }

  Future<RecipeModel?> choose(
    List<RecipeModel> rows,
    String? last,
    String category,
  ) async {
    final shuffled = List.of(rows)..shuffle();
    final choices = [
      ...shuffled.where((r) => r.key != last),
      ...shuffled.where((r) => r.key == last),
    ];
    bool failed = false;
    for (final r in choices) {
      final id = r.id;
      if (failed &&
          r.source == 'themealdb' &&
          r.instructions.isEmpty &&
          !cache.containsKey('meal:detail:$id')) {
        continue;
      }
      try {
        final result = await full(r);
        if (matchesMeal(result, category)) return result;
      } catch (_) {
        failed = true;
      }
    }
    if (failed) throw const FormatException('Details unavailable');
    return null;
  }
}
