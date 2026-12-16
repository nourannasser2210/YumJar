# YumJar 1.1 verification

Checks on December 16, 2026 used Flutter 3.44.9 and Dart 3.12.2.

| Check | Outcome |
|---|---|
| flutter analyze --no-pub | No issues found. |
| flutter test --no-pub | 25 passed, including the 8 original tests. |
| Gradle :app:assembleDebug --offline | Build succeeded. Gradle reported deprecations for a future upgrade. |
| aapt dump badging | com.yumjar.yumjar 1.1.0 (2), min SDK 24, target 36, INTERNET, arm64-v8a, armeabi-v7a and x86_64. |
| apksigner verify | v2 verified. Certificate matches the previous YumJar-debug.apk artifact. A different local debug build may use another key. |
| flutter build web --no-pub --no-wasm-dry-run | Build succeeded with a Cupertino font warning. App icons use Material. |

## What was exercised

Mock HTTP responses, provider failures, detail lookup, category and filter rules, stale responses, old favorite keys, local database reopening, week rollover, theme changes, timer resume and screen interactions. Widget previews in screenshots use sample data and a local image placeholder. Test stores are separate from personal data.

## What still needs a device

No emulator, physical phone or iOS run was performed. Local DNS blocked direct calls to both recipe hosts. Test live results, photos, motion sensitivity and an in-place upgrade on a connected Android device. Check that rotating or backgrounding does not cause repeated selections. The countdown signals inside the app and does not schedule OS notifications.

## Build notes

The restricted Windows environment used temporary writable Flutter, Pub, Android and Gradle caches, a JDK 25 session, cached matching engine artifacts and a Gradle initialization override for the sensor plugin. The temporary settings, signing key and machine paths are excluded from the source archive. For a regular connected environment start with flutter pub get. See the [setup guide](LOW_SPEC_SETUP.md) and [earlier build notes](REPORT.md). The Android package is a debug build for testing.
