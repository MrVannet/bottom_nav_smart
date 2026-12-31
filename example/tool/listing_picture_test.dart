// Renders ../screenshots/liquid_glass.png, the small square picture in the
// search results of pub.dev. Impeller is needed for the lens.
// Run: flutter test --enable-impeller tool/listing_picture_test.dart
import 'package:example/widgets/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import 'screenshot_support.dart';

const _items = [
  SmartNavItem(id: 'home', icon: Icons.home_rounded, label: 'Home'),
  SmartNavItem(
    id: 'cart',
    icon: Icons.shopping_cart_rounded,
    label: 'Cart',
    badge: SmartBadgeConfig.text('3'),
  ),
  SmartNavItem(id: 'profile', icon: Icons.person_rounded, label: 'Profile'),
];

Widget _half(Brightness brightness) => Theme(
  data: ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4F46E5),
      brightness: brightness,
    ),
    fontFamily: 'Roboto',
  ),
  child: const Expanded(
    child: Stack(
      alignment: Alignment.center,
      children: [
        ArtBackground(),
        SmartBottomNavigationBar(
          items: _items,
          style: SmartNavStyle.liquidGlass,
          safeArea: false,
        ),
      ],
    ),
  ),
);

void main() {
  setUpAll(loadScreenshotFonts);

  testWidgets('listing picture', (tester) async {
    debugDisableShadows = false;
    tester.view
      ..devicePixelRatio = 4
      ..physicalSize = const Size.square(960);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Material(
          child: Column(
            children: [_half(Brightness.light), _half(Brightness.dark)],
          ),
        ),
      ),
    );
    // The lens loads its shader.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await settleFrames(tester);
    // Two fingers hold the lens over the middle item.
    final fingers = <TestGesture>[];
    for (var i = 0; i < 2; i++) {
      final from = tester.getCenter(find.byIcon(Icons.home_rounded).at(i));
      final to = tester.getCenter(
        find.byIcon(Icons.shopping_cart_rounded).at(i),
      );
      final finger = await tester.startGesture(from, pointer: 10 + i);
      for (var step = 1; step <= 10; step++) {
        await finger.moveTo(Offset.lerp(from, to, step / 10)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      fingers.add(finger);
    }
    await settleFrames(tester);
    await savePng(
      tester,
      '../screenshots/liquid_glass.png',
      find.byType(MaterialApp),
    );
    for (final finger in fingers) {
      await finger.up();
    }
    await finish(tester);
  });
}
