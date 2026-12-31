import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../helpers.dart';

void main() {
  group('SmartNavItem', () {
    test('reads decoded JSON', () {
      final item = SmartNavItem.fromMap(const {
        'id': 7,
        'label': 'Cart',
        'icon': 'cart',
        'activeIcon': 'cart_full',
        'badgeCount': '4',
        'enabled': false,
      }, iconFor: (name) => name == 'cart' ? Icons.abc : Icons.zoom_in);
      expect(item.id, '7');
      expect((item.icon, item.activeIcon), (Icons.abc, Icons.zoom_in));
      expect((item.badgeCount, item.enabled, item.visible), (4, false, true));
      final small = SmartNavItem.fromMap(const {
        'id': 'a',
        'badgeCount': 'many',
      }, iconFor: (_) => Icons.abc);
      expect((small.label, small.badgeCount), ('a', 0));
      expect(
        () => SmartNavItem.fromMap(const {}, iconFor: (_) => Icons.abc),
        throwsFormatException,
      );
    });

    test('copies and keeps the rest', () {
      final copy = items[2].copyWith(label: 'Bag');
      expect((copy.id, copy.label, copy.badgeCount), ('cart', 'Bag', 3));
      expect(copy.copyWith(badgeCount: 9).effectiveBadge.count, 9);
    });
  });

  group('SmartBadgeConfig', () {
    test('hides zero and shortens large numbers', () {
      expect(const SmartBadgeConfig().isShown, isFalse);
      expect(const SmartBadgeConfig(showZero: true).isShown, isTrue);
      expect(const SmartBadgeConfig(count: 5, visible: false).isShown, isFalse);
      expect(const SmartBadgeConfig(count: 99).displayText, '99');
      expect(const SmartBadgeConfig(count: 100).displayText, '99+');
      expect(const SmartBadgeConfig(count: 12, maxCount: 9).displayText, '9+');
    });

    test('has a name for screen readers', () {
      expect(const SmartBadgeConfig(count: 5).effectiveSemanticLabel, '5');
      expect(const SmartBadgeConfig.dot().effectiveSemanticLabel, isNull);
      expect(
        const SmartBadgeConfig.progress(0.456).effectiveSemanticLabel,
        '46%',
      );
      expect(const SmartBadgeConfig.text('New').effectiveSemanticLabel, 'New');
    });
  });

  test('glass: equality, copy, contrast and lerp', () {
    const a = SmartGlassConfig();
    expect(a.copyWith(), a);
    expect(a.copyWith().hashCode, a.hashCode);
    final b = a.copyWith(blur: 40, tint: Colors.red);
    expect(b, isNot(a));
    expect(SmartGlassConfig.lerp(a, b, 0.5).blur, 30);
    expect(a.effectiveOpacity, greaterThan(a.opacity));
    expect(a.copyWith(adaptiveContrast: false).effectiveOpacity, 0.15);
    expect(() => SmartGlassConfig(opacity: 1.0 + 1), throwsAssertionError);
  });

  test('motion: equality and copy', () {
    const a = SmartNavMotion();
    expect(a.copyWith(), a);
    expect(a.copyWith().hashCode, a.hashCode);
    expect(a.copyWith(damping: 5), isNot(a));
  });

  test('config copies', () {
    const a = SmartNavConfig(iconSize: 30);
    final b = a.copyWith(maxWidth: 300);
    expect((b.iconSize, b.maxWidth), (30, 300));
  });

  group('theme', () {
    const base = SmartNavThemeData(
      activeColor: Colors.red,
      labelStyle: TextStyle(fontSize: 11),
    );

    test('merges with the closest settings first', () {
      final merged = base.merge(
        const SmartNavThemeData(
          activeColor: Colors.blue,
          labelStyle: TextStyle(letterSpacing: 1),
        ),
      );
      expect(merged.activeColor, Colors.blue);
      expect(merged.labelStyle!.fontSize, 11);
      expect(merged.labelStyle!.letterSpacing, 1);
      expect(base.merge(null), base);
    });

    test('blends colours, but not with a missing colour', () {
      const other = SmartNavThemeData(
        activeColor: Colors.blue,
        badgeColor: Colors.green,
        glass: SmartGlassConfig(blur: 10),
      );
      final early = base.lerp(other, 0.25);
      expect(early.activeColor, Color.lerp(Colors.red, Colors.blue, 0.25));
      expect(early.badgeColor, isNull);
      expect(base.lerp(other, 0.75).badgeColor, Colors.green);
      expect(base.lerp(null, 0.5), base);
      expect(base.lerp(other, 1), other);
      const glass = SmartNavThemeData.glass(SmartGlassConfig(blur: 30));
      expect(glass.lerp(other, 0.5).glass!.blur, 20);
    });

    test('has ready-made themes', () {
      final light = SmartNavThemeData.light();
      final dark = SmartNavThemeData.dark(style: SmartNavStyle.pill);
      expect(
        light.backgroundColor!.computeLuminance(),
        greaterThan(dark.backgroundColor!.computeLuminance()),
      );
      expect(dark.style, SmartNavStyle.pill);
      expect(const SmartNavThemeData.highContrast().highContrast, isTrue);
      final gradient = SmartNavThemeData.gradient(
        const LinearGradient(colors: [Colors.red, Colors.blue]),
      );
      expect(gradient.style, SmartNavStyle.gradient);
      expect(gradient.config!.gradient.background, isNotNull);
    });
  });

  test('breakpoints', () {
    const points = SmartNavBreakpoints();
    SmartNavLayoutType at(double w, double h) => points.layoutFor(Size(w, h));
    expect(at(360, 780), SmartNavLayoutType.bottomBar);
    expect(at(600, 900), SmartNavLayoutType.floatingBar);
    expect(at(800, 1100), SmartNavLayoutType.rail);
    expect(at(700, 390), SmartNavLayoutType.rail);
    expect(at(1400, 900), SmartNavLayoutType.extendedRail);
    expect(at(1400, 400), SmartNavLayoutType.rail);
  });

  test('glass quality goes down after slow frames and stays there', () {
    final monitor = SmartGlassQualityMonitor();
    addTearDown(monitor.dispose);
    void frames(int count, int ms) {
      for (var i = 0; i < count; i++) {
        monitor.addRasterTime(Duration(milliseconds: ms));
      }
    }

    final start = monitor.value;
    frames(200, 5);
    expect(monitor.value, start);
    monitor.value = SmartGlassQuality.high;
    frames(30, 30);
    expect(monitor.value, SmartGlassQuality.high);
    frames(1, 30);
    expect(monitor.value, SmartGlassQuality.medium);
    frames(60, 30);
    expect(monitor.value, SmartGlassQuality.low);
    frames(200, 2);
    expect(monitor.value, SmartGlassQuality.low);
    expect(monitor.resolve(SmartGlassQuality.high), SmartGlassQuality.high);
    expect(
      monitor.resolve(SmartGlassQuality.high, highContrast: true),
      SmartGlassQuality.low,
    );
    monitor.reset();
    expect(monitor.resolve(SmartGlassQuality.auto), start);
  });
}
