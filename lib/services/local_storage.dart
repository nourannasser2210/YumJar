import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/recipe_model.dart';

class LocalStorage {
  static Box get settings => Hive.box('settingsBox');
  static Box get _user => Hive.box('userBox');
  static Box get _favorites => Hive.box('favoritesBox');
  static Box get _cache => Hive.box('recipesBox');
  static ValueListenable<Box> get userChanges => _user.listenable();
  static ValueListenable<Box> get favoritesChanges => _favorites.listenable();

  static Future<void> initialize({String? testPath}) async {
    if (testPath == null) {
      await Hive.initFlutter();
    } else {
      Hive.init(testPath);
    }
    for (final name in [
      'userBox',
      'favoritesBox',
      'settingsBox',
      'recipesBox',
      'mealPlannerBox',
    ]) {
      if (!Hive.isBoxOpen(name)) await Hive.openBox(name);
    }
  }

  static Map<String, String> getUser() {
    String read(String key) => _user.get(key) is String ? _user.get(key) : '';
    return {'name': read('name'), 'email': read('email')};
  }

  static Future<void> saveUser(String name, String email) =>
      _user.putAll({'name': name.trim(), 'email': email.trim()});
  static Future<void> updateUser(String name, String email) =>
      saveUser(name, email);
  static List<RecipeModel> getFavorites() =>
      RecipeModel.parseMany(_favorites.values);
  static Future<void> addFavorite(RecipeModel r) =>
      _favorites.put(r.key, r.toJson());
  static Future<void> removeFavorite(Object id) =>
      _favorites.delete(id.toString());
  static bool isFavorite(Object id) => _favorites.containsKey(id.toString());
  static int getFavoritesCount() => getFavorites().length;
  static Future<void> cacheRecipes(List<RecipeModel> list) =>
      _cache.put('recipes', list.map((r) => r.toJson()).toList());
  static List<RecipeModel> getCachedRecipes() =>
      RecipeModel.parseMany(_cache.get('recipes'));
}
