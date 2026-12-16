import 'dart:typed_data';
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yumjar/main.dart';
import 'package:yumjar/models/recipe_model.dart';
import 'package:yumjar/services/local_storage.dart';
import 'package:yumjar/services/recipe_api.dart';
import 'package:yumjar/screens/home_screen.dart';
import 'package:yumjar/screens/recipe_details_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  final soup = RecipeModel.fromJson({
    'id': 1,
    'name': 'Soup',
    'ingredients': ['Onion'],
    'instructions': ['Simmer'],
    'prepTimeMinutes': 5,
    'cookTimeMinutes': 10,
    'rating': 4,
  });
  setUp(() async {
    folder = await Directory.systemTemp.createTemp('yumjar_test_');
    // In-memory boxes keep widget tests independent of real disk timing.
    for (final name in [
      'userBox',
      'favoritesBox',
      'settingsBox',
      'recipesBox',
      'mealPlannerBox',
    ]) {
      await Hive.openBox(name, bytes: Uint8List(0));
    }
    await LocalStorage.initialize(testPath: folder.path);
  });
  tearDown(() async {
    await Hive.close();
    await folder.delete(recursive: true);
  });
  test('Hive survives reopen, deduplicates and preserves removal', () async {
    await Hive.close();
    await LocalStorage.initialize(testPath: folder.path);
    await LocalStorage.saveUser('Nour', 'n@example.org');
    await LocalStorage.addFavorite(soup);
    await LocalStorage.addFavorite(soup);
    await LocalStorage.cacheRecipes([soup]);
    await Hive.close();
    await LocalStorage.initialize(testPath: folder.path);
    expect(LocalStorage.getUser()['name'], 'Nour');
    expect(LocalStorage.getFavorites().single.toJson(), soup.toJson());
    expect(LocalStorage.getCachedRecipes().single.name, 'Soup');
    await LocalStorage.updateUser('Sara', 's@example.org');
    await LocalStorage.removeFavorite(1);
    await Hive.close();
    await LocalStorage.initialize(testPath: folder.path);
    expect(LocalStorage.isFavorite(1), false);
    expect(LocalStorage.getUser()['name'], 'Sara');
    expect(Hive.box('userBox').keys, unorderedEquals(['name', 'email']));
    await Hive.box('favoritesBox').put('bad', {'id': null});
    expect(LocalStorage.getFavoritesCount(), 0);
  });
  test(
    'API parses response, chooses an alternative and handles one recipe',
    () async {
      final recipes = await RecipeApi.fetchRecipes(
        client: MockClient((req) async {
          expect(req.url.toString(), 'https://dummyjson.com/recipes?limit=0');
          return http.Response(
            '{"recipes":[{"id":2,"name":"Rice","rating":4.5},null]}',
            200,
          );
        }),
      );
      expect(recipes.single.rating, 4.5);
      expect(soup.totalCookingTime, 15);
      expect(RecipeApi.pick([soup, ...recipes], 1).id, 2);
      expect(RecipeApi.pick([soup], 1), soup);
    },
  );
  test('HTTP failure, malformed JSON, empty list and timeout', () async {
    for (final res in [
      http.Response('error', 503),
      http.Response('invalid', 200),
      http.Response('{"recipes":[]}', 200),
    ]) {
      await expectLater(
        RecipeApi.fetchRecipes(client: MockClient((_) async => res)),
        throwsException,
      );
    }
    await expectLater(
      RecipeApi.fetchRecipes(
        client: MockClient((_) => Completer<http.Response>().future),
        timeout: const Duration(milliseconds: 10),
      ),
      throwsA(isA<TimeoutException>()),
    );
  });
  Future<void> tap(WidgetTester t, String label) async {
    final target = find.text(label).last;
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  testWidgets(
    'Splash, validation, demo, tabs, edit and logout on small screen',
    (t) async {
      t.view.physicalSize = const Size(320, 568);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const YumJar());
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
      await tap(t, 'Login');
      expect(find.text('Enter your email'), findsOneWidget);
      await tap(t, 'Sign Up');
      await t.enterText(find.byType(TextFormField).at(2), 'abc123');
      await t.enterText(find.byType(TextFormField).at(3), 'abcdef');
      await tap(t, 'Create Account');
      expect(find.text('Passwords do not match'), findsOneWidget);
      await tap(t, 'Login');
      await tap(t, 'Continue with Google (demo)');
      await tap(t, 'Favorites');
      expect(find.text('Your jar is empty'), findsOneWidget);
      await tap(t, 'Discover recipes');
      await tap(t, 'Profile');
      await tap(t, 'Edit Profile');
      await t.enterText(find.byType(TextFormField).first, 'Nour');
      await tap(t, 'Save Changes');
      expect(find.text('Nour'), findsOneWidget);
      await tap(t, 'Home');
      expect(find.textContaining('Hi, Nour'), findsOneWidget);
      await tap(t, 'Profile');
      await tap(t, 'Logout');
      expect(find.text('Welcome Back!'), findsOneWidget);
      expect(Navigator.canPop(t.element(find.text('Welcome Back!'))), isFalse);
    },
  );
  testWidgets('Shake retries a failure and reuses successful response', (
    t,
  ) async {
    var calls = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeScreen(
            active: true,
            fetch: () async {
              if (++calls == 1) throw const SocketException('offline');
              return [soup];
            },
          ),
        ),
      ),
    );
    await t.tap(find.text('Shake the Jar'));
    await t.tap(find.text('Shake the Jar'));
    await t.pumpAndSettle();
    expect(calls, 1);
    await tap(t, 'Retry');
    expect(find.text('Soup'), findsOneWidget);
    await tap(t, 'Shake Again');
    expect(calls, 2);
  });
  testWidgets('Ingredient checklist, instructions and favorite toggle', (
    t,
  ) async {
    await t.pumpWidget(MaterialApp(home: RecipeDetailsScreen(soup)));
    await tap(t, 'Onion');
    expect(t.widget<Checkbox>(find.byType(Checkbox)).value, true);
    await tap(t, 'Instructions');
    expect(find.text('Simmer'), findsOneWidget);
    await tap(t, 'Add to Favorites');
    expect(LocalStorage.getFavoritesCount(), 1);
    await tap(t, 'Remove from Favorites');
    expect(LocalStorage.getFavoritesCount(), 0);
  });
  testWidgets(
    'Cached recipe appears offline and missing image has a fallback',
    (t) async {
      await LocalStorage.cacheRecipes([soup]);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeScreen(
              active: true,
              fetch: () async => throw const SocketException('offline'),
            ),
          ),
        ),
      );
      await tap(t, 'Shake the Jar');
      expect(find.textContaining('Offline'), findsOneWidget);
      expect(find.text('Soup'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image ==
                  const AssetImage('assets/images/recipe_placeholder.png'),
        ),
        findsOneWidget,
      );
    },
  );
  testWidgets('Signup with keyboard, saved list, details and live count', (
    t,
  ) async {
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await LocalStorage.addFavorite(soup);
    await t.pumpWidget(const YumJar());
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    await tap(t, 'Sign Up');
    t.view.viewInsets = const FakeViewPadding(bottom: 240);
    for (final (i, value) in [
      'Nour',
      'n@example.org',
      'abc123',
      'abc123',
    ].indexed) {
      await t.enterText(find.byType(TextFormField).at(i), value);
    }
    await t.pumpAndSettle();
    t.view.resetViewInsets();
    await tap(t, 'Create Account');
    expect(find.textContaining('Hi, Nour'), findsOneWidget);
    await tap(t, 'Profile');
    expect(find.text('1  ›'), findsOneWidget);
    await tap(t, 'Favorite Recipes');
    await tap(t, 'Soup');
    await tap(t, 'Remove from Favorites');
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Your jar is empty'), findsOneWidget);
    await tap(t, 'Profile');
    expect(find.text('0  ›'), findsOneWidget);
  });
}
