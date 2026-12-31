import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';
import 'package:smart_bottom_nav/src/glass/glass_lens.dart';
import 'package:smart_bottom_nav/src/widgets/smart_navigation_item.dart';

import '../helpers.dart';

SmartNavAnimator _animatorOf(WidgetTester tester) =>
    tester.widget<SmartIndicator>(find.byType(SmartIndicator)).details.animator;

void main() {
  group('selection', () {
    testWidgets('controlled: reports taps and follows the app', (tester) async {
      await tester.pumpWidget(
        app(
          Host(
            build: (index, onTap) => SmartBottomNavigationBar(
              items: items,
              currentIndex: index,
              onTap: onTap,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Cart'));
      await tester.settle();
      final host = tester.state<HostState>(find.byType(Host));
      expect(host.index, 2);
      expect(_animatorOf(tester).position.value, 2);
      await tester.tap(find.text('Cart'));
      expect(host.taps, [2, 2], reason: 'a second tap can scroll to the top');
    });

    testWidgets('controlled: does not move when the app refuses', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(const SmartBottomNavigationBar(items: items, currentIndex: 0)),
      );
      await tester.tap(find.text('Cart'));
      await tester.settle();
      expect(_animatorOf(tester).position.value, 0);
    });

    testWidgets('uncontrolled: keeps its own selection', (tester) async {
      SmartNavItem? chosen;
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(
            items: items,
            onItemSelected: (item) => chosen = item,
          ),
        ),
      );
      await tester.tap(find.text('Inbox'));
      await tester.settle();
      expect(chosen!.id, 'inbox');
      expect(_animatorOf(tester).position.value, 3);
    });

    testWidgets('controller: taps and calls both work', (tester) async {
      final controller = SmartNavController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(SmartBottomNavigationBar(items: items, controller: controller)),
      );
      await tester.tap(find.text('Explore'));
      expect(controller.selectedId, 'explore');
      controller.selectItem('profile');
      await tester.settle();
      expect(_animatorOf(tester).position.value, 4);
    });

    test('needs a single owner', () {
      final controller = SmartNavController();
      addTearDown(controller.dispose);
      expect(
        () => SmartBottomNavigationBar(currentIndex: 0, controller: controller),
        throwsAssertionError,
      );
      expect(
        () => SmartBottomNavigationBar(currentIndex: 0, currentId: 'a'),
        throwsAssertionError,
      );
    });

    testWidgets('invalid positions mark nothing', (tester) async {
      for (final index in [-1, 5, 99]) {
        await tester.pumpWidget(
          app(SmartBottomNavigationBar(items: items, currentIndex: index)),
        );
        await tester.settle();
        expect(find.byType(SmartIndicator), findsNothing);
      }
      await tester.pumpWidget(
        app(const SmartBottomNavigationBar(items: items, currentId: 'cart')),
      );
      await tester.settle();
      expect(_animatorOf(tester).position.value, 2);
    });

    testWidgets('disabled items cannot be chosen', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(
            currentIndex: 0,
            onTap: (_) => taps++,
            items: [items[0], items[1].copyWith(enabled: false)],
          ),
        ),
      );
      await tester.tap(find.text('Explore'));
      expect(taps, 0);
    });

    testWidgets('positions count hidden items', (tester) async {
      int? tapped;
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(
            currentIndex: 0,
            onTap: (index) => tapped = index,
            items: [items[0], items[1].copyWith(visible: false), items[2]],
          ),
        ),
      );
      expect(find.text('Explore'), findsNothing);
      await tester.tap(find.text('Cart'));
      expect(tapped, 2);
    });

    testWidgets('long press replaces the tooltip', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(
            items: [
              items[0].copyWith(tooltip: 'Go home'),
              items[1].copyWith(tooltip: 'Find', onLongPress: () => pressed++),
            ],
          ),
        ),
      );
      await tester.longPress(find.text('Explore'));
      await tester.pump(const Duration(seconds: 1));
      expect(pressed, 1);
      expect(find.text('Find'), findsNothing);
      await tester.longPress(find.text('Home'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Go home'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('vibrates for a new item only', (tester) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(
        app(
          const SmartBottomNavigationBar(
            items: items,
            enableHapticFeedback: true,
          ),
        ),
      );
      int count() => calls.where((c) => c == 'HapticFeedback.vibrate').length;
      await tester.tap(find.text('Cart'));
      expect(count(), 1);
      await tester.settle();
      await tester.tap(find.text('Cart'));
      expect(count(), 1);
    });
  });

  group('changing items', () {
    testWidgets('adding, removing and moving keep the selected id', (
      tester,
    ) async {
      final controller = SmartNavController(initialIndex: 2, items: items);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(SmartBottomNavigationBar(controller: controller)),
      );
      controller.addItem(
        const SmartNavItem(id: 'new', icon: Icons.add, label: 'New'),
        index: 0,
      );
      await tester.settle();
      expect(find.text('New'), findsOneWidget);
      expect(_animatorOf(tester).position.value, 3);
      controller.moveItem(3, 0);
      await tester.settle();
      expect(_animatorOf(tester).position.value, 0);
      controller.removeItem('cart');
      await tester.settle();
      expect(controller.selectedId, 'new');
      expect(find.text('Cart'), findsNothing);
      controller.setItems(const []);
      await tester.settle();
      expect(find.byType(SmartIndicator), findsNothing);
      expect(tester.takeException(), isNull);
    });

    for (final interruption in SmartNavInterruption.values) {
      testWidgets('${interruption.name}: the item that takes the place of the '
          'removed one looks selected', (tester) async {
        final controller = SmartNavController(items: plain(4), initialIndex: 1);
        addTearDown(controller.dispose);
        SmartNavDetails? details;
        await tester.pumpWidget(
          app(
            SmartBottomNavigationBar(
              controller: controller,
              motion: SmartNavMotion(interruption: interruption),
              builders: SmartNavBuilders(
                item: (context, item) {
                  details = item.navigation;
                  return item.icon;
                },
              ),
            ),
          ),
        );
        // Once at rest, and once in the middle of a movement.
        controller.removeItem('i1');
        await tester.settle();
        expect(controller.selectedId, 'i2');
        expect(details!.animator.progress('i2').value, 1);

        controller.selectItem('i0');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        controller.removeItem('i0');
        await tester.settle();
        expect(controller.selectedId, 'i2');
        expect(details!.animator.progress('i2').value, 1);
        expect(details!.animator.progress('i3').value, 0);
        expect(details!.animator.position.value, closeTo(0, 0.01));
      });
    }

    testWidgets('items of the widget: tells listeners after the frame', (
      tester,
    ) async {
      final controller = SmartNavController(initialIndex: 1);
      addTearDown(controller.dispose);
      final seen = <String?>[];
      controller.addListener(() => seen.add(controller.selectedId));
      Widget build(List<SmartNavItem> list) =>
          app(SmartBottomNavigationBar(items: list, controller: controller));
      await tester.pumpWidget(build(items));
      expect(seen, isEmpty);
      await tester.pumpWidget(build([items[0], items[2]]));
      await tester.settle();
      expect(seen, ['cart']);
    });

    testWidgets('refuses items from two owners', (tester) async {
      final controller = SmartNavController(items: items);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(SmartBottomNavigationBar(items: items, controller: controller)),
      );
      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('labels, icons and badges update', (tester) async {
      final controller = SmartNavController(items: items);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(SmartBottomNavigationBar(controller: controller)),
      );
      controller
        ..updateItem('home', (i) => i.copyWith(label: 'Start'))
        ..updateItem('explore', (i) => i.copyWith(icon: Icons.map))
        ..updateBadge('cart', 150);
      await tester.settle();
      expect(find.text('Start'), findsOneWidget);
      expect(find.byIcon(Icons.map), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
    });

    testWidgets('the controller can be exchanged and outlive the bar', (
      tester,
    ) async {
      final a = SmartNavController(initialIndex: 1);
      final b = SmartNavController(initialIndex: 4);
      addTearDown(a.dispose);
      Widget build(SmartNavController? c) =>
          app(SmartBottomNavigationBar(items: items, controller: c));
      await tester.pumpWidget(build(a));
      await tester.pumpWidget(build(b));
      await tester.settle();
      expect(_animatorOf(tester).position.value, 4);
      a.selectIndex(0);
      await tester.settle();
      expect(_animatorOf(tester).position.value, 4);
      await tester.pumpWidget(build(null));
      await tester.settle();
      expect(_animatorOf(tester).position.value, 4);
      b.dispose();
      await tester.pumpWidget(const SizedBox());
      a.selectIndex(2);
      expect(tester.takeException(), isNull);
    });
  });

  group('animation', () {
    for (final animation in SmartNavAnimation.values) {
      testWidgets('$animation: rapid taps end on the last item', (
        tester,
      ) async {
        await tester.pumpWidget(
          app(
            Host(
              build: (index, onTap) => SmartBottomNavigationBar(
                items: items,
                currentIndex: index,
                onTap: onTap,
                style: SmartNavStyle.floating,
                animation: animation,
              ),
            ),
          ),
        );
        for (final i in [4, 1, 3, 0, 2]) {
          await tester.tap(find.byType(SmartNavigationItem).at(i));
          await tester.pump(const Duration(milliseconds: 40));
        }
        await tester.settle();
        final animator = _animatorOf(tester);
        expect(animator.position.value, closeTo(2, 0.01));
        for (final item in items) {
          expect(animator.progress(item.id).value, item.id == 'cart' ? 1 : 0);
        }
        expect(tester.takeException(), isNull);
      });
    }

    Future<SmartNavAnimator> interrupt(
      WidgetTester tester,
      SmartNavInterruption policy,
    ) async {
      Widget build(int index) => app(
        SmartBottomNavigationBar(
          items: items,
          currentIndex: index,
          animation: SmartNavAnimation.slide,
          motion: SmartNavMotion(interruption: policy, curve: Curves.linear),
        ),
      );
      await tester.pumpWidget(build(0));
      await tester.pumpWidget(build(4));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 210));
      await tester.pumpWidget(build(1));
      return _animatorOf(tester);
    }

    testWidgets('blend continues from the current place', (tester) async {
      final animator = await interrupt(tester, SmartNavInterruption.blend);
      expect(animator.from, closeTo(2, 0.1));
      await tester.settle();
      expect(animator.position.value, 1);
    });

    testWidgets('restart jumps to the end first', (tester) async {
      final animator = await interrupt(tester, SmartNavInterruption.restart);
      expect(animator.from, 4);
      await tester.settle();
      expect(animator.position.value, 1);
    });

    testWidgets('finish waits for the running animation', (tester) async {
      final animator = await interrupt(tester, SmartNavInterruption.finish);
      expect(animator.to, 4);
      await tester.settle();
      expect(animator.position.value, 1);
    });

    testWidgets('reduced motion jumps, unless told otherwise', (tester) async {
      Widget build(int index, {bool respect = true}) => app(
        SmartBottomNavigationBar(
          items: items,
          currentIndex: index,
          style: SmartNavStyle.neon,
          motion: SmartNavMotion(respectReducedMotion: respect),
        ),
        media: (data) => data.copyWith(disableAnimations: true),
      );
      await tester.pumpWidget(build(0));
      await tester.pumpWidget(build(3));
      expect(_animatorOf(tester).position.value, 3);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pumpWidget(build(0, respect: false));
      expect(_animatorOf(tester).position.value, 3);
      await tester.settle();
      expect(_animatorOf(tester).position.value, 0);
    });

    testWidgets('dragging selects the closest item', (tester) async {
      await tester.pumpWidget(
        app(
          Host(
            build: (index, onTap) => SmartBottomNavigationBar(
              items: items,
              currentIndex: index,
              onTap: onTap,
              animation: SmartNavAnimation.magnetic,
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Home')),
      );
      await gesture.moveTo(tester.getCenter(find.text('Explore')));
      await gesture.moveTo(tester.getCenter(find.text('Inbox')));
      await tester.pump();
      expect(_animatorOf(tester).isDragging, isTrue);
      await gesture.up();
      await tester.settle();
      expect(tester.state<HostState>(find.byType(Host)).index, 3);
      expect(_animatorOf(tester).position.value, closeTo(3, 0.01));
    });

    for (final style in SmartNavStyle.values) {
      final slides = style == SmartNavStyle.liquidGlass;
      testWidgets('${style.name}: sliding along the bar '
          '${slides ? 'selects' : 'does nothing'}', (tester) async {
        final host = GlobalKey<HostState>();
        await tester.pumpWidget(
          app(
            Host(
              key: host,
              build: (index, onTap) => SmartBottomNavigationBar(
                items: items,
                currentIndex: index,
                onTap: onTap,
                style: style,
                animation: SmartNavAnimation.liquid,
                config: still,
              ),
            ),
          ),
        );
        await tester.settle();
        final start = tester.getCenter(find.byIcon(Icons.home_rounded).last);
        final end = tester.getCenter(find.byIcon(Icons.mail_outline_rounded));
        final finger = await tester.startGesture(start);
        for (var i = 1; i <= 10; i++) {
          await finger.moveTo(Offset.lerp(start, end, i / 10)!);
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(host.currentState!.taps, isEmpty);
        await finger.up();
        await tester.settle();
        expect(host.currentState!.taps, slides ? [3] : isEmpty);
        expect(tester.takeException(), isNull);
      });
    }

    for (final reduced in [false, true]) {
      testWidgets(
        'glass: the lens ${reduced ? 'stays flat with reduced '
                  'motion' : 'swells, stretches and ticks'}',
        (tester) async {
          var ticks = 0;
          final messenger = tester.binding.defaultBinaryMessenger
            ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'HapticFeedback.vibrate') ticks++;
              return null;
            });
          addTearDown(
            () => messenger.setMockMethodCallHandler(
              SystemChannels.platform,
              null,
            ),
          );
          SmartNavDetails? details;
          await tester.pumpWidget(
            app(
              media: (data) => data.copyWith(disableAnimations: reduced),
              SmartBottomNavigationBar(
                items: items,
                style: SmartNavStyle.liquidGlass,
                enableHapticFeedback: true,
                builders: SmartNavBuilders(
                  item: (context, item) {
                    details = item.navigation;
                    return item.icon;
                  },
                ),
              ),
            ),
          );
          await tester.settle();
          final rest = details!.indicatorFrame!.rect;
          final start = tester.getCenter(find.byIcon(Icons.home_rounded));
          final end = tester.getCenter(
            find.byIcon(Icons.person_outline_rounded),
          );
          final finger = await tester.startGesture(start);
          for (var i = 1; i <= 24; i++) {
            await finger.moveTo(Offset.lerp(start, end, i / 24)!);
            await tester.pump(const Duration(milliseconds: 16));
          }
          final moving = details!.indicatorFrame!.rect;
          expect(ticks, 4);
          for (var i = 0; i < 20; i++) {
            await tester.pump(const Duration(milliseconds: 16));
          }
          final held = details!.indicatorFrame!.rect;
          if (reduced) {
            expect(moving.size, within(distance: 0.01, from: rest.size));
            expect(held.size, within(distance: 0.01, from: rest.size));
          } else {
            expect(moving.width, greaterThan(held.width));
            expect(moving.height, lessThan(held.height));
            expect(held.width, closeTo(rest.width * 1.34, 0.5));
          }
          await finger.up();
          await tester.settle();
          final end2 = details!.indicatorFrame!.rect;
          expect(end2.width, closeTo(rest.width, 0.01));
          expect(end2.height, closeTo(rest.height, 0.01));
          expect(ticks, 4, reason: 'Lifting the finger does not tick again');
        },
      );
    }

    for (final contrast in [false, true]) {
      testWidgets(
        'glass: a tap ${contrast ? 'shows no lens in high contrast' : 'lifts '
                  'the lens until it lands'}',
        (tester) async {
          SmartNavDetails? details;
          await tester.pumpWidget(
            app(
              media: (data) => data.copyWith(highContrast: contrast),
              SmartBottomNavigationBar(
                items: items,
                style: SmartNavStyle.liquidGlass,
                builders: SmartNavBuilders(
                  item: (context, item) {
                    details = item.navigation;
                    return item.icon;
                  },
                ),
              ),
            ),
          );
          await tester.settle();
          expect(details!.animator.grip.value, 0);
          await tester.tap(find.byIcon(Icons.person_outline_rounded));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          expect(details!.animator.grip.value, contrast ? 0 : greaterThan(0.3));
          expect(
            find.byType(SmartGlassLens),
            contrast ? findsNothing : findsOneWidget,
          );
          await tester.settle();
          expect(details!.animator.grip.value, 0);
          expect(details!.animator.position.value, items.length - 1);
        },
      );
    }

    for (final (place, goal, cancels) in [
      (0.4, 0, false),
      (0.6, 1, false),
      (2.45, 2, false),
      (2.55, 3, false),
      (2.55, 3, true),
    ]) {
      testWidgets('glass: lifting at $place moves the lens to $goal'
          '${cancels ? ', also when the system takes the touch' : ''}', (
        tester,
      ) async {
        await tester.pumpWidget(
          app(
            Host(
              build: (index, onTap) => SmartBottomNavigationBar(
                items: items,
                currentIndex: index,
                onTap: onTap,
                style: SmartNavStyle.liquidGlass,
              ),
            ),
          ),
        );
        await tester.settle();
        final animator = _animatorOf(tester);
        final start = tester.getCenter(find.byIcon(Icons.home_rounded));
        final next = tester.getCenter(find.byIcon(Icons.search_rounded));
        final finger = await tester.startGesture(start);
        for (var i = 1; i <= 12; i++) {
          await finger.moveTo(start + (next - start) * place * (i / 12));
          await tester.pump(const Duration(milliseconds: 16));
        }
        // The finger rests, and the lens stays with it.
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(animator.position.value, closeTo(place, 0.15));
        expect(animator.position.value, isNot(closeTo(goal, 0.1)));
        cancels ? await finger.cancel() : await finger.up();
        await tester.settle();
        expect(animator.position.value, closeTo(goal, 0.001));
        expect(animator.grip.value, 0);
        expect(animator.isDragging, isFalse);
        expect(tester.state<HostState>(find.byType(Host)).index, goal);
      });
    }

    testWidgets('glass: the indicator follows a finger evenly', (tester) async {
      SmartNavDetails? details;
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(
            items: items,
            style: SmartNavStyle.liquidGlass,
            builders: SmartNavBuilders(
              item: (context, item) {
                details = item.navigation;
                return item.icon;
              },
            ),
          ),
        ),
      );
      await tester.settle();
      double position() => details!.animator.position.value;
      final start = tester.getCenter(find.byIcon(Icons.home_rounded));
      final end = tester.getCenter(find.byIcon(Icons.person_outline_rounded));
      final finger = await tester.startGesture(start);
      // A phone with 120 Hz that reports the finger twice per frame.
      const frames = 60;
      final steps = <double>[];
      for (var i = 1; i <= frames; i++) {
        final before = position();
        await finger.moveTo(Offset.lerp(start, end, (i - 0.5) / frames)!);
        await finger.moveTo(Offset.lerp(start, end, i / frames)!);
        await tester.pump(const Duration(microseconds: 8333));
        steps.add(position() - before);
      }
      const even = 4 / frames;
      for (final step in steps.skip(25)) {
        expect(step, closeTo(even, even * 0.2));
      }
      expect(position(), greaterThan(3.6), reason: 'It stays at the finger');
      // Lifting the finger continues the movement without a stop or a jump.
      await finger.up();
      var before = position();
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(microseconds: 8333));
        expect((position() - before).abs(), lessThan(even * 2));
        before = position();
      }
      await tester.settle();
      expect(position(), closeTo(4, 0.001));
    });

    testWidgets('glass: sliding works right to left, skips disabled items and '
        'returns', (tester) async {
      final host = GlobalKey<HostState>();
      await tester.pumpWidget(
        app(
          direction: TextDirection.rtl,
          Host(
            key: host,
            list: const [],
            build: (index, onTap) => SmartBottomNavigationBar(
              items: [
                for (final item in items)
                  item.id == 'cart' ? item.copyWith(enabled: false) : item,
              ],
              currentIndex: index,
              onTap: onTap,
              style: SmartNavStyle.liquidGlass,
            ),
          ),
        ),
      );
      await tester.settle();
      Offset at(IconData icon) => tester.getCenter(find.byIcon(icon).last);
      final home = at(Icons.home_rounded);
      await tester.timedDragFrom(
        home,
        at(Icons.shopping_cart_outlined) - home,
        const Duration(milliseconds: 200),
      );
      await tester.settle();
      expect(host.currentState!.taps, isEmpty);
      await tester.timedDragFrom(
        home,
        at(Icons.person_outline_rounded) - home,
        const Duration(milliseconds: 200),
      );
      await tester.settle();
      expect(host.currentState!.taps, [4]);
    });

    testWidgets('the indicator follows the mouse and returns', (tester) async {
      await tester.pumpWidget(
        app(
          const SmartBottomNavigationBar(
            items: items,
            currentIndex: 0,
            animation: SmartNavAnimation.magnetic,
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Cart')));
      await tester.pump();
      expect(_animatorOf(tester).position.value, closeTo(2, 0.05));
      await mouse.moveTo(Offset.zero);
      await tester.settle();
      expect(_animatorOf(tester).position.value, closeTo(0, 0.01));
      await mouse.removePointer();
    });

    testWidgets('selecting does not rebuild the items', (tester) async {
      var builds = 0;
      final controller = SmartNavController();
      addTearDown(controller.dispose);
      final builders = SmartNavBuilders(
        item: (context, details) {
          builds++;
          return details.icon;
        },
      );
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(
            items: items,
            controller: controller,
            builders: builders,
          ),
        ),
      );
      builds = 0;
      controller.selectIndex(3);
      await tester.settle();
      expect(builds, lessThanOrEqualTo(items.length));
    });
  });

  group('colours while moving', () {
    testWidgets('an icon changes colour when the indicator is there', (
      tester,
    ) async {
      Widget build(int index) => app(
        SmartBottomNavigationBar(
          items: items,
          currentIndex: index,
          style: SmartNavStyle.curved,
          animation: SmartNavAnimation.slide,
          motion: const SmartNavMotion(curve: Curves.linear),
        ),
      );
      await tester.pumpWidget(build(0));
      await tester.settle();
      await tester.pumpWidget(build(4));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 210));
      final details = tester
          .widget<SmartIndicator>(find.byType(SmartIndicator))
          .details;
      expect(details.coverage(2), closeTo(1, 0.1));
      expect(details.coverage(4), 0);
      final context = tester.element(find.byIcon(Icons.person_outline_rounded));
      expect(IconTheme.of(context).color, details.palette.inactive);
      await tester.settle();
      expect(details.coverage(4), 1);
      expect(
        IconTheme.of(tester.element(find.byIcon(Icons.person_outline_rounded)))
            .color,
        details.palette.onIndicator,
      );
    });

    testWidgets('a label that opens stays centred', (tester) async {
      Widget build(int index) => app(
        SmartBottomNavigationBar(
          items: items,
          currentIndex: index,
          style: SmartNavStyle.floating,
          animation: SmartNavAnimation.collapse,
        ),
      );
      await tester.pumpWidget(build(0));
      await tester.settle();
      await tester.pumpWidget(build(4));
      await tester.pump();
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(
          tester.getCenter(find.text('Profile')).dx,
          closeTo(
            tester.getCenter(find.byIcon(Icons.person_outline_rounded)).dx,
            1,
          ),
        );
      }
    });
  });

  group('styles', () {
    for (final style in SmartNavStyle.values) {
      testWidgets('$style works in narrow, wide, large text and Khmer', (
        tester,
      ) async {
        for (final (size, scale, list) in [
          (const Size(320, 600), 1.0, items),
          (const Size(320, 600), 3.0, khmerItems),
          (const Size(844, 390), 2.0, khmerItems),
          (const Size(1280, 800), 1.0, items),
          (const Size(360, 600), 1.0, plain(1)),
          (const Size(360, 600), 1.0, plain(2)),
        ]) {
          tester.useSize(size);
          for (final direction in TextDirection.values) {
            await tester.pumpWidget(
              app(
                SmartBottomNavigationBar(
                  items: list,
                  currentIndex: 0,
                  style: style,
                  centerAction: SmartNavAction(
                    label: 'Add',
                    icon: Icons.add,
                    onPressed: () {},
                  ),
                ),
                direction: direction,
                media: (data) => data.copyWith(
                  textScaler: TextScaler.linear(scale),
                  padding: const EdgeInsets.only(bottom: 34),
                ),
              ),
            );
            await tester.settle();
            expect(
              tester.takeException(),
              isNull,
              reason: '$size $scale $direction',
            );
          }
        }
      });
    }

    testWidgets('style, animation and theme change while running', (
      tester,
    ) async {
      for (final style in SmartNavStyle.values) {
        await tester.pumpWidget(
          app(
            SmartBottomNavigationBar(
              items: items,
              currentIndex: style.index % items.length,
              style: style,
              animation: SmartNavAnimation.values[style.index],
            ),
            theme: appTheme(Brightness.values[style.index % 2]),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('labels are never cut at the top or bottom', (tester) async {
      tester.useSize(const Size(360, 600));
      for (final style in SmartNavStyle.values) {
        await tester.pumpWidget(
          app(
            SmartBottomNavigationBar(
              items: khmerItems,
              currentIndex: 2,
              style: style,
            ),
            media: (data) =>
                data.copyWith(textScaler: const TextScaler.linear(1.6)),
          ),
        );
        await tester.settle();
        final bar = tester.getRect(find.byType(SmartBottomNavigationBar));
        for (final text in find.textContaining(RegExp('[ក-៹]')).evaluate()) {
          final rect = tester.getRect(find.byWidget(text.widget));
          expect(rect.bottom, lessThanOrEqualTo(bar.bottom), reason: '$style');
          expect(rect.top, greaterThanOrEqualTo(bar.top), reason: '$style');
        }
      }
    });

    testWidgets('the centre action works, in the notch and without', (
      tester,
    ) async {
      var presses = 0;
      for (final style in [SmartNavStyle.notched, SmartNavStyle.floating]) {
        for (final position in SmartNavActionPosition.values) {
          await tester.pumpWidget(
            app(
              SmartBottomNavigationBar(
                items: items,
                currentIndex: 0,
                style: style,
                config: SmartNavConfig(
                  notch: SmartNotchConfig(position: position),
                ),
                centerAction: SmartNavAction(
                  label: 'Add',
                  icon: Icons.add,
                  onPressed: () => presses++,
                ),
              ),
            ),
          );
          await tester.settle();
          final before = presses;
          final button = tester.getRect(find.byIcon(Icons.add));
          // The top part is above the bar.
          await tester.tapAt(button.topCenter - const Offset(0, 8));
          expect(presses, before + 1);
          if (position == SmartNavActionPosition.center) {
            expect(button.center.dx, closeTo(400, 0.5));
          }
        }
      }
    });

    testWidgets('the raised cart takes taps above the bar', (tester) async {
      int? tapped;
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(
            items: items,
            currentIndex: 0,
            onTap: (i) => tapped = i,
            style: SmartNavStyle.ecommerce,
          ),
        ),
      );
      final icon = tester.getRect(find.byIcon(Icons.shopping_cart_outlined));
      await tester.tapAt(icon.topCenter - const Offset(0, 10));
      expect(tapped, 2);
    });

    testWidgets('an animated gradient turns, and stands still with reduced '
        'motion', (tester) async {
      Widget bar() => const SmartBottomNavigationBar(
        items: items,
        style: SmartNavStyle.gradient,
        config: SmartNavConfig(
          gradient: SmartGradientConfig(
            background: LinearGradient(colors: [Colors.indigo, Colors.pink]),
            border: LinearGradient(colors: [Colors.white, Colors.amber]),
            animate: true,
          ),
        ),
      );
      await tester.pumpWidget(app(bar()));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.settle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        app(bar(), media: (data) => data.copyWith(disableAnimations: true)),
      );
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('builders replace parts of a style', (tester) async {
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(
            items: items,
            currentIndex: 2,
            style: SmartNavStyle.custom,
            builders: SmartNavBuilders(
              item: (context, details) => Column(
                children: [details.icon, Text('* ${details.item.id}')],
              ),
              background: (context, details) =>
                  const ColoredBox(key: Key('back'), color: Colors.teal),
              indicator: (context, details) => AnimatedBuilder(
                animation: details.animator,
                builder: (context, _) => Stack(
                  children: [
                    Positioned.fromRect(
                      rect: details.indicatorFrame!.rect,
                      child: const Placeholder(key: Key('mark')),
                    ),
                  ],
                ),
              ),
              badge: (context, item, badge) => const Text('badge'),
              animation: (context, item, progress, child) =>
                  FadeTransition(opacity: progress, child: child),
            ),
          ),
        ),
      );
      await tester.settle();
      expect(find.text('* cart'), findsOneWidget);
      expect(find.byKey(const Key('back')), findsOneWidget);
      expect(find.text('badge'), findsNWidgets(2));
      expect(
        tester.getCenter(find.byKey(const Key('mark'))).dx,
        closeTo(tester.getCenter(find.text('* cart')).dx, 1),
      );
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(
            items: items,
            style: SmartNavStyle.custom,
            builders: SmartNavBuilders(backgroundPainter: (details) => _Fill()),
          ),
        ),
      );
      expect(
        find.byWidgetPredicate((w) => w is CustomPaint && w.painter is _Fill),
        findsOneWidget,
      );
    });
  });

  group('dynamic island', () {
    testWidgets('opens and closes', (tester) async {
      final controller = SmartNavController(initiallyExpanded: false);
      addTearDown(controller.dispose);
      var actions = 0;
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(
            items: items,
            controller: controller,
            style: SmartNavStyle.dynamicIsland,
            config: SmartNavConfig(
              island: SmartIslandConfig(
                collapseAfterSelection: true,
                actionsFor: (id) => [
                  if (id == 'home')
                    SmartNavAction(
                      label: 'New post',
                      icon: Icons.edit,
                      onPressed: () => actions++,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      final island = find.byType(SmartBottomNavigationBar);
      final closed = tester.getSize(island).height;
      expect(find.byIcon(Icons.search_rounded), findsNothing);
      await tester.tap(find.text('Home'));
      await tester.settle();
      expect(controller.isExpanded, isTrue);
      expect(tester.getSize(island).height, greaterThan(closed + 50));
      await tester.tap(find.text('New post'));
      expect(actions, 1);
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.settle();
      expect(controller.selectedId, 'explore');
      expect(controller.isExpanded, isFalse);
      await tester.fling(find.text('Explore'), const Offset(0, -60), 800);
      await tester.settle();
      expect(controller.isExpanded, isTrue);
      await tester.fling(
        find.byIcon(Icons.search_rounded),
        const Offset(0, 40),
        800,
      );
      await tester.settle();
      expect(controller.isExpanded, isFalse);
    });

    testWidgets('a tap on the selected item closes it', (tester) async {
      final controller = SmartNavController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(
          SmartBottomNavigationBar(
            items: items,
            controller: controller,
            style: SmartNavStyle.dynamicIsland,
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.home_rounded));
      await tester.settle();
      expect(controller.isExpanded, isFalse);
    });
  });
}

class _Fill extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(_Fill oldDelegate) => false;
}
