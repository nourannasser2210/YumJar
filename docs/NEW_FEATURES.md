# YumJar 1.1 feature guide

| Start here | Action | Expected behavior |
|---|---|---|
| Home · selector above the jar | Choose Savory, Sweet, Breakfast, Lunch, Dinner, Snacks or Surprise Me | Selection persists. Tap the jar, press Shake the Jar or shake an active phone. A category change discards the previous result and ignores late responses. |
| Home · magnifying glass | Search by recipe name or ingredient, then tap the sliders | Combine meal, taste, time, difficulty, calorie range, cuisine and rating. Apply or reset filters. Sort by time, rating, calories or name. Tap a result for the details or the heart to save it. |
| Details · Add to Meal Plan | Choose a date, meal slot and Confirm | Replacement needs confirmation. Saving a meal copies the recipe locally. |
| Home · calendar or Profile · Meal Planner | Choose the week and day, then add from favorites or search | Saturday to Friday with Breakfast, Lunch, Dinner and Snack. Replace or delete an entry. Daily calories assume one serving per saved recipe and mark incomplete totals. |
| Details · Start Cooking | Move between steps and start a preset or custom countdown | The timer stays active between steps. Pause, resume or reset. Leaving an unfinished session asks for confirmation. The countdown uses an end time to catch up after resume. |
| Profile · Appearance | Select Light, Dark or System default | The theme updates across screens and is saved for the next launch. |

## During a demo

Use the tap action in a browser or emulator. Try chicken in Explore, set a time limit and then clear it. If the result count shrinks, some providers do not report preparation times. The filters only use available fields. For an offline demonstration, first save a full recipe while online. Its ingredients, instructions and plan entry remain accessible independently of photo availability.

## Screens

| Home | Search | Filters | Details |
|---|---|---|---|
| ![Home](screenshots/home.png) | ![Search](screenshots/explore.png) | ![Filters](screenshots/filters.png) | ![Details](screenshots/details.png) |

Images were rendered in isolated Flutter widget tests with sample data. The live shell adds navigation and back controls.
