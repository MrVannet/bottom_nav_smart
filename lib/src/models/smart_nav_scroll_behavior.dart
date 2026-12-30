import 'package:flutter/widgets.dart';

/// When the bar hides and shows by itself.
@immutable
class SmartNavScrollBehavior {
  /// Creates a behaviour.
  const SmartNavScrollBehavior({
    this.hideOnScroll = true,
    this.threshold = 24,
    this.duration = const Duration(milliseconds: 260),
    this.curve = Curves.easeOutCubic,
    this.hideWithKeyboard = true,
    this.canHide = true,
  }) : assert(threshold >= 0);

  /// Hides while the user scrolls down and shows while they scroll up.
  ///
  /// This needs a `scrollController` on the bar, or a `SmartNavScrollObserver`
  /// around the page.
  final bool hideOnScroll;

  /// How far the user has to scroll in one direction, in logical pixels.
  final double threshold;

  /// How long hiding and showing takes.
  final Duration duration;

  /// The curve of hiding and showing.
  final Curve curve;

  /// Hides while the on-screen keyboard is open.
  final bool hideWithKeyboard;

  /// Set this to false to keep the bar from hiding by itself. `hide()` of the
  /// controller still works.
  ///
  /// The bar also never hides on scroll while a screen reader or switch access
  /// is on.
  final bool canHide;
}
