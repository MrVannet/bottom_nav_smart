import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../controllers/smart_nav_controller.dart';
import '../models/smart_nav_scroll_behavior.dart';

/// Turns scrolling into calls of `hide` and `show`.
///
/// Only scrolling by the user counts. `animateTo` and layout changes, such as
/// the page growing because the bar went away, have no scroll direction.
class ScrollTracker {
  double? _last;
  double _travelled = 0;
  ScrollDirection _direction = ScrollDirection.idle;

  /// Handles a new scroll offset.
  void update({
    required ScrollMetrics metrics,
    required ScrollDirection direction,
    required SmartNavScrollBehavior behavior,
    required SmartNavController controller,
    required bool mayHide,
  }) {
    final pixels = metrics.pixels;
    final delta = pixels - (_last ?? pixels);
    _last = pixels;
    if (!behavior.hideOnScroll || !behavior.canHide) return;
    if (direction == ScrollDirection.idle || direction != _direction) {
      _direction = direction;
      _travelled = 0;
      if (direction == ScrollDirection.idle) return;
    }
    if (pixels <= metrics.minScrollExtent) {
      controller.show();
      return;
    }
    // Overscrolling at the end springs back, which is not scrolling up.
    if (pixels > metrics.maxScrollExtent) return;
    _travelled = math.max(
      0,
      _travelled + (direction == ScrollDirection.reverse ? delta : -delta),
    );
    if (_travelled < behavior.threshold) return;
    if (direction == ScrollDirection.forward) {
      controller.show();
    } else if (mayHide) {
      controller.hide();
    }
  }
}

/// Hides and shows the navigation of [controller] while the page below it
/// scrolls. Use it when the page has no single `ScrollController`, such as a
/// nested scroll view or several tabs.
class SmartNavScrollObserver extends StatefulWidget {
  /// Creates an observer.
  const SmartNavScrollObserver({
    super.key,
    required this.controller,
    this.behavior = const SmartNavScrollBehavior(),
    required this.child,
  });

  /// The controller of the bar.
  final SmartNavController controller;

  /// When to hide and show. Duration and curve come from the bar.
  final SmartNavScrollBehavior behavior;

  /// The page.
  final Widget child;

  @override
  State<SmartNavScrollObserver> createState() => _SmartNavScrollObserverState();
}

class _SmartNavScrollObserverState extends State<SmartNavScrollObserver> {
  final _tracker = ScrollTracker();
  ScrollDirection _direction = ScrollDirection.idle;

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification is UserScrollNotification) {
      _direction = notification.direction;
    }
    _tracker.update(
      metrics: notification.metrics,
      direction: _direction,
      behavior: widget.behavior,
      controller: widget.controller,
      mayHide: !MediaQuery.accessibleNavigationOf(context),
    );
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: widget.child,
      );
}
