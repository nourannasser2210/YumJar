# YumJar 1.1

**Shake. Discover. Cook.** Pick a craving, shake the illustrated jar, then cook the result or plan it for another day. The original light palette, artwork and three main tabs are retained.

| Choose a category | Plan a week | Follow the recipe | Profile in dark mode |
|---|---|---|---|
| ![Jar](docs/screenshots/categories.png) | ![Plan](docs/screenshots/plan.png) | ![Cooking](docs/screenshots/cooking.png) | ![Profile](docs/screenshots/dark.png) |

Flutter widget previews use a sample recipe, demo profile and local fallback art. See [more previews](docs/screenshots).

## تشغيل سريع

افتحي فولدر yumjar اللي فيه pubspec.yaml. شغلي المحاكي من Device Manager وافتحي PowerShell في نفس فولدر المشروع.

```powershell
flutter pub get
flutter devices
flutter run -d emulator-5554
```

لو رقم المحاكي عندك مختلف استخدمي الرقم اللي ظهر في flutter devices. لو عندك محاكي واحد تقدري تشغّلي التطبيق عليه مباشرة بالأمر flutter run. للمتصفح استخدمي الأمر ده.

```powershell
flutter run -d chrome --web-port=7357
```

اختاري Continue with Google (demo) أو استخدمي بيانات تجريبية. افتحي الاختيار فوق البرطمان، اختاري Sweet واضغطي Shake the Jar. أول تحميل للوصفات محتاج إنترنت. افتحي View Recipe عشان تبدأي الطبخ أو تضيفي الوجبة للجدول.

## Project guide

- [شرح بالمصري وسيناريو للمناقشة](docs/ARABIC_EXPLANATION.md)
- [Feature guide](docs/NEW_FEATURES.md) and [team guide](TEAM_GUIDE.md)
- [Recipe providers](docs/API_INTEGRATION.md) and [Hive storage](docs/HIVE_DATABASE.md)
- [Windows setup and troubleshooting](docs/LOW_SPEC_SETUP.md)
- [Verification and limitations](docs/TEST_REPORT.md) and [sources](SOURCES.md)

Built with Flutter 3.44.9 and Dart 3.12.2. The app uses Material, Navigator, setState, ValueListenableBuilder, http, Hive and sensors_plus. No Firebase or account server. Demo login stores one local profile. Use fictional details. Other people using the same installation can see the saved data after logging in.

```powershell
flutter analyze
flutter test
flutter build apk --debug
```
