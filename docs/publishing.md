# Publishing

Publishing is done by hand. CI only checks. A published version cannot be
deleted from pub.dev.

1. Merge everything to `main`, and wait until CI is green on all platforms.
2. Set the version in `pubspec.yaml` and describe it in `CHANGELOG.md`.
3. Check that the pictures in the README load. They are read from `main` on
   GitHub, so they must be pushed first.
4. Run the checks:

   ```bash
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   flutter test
   (cd example && flutter test && flutter test tool/check_docs_test.dart)
   dart pub publish --dry-run
   ```

   The dry run must report no warnings. It warns while files are not committed.
5. Look at the list of files in the dry run. Tests, tools and most pictures are
   left out by `.pubignore`.
6. Publish and tag:

   ```bash
   dart pub publish
   git tag v0.1.0
   git push origin v0.1.0
   ```
