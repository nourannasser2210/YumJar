# Team guide

```mermaid
flowchart TD
    A[UI screens] --> B[Shared widgets]
    A --> C[RecipeRepository]
    B --> D[LocalStorage]
    A --> D
    C --> E[RecipeApi and DummyJSON]
    C --> G[TheMealDB]
    A --> H[MealPlanner]
    H --> F[Hive]
    D --> F[Hive]
```

## Screen ownership

| Screen | Route or tab | Responsibility and shared parts |
|---|---|---|
| Splash | /splash | Brand, logo.png, leaves and waves, timed replacement |
| Login | /login | ProfileForm login mode, google_icon.png and Brand |
| Signup | /signup | ProfileForm signup mode, confirmation and local save |
| Main | /home | IndexedStack and one BottomNavBar for all tabs |
| Home | tab 0 | AnimatedJar, jar_main.png, paper_note.png, RecipeRevealCard, loading, network_error.png and retry |
| Details | /details | RecipeModel argument, FoodImage, checklist, instructions, save toggle |
| Favorites | tab 1 | RecipeCard list, empty_favorites.png and home callback |
| Profile | tab 2 | avatar_placeholder.png, user and favorites listeners, logout |
| Explore | /search | Name and ingredient queries, filters, favorites, optional planner selection |
| Planner | /meal-planner | Week and date selector, slot CRUD, daily totals |
| Cooking | /cooking-mode | Recipe steps and session countdown |
| Edit | /edit-profile | ProfileForm edit mode, prefilled fields and avatar_placeholder.png |

DecorativeBackground uses leaf_corner.png and background_waves.png. FoodImage uses recipe_placeholder.png. ProfileForm shares CustomButton and CustomTextField. Each screen has a separate file under lib/screens. Signup and login remove previous routes on success. Details and Edit pop to the originating screen.

## Contracts

- Use RecipeRepository.find, choose and full for discovery. Pass recipe.key for favorite lookups and removals. RecipeApi.pick remains a helper for the original single-source tests.
- RecipeApi.fetchRecipes({http.Client? client, Duration timeout}) returns Future<List<RecipeModel>>. Inject a MockClient in tests. RecipeApi.pick(list, lastId) chooses from validated models. Pass the model as the details route argument.
- LocalStorage.initialize() awaits Hive.initFlutter() and all five boxes. userBox contains string keys name and email. saveUser and updateUser accept two strings. getUser returns a string map.
- favoritesBox maps source-aware ID strings to RecipeModel.toJson() maps. Use addFavorite(recipe), removeFavorite(id), isFavorite(id), getFavorites() and getFavoritesCount(). Subscribe to favoritesChanges and userChanges for live updates.
- recipesBox stores a list of maps under recipes via cacheRecipes(list) and getCachedRecipes(). settingsBox stores the theme, category and recent searches. mealPlannerBox holds dated snapshots. See [storage](docs/HIVE_DATABASE.md). No image bytes or passwords.
- Home cancels the sensor subscription on covered routes, inactive tabs, lifecycle pause and disposal. Tap and accelerometer events call the same shake method. Busy state blocks concurrent requests and the sensor has a second cooldown.

## Integration

Coordinate changes to main.dart, core, pubspec, RecipeModel, services, ProfileForm and BottomNavBar through one integrator. Start from the same reviewed base, work on one screen per branch, use shared contracts and avoid committing generated build folders. Run dart format lib test, flutter analyze and flutter test before merging. Review git remote -v from inside yumjar. The parent folder belongs to a separate repository.

## Suggested commit order

1. chore: scaffold Flutter platforms and dependencies
2. style: add Pistachio and Peach theme, assets and fonts
3. feat: parse and fetch DummyJSON recipes
4. feat: initialize Hive and persist profile, favorites and cache
5. feat: add splash and demo forms
6. feat: add tab navigation, motion handling and jar reveal
7. feat: add recipe details, checklist and favorites
8. feat: add profile editing and logout
9. test: cover storage, network and small-screen flows
10. docs: explain setup, validation, sources and team contracts
