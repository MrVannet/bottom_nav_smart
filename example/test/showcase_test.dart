import 'package:example/app/samples.dart';
import 'package:example/app/showcase_app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';
import 'package:smart_bottom_nav/src/widgets/smart_navigation_item.dart';

extension on WidgetTester {
  Future<void> settle() async {
    await pump();
    for (var i = 0; i < 20; i++) {
      await pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> open(
    String path, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearAllTestValues);
    await pumpWidget(ShowcaseApp(key: UniqueKey(), initialLocation: path));
    await settle();
  }

  SmartNavController get controller => widget<SmartBottomNavigationBar>(
    find.byType(SmartBottomNavigationBar).last,
  ).controller!;
}

const _pages = [
  '/',
  '/styles',
  '/motion',
  '/glass',
  '/demo/playground',
  '/demo/items',
  '/demo/scroll',
  '/demo/controller',
  '/demo/responsive',
  '/demo/router',
  '/demo/bloc',
];

void main() {
  for (final (place, goal) in [(0.45, 0), (0.55, 1), (1.45, 1), (2.6, 3)]) {
    testWidgets('lifting a finger at $place of the main bar lands on $goal', (
      tester,
    ) async {
      await tester.open('/');
      final bar = find.byType(SmartBottomNavigationBar).last;
      Finder label(String text) =>
          find.descendant(of: bar, matching: find.text(text));
      final start = tester.getCenter(label('Home'));
      final width = tester.getCenter(label('Styles')).dx - start.dx;
      final finger = await tester.startGesture(start);
      for (var i = 1; i <= 15; i++) {
        await finger.moveTo(start + Offset(width * place * i / 15, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 500));
      await finger.up();
      await tester.settle();
      final item = tester.widget<SmartNavigationItem>(
        find
            .descendant(of: bar, matching: find.byType(SmartNavigationItem))
            .first,
      );
      final animator = item.details.animator;
      expect(animator.position.value, closeTo(goal, 0.001));
      expect(animator.grip.value, 0);
    });
  }

  for (final path in _pages) {
    testWidgets('$path fits every window and text size', (tester) async {
      for (final (size, scale) in [
        (const Size(360, 700), 1.0),
        (const Size(360, 700), 1.6),
        (const Size(820, 1100), 1.0),
        (const Size(1400, 900), 1.0),
      ]) {
        await tester.open(path, size: size, textScale: scale);
        expect(tester.takeException(), isNull, reason: '$size $scale');
      }
    });
  }

  testWidgets('every style has a working demo', (tester) async {
    for (final style in SmartNavStyle.values) {
      await tester.open('/styles/${style.name}');
      expect(find.text(describe(style).$1), findsOneWidget);
      tester.controller.selectItem('profile');
      await tester.settle();
      expect(find.text('Profile'), findsWidgets);
      expect(tester.takeException(), isNull, reason: '$style');
    }
  });

  testWidgets('tabs change the page and keep their state', (tester) async {
    await tester.open('/');
    await tester.tap(find.text('Motion'));
    await tester.settle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -200));
    await tester.settle();
    await tester.tap(find.text('rotate'));
    await tester.tap(find.text('Glass'));
    await tester.settle();
    expect(find.text('Quality'), findsWidgets);
    await tester.tap(find.text('Motion'));
    await tester.settle();
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'rotate'))
          .selected,
      isTrue,
    );
  });

  testWidgets('dark mode and colour', (tester) async {
    await tester.open('/', size: const Size(390, 1500));
    await tester.tap(find.text('Dark'));
    await tester.tap(find.byTooltip('Rose'));
    await tester.settle();
    final theme = Theme.of(tester.element(find.text('Appearance')));
    expect(theme.brightness, Brightness.dark);
    expect(HSLColor.fromColor(theme.colorScheme.primary).hue, isNot(243));
  });

  testWidgets('code can be copied', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tester.open('/demo/controller', size: const Size(390, 1400));
    await tester.tap(find.byTooltip('Copy code'));
    await tester.settle();
    expect(copied, contains('SmartNavController'));
    expect(find.text('Code copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('items can be added, hidden, renamed and removed', (
    tester,
  ) async {
    await tester.open('/demo/items', size: const Size(500, 1400));
    await tester.tap(find.text('Add item'));
    await tester.tap(find.byTooltip('Hide Explore'));
    await tester.tap(find.byTooltip('Remove Inbox'));
    await tester.tap(find.byTooltip('Add one to the badge of Cart'));
    await tester.settle();
    final items = tester.controller.items;
    expect(items.map((i) => i.id), [
      'home',
      'explore',
      'cart',
      'profile',
      'new1',
    ]);
    expect(items[1].visible, isFalse);
    expect(items[2].effectiveBadge.count, 4);

    await tester.tap(find.byTooltip('Rename Home'));
    await tester.settle();
    await tester.enterText(find.byType(TextField), 'ទំព័រដើម');
    await tester.tap(find.text('Rename'));
    await tester.settle();
    expect(find.text('ទំព័រដើម'), findsWidgets);

    await tester.tap(find.byTooltip('Badge of Profile'));
    await tester.settle();
    await tester.tap(find.text('progress'));
    await tester.settle();
    expect(tester.controller.items[3].badge!.type, SmartBadgeType.progress);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the bar hides while scrolling, unless switched off', (
    tester,
  ) async {
    await tester.open('/demo/scroll');
    double height() =>
        tester.getSize(find.byType(SmartBottomNavigationBar).last).height;
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.settle();
    expect(height(), 0);
    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.settle();
    expect(height(), greaterThan(40));
    await tester.tap(find.byType(Switch));
    await tester.settle();
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.settle();
    expect(height(), greaterThan(40));
  });

  testWidgets('cubit and bloc drive the bar', (tester) async {
    await tester.open('/demo/bloc', size: const Size(500, 900));
    await tester.tap(find.text('Add product'));
    await tester.tap(find.text('Add product'));
    await tester.settle();
    expect(find.text('2 products in the cart'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.text('Inbox'));
    await tester.settle();
    expect(find.text('Tab: inbox'), findsOneWidget);
    await tester.tap(find.text('Clear cart'));
    await tester.settle();
    expect(find.text('2'), findsNothing);
  });

  testWidgets('responsive preview changes the layout', (tester) async {
    await tester.open('/demo/responsive', size: const Size(500, 1200));
    for (final (window, rails) in [('Tablet', 1), ('Phone', 0)]) {
      await tester.tap(find.text(window));
      await tester.settle();
      expect(find.byType(SmartNavigationRail), findsNWidgets(rails));
    }
  });
}
