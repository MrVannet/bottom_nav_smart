@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../helpers.dart';

const _glass = SmartGlassConfig(quality: SmartGlassQuality.medium);

Widget _bar(
  SmartNavStyle style, {
  int index = 2,
  List<SmartNavItem> list = items,
  SmartNavConfig config = still,
}) => SmartBottomNavigationBar(
  items: list,
  currentIndex: index,
  style: style,
  config: config,
  glassConfig: _glass,
  centerAction: style == SmartNavStyle.notched
      ? SmartNavAction(label: 'Add', icon: Icons.add, onPressed: () {})
      : null,
);

void main() {
  setUp(() => debugDisableShadows = false);
  tearDown(() => debugDisableShadows = true);

  Future<void> check(
    WidgetTester tester,
    String name,
    Widget widget, {
    Size size = const Size(390, 150),
  }) async {
    tester.useSize(size);
    await tester.pumpWidget(widget);
    await tester.settle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('images/$name.png'),
    );
    debugDisableShadows = true;
  }

  for (final style in SmartNavStyle.values) {
    for (final brightness in Brightness.values) {
      testWidgets('${style.name} ${brightness.name}', (tester) async {
        await check(
          tester,
          '${style.name}_${brightness.name}',
          app(
            _bar(style, index: style == SmartNavStyle.ecommerce ? 1 : 2),
            theme: appTheme(brightness),
          ),
        );
      });
    }
  }

  testWidgets('island closed', (tester) async {
    final controller = SmartNavController(
      initialIndex: 2,
      initiallyExpanded: false,
    );
    addTearDown(controller.dispose);
    await check(
      tester,
      'dynamicIsland_closed',
      app(
        SmartBottomNavigationBar(
          items: items,
          controller: controller,
          style: SmartNavStyle.dynamicIsland,
        ),
      ),
    );
  });

  testWidgets('island with actions', (tester) async {
    await check(
      tester,
      'dynamicIsland_actions',
      app(
        _bar(
          SmartNavStyle.dynamicIsland,
          config: SmartNavConfig(
            island: SmartIslandConfig(
              actionsFor: (id) => [
                SmartNavAction(
                  label: 'Checkout',
                  icon: Icons.credit_card,
                  onPressed: () {},
                ),
                SmartNavAction(
                  label: 'Share',
                  icon: Icons.ios_share,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
      size: const Size(390, 200),
    );
  });

  for (final style in [
    SmartNavStyle.liquidGlass,
    SmartNavStyle.pill,
    SmartNavStyle.material3,
    SmartNavStyle.curved,
  ]) {
    testWidgets('khmer ${style.name}', (tester) async {
      await check(
        tester,
        'khmer_${style.name}',
        app(_bar(style, list: khmerItems)),
        size: const Size(360, 150),
      );
    });
  }

  testWidgets('right to left', (tester) async {
    await check(
      tester,
      'rtl_pill',
      app(_bar(SmartNavStyle.pill, index: 0), direction: TextDirection.rtl),
    );
  });

  testWidgets('high contrast', (tester) async {
    await check(
      tester,
      'high_contrast_glass',
      app(
        _bar(SmartNavStyle.liquidGlass),
        media: (data) => data.copyWith(highContrast: true),
      ),
    );
  });

  testWidgets('glass without blur', (tester) async {
    await check(
      tester,
      'glass_low',
      app(
        const SmartBottomNavigationBar(
          items: items,
          currentIndex: 2,
          glassConfig: SmartGlassConfig(quality: SmartGlassQuality.low),
        ),
      ),
    );
  });

  testWidgets('badges', (tester) async {
    await check(
      tester,
      'badges',
      app(
        _bar(
          SmartNavStyle.floating,
          index: 0,
          list: const [
            SmartNavItem(
              id: 'a',
              icon: Icons.chat_bubble_outline,
              label: 'Count',
              badgeCount: 120,
            ),
            SmartNavItem(
              id: 'b',
              icon: Icons.sell_outlined,
              label: 'Text',
              badge: SmartBadgeConfig.text('New'),
            ),
            SmartNavItem(
              id: 'c',
              icon: Icons.person_outline,
              label: 'Icon',
              badge: SmartBadgeConfig.icon(Icons.check),
            ),
            SmartNavItem(
              id: 'd',
              icon: Icons.download_outlined,
              label: 'Progress',
              badge: SmartBadgeConfig.progress(0.65),
            ),
            SmartNavItem(
              id: 'e',
              icon: Icons.star_border,
              label: 'Custom',
              badge: SmartBadgeConfig.custom(
                child: Icon(Icons.bolt, size: 14, color: Colors.orange),
              ),
            ),
          ],
        ),
      ),
    );
  });

  for (final extended in [false, true]) {
    testWidgets('rail extended=$extended', (tester) async {
      await check(
        tester,
        extended ? 'rail_extended' : 'rail',
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: appTheme(),
          home: Row(
            children: [
              SmartNavigationRail(
                items: items,
                currentIndex: 2,
                style: extended
                    ? SmartNavStyle.floating
                    : SmartNavStyle.material3,
                extended: extended,
              ),
              const Expanded(child: ColourfulPage()),
            ],
          ),
        ),
        size: const Size(400, 420),
      );
    });
  }
}
