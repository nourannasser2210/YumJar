# Hive storage

LocalStorage.initialize opens five boxes before the app starts. Startup failure offers a retry. The data is local to this installation or browser origin. One demo profile shares these records across logins. Logout retains saved preferences, favorites and calendar entries.

| Box | Key and value |
|---|---|
| userBox | name and email strings. Passwords are discarded. |
| favoritesBox | Recipe snapshot keyed by decimal ID for DummyJSON or themealdb_ID for TheMealDB. Old maps without source are treated as DummyJSON. |
| recipesBox | recipes holds the base list. The meal: prefix separates group, name, item and detail caches. The repository limits new meal cache entries to 60 and in-memory lists to 40. |
| settingsBox | category, themeMode and recent. Search history keeps up to six successful terms. |
| mealPlannerBox | One local date and slot per key, for example 2026-12-16_lunch. Each record contains date, slot, a recipe snapshot and its creation time in UTC. |

The planner uses calendar dates and Saturday week boundaries. A recipe can appear on several dates. Deleting a favorite leaves meal plans intact. Replacing an occupied slot requires confirmation. Unknown calorie values are excluded from totals and marked as missing. Timer state is in memory for the current cooking session.

Tests open temporary stores. They check older maps, provider ID collisions, dates crossing a year boundary and persistence after reopening boxes. No user store is deleted during startup or upgrades.
