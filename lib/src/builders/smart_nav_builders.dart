import 'package:flutter/widgets.dart';

import '../models/smart_badge_config.dart';
import '../models/smart_nav_item.dart';
import '../styles/smart_nav_details.dart';

/// What an item builder can use.
@immutable
class SmartNavItemDetails {
  /// Creates the details.
  const SmartNavItemDetails({
    required this.item,
    required this.selected,
    required this.progress,
    required this.icon,
    required this.label,
    required this.navigation,
  });

  /// The item.
  final SmartNavItem item;

  /// Whether it is selected.
  final bool selected;

  /// How far it is selected, from 0 to 1.
  final Animation<double> progress;

  /// The finished icon with its badge and motion.
  final Widget icon;

  /// The finished label.
  final Widget label;

  /// The navigation around the item.
  final SmartNavDetails navigation;
}

/// Builds the inside of an item. Taps and semantics are added around it.
typedef SmartNavItemBuilder = Widget Function(
  BuildContext context,
  SmartNavItemDetails details,
);

/// Builds a layer of the navigation, such as the background.
typedef SmartNavLayerBuilder = Widget Function(
  BuildContext context,
  SmartNavDetails details,
);

/// Builds a badge. Position and semantics are added around it.
typedef SmartNavBadgeBuilder = Widget Function(
  BuildContext context,
  SmartNavItem item,
  SmartBadgeConfig badge,
);

/// Wraps an icon with your own animation.
typedef SmartNavAnimationBuilder = Widget Function(
  BuildContext context,
  SmartNavItem item,
  Animation<double> progress,
  Widget child,
);

/// Creates a painter for the background. Pass `details.animator` as its
/// `repaint` to follow the selection.
typedef SmartNavPainterBuilder = CustomPainter Function(
  SmartNavDetails details,
);

/// Replaces parts of a style.
///
/// They work with every style. `SmartNavStyle.custom` is a plain base for
/// them. Keep the functions in fields or use static ones, so that the
/// navigation is not rebuilt more than needed.
@immutable
class SmartNavBuilders {
  /// Creates a set of builders. Null keeps the part of the style.
  const SmartNavBuilders({
    this.item,
    this.background,
    this.backgroundPainter,
    this.indicator,
    this.badge,
    this.animation,
  });

  /// Builds the inside of every item.
  final SmartNavItemBuilder? item;

  /// Builds the background.
  final SmartNavLayerBuilder? background;

  /// Paints the background. Used when [background] is null.
  final SmartNavPainterBuilder? backgroundPainter;

  /// Builds the indicator layer, which covers the whole navigation. Listen to
  /// `details.animator` and place the indicator at `details.indicatorFrame`.
  final SmartNavLayerBuilder? indicator;

  /// Builds every badge.
  final SmartNavBadgeBuilder? badge;

  /// Wraps every icon.
  final SmartNavAnimationBuilder? animation;
}
