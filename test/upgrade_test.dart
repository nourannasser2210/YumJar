import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yumjar/main.dart';
import 'package:yumjar/services/recipe_repository.dart';
import 'package:yumjar/services/local_storage.dart';
import 'package:yumjar/services/meal_planner_service.dart';
import 'package:yumjar/models/recipe_model.dart';
import 'package:yumjar/screens/cooking_mode_screen.dart';
import 'package:yumjar/screens/search_screen.dart';
import 'package:yumjar/screens/home_screen.dart';
import 'package:yumjar/screens/meal_planner_screen.dart';
import 'package:yumjar/screens/recipe_details_screen.dart';

final savory = RecipeModel.fromJson({
  'id': 1,
  'name': 'Chicken soup',
  'rating': 4.7,
  'caloriesPerServing': 350,
  'prepTimeMinutes': 5,
  'cookTimeMinutes': 20,
  'mealType': ['Lunch', 'Dinner'],
  'ingredients': ['Onion'],
  'instructions': ['Slice', 'Boil'],
});
final dessert = RecipeModel.fromJson({
  'id': 2,
  'name': 'Berry pie',
  'mealType': ['Breakfast', 'Dessert', 'Snack'],
  'rating': 3.5,
});
const meal = {
  'idMeal': '1',
  'strMeal': 'Banana cake',
  'strCategory': 'Dessert',
  'strIngredient1': 'Banana',
  'strMeasure1': '2',
  'strInstructions': 'Mix\r\nBake',
  'strArea': 'English',
};
final cake = RecipeRepository.fromMeal(meal);
Future<void> tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    for (final key in [
      'userBox',
      'favoritesBox',
      'recipesBox',
      'settingsBox',
      'mealPlannerBox',
    ]) {
      await Hive.openBox(key, bytes: Uint8List(0));
    }
  });
  tearDown(() async {
    await Hive.close();
  });
  test('All category rules and exclusion of unrelated dishes', () {
    for (final c in categories) {
      expect(
        matchesMeal(savory, c),
        ['Savory', 'Lunch', 'Dinner', 'Surprise Me'].contains(c),
      );
      expect(
        matchesMeal(dessert, c),
        ['Sweet', 'Breakfast', 'Snacks', 'Surprise Me'].contains(c),
      );
    }
    expect(matchesMeal(cake, 'Savory'), isFalse);
  });
  test(
    'Two providers can share a number without overwriting legacy keys',
    () async {
      expect(cake.instructions, ['Mix', 'Bake']);
      expect(cake.ingredients, ['2 Banana']);
      expect(cake.totalCookingTime, isNull);
      final old = Map.of(savory.toJson())..remove('source');
      await Hive.box('favoritesBox').put('1', old);
      await LocalStorage.addFavorite(cake);
      expect(LocalStorage.getFavoritesCount(), 2);
      await LocalStorage.removeFavorite(cake.key);
      expect(LocalStorage.getFavorites().single.name, savory.name);
    },
  );
  test('Grouped queries reuse summaries and lazily load details', () async {
    var count = 0;
    final repository = RecipeRepository(
      fetch: () async => [savory],
      client: MockClient((req) async {
        count++;
        final lookup = req.url.path.endsWith('lookup.php');
        if (!lookup) expect(req.url.queryParameters['c'], 'Dessert');
        return http.Response(
          jsonEncode({
            'meals': [
              lookup ? meal : {'idMeal': '1', 'strMeal': 'Banana cake'},
            ],
          }),
          200,
        );
      }),
    );
    final data = await repository.find(category: 'Sweet');
    expect(data.rows.single.ingredients, isEmpty);
    expect((await repository.full(data.rows.single)).instructions.length, 2);
    await repository.find(category: 'Sweet');
    await repository.full(data.rows.single);
    expect(count, 2);
    expect(
      (await repository.choose([cake, savory], cake.key, 'Surprise Me'))!.name,
      savory.name,
    );
  });
  test('Failed provider keeps valid matches and offline cache', () async {
    final repository = RecipeRepository(
      fetch: () async => [savory],
      client: MockClient((req) async => http.Response('bad', 503)),
    );
    final data = await repository.find(query: '  ONION ');
    expect(data.partial, isTrue);
    expect(data.rows.single.key, savory.key);
    final fallback = RecipeRepository(
      includeMeals: false,
      fetch: () async => throw const SocketException('offline'),
    );
    expect((await fallback.find()).offline, isTrue);
  });
  test('Remote-only results survive primary failure and null fields', () async {
    final repository = RecipeRepository(
      fetch: () async => throw const FormatException(),
      client: MockClient(
        (req) async => http.Response(
          jsonEncode({
            'meals': req.url.path.endsWith('search.php') ? [meal] : null,
          }),
          200,
        ),
      ),
    );
    expect((await repository.find(query: 'banana')).rows.single.key, cake.key);
  });
  test('Advanced filters combine, reset and sort missing data last', () {
    final rows = [cake, dessert, savory];
    final f = RecipeFilters({
      'Meal': 'Lunch',
      'Taste': 'Savory',
      'Calories': 'Custom',
      'From': '300',
      'To': '400',
      'Minutes': '30',
      'Minimum rating': '4.5',
    });
    expect(f.apply(rows), [savory]);
    f.values.clear();
    expect(f.apply(rows).length, 3);
    f.values['Sort by'] = 'Fastest';
    expect(f.apply(rows).first, savory);
    f.values['Calories'] = '400';
    expect(f.apply(rows), [savory]);
    f.values['Minutes'] = '15';
    expect(f.apply(rows), isEmpty);
  });
  test(
    'Plan crosses year on Saturday and survives reopening with settings',
    () async {
      await Hive.close();
      final dir = await Directory.systemTemp.createTemp('yj-plan');
      try {
        await LocalStorage.initialize(testPath: dir.path);
        final date = DateTime(2027, 1, 1, 22);
        expect(MealPlanner.saturday(date), DateTime(2026, 12, 26));
        await MealPlanner.addMeal(date, 'Lunch', savory);
        await expectLater(
          MealPlanner.addMeal(date, 'Lunch', cake),
          throwsStateError,
        );
        await MealPlanner.addMeal(date, 'Snack', cake);
        expect(MealPlanner.getDailyCalories(date), contains('partial'));
        await LocalStorage.settings.putAll({
          'themeMode': 'dark',
          'category': 'Sweet',
          'recent': ['rice'],
        });
        await Hive.close();
        await LocalStorage.initialize(testPath: dir.path);
        expect(LocalStorage.settings.get('themeMode'), 'dark');
        expect(LocalStorage.settings.get('category'), 'Sweet');
        expect(MealPlanner.getMealsForWeek(date).last.length, 2);
        await MealPlanner.updateMeal(date, 'Lunch', cake);
        expect(MealPlanner.read(date, 'Lunch')!.key, cake.key);
        await MealPlanner.removeMeal(date, 'Lunch');
        await Hive.close();
        await LocalStorage.initialize(testPath: dir.path);
        expect(MealPlanner.isSlotOccupied(date, 'Lunch'), isFalse);
      } finally {
        await Hive.close();
        await dir.delete(recursive: true);
      }
    },
  );
  testWidgets('Switching category cancels stale reveal', (t) async {
    final pending = Completer<List<RecipeModel>>();
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeScreen(active: true, fetch: () => pending.future),
        ),
      ),
    );
    await t.tap(find.text('Shake the Jar'));
    await t.pump();
    await t.tap(find.textContaining('Surprise Me'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 450));
    await t.tap(find.text('Sweet'));
    await t.pumpAndSettle();
    pending.complete([savory, dessert]);
    await t.pumpAndSettle();
    expect(find.text('Chicken soup'), findsNothing);
    await tap(t, find.text('Shake the Jar'));
    expect(find.text('Berry pie'), findsOneWidget);
  });
  testWidgets('Debounced ingredient query and clear history', (t) async {
    final repo = RecipeRepository(
      fetch: () async => [savory, dessert],
      includeMeals: false,
    );
    await t.pumpWidget(MaterialApp(home: SearchScreen(repository: repo)));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'on');
    await t.pump(const Duration(milliseconds: 150));
    await t.enterText(find.byType(TextField), 'onion');
    await t.pump(const Duration(milliseconds: 450));
    await t.pumpAndSettle();
    expect(find.text('Chicken soup'), findsOneWidget);
    expect(find.text('Berry pie'), findsNothing);
    expect(LocalStorage.settings.get('recent'), ['onion']);
    await tap(t, find.byIcon(Icons.clear));
    await tap(t, find.text('Clear recent'));
    expect(LocalStorage.settings.get('recent'), isNull);
  });
  testWidgets('Countdown pauses, resumes, expires once and resets', (t) async {
    var now = DateTime(2026);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(body: CookingTimer(now: () => now)),
      ),
    );
    await tap(t, find.text('1m'));
    await t.tap(find.text('Start'));
    await t.pump();
    now = now.add(const Duration(seconds: 15));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('00:45'), findsOneWidget);
    await t.tap(find.text('Pause'));
    await t.pumpAndSettle();
    now = now.add(const Duration(minutes: 2));
    await t.tap(find.text('Resume'));
    await t.pump();
    now = now.add(const Duration(seconds: 50));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.text('Time is up!'), findsOneWidget);
    await tap(t, find.text('Reset'));
    expect(find.text('01:00'), findsOneWidget);
  });
  testWidgets('Cooking navigation, finish and missing steps', (t) async {
    await t.pumpWidget(MaterialApp(home: CookingModeScreen(savory)));
    await tap(t, find.text('Next'));
    expect(find.text('Boil'), findsOneWidget);
    await tap(t, find.byTooltip('Previous'));
    expect(find.text('Slice'), findsOneWidget);
    await tap(t, find.text('Next'));
    await tap(t, find.text('Finish Cooking'));
    expect(find.text('You did it!'), findsOneWidget);
    await t.pumpWidget(MaterialApp(home: RecipeDetailsScreen(dessert)));
    await t.pumpAndSettle();
    expect(find.text('Cooking instructions unavailable.'), findsOneWidget);
  });
  testWidgets('Select theme from Profile and preserve across logout', (
    t,
  ) async {
    await t.pumpWidget(const YumJar());
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    await tap(t, find.text('Continue with Google (demo)'));
    await tap(t, find.text('Profile'));
    await tap(t, find.text('Appearance'));
    await tap(t, find.text('Dark'));
    expect(
      Theme.of(t.element(find.text('Logout'))).brightness,
      Brightness.dark,
    );
    await tap(t, find.text('Logout'));
    expect(Theme.of(t.element(find.text('Login'))).brightness, Brightness.dark);
  });
  for (final size in [
    const Size(320, 568),
    const Size(360, 640),
    const Size(375, 812),
    const Size(390, 844),
    const Size(412, 915),
  ]) {
    testWidgets('Planner and recipe screens at $size', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await MealPlanner.addMeal(DateTime.now(), 'Lunch', savory);
      await t.pumpWidget(const MaterialApp(home: MealPlannerScreen()));
      await t.pumpAndSettle();
      await tap(t, find.byTooltip('Next week'));
      await tap(t, find.byTooltip('Previous week'));
      expect(find.text('Chicken soup'), findsOneWidget);
      await t.pumpWidget(MaterialApp(home: RecipeDetailsScreen(savory)));
      await t.pumpAndSettle();
      await tap(t, find.text('Add to Meal Plan'));
      await tap(t, find.text('Confirm'));
      expect(MealPlanner.read(DateTime.now(), 'Breakfast')!.key, savory.key);
    });
  }
}
