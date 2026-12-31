import 'dart:io';
import 'dart:ui' as ui;

import 'package:example/app/showcase_app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Loads the fonts in ../test/fonts, so images do not depend on the machine.
Future<void> loadScreenshotFonts() async {
  final files = [
    for (final file in Directory('../test/fonts').listSync())
      if (RegExp(r'\.(ttf|otf)$').hasMatch(file.path)) file as File,
  ];
  for (final (family, prefix) in [
    ('Roboto', 'Roboto'),
    ('monospace', 'Roboto'),
    ('NotoSansKhmer', 'NotoSansKhmer'),
    ('MaterialIcons', 'MaterialIcons'),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      if (file.uri.pathSegments.last.startsWith(prefix)) {
        loader.addFont(
          Future.value(ByteData.sublistView(file.readAsBytesSync())),
        );
      }
    }
    await loader.load();
  }
}

/// Opens [path] of the real example app.
Future<void> openForScreenshot(
  WidgetTester tester,
  String path, {
  Size size = const Size(390, 844),
  double pixelRatio = 2,
  Brightness brightness = Brightness.light,
}) async {
  debugDisableShadows = false;
  tester.view
    ..devicePixelRatio = pixelRatio
    ..physicalSize = size * pixelRatio;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    ShowcaseApp(key: UniqueKey(), initialLocation: path, fontFamily: 'Roboto'),
  );
  await settleFrames(tester);
}

Future<void> settleFrames(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 80));
  }
}

/// Writes what [finder] shows to [path].
Future<void> savePng(WidgetTester tester, String path, [Finder? finder]) async {
  await tester.runAsync(() async {
    final image = await captureImage(
      tester.element(finder ?? find.byType(ShowcaseApp)),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
    image.dispose();
  });
}

/// Ends the test without pending timers.
Future<void> finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
  debugDisableShadows = true;
}
