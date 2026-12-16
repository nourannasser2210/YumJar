import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/recipe_model.dart';

class RecipeApi {
  static final endpoint = Uri.parse('https://dummyjson.com/recipes?limit=0');
  static Future<List<RecipeModel>> fetchRecipes({
    http.Client? client,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final connection = client ?? http.Client();
    try {
      final response = await connection.get(endpoint).timeout(timeout);
      if (response.statusCode != 200) {
        throw http.ClientException('HTTP ${response.statusCode}', endpoint);
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final recipes = RecipeModel.parseMany(
        data is Map ? data['recipes'] : null,
      );
      if (recipes.isEmpty) throw const FormatException('No usable recipes');
      return recipes;
    } finally {
      if (client == null) connection.close();
    }
  }

  static RecipeModel pick(List<RecipeModel> recipes, int? last) {
    final choices = recipes.where((r) => r.id != last).toList();
    return choices.isEmpty
        ? recipes.first
        : choices[Random().nextInt(choices.length)];
  }
}
