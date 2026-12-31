import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

const _rects = [
  Rect.fromLTWH(0, 0, 100, 60),
  Rect.fromLTWH(100, 0, 100, 60),
  Rect.fromLTWH(200, 0, 100, 60),
];

SmartIndicatorFrame _frame(SmartNavAnimation animation, double position) =>
    SmartAnimationEngine(animation: animation)
        .indicatorFrame(_rects, position: position, from: 0, to: 2);

void main() {
  test('every animation starts and ends exactly on an item', () {
    for (final animation in SmartNavAnimation.values) {
      for (final (position, rect) in [(0.0, _rects[0]), (2.0, _rects[2])]) {
        final frame = _frame(animation, position);
        expect(frame.rect.left, closeTo(rect.left, 0.01), reason: '$animation');
        expect(frame.rect.right, closeTo(rect.right, 0.01));
        expect(frame.rect.height, closeTo(60, 0.01));
        expect(frame.opacity, closeTo(1, 0.01));
      }
    }
  });

  test('the shapes differ on the way', () {
    expect(_frame(SmartNavAnimation.elastic, 1).rect.width, greaterThan(100));
    expect(_frame(SmartNavAnimation.liquid, 1).rect.width, greaterThan(100));
    expect(_frame(SmartNavAnimation.morph, 1).rect.width, lessThan(100));
    expect(_frame(SmartNavAnimation.fade, 0.5).opacity, closeTo(0.5, 0.01));
    expect(_frame(SmartNavAnimation.scale, 1.5).rect.width, closeTo(50, 0.1));
    expect(_frame(SmartNavAnimation.slide, 1).rect, _rects[1]);
  });

  test('without intensity nothing is stretched', () {
    const engine = SmartAnimationEngine(
      animation: SmartNavAnimation.elastic,
      motion: SmartNavMotion(intensity: 0),
    );
    final frame = engine.indicatorFrame(_rects, position: 1, from: 0, to: 2);
    expect(frame.rect, _rects[1]);
  });

  test('icons move only for the animations that move them', () {
    SmartItemMotion at(SmartNavAnimation a, double t, {int distance = 0}) =>
        SmartAnimationEngine(animation: a)
            .itemMotion(t, pulse: 0.3, distance: distance);
    expect(at(SmartNavAnimation.scale, 1).scale, greaterThan(1));
    expect(at(SmartNavAnimation.collapse, 0).scale, lessThan(1));
    expect(at(SmartNavAnimation.floating, 1).dy, lessThan(0));
    expect(at(SmartNavAnimation.bounce, 1).dy, lessThan(0));
    expect(at(SmartNavAnimation.bounce, 1, distance: 1).dy, 0);
    expect(at(SmartNavAnimation.rotate, 0.5).rotation, greaterThan(3));
    expect(at(SmartNavAnimation.glow, 1).glow, 1);
    expect(at(SmartNavAnimation.ripple, 1).ripple, 0.3);
    expect(at(SmartNavAnimation.fade, 0.5).opacity, lessThan(1));
    expect(at(SmartNavAnimation.elastic, 1).scale, greaterThan(1));
    // The wave has reached the neighbour more than an item far away.
    expect(
      at(SmartNavAnimation.staggered, 0, distance: 1).dy,
      lessThan(at(SmartNavAnimation.staggered, 0, distance: 3).dy),
    );
    const reduced = SmartAnimationEngine(
      animation: SmartNavAnimation.scale,
      reduced: true,
    );
    expect(reduced.itemMotion(1).scale, 1);
  });

  test('liquid pops when the indicator arrives, and ends at rest', () {
    SmartItemMotion at(double pulse, {int distance = 0}) =>
        const SmartAnimationEngine(animation: SmartNavAnimation.liquid)
            .itemMotion(1, pulse: pulse, distance: distance);
    expect(at(0.1).scale, 1);
    expect(at(0.33).scale, greaterThan(1.1));
    expect(at(0.6).scale, lessThan(1));
    expect(at(0.6).glow, greaterThan(0.2));
    expect(at(0.33, distance: 1).scale, 1);
    expect(at(1).scale, closeTo(1, 0.001));
    expect(at(1).glow, closeTo(0, 0.001));
  });

  group('geometry', () {
    const geometry = SmartNavGeometry(
      rest: [50, 50, 50],
      grown: [100, 100, 100],
      start: 10,
      extent: 220,
      cross: 60,
      gapIndex: 1,
      gap: 20,
    );

    test('fills the room at every moment', () {
      for (final t in [0.0, 0.3, 1.0]) {
        final rects = geometry.rects((i) => i == 0 ? t : 0);
        expect(rects.first.left, 10);
        expect(rects.last.right, closeTo(230, 0.001));
        expect(rects[1].left - rects[0].right, closeTo(20, 0.001));
        expect(geometry.gapCenter(rects), closeTo(rects[0].right + 10, 0.001));
      }
    });

    test('mirrors right to left', () {
      const mirrored = SmartNavGeometry(
        rest: [50, 50],
        grown: [50, 50],
        start: 0,
        extent: 120,
        cross: 60,
        gapIndex: 2,
        gap: 20,
        mirrored: true,
      );
      final rects = mirrored.rects((_) => 0);
      expect(rects.first.right, 120);
      expect(mirrored.gapCenter(rects), 10);
    });

    test('finds positions between items', () {
      expect(
        SmartNavGeometry.positionAt(_rects, const Offset(100, 0), false),
        closeTo(0.5, 0.001),
      );
      expect(
        SmartNavGeometry.positionAt(_rects, const Offset(900, 0), false),
        2,
      );
      expect(SmartNavGeometry.positionAt(const [], Offset.zero, false), 0);
      expect(SmartNavGeometry.rectAt(const [], 1), Rect.zero);
    });

    test('overshoots a little at the ends, never far', () {
      expect(SmartNavGeometry.rectAt(_rects, -0.05).left, closeTo(-5, 0.01));
      expect(SmartNavGeometry.rectAt(_rects, 9).left, closeTo(212, 0.01));
    });
  });
}
