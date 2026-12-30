import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../core/enums.dart';
import '../core/smart_nav_geometry.dart';
import '../models/smart_nav_motion.dart';
import 'liquid_animation.dart';
import 'morph_animation.dart';
import 'spring_animation.dart';

/// How an icon is drawn at one moment.
@immutable
class SmartItemMotion {
  /// Creates a moment.
  const SmartItemMotion({
    this.scale = 1,
    this.dy = 0,
    this.opacity = 1,
    this.rotation = 0,
    this.glow = 0,
    this.ripple = 0,
  });

  /// The size of the icon.
  final double scale;

  /// How far the icon is moved down.
  final double dy;

  /// The opacity of the icon.
  final double opacity;

  /// The turn of the icon in radians.
  final double rotation;

  /// The strength of the light behind the icon, from 0 to 1.
  final double glow;

  /// How far the ring has spread, from 0 to 1.
  final double ripple;
}

/// How the indicator is drawn at one moment.
@immutable
class SmartIndicatorFrame {
  /// Creates a moment.
  const SmartIndicatorFrame(this.rect, {this.opacity = 1, this.travel = 1});

  /// The area of the indicator.
  final Rect rect;

  /// The opacity of the indicator.
  final double opacity;

  /// How far it has moved to the new item, from 0 to 1.
  final double travel;
}

/// Turns a [SmartNavAnimation] and a [SmartNavMotion] into movement.
///
/// It holds no state, so that every navigation widget can share it.
@immutable
class SmartAnimationEngine {
  /// Creates an engine. With [reduced], everything jumps to its end.
  const SmartAnimationEngine({
    required this.animation,
    this.motion = const SmartNavMotion(),
    this.reduced = false,
  });

  /// The kind of movement.
  final SmartNavAnimation animation;

  /// Timing and strength.
  final SmartNavMotion motion;

  /// Whether movement is off.
  final bool reduced;

  /// The same rules with another animation.
  SmartAnimationEngine withAnimation(SmartNavAnimation animation) =>
      SmartAnimationEngine(
        animation: animation,
        motion: motion,
        reduced: reduced,
      );

  /// Whether nothing moves.
  bool get isStill => reduced || animation == SmartNavAnimation.none;

  /// Whether the indicator moves by a spring instead of a curve.
  bool get usesSpring => switch (animation) {
    SmartNavAnimation.spring ||
    SmartNavAnimation.elastic ||
    SmartNavAnimation.magnetic ||
    SmartNavAnimation.floating => true,
    _ => false,
  };

  /// Moves [controller] to [target] from its current value and speed.
  TickerFuture drive(AnimationController controller, double target) {
    if (isStill) {
      controller.value = target;
      return TickerFuture.complete();
    }
    if (usesSpring) {
      return controller.animateWith(
        springTo(
          motion,
          from: controller.value,
          to: target,
          velocity: controller.velocity,
        ),
      );
    }
    return controller.animateTo(
      target,
      duration: motion.duration,
      curve: animation == SmartNavAnimation.bounce
          ? Curves.bounceOut
          : motion.curve,
    );
  }

  /// Moves the progress of one item to selected or not selected.
  void driveItem(AnimationController controller, bool selected) {
    final target = selected ? 1.0 : 0.0;
    if (isStill) {
      controller.value = target;
      return;
    }
    controller.animateTo(
      target,
      duration: selected
          ? motion.duration
          : motion.reverseDuration ?? motion.duration,
      curve: selected ? motion.curve : motion.reverseCurve ?? motion.curve,
    );
  }

