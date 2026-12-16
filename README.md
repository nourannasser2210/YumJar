# 🍯 YumJar

<p align="center">
  <strong>Shake. Discover. Cook.</strong><br/>
  Your next meal idea is just one shake away.
</p>

<p align="center">
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.44.9-02569B?logo=flutter&logoColor=white" alt="Flutter 3.44.9"></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.12.2-0175C2?logo=dart&logoColor=white" alt="Dart 3.12.2"></a>
  <a href="https://pub.dev/packages/hive"><img src="https://img.shields.io/badge/Local%20Storage-Hive-FFC107?logo=hive&logoColor=black" alt="Hive"></a>
  <a href="https://pub.dev/packages/sensors_plus"><img src="https://img.shields.io/badge/Sensors-sensors__plus-6C63FF" alt="sensors_plus"></a>
  <a href="https://dummyjson.com/docs/recipes"><img src="https://img.shields.io/badge/Recipe%20API-DummyJSON-2E8B57" alt="DummyJSON"></a>
  <a href="https://www.themealdb.com/api.php"><img src="https://img.shields.io/badge/Recipe%20API-TheMealDB-EA8C2A" alt="TheMealDB"></a>
</p>

YumJar is a Flutter recipe-discovery and meal-planning app built around a simple everyday question: **“What should we eat today?”**

Choose what you feel like eating, shake the illustrated jar (or tap the button), discover a recipe, and save it for later or follow its cooking steps. YumJar combines recipe discovery with local favorites, a weekly planner, and a focused cooking mode.

---

## ✨ Features

| Feature | What it does |
|---|---|
| **Smart Jar** | Choose **Savory, Sweet, Breakfast, Lunch, Dinner, Snacks**, or **Surprise Me**. Shake a supported phone or tap the jar to reveal a recipe. |
| **Recipe Discovery** | Discover recipes using data from **DummyJSON** and **TheMealDB**. Results are combined and deduplicated by recipe name. |
| **Search & Filters** | Search by recipe name or ingredient. Refine results using available meal type, taste/category, time, difficulty, calories, cuisine, and rating fields. Sort by time, rating, calories, or name. |
| **Recipe Details** | View recipe information, ingredients, instructions, and available preparation details. |
| **Favorites** | Save recipe snapshots locally and revisit or remove them without needing to fetch the full recipe again. |
| **Weekly Meal Planner** | Plan meals from **Saturday to Friday** across Breakfast, Lunch, Dinner, and Snack slots. Add, replace, and remove planned meals. |
| **Daily Calorie Summary** | See the calorie total for known recipe values in a planned day. Unknown values are not estimated. |
| **Cooking Mode** | Follow recipe instructions step by step with a countdown timer that can be started, paused, resumed, or reset. |
| **Theme Settings** | Switch between Light, Dark, and System appearance. The selected preference is saved locally. |
| **Local Profile** | Use the demo Login/Sign Up flow, edit the local name and email, and log out. |
| **Offline Resilience** | Reopen saved favorites and planned meals, and use cached recipe data when available. |

## 🧰 Tech Stack

- **Flutter** — cross-platform UI framework.
- **Dart** — application language.
- **Material** — UI components and theming.
- **Hive / hive_flutter** — local persistence for profile details, favorites, cached recipes, preferences, and meal plans.
- **http** — recipe API requests.
- **sensors_plus** — phone accelerometer events for shake detection.
- **DummyJSON Recipes API** — recipe catalog and structured recipe data.
- **TheMealDB API** — recipe search, category discovery, and full recipe lookup.
- **Poppins & Fredoka** — bundled typography.

## 📸 Screenshots

> **Real-device and emulator screenshots will be added here.** The current preview images in the repository are isolated Flutter widget-test previews using sample data; they are not presented as live emulator captures.

When the final captures are ready, place them in `docs/app-screenshots/` and add them here. Suggested screens:

- Splash, Login, and Sign Up
- Home / Smart Jar
- Search and Filters
- Recipe Details
- Favorites
- Weekly Meal Planner
- Cooking Mode
- Profile and Dark Mode

## 🚀 Getting Started

### Prerequisites

