# YumJar 🍯
### Recipe Discovery & Weekly Meal Planning App

YumJar is a Flutter application designed to make the everyday question **“What should we eat today?”** easier to answer. Users can discover recipes through an interactive Smart Jar, search and filter meals, save favorites, and organize a weekly meal plan.

## Features

- **Login & Sign Up:** Local demo authentication flow.
- **Smart Jar:** Choose Sweet, Savory, Breakfast, Lunch, Dinner, Snacks, or Random, then shake the device or tap the jar to discover a matching recipe.
- **Search & Filters:** Search by recipe name or ingredients and filter by preparation time, calories, difficulty, rating, and cuisine.
- **Recipe Details:** View recipe images, ingredients, preparation steps, cooking time, calories, and available recipe information.
- **Favorites:** Save recipes and access them later.
- **Weekly Meal Planner:** Add, edit, and remove meals from the weekly plan, with daily calorie tracking.
- **Cooking Mode:** Follow recipe instructions step by step and use an interactive timer.
- **Dark Mode:** Switch between light and dark themes.
- **Profile:** View and edit profile information and log out.
- **Offline Support:** Access locally stored information and saved content when offline.

## Tech Stack

- **Flutter & Dart** — cross-platform application development.
- **DummyJSON Recipes API / TheMealDB** — recipe data and discovery.
- **Hive** — local persistence and offline data storage.
- **sensors_plus** — device shake detection.
- **Material UI and Flutter animations** — interface components and interactions.

## Getting Started

1. Install Flutter and configure an Android emulator or physical device.
2. Clone this repository.
3. From the project root, install dependencies:

   ```bash
   flutter pub get
   ```

4. Run the application:

   ```bash
   flutter run
   ```

## Project Structure

The Flutter source code is organized under `lib/`, with separate areas for application configuration, models, services, screens, and reusable widgets. Static resources are stored under `assets/`, and automated tests are under `test/`.

## Notes

- This project uses local storage and API-backed recipe data; it does not require Firebase.
- Some features, such as device shake detection, require a supported physical device. The Smart Jar can also be triggered using the on-screen button.

---

**YumJar — Shake the jar. Discover your next meal.**