  /// The look of an icon.
  ///
  /// [progress] is how far it is selected. [pulse] runs from 0 to 1 once per
  /// selection. [distance] is how many items away the selected one is.
  SmartItemMotion itemMotion(
    double progress, {
    double pulse = 1,
    int distance = 0,
  }) {
    if (isStill) return const SmartItemMotion();
    final k = motion.intensity;
    final wave = math.sin(math.pi * pulse.clamp(0.0, 1.0));
    final isTarget = distance == 0;
    switch (animation) {
      case SmartNavAnimation.scale:
        return SmartItemMotion(scale: 1 + 0.18 * k * progress);
      case SmartNavAnimation.bounce:
        if (!isTarget) return const SmartItemMotion();
        final hops = math.sin(2 * math.pi * pulse).abs() * (1 - pulse);
        return SmartItemMotion(dy: -7 * k * hops);
      case SmartNavAnimation.fade:
        final dip = math.sin(math.pi * progress.clamp(0.0, 1.0));
        return SmartItemMotion(opacity: (1 - 0.6 * k * dip).clamp(0.0, 1.0));
      case SmartNavAnimation.rotate:
        return SmartItemMotion(rotation: 2 * math.pi * progress);
      case SmartNavAnimation.floating:
        return SmartItemMotion(dy: -4 * k * progress);
      case SmartNavAnimation.glow:
        return SmartItemMotion(glow: (progress * k).clamp(0.0, 1.0));
      case SmartNavAnimation.ripple:
        return SmartItemMotion(
          ripple: isTarget && pulse > 0 && pulse < 1 ? pulse : 0,
          scale: isTarget ? 1 - 0.08 * k * wave : 1,
        );
      case SmartNavAnimation.collapse:
        return SmartItemMotion(scale: 1 - 0.14 * k * (1 - progress));
      case SmartNavAnimation.staggered:
        final start = math.min(distance * 0.12, 0.5);
        final local = ((pulse - start) / 0.5).clamp(0.0, 1.0);
        return SmartItemMotion(dy: -6 * k * math.sin(math.pi * local));
      case SmartNavAnimation.liquid:
        if (!isTarget) return const SmartItemMotion();
        // Starts when the indicator arrives: a pop that swings out.
        final local = ((pulse - 0.2) / 0.8).clamp(0.0, 1.0);
        final swing = math.sin(3 * math.pi * local) * (1 - local);
        return SmartItemMotion(
          scale: 1 + 0.2 * k * swing,
          glow: (0.3 * k * math.sin(math.pi * local)).clamp(0.0, 1.0),
        );
      case SmartNavAnimation.elastic:
        return SmartItemMotion(scale: isTarget ? 1 + 0.1 * k * wave : 1);
      case SmartNavAnimation.spring || SmartNavAnimation.magnetic:
        return SmartItemMotion(scale: 1 + 0.06 * k * progress);
      case SmartNavAnimation.none ||
          SmartNavAnimation.slide ||
          SmartNavAnimation.morph ||
          SmartNavAnimation.expand:
        return const SmartItemMotion();
    }
  }

  /// The look of the indicator on its way from position [from] to [to].
  SmartIndicatorFrame indicatorFrame(
    List<Rect> rects, {
    required double position,
    required double from,
    required double to,
  }) {
    final rect = SmartNavGeometry.rectAt(rects, position);
    if (isStill || from == to) return SmartIndicatorFrame(rect);
    final travel = ((position - from) / (to - from)).clamp(0.0, 1.0);
    final k = motion.intensity;
    switch (animation) {
      case SmartNavAnimation.elastic:
        return SmartIndicatorFrame(
          stretchRect(rect, travel, 0.35 * k),
          travel: travel,
        );
      case SmartNavAnimation.liquid:
        return SmartIndicatorFrame(
          liquidRect(rects, from: from, to: to, travel: travel, intensity: k),
          travel: travel,
        );
      case SmartNavAnimation.morph:
        return SmartIndicatorFrame(
          dropRect(rect, travel, 0.5 * k),
          travel: travel,
        );
      case SmartNavAnimation.fade || SmartNavAnimation.scale:
        final leaving = travel < 0.5;
        final amount = (travel * 2 - 1).abs();
        final still = SmartNavGeometry.rectAt(rects, leaving ? from : to);
        return SmartIndicatorFrame(
          animation == SmartNavAnimation.scale
              ? Rect.fromCenter(
                  center: still.center,
                  width: still.width * amount,
                  height: still.height * amount,
                )
              : still,
          opacity: amount,
          travel: travel,
        );
      default:
        return SmartIndicatorFrame(rect, travel: travel);
    }
  }
}
