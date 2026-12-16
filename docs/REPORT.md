# YumJar 1.0 development report

Historical notes. See the [1.1 verification report](TEST_REPORT.md) for the current version.

## Scope

New local Git project on main with origin https://github.com/nourannasser2210/YumJar.git. The GitHub connector reported a private repository of size zero. A direct network clone failed at DNS resolution. No commit, push or remote change was made. Check the remote for new work before publishing. Do not add this folder from the parent uni repository.

Created Android, web and iOS scaffolding, 27 Dart files under lib, tests, team documentation and assets. Replaced Flutter starter files and adjusted the Android manifest, Gradle memory limits, iOS display name and motion description, web metadata, pubspec and lockfile. Supplied artwork and handoff files are unchanged. See [commit order](../TEAM_GUIDE.md) and [run instructions](LOW_SPEC_SETUP.md).

## Hive diagnosis

There was no prior YumJar pubspec, lockfile, database initialization, runtime log or Flutter source in the supplied folder. The historical Hive fault cannot be identified. Cached hive 2.2.3 and hive_flutter 1.1.0 resolved with Dart 3.12.2. The actual setup problems observed were a stale JAVA_HOME, unavailable Android command-line tools, SDK write restrictions here and blocked package downloads. None proves a Hive version conflict.

New startup waits for bindings, Hive.initFlutter and four boxes. Recipes are stored as primitive maps. Disk tests closed and reopened the boxes twice to check profile persistence, editing, favorites, removal, cache, deduplication and malformed records. No existing user database was opened or erased. Device storage paths and browser persistence still require runtime checks.

## Verification

- Flutter 3.44.9 and Dart 3.12.2, Android SDK 36, Gradle 9.1.0, AGP 9.0.1 and a temporary JDK 25 session. The Android project compiles Java and Kotlin to version 17.
- flutter pub get --offline succeeded with cached packages and official sensors_plus 7.1.1 and sensors_plus_platform_interface 2.0.2 source files retrieved from GitHub into a temporary cache. http 1.6.0 supplies the client. Run normal flutter pub get online for standard package archives and checksums. No path overrides are committed.
- dart format completed. flutter analyze --no-pub reported no issues. flutter test --no-pub passed all eight tests. Widget tests use Hive memory boxes and mocked HTTP. A separate test uses real temporary files.
- The preview images below were rendered from Flutter widgets at a 375 by 760 logical viewport. Tests covered a 320 by 568 viewport, keyboard insets, validation, navigation, duplicate taps, offline fallback, retry, recipe checklist and profile changes.
- The public DummyJSON endpoint returned recipe JSON in a separate web check. Local DNS blocked requests from this build environment. Real in-app HTTP, remote images, motion and haptics were not exercised on hardware. No Android device appeared in flutter devices. iOS was not built on Windows.
- Android verification used an isolated debug signing key, cached Kotlin plugin 2.2.20 for the sensor dependency and ARM native libraries from the same local Flutter engine revision. These are test-environment accommodations only. The standard multi-project flutter build apk --debug task could not download additional annotation tooling from Google Maven.

![Login widget](login.png) ![Home widget](home.png)


## Final builds

- Android app-only offline Gradle build succeeded with gradlew.bat :app:assembleDebug --offline and the temporary dependencies above. apksigner verified the debug APK with v2 signing. aapt confirmed YumJar 1.0.0, INTERNET permission, minSdk 24, targetSdk 36 and arm64-v8a, armeabi-v7a and x86_64. This package is for testing. A future locally signed build may use a different key. Use the same signing key to update in place and preserve local data.
- flutter build web --no-pub --no-wasm-dry-run succeeded. Flutter warned about unused Cupertino icon font references. The UI uses Material icons and the bundled Poppins and Fredoka files. The preview check confirmed the Material icons render.
- To reproduce on a connected computer, run flutter pub get first, then flutter run as described in LOW_SPEC_SETUP.md. The temporary cache, local signing key, machine paths and build products are excluded from the source archive.
