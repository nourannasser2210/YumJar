class RecipeModel {
  final int id;
  final int? prepTimeMinutes;
  final int? cookTimeMinutes;
  final int? servings;
  final int? caloriesPerServing;
  final String name;
  final String image;
  final String difficulty;
  final String cuisine;
  final double? rating;
  final List<String> ingredients;
  final List<String> instructions;
  final List<String> mealType;
  final List<String> tags;
  const RecipeModel({
    this.source = 'dummyjson',
    this.category = '',
    required this.id,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.caloriesPerServing,
    required this.name,
    required this.image,
    required this.difficulty,
    required this.cuisine,
    required this.rating,
    required this.ingredients,
    required this.instructions,
    required this.mealType,
    required this.tags,
  });

  final String source, category;
  // Preserve numeric keys for old favorites.
  String get key => source == 'dummyjson' ? id.toString() : 'themealdb_$id';
  int? get totalCookingTime =>
      prepTimeMinutes == null || cookTimeMinutes == null
      ? null
      : prepTimeMinutes! + cookTimeMinutes!;
  String get summary => [
    if (rating != null) '$rating/5',
    if (totalCookingTime != null) '$totalCookingTime min',
    if (servings != null) '$servings servings',
    if (cuisine.isNotEmpty) cuisine,
    if (category.isNotEmpty) category,
  ].join(' · ');

  factory RecipeModel.fromJson(Map json) {
    num? number(String key) {
      final v = num.tryParse(json[key].toString());
      return v != null && v.isFinite && v >= 0 ? v : null;
    }

    String str(String key) =>
        json[key] is String ? (json[key] as String).trim() : '';
    List<String> strings(String key) => json[key] is List
        ? (json[key] as List)
              .whereType<String>()
              .where((s) => s.trim().isNotEmpty)
              .toList()
        : [];
    if ((number('id')?.toInt() ?? 0) < 1 || str('name').isEmpty) {
      throw const FormatException('Invalid recipe');
    }
    return RecipeModel(
      category: str('category'),
      source: str('source') == 'themealdb' ? 'themealdb' : 'dummyjson',
      id: number('id')!.toInt(),
      prepTimeMinutes: number('prepTimeMinutes')?.toInt(),
      cookTimeMinutes: number('cookTimeMinutes')?.toInt(),
      servings: number('servings')?.toInt(),
      caloriesPerServing: number('caloriesPerServing')?.toInt(),
      name: str('name'),
      image: str('image'),
      difficulty: str('difficulty'),
      cuisine: str('cuisine'),
      rating: number('rating')?.toDouble(),
      ingredients: strings('ingredients'),
      instructions: strings('instructions'),
      mealType: strings('mealType'),
      tags: strings('tags'),
    );
  }
  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category,
    'source': source,
    'prepTimeMinutes': prepTimeMinutes,
    'cookTimeMinutes': cookTimeMinutes,
    'servings': servings,
    'caloriesPerServing': caloriesPerServing,
    'name': name,
    'image': image,
    'difficulty': difficulty,
    'cuisine': cuisine,
    'rating': rating,
    'ingredients': ingredients,
    'instructions': instructions,
    'mealType': mealType,
    'tags': tags,
  };
  static List<RecipeModel> parseMany(dynamic data) {
    final result = <String, RecipeModel>{};
    if (data is Iterable) {
      for (final item in data.whereType<Map>()) {
        try {
          final recipe = RecipeModel.fromJson(item);
          result[recipe.key] = recipe;
        } on FormatException {
          continue;
        }
      }
    }
    return result.values.toList();
  }
}
