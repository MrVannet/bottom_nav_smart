// Renders the frames of the GIFs in ../screenshots from the example app.
// Run: flutter test --enable-impeller tool/gif_frames_test.dart
// Impeller is needed for the lens of the Liquid Glass style.
// Then, on macOS: sh tool/make_gifs.sh
import 'dart:io';

import 'package:example/app/samples.dart';
import 'package:example/widgets/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import 'screenshot_support.dart';

const _root = 'build/gif_frames';

void main() {
  setUpAll(loadScreenshotFonts);

  Future<void> record(
    WidgetTester tester,
    String name,
    Widget bar,
    SmartNavController controller, {
    void Function(int step)? onStep,
  }) async {
    final folder = Directory('$_root/$name');
    if (folder.existsSync()) folder.deleteSync(recursive: true);
    debugDisableShadows = false;
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 130);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF4F46E5),
          fontFamily: 'Roboto',
        ),
        home: Scaffold(
          extendBody: true,
          body: const ArtBackground(),
          bottomNavigationBar: bar,
        ),
      ),
    );
    await settleFrames(tester);
    var frame = 0;
    for (final (step, index) in [2, 4, 1, 0].indexed) {
      onStep == null ? controller.selectIndex(index) : onStep(step);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        final file = '${'${frame++}'.padLeft(4, '0')}.png';
        await savePng(tester, '${folder.path}/$file', find.byType(MaterialApp));
      }
    }
    await finish(tester);
  }

  for (final style in SmartNavStyle.values) {
    testWidgets('style ${style.name}', (tester) async {
      final controller = SmartNavController();
      addTearDown(controller.dispose);
      await record(
        tester,
        'styles/${style.name}',
        StyleBar(style: style, controller: controller),
        controller,
        onStep: style == SmartNavStyle.dynamicIsland
            ? (step) => switch (step) {
                0 => controller.collapse(),
                1 => controller.expand(),
                2 => controller.selectItem('inbox'),
                _ => controller.selectItem('home'),
              }
            : null,
      );
    });
  }

  for (final animation in SmartNavAnimation.values) {
    if (animation == SmartNavAnimation.none) continue;
    testWidgets('animation ${animation.name}', (tester) async {
      final controller = SmartNavController();
      addTearDown(controller.dispose);
      await record(
        tester,
        'animations/${animation.name}',
        SmartBottomNavigationBar(
          items: sampleItems,
          controller: controller,
          style: SmartNavStyle.floating,
          animation: animation,
        ),
        controller,
      );
    });
  }
}
