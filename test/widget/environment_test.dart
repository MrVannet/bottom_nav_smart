import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';
import 'package:smart_bottom_nav/src/styles/smart_nav_styles.dart';

import '../helpers.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance() + 0.05, b.computeLuminance() + 0.05);
  return x > y ? x / y : y / x;
}

void main() {
  group('scrolling', () {
    late ScrollController scroll;
    late SmartNavController nav;

    Widget page({
      SmartNavScrollBehavior behavior = const SmartNavScrollBehavior(),
      bool accessible = false,
    }) => app(
      SmartBottomNavigationBar(
        items: items,
        controller: nav,
        scrollController: scroll,
        scrollBehavior: behavior,
      ),
      body: ListView.builder(
        controller: scroll,
        itemCount: 60,
        itemBuilder: (context, i) =>
            SizedBox(height: 60, child: Text('Row $i')),
      ),
      media: (data) => data.copyWith(accessibleNavigation: accessible),
    );

    setUp(() {
      scroll = ScrollController();
      nav = SmartNavController();
      addTearDown(scroll.dispose);
      addTearDown(nav.dispose);
    });

    Future<void> drag(WidgetTester tester, double dy) async {
      await tester.drag(find.byType(ListView), Offset(0, dy));
      await tester.settle();
    }

    testWidgets('hides on the way down and shows on the way up', (
      tester,
    ) async {
      await tester.pumpWidget(page());
      final bar = find.byType(SmartBottomNavigationBar);
      expect(tester.getSize(bar).height, greaterThan(50));
      await drag(tester, -300);
      expect(nav.isVisible, isFalse);
      expect(tester.getSize(bar).height, 0);
      await drag(tester, 100);
      expect(nav.isVisible, isTrue);
      expect(tester.getSize(bar).height, greaterThan(50));
    });

    testWidgets('ignores movement below the threshold', (tester) async {
      await tester.pumpWidget(
        page(behavior: const SmartNavScrollBehavior(threshold: 500)),
      );
      await drag(tester, -300);
      expect(nav.isVisible, isTrue);
    });

    testWidgets('stays when it must not hide', (tester) async {
      await tester.pumpWidget(page(accessible: true));
      await drag(tester, -300);
      expect(nav.isVisible, isTrue);
      await tester.pumpWidget(
        page(behavior: const SmartNavScrollBehavior(canHide: false)),
      );
      await drag(tester, -300);
      expect(nav.isVisible, isTrue);
    });

    testWidgets('ignores scrolling by the app', (tester) async {
      await tester.pumpWidget(page());
      scroll.jumpTo(800);
      await tester.settle();
      expect(nav.isVisible, isTrue);
    });

    testWidgets('does not flicker at the end of the page', (tester) async {
      await tester.pumpWidget(page());
      await tester.fling(find.byType(ListView), const Offset(0, -500), 9000);
      await tester.settle();
      await tester.settle();
      expect(scroll.offset, scroll.position.maxScrollExtent);
      expect(nav.isVisible, isFalse);
    });

    testWidgets('works with an observer and nested scroll views', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(items: items, controller: nav),
          body: SmartNavScrollObserver(
            controller: nav,
            child: ListView(
              children: [
                SizedBox(
                  height: 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: const [
                      SizedBox(width: 4000, child: Text('Wide')),
                    ],
                  ),
                ),
                const SizedBox(height: 4000, child: Text('Tall')),
              ],
            ),
          ),
        ),
      );
      await tester.dragFrom(const Offset(400, 50), const Offset(-300, 0));
      await tester.settle();
      expect(nav.isVisible, isTrue);
      await tester.dragFrom(const Offset(300, 400), const Offset(0, -200));
      await tester.settle();
      expect(nav.isVisible, isFalse);
      await tester.dragFrom(const Offset(300, 200), const Offset(0, 60));
      await tester.settle();
      expect(nav.isVisible, isTrue);
    });

    testWidgets('a hidden bar cannot be used, and show() brings it back', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(page());
      nav.hide();
      await tester.settle();
      expect(find.semantics.byLabel(RegExp('Home')), findsNothing);
      nav.show();
      await tester.settle();
      expect(find.semantics.byLabel(RegExp('Home')), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets('hides behind the keyboard', (tester) async {
    Widget build(SmartNavScrollBehavior behavior) => MediaQuery(
      data: const MediaQueryData(
        size: Size(400, 800),
        viewInsets: EdgeInsets.only(bottom: 300),
      ),
      child: MaterialApp(
        home: Align(
          alignment: Alignment.bottomCenter,
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(viewInsets: const EdgeInsets.only(bottom: 300)),
              child: SmartBottomNavigationBar(
                items: items,
                scrollBehavior: behavior,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(build(const SmartNavScrollBehavior()));
    await tester.settle();
    final bar = find.byType(SmartBottomNavigationBar);
    expect(tester.getSize(bar).height, 0);
    await tester.pumpWidget(
      build(const SmartNavScrollBehavior(hideWithKeyboard: false)),
    );
    await tester.settle();
    expect(tester.getSize(bar).height, greaterThan(50));
  });

  group('accessibility', () {
    testWidgets('describes items for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(
            currentIndex: 2,
            onTap: (_) {},
            items: [
              items[0].copyWith(semanticLabel: 'Start page'),
              items[1].copyWith(enabled: false),
              ...items.skip(2),
            ],
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Cart'))),
        matchesSemantics(
          label: 'Cart, 3\nTab 3 of 5',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Explore'))),
        matchesSemantics(
          label: 'Explore\nTab 2 of 5',
          isButton: true,
          hasSelectedState: true,
          hasEnabledState: true,
        ),
      );
      expect(find.bySemanticsLabel(RegExp('^Start page')), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('^Inbox, New messages')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('every style has large tap targets with a label', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      tester.useSize(const Size(360, 700));
      for (final style in SmartNavStyle.values) {
        await tester.pumpWidget(
          app(
            SmartBottomNavigationBar(
              items: items,
              currentIndex: 1,
              onTap: (_) {},
              style: style,
            ),
          ),
        );
        await tester.settle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      semantics.dispose();
    });

    test('colours of solid styles have enough contrast', () {
      for (final style in SmartNavStyle.values) {
        // Its background depends on the page.
        if (style == SmartNavStyle.liquidGlass) continue;
        for (final brightness in Brightness.values) {
          final delegate = delegateFor(style);
          final palette = delegate.palette(
            ColorScheme.fromSeed(
              seedColor: const Color(0xFF4F46E5),
              brightness: brightness,
            ),
          );
          final spec = delegate.spec(const SmartNavConfig());
          final back = palette.background;
          final reason = '$style $brightness';
          expect(
            _contrast(palette.inactive, back),
            greaterThan(4.5),
            reason: reason,
          );
          expect(
            _contrast(
              palette.onIndicator,
              Color.alphaBlend(palette.indicator, back),
            ),
            greaterThan(4.5),
            reason: reason,
          );
          if (!spec.labelOnIndicator) {
            expect(
              _contrast(palette.active, back),
              greaterThan(4.5),
              reason: reason,
            );
          }
        }
      }
    });

    test('the glass indicator can be seen on a white and a black page', () {
      const glass = SmartGlassConfig();
      for (final brightness in Brightness.values) {
        final palette = delegateFor(SmartNavStyle.liquidGlass).palette(
          ColorScheme.fromSeed(
            seedColor: const Color(0xFF4F46E5),
            brightness: brightness,
          ),
        );
        final page = brightness == Brightness.dark
            ? const Color(0xFF000000)
            : const Color(0xFFFFFFFF);
        final surface = Color.alphaBlend(
          palette.background.withValues(alpha: glass.effectiveOpacity),
          page,
        );
        final mark = Color.alphaBlend(palette.indicator, surface);
        expect(_contrast(mark, surface), greaterThan(1.12));
        expect(_contrast(palette.onIndicator, mark), greaterThan(4.5));
        expect(_contrast(palette.inactive, surface), greaterThan(4.5));
      }
    });

    testWidgets('announces selections made by the app only', (tester) async {
      final said = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler(
        SystemChannels.accessibility,
        (message) async {
          said.add(((message! as Map)['data'] as Map)['message']);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<Object?>(
              SystemChannels.accessibility,
              null,
            ),
      );
      final controller = SmartNavController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(items: items, controller: controller),
          media: (data) => data.copyWith(supportsAnnounce: true),
        ),
      );
      await tester.tap(find.text('Explore'));
      await tester.settle();
      expect(said.whereType<String>(), isEmpty);
      controller.selectItem('profile');
      await tester.settle();
      expect(said.whereType<String>(), ['Profile']);
    });

    for (final direction in TextDirection.values) {
      testWidgets('arrow keys move the focus, $direction', (tester) async {
        int? tapped;
        await tester.pumpWidget(
          app(
            SmartBottomNavigationBar(
              currentIndex: 0,
              onTap: (i) => tapped = i,
              items: [
                items[0],
                items[1].copyWith(enabled: false),
                ...items.skip(2),
              ],
            ),
            direction: direction,
          ),
        );
        final forward = direction == TextDirection.ltr
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
        final back = direction == TextDirection.ltr
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight;
        Future<void> press(LogicalKeyboardKey key) async {
          await tester.sendKeyEvent(key);
          await tester.pump();
        }

        Future<int?> enter() async {
          tapped = null;
          await press(LogicalKeyboardKey.enter);
          return tapped;
        }

        await press(LogicalKeyboardKey.tab);
        await press(LogicalKeyboardKey.home);
        expect(await enter(), 0);
        await press(forward);
        expect(await enter(), 2, reason: 'skips the disabled item');
        await press(back);
        await press(back);
        expect(await enter(), 4, reason: 'goes around');
        await press(LogicalKeyboardKey.home);
        await press(LogicalKeyboardKey.end);
        expect(await enter(), 4);
        await tester.settle();
      });
    }

    testWidgets('high contrast uses black and white', (tester) async {
      await tester.pumpWidget(
        app(
          const SmartBottomNavigationBar(items: items, currentIndex: 0),
          media: (data) => data.copyWith(highContrast: true),
        ),
      );
      final details = tester
          .widget<SmartIndicator>(find.byType(SmartIndicator))
          .details;
      expect(details.palette.background, const Color(0xFFFFFFFF));
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('themes', () {
    testWidgets('widget wins over the closest theme and the app', (
      tester,
    ) async {
      Color active() => tester
          .widget<SmartIndicator>(find.byType(SmartIndicator))
          .details
          .palette
          .active;
      Widget build(Widget bar) => app(
        bar,
        theme: appTheme().copyWith(
          extensions: const [
            SmartNavThemeData(
              activeColor: Colors.red,
              style: SmartNavStyle.pill,
            ),
          ],
        ),
      );
      await tester.pumpWidget(
        build(const SmartBottomNavigationBar(items: items)),
      );
      await tester.settle();
      expect(active(), Colors.red);
      expect(find.text('Explore'), findsNothing, reason: 'the pill style');
      await tester.pumpWidget(
        build(
          const SmartNavTheme(
            data: SmartNavThemeData(activeColor: Colors.green),
            child: SmartBottomNavigationBar(items: items),
          ),
        ),
      );
      expect(active(), Colors.green);
      await tester.pumpWidget(
        build(
          const SmartNavTheme(
            data: SmartNavThemeData(activeColor: Colors.green),
            child: SmartBottomNavigationBar(
              items: items,
              theme: SmartNavThemeData(activeColor: Colors.blue),
            ),
          ),
        ),
      );
      expect(active(), Colors.blue);
    });
  });

  group('glass', () {
    Widget glass(SmartGlassQuality quality) => app(
      SmartBottomNavigationBar(
        items: items,
        glassConfig: SmartGlassConfig(quality: quality),
      ),
    );

    testWidgets('low quality has no blur', (tester) async {
      await tester.pumpWidget(glass(SmartGlassQuality.medium));
      expect(find.byType(BackdropFilter), findsOneWidget);
      await tester.pumpWidget(glass(SmartGlassQuality.low));
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('high quality works with and without the shader', (
      tester,
    ) async {
      await tester.pumpWidget(glass(SmartGlassQuality.high));
      await tester.runAsync(SmartLiquidGlass.precache);
      await tester.settle();
      expect(tester.takeException(), isNull);
      expect(find.byType(BackdropFilter), findsOneWidget);
    });

    testWidgets('a slow device loses the blur', (tester) async {
      final monitor = SmartGlassQualityMonitor.instance;
      addTearDown(monitor.reset);
      await tester.pumpWidget(glass(SmartGlassQuality.auto));
      expect(find.byType(BackdropFilter), findsOneWidget);
      for (var i = 0; i < 120; i++) {
        monitor.addRasterTime(const Duration(milliseconds: 40));
      }
      await tester.pump();
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('can be used on its own', (tester) async {
      await tester.pumpWidget(
        app(const SizedBox(), body: const SmartLiquidGlass(child: Text('Hi'))),
      );
      expect(find.text('Hi'), findsOneWidget);
    });
  });

  group('rail and adaptive layout', () {
    testWidgets('the rail selects and moves the focus', (tester) async {
      for (final style in SmartNavStyle.values) {
        for (final extended in [false, true]) {
          await tester.pumpWidget(
            app(
              const SizedBox(),
              body: Row(
                children: [
                  SmartNavigationRail(
                    items: items,
                    style: style,
                    extended: extended,
                    floating: extended,
                    leading: const FlutterLogo(),
                    trailing: const Icon(Icons.settings),
                  ),
                ],
              ),
            ),
          );
          await tester.tap(find.byIcon(Icons.mail_outline_rounded));
          await tester.settle();
          expect(tester.takeException(), isNull, reason: '$style');
          final details = tester
              .widget<SmartIndicator>(find.byType(SmartIndicator))
              .details;
          expect(details.items[details.selectedIndex].id, 'inbox');
        }
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.settle();
      final details = tester
          .widget<SmartIndicator>(find.byType(SmartIndicator))
          .details;
      expect(details.selectedIndex, 1);
    });

    testWidgets('changes the layout and keeps selection and page', (
      tester,
    ) async {
      var presses = 0;
      final navigation = SmartAdaptiveNavigation(
        items: items,
        style: SmartNavStyle.material3,
        centerAction: SmartNavAction(
          label: 'Add',
          icon: Icons.add,
          onPressed: () => presses++,
        ),
        railLeading: const FlutterLogo(),
        body: const TextField(),
      );
      Future<void> resize(Size size) async {
        tester.useSize(size);
        await tester.pumpWidget(
          MaterialApp(theme: appTheme(), home: navigation),
        );
        await tester.settle();
        expect(tester.takeException(), isNull);
      }

      int selected() => tester
          .widget<SmartIndicator>(find.byType(SmartIndicator))
          .details
          .selectedIndex;

      await resize(const Size(390, 800));
      expect(find.byType(SmartBottomNavigationBar), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'draft');
      await tester.tap(find.text('Inbox'));
      await tester.settle();
      for (final (size, extended) in [
        (const Size(900, 1000), false),
        (const Size(1400, 900), true),
      ]) {
        await resize(size);
        final rail = tester.widget<SmartNavigationRail>(
          find.byType(SmartNavigationRail),
        );
        expect(rail.extended, extended);
        expect(selected(), 3);
        expect(find.text('draft'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.add));
      }
      expect(presses, 2);
      await resize(const Size(600, 900));
      expect(find.byType(SmartBottomNavigationBar), findsOneWidget);
      expect(selected(), 3);
    });

    testWidgets('takes a layout from the app', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SmartAdaptiveNavigation(
            items: items,
            currentIndex: 1,
            layoutFor: (context, size) => SmartNavLayoutType.extendedRail,
            body: const SizedBox(),
          ),
        ),
      );
      expect(find.byType(SmartNavigationRail), findsOneWidget);
    });
  });

  testWidgets('works without MaterialApp and without an overlay', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(size: Size(400, 800)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SmartBottomNavigationBar(
              items: items,
              style: SmartNavStyle.pill,
            ),
          ),
        ),
      ),
    );
    await tester.settle();
    expect(tester.takeException(), isNull);
  });
}
