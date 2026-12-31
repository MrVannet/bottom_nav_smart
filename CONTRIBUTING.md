# Contributing

## Set up

```bash
flutter pub get
cd example && flutter pub get
```

Use Flutter 3.47.5. Golden images differ slightly between Flutter versions.

## Before you propose a change

```bash
dart format .
flutter analyze
flutter test
cd example
flutter analyze
flutter test
flutter test tool/check_docs_test.dart
```

- Add a test for new behaviour, and one that fails without the fix for a bug.
- Document every public member.
- If a visual change is intended, run
  `flutter test test/golden --update-goldens` on macOS and look at each changed
  image.
- To renew the pictures of the README, run in `example/`:
  `flutter test tool/screenshots_test.dart`,
  `flutter test tool/gif_frames_test.dart` and, on macOS,
  `sh tool/make_gifs.sh`.
- Do not run `flutter test` in `example/` while an app build runs there. It
  rewrites the list of plugins, and the build can fail.

## Add a style

1. Add a value to `SmartNavStyle`.
2. Write a `SmartNavStyleDelegate` in its own folder in `lib/src/styles/`, and
   return it in `delegateFor`.
3. The golden, layout, tap target and contrast tests include it by themselves.

## Decisions to keep

- The package depends on Flutter and `material_ui` only.
- The selection has one owner. See `SmartNavWidget`.
- Do not describe the glass as Apple's native material.
- Performance numbers in the docs are measured, with the device named.
