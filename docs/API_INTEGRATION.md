# Recipe providers

The UI calls RecipeRepository.find, choose and full. RecipeModel converts the two payloads into a common shape. Only the recipe discovery features contact external services. Cooking, appearance and the calendar work locally.

| GET request | Purpose |
|---|---|
| https://dummyjson.com/recipes?limit=0 | Get the base catalog, filter names and ingredients locally, and use mealType, tags, times, servings, calories and ratings when available. |
| https://www.themealdb.com/api/json/v1/1/filter.php?c=Dessert | Category summaries. Other requests use Breakfast, Chicken, Beef, Seafood and Pasta as appropriate. |
| https://www.themealdb.com/api/json/v1/1/search.php?s=chicken | Search names. |
| https://www.themealdb.com/api/json/v1/1/filter.php?i=chicken_breast | Look up a single ingredient. |
| https://www.themealdb.com/api/json/v1/1/lookup.php?i=52772 | Fetch the selected summary by ID before showing, cooking, planning or saving it. |

TheMealDB uses the educational test key 1. Review [provider terms](https://www.themealdb.com/api.php) before public distribution. Search text is sent to TheMealDB. No email, profile or meal plan is sent.

## Decisions and limits

- Sweet uses dessert tags, categories and selected dessert names. Savory matches known savory tags and names while excluding desserts. Breakfast and Snacks rely on explicit labels. Snacks use the base catalog. TheMealDB main courses can qualify for both lunch and dinner. These are app rules, not dietary guarantees.
- Search waits 400 ms after typing. Results merge by normalized name. If both services return the same name, DummyJSON is preferred. Summaries can lack fields until opened. Strict filters omit unknown values. No times, ratings or calorie estimates are generated.
- TheMealDB fields strIngredient1 through strIngredient20 are paired with their corresponding measures. Instructions split at new lines or numbered Step markers. A single paragraph can appear as one step.
- Parallel requests share in-flight work. Timeouts are 15 seconds for DummyJSON and 9 seconds per TheMealDB request. On failure the corresponding saved list can be used. Failed detail fetches can fall back to other eligible recipes in the jar. Retry after reconnecting if no usable result is available.
- Full images use provider URLs and local fallback artwork. Full offline search over the entire external catalog is unavailable.
