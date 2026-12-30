import 'package:flutter/widgets.dart';

import '../animations/liquid_animation.dart';
import '../animations/smart_animation_engine.dart';
import '../animations/smart_nav_animator.dart';
import '../core/enums.dart';
import '../core/smart_nav_geometry.dart';
import '../models/smart_glass_config.dart';
import '../models/smart_nav_config.dart';
import '../models/smart_nav_item.dart';
import '../themes/smart_nav_palette.dart';

/// Everything that the layers of a style can use to draw themselves.
///
/// Positions are relative to the top left corner of the surface.
@immutable
class SmartNavDetails {
  /// Creates the details.
  const SmartNavDetails({
    required this.size,
    required this.contentHeight,
    required this.items,
    required this.selectedIndex,
    required this.animator,
    required this.engine,
    required this.geometry,
    required this.palette,
    required this.config,
    required this.glass,
    required this.radius,
    required this.floating,
    required this.elevation,
    required this.brightness,
    required this.highContrast,
    required this.iconBox,
    required this.iconCenter,
    this.actionCenter,
  });

  /// The size of the surface, including the safe area at the bottom.
  final Size size;

  /// The height without the safe area at the bottom.
  final double contentHeight;

  /// The items that show.
  final List<SmartNavItem> items;

  /// The position of the selected item in [items], or -1.
  final int selectedIndex;

  /// Notifies on every step of the selection animation.
  final SmartNavAnimator animator;

  /// The rules of the movement.
  final SmartAnimationEngine engine;

  /// Where the items are.
  final SmartNavGeometry geometry;

  /// The colours.
  final SmartNavPalette palette;

  /// Sizes and options.
  final SmartNavConfig config;

  /// The look of the glass.
  final SmartGlassConfig glass;

  /// The corner radius of the surface. Zero at a docked bar.
  final double radius;

  /// Whether the surface floats above the page.
  final bool floating;

  /// The strength of the shadow.
  final double elevation;

  /// Whether the surface is light or dark.
  final Brightness brightness;

  /// Whether the strongest contrast is asked for.
  final bool highContrast;

  /// The room for each icon.
  final Size iconBox;

  /// Where the centre of a selected icon is, from the top of its item.
  final double iconCenter;

  /// The place of the centre action, if there is one.
  final Offset? actionCenter;

  /// The corners of the surface.
  BorderRadius get borderRadius => BorderRadius.circular(radius);

  /// The areas of the items at this moment.
  List<Rect> get itemRects => geometry.rects(
    (i) => i < items.length ? animator.progress(items[i].id).value : 0,
  );

  /// How far the indicator covers the item with [index], from 0 to 1.
  ///
  /// Colours for the indicator follow this instead of the progress of the item.
  /// Otherwise an icon would have the colour of the indicator before the
  /// indicator arrives, and could not be seen.
  double coverage(int index) {
    if (selectedIndex < 0) return 0;
    if (animator.from != animator.to) {
      switch (engine.animation) {
        case SmartNavAnimation.fade || SmartNavAnimation.scale:
          final frame = indicatorFrame!;
          final at = frame.travel < 0.5 ? animator.from : animator.to;
          return (1 - (at - index).abs()).clamp(0.0, 1.0) *
              (frame.travel * 2 - 1).abs();
        default:
          break;
      }
    }
    return (1 - (animator.position.value - index).abs()).clamp(0.0, 1.0);
  }

  /// The place of the indicator at this moment, or null without a selection.
  SmartIndicatorFrame? get indicatorFrame {
    if (selectedIndex < 0 || items.isEmpty) return null;
    final frame = engine.indicatorFrame(
      itemRects,
      position: animator.position.value,
      from: animator.from,
      to: animator.to,
    );
    final grip = animator.grip.value;
    if (grip == 0) return frame;
    return SmartIndicatorFrame(
      lensRect(
        frame.rect,
        grip: grip,
        speed: animator.position.velocity,
        intensity: engine.motion.intensity,
      ),
      opacity: frame.opacity,
      travel: frame.travel,
    );
  }
}