- Flutter **3.44.9** or a compatible Flutter SDK.
- Dart **3.12.2** (the project requires Dart SDK `^3.12.0`).
- Android Studio / Android SDK with an emulator, or a connected Android device.
- Git.

### 1. Clone the repository

```bash
git clone https://github.com/nourannasser2210/YumJar.git
cd YumJar
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Check available devices

```bash
flutter devices
```

### 4. Run the app

For an Android emulator or connected phone:

```bash
flutter run
```

For Chrome:

```bash
flutter run -d chrome --web-port=7357
```

> **Tip:** On an emulator or in Chrome, use the on-screen **Shake the Jar** action. Physical shake detection depends on a supported device sensor.

## 🧪 Verification

The project verification report records the following checks on **December 16, 2026**:

| Check | Recorded result |
|---|---|
| `flutter analyze --no-pub` | No issues found |
| `flutter test --no-pub` | 25 tests passed |
| Android debug build | Successful |
| Web build | Successful |

Run the checks locally:

```bash
flutter analyze
flutter test
flutter build apk --debug
flutter build web
```

See [the detailed verification report](docs/TEST_REPORT.md) for test coverage and known device-testing gaps.

## 🏗️ Project Structure

```text
YumJar/
├── android/                 # Android platform project
├── ios/                     # iOS platform project
├── web/                     # Web platform project
├── assets/
│   ├── fonts/               # Poppins and Fredoka fonts
│   ├── icons/               # App icons
│   └── images/              # App illustrations and image assets
├── lib/
│   ├── core/                # Theme, colors, assets, and routes
│   ├── models/              # Recipe and app data models
│   ├── screens/             # App screens
│   ├── services/            # API, repository, Hive, and planner logic
│   ├── widgets/              # Reusable UI components
│   └── main.dart            # App entry point
├── docs/                    # Setup, API, storage, feature, and test guides
├── test/                    # Unit and widget tests
├── pubspec.yaml
├── pubspec.lock
├── README.md
├── SOURCES.md
└── TEAM_GUIDE.md
```

## 🧠 How It Works

1. The user chooses a food category or a surprise.
2. The app requests matching recipe data from the available providers.
3. The repository merges results, removes duplicate names, and applies the selected category rules.
4. The Smart Jar selects a recipe and opens its details.
5. The user can save the recipe, add it to a planner slot, or start Cooking Mode.
6. Hive keeps supported user data and saved recipe information on the current device.

## 💾 Data, Privacy & Offline Notes

- YumJar does **not** use Firebase or a remote account server.
- Login and Sign Up are **demo-only local flows**, not production authentication.
- The app stores the demo profile name and email locally. Passwords are not saved.
- The local Hive data belongs to the current app installation or browser origin. It is not synced between devices, and users of the same installation may access the same locally saved data.
- Saved favorites and meal-plan entries contain local recipe snapshots.
- Cached recipe data can help when a provider is unavailable. **Full offline search across the external recipe catalogs is not available.**
- Recipe images may still need an internet connection.
- The cooking countdown runs inside the app; it does not schedule operating-system notifications.
- Search terms are sent to TheMealDB when that provider is used. Profile information and meal plans are not sent to recipe providers.

## 📚 Project Documentation

- [Feature guide](docs/NEW_FEATURES.md)
- [Arabic project explanation](docs/ARABIC_EXPLANATION.md)
- [Recipe API integration](docs/API_INTEGRATION.md)
- [Hive database design](docs/HIVE_DATABASE.md)
- [Windows setup and troubleshooting](docs/LOW_SPEC_SETUP.md)
- [Test and verification report](docs/TEST_REPORT.md)
- [Team integration guide](TEAM_GUIDE.md)
- [Sources and licenses](SOURCES.md)

## ⚠️ Current Limitations

- Live recipe discovery requires an internet connection unless usable cached data is available.
- Provider data is not uniform; some recipes do not include every time, nutrition, rating, or difficulty field. Filters only use fields that are actually available.
- Daily calorie summaries include known values only and assume one serving per planned recipe.
- Physical shake detection requires a compatible device; the button is the fallback for unsupported environments.
- The verification report notes that no physical Android phone or iOS device run was performed as part of that verification.

---

<p align="center">
  <strong>YumJar 🍯</strong><br/>
  Shake the jar. Discover your next meal.
</p>
