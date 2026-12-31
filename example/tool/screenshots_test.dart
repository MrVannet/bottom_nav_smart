// Renders the pictures in ../screenshots from the example app.
// Run: flutter test tool/screenshots_test.dart
import 'package:example/widgets/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import 'screenshot_support.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  for (final (name, path, size, brightness) in [
    ('home', '/', const Size(390, 844), Brightness.light),
    ('home_dark', '/', const Size(390, 844), Brightness.dark),
    ('glass', '/glass', const Size(390, 844), Brightness.light),
    ('motion', '/motion', const Size(390, 844), Brightness.dark),
    ('playground', '/demo/playground', const Size(390, 844), Brightness.light),
    ('items', '/demo/items', const Size(390, 844), Brightness.light),
    ('tablet', '/styles', const Size(900, 700), Brightness.light),
    ('desktop', '/', const Size(1280, 800), Brightness.light),
  ]) {
    testWidgets(name, (tester) async {
      await openForScreenshot(
        tester,
        path,
        size: size,
        brightness: brightness,
        pixelRatio: size.width > 500 ? 1.5 : 2,
      );
      await savePng(tester, '../screenshots/$name.png');
      await finish(tester);
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('styles ${brightness.name}', (tester) async {
      await openForScreenshot(
        tester,
        '/styles',
        size: const Size(438, 4200),
        brightness: brightness,
      );
      for (final (i, style) in SmartNavStyle.values.indexed) {
        final stage = find.byType(PreviewStage).at(i);
        await tester.tap(
          find
              .descendant(
                of: stage,
                matching: find.byIcon(Icons.mail_outline_rounded),
              )
              .first,
        );
        await settleFrames(tester);
        final dark = brightness == Brightness.dark ? '_dark' : '';
        await savePng(
          tester,
          '../screenshots/styles/${style.name}$dark.png',
          stage,
        );
      }
      await finish(tester);
    });
  }
}
