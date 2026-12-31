import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import 'smart_nav_item.dart';

/// Sizes, distances and the options of each style.
@immutable
class SmartNavConfig {
  /// Creates a configuration. Null uses the default of the style.
  const SmartNavConfig({
    this.minHeight,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 12),
    this.borderRadius,
    this.elevation,
    this.maxWidth = 560,
    this.iconSize = 24,
    this.labelBehavior,
    this.maxTextScale = 1.6,
    this.pill = const SmartPillConfig(),
    this.island = const SmartIslandConfig(),
    this.curve = const SmartCurveConfig(),
    this.notch = const SmartNotchConfig(),
    this.minimal = const SmartMinimalConfig(),
    this.gradient = const SmartGradientConfig(),
    this.ecommerce = const SmartEcommerceConfig(),
    this.neon = const SmartNeonConfig(),
    this.morph = const SmartMorphConfig(),
  }) : assert(iconSize > 0),
       assert(maxTextScale >= 1);

  /// The least height. The bar grows when the labels need more room.
  final double? minHeight;

  /// The distance to the edges of the screen while floating.
  ///
  /// At the bottom, the larger of this and the safe area is used.
  final EdgeInsets margin;

  /// The corner radius.
  final double? borderRadius;

  /// The strength of the shadow.
  final double? elevation;

  /// The largest width of a floating bar.
  final double maxWidth;

  /// The size of the icons.
  final double iconSize;

  /// When labels show.
  final SmartNavLabelBehavior? labelBehavior;

  /// The largest text scale of the labels. Tooltips have no limit.
  final double maxTextScale;

  /// Options of [SmartNavStyle.pill].
  final SmartPillConfig pill;

  /// Options of [SmartNavStyle.dynamicIsland].
  final SmartIslandConfig island;

  /// Options of [SmartNavStyle.curved].
  final SmartCurveConfig curve;

  /// Options of the centre action and of [SmartNavStyle.notched].
  final SmartNotchConfig notch;

  /// Options of [SmartNavStyle.minimal].
  final SmartMinimalConfig minimal;

  /// Options of [SmartNavStyle.gradient].
  final SmartGradientConfig gradient;

  /// Options of [SmartNavStyle.ecommerce].
  final SmartEcommerceConfig ecommerce;

  /// Options of [SmartNavStyle.neon].
  final SmartNeonConfig neon;

  /// Options of [SmartNavStyle.morphing].
  final SmartMorphConfig morph;

  /// A copy with other values.
  SmartNavConfig copyWith({
    double? minHeight,
    EdgeInsets? margin,
    double? borderRadius,
    double? elevation,
    double? maxWidth,
    double? iconSize,
    SmartNavLabelBehavior? labelBehavior,
    double? maxTextScale,
    SmartPillConfig? pill,
    SmartIslandConfig? island,
    SmartCurveConfig? curve,
    SmartNotchConfig? notch,
    SmartMinimalConfig? minimal,
    SmartGradientConfig? gradient,
    SmartEcommerceConfig? ecommerce,
    SmartNeonConfig? neon,
    SmartMorphConfig? morph,
  }) => SmartNavConfig(
    minHeight: minHeight ?? this.minHeight,
    margin: margin ?? this.margin,
    borderRadius: borderRadius ?? this.borderRadius,
    elevation: elevation ?? this.elevation,
    maxWidth: maxWidth ?? this.maxWidth,
    iconSize: iconSize ?? this.iconSize,
    labelBehavior: labelBehavior ?? this.labelBehavior,
    maxTextScale: maxTextScale ?? this.maxTextScale,
    pill: pill ?? this.pill,
    island: island ?? this.island,
    curve: curve ?? this.curve,
    notch: notch ?? this.notch,
    minimal: minimal ?? this.minimal,
    gradient: gradient ?? this.gradient,
    ecommerce: ecommerce ?? this.ecommerce,
    neon: neon ?? this.neon,
    morph: morph ?? this.morph,
  );
}

/// Options of the pill style.
@immutable
class SmartPillConfig {
  /// Creates the options.
  const SmartPillConfig({this.radius = 24, this.inset = 6});

  /// The corner radius of the pill.
  final double radius;

  /// The distance between the pill and the edge of the bar.
  final double inset;
}

/// Options of the dynamic island style.
@immutable
class SmartIslandConfig {
  /// Creates the options.
  const SmartIslandConfig({
    this.collapseAfterSelection = false,
    this.actionsFor,
  });

  /// Whether choosing an item collapses the island.
  final bool collapseAfterSelection;

  /// Returns the extra actions for the selected item, such as "Compose" for an
  /// inbox. They show in a row above the items.
  final List<SmartNavAction> Function(String? selectedId)? actionsFor;
}

/// Options of the curved style.
@immutable
class SmartCurveConfig {
  /// Creates the options.
  const SmartCurveConfig({
    this.depth = 32,
    this.width = 92,
    this.iconOffset = 22,
  }) : assert(depth >= 0),
       assert(width > 0);

  /// How deep the curve goes.
  final double depth;

  /// How wide the curve is.
  final double width;

  /// How far the selected icon rises.
  final double iconOffset;
}

/// Options of the notch and the centre action.
@immutable
class SmartNotchConfig {
  /// Creates the options.
  const SmartNotchConfig({
    this.actionSize = 56,
    this.margin = 6,
    this.position = SmartNavActionPosition.center,
    this.shape = const CircularNotchedRectangle(),
    this.actionShape = const CircleBorder(),
  });

  /// The size of the action.
  final double actionSize;

  /// The gap between the action and the notch.
  final double margin;

  /// Where the action sits.
  final SmartNavActionPosition position;

  /// The shape of the notch.
  final NotchedShape shape;

  /// The shape of the action.
  final ShapeBorder actionShape;
}

/// Options of the minimal style.
@immutable
class SmartMinimalConfig {
  /// Creates the options.
  const SmartMinimalConfig({
    this.indicator = SmartMinimalIndicator.dot,
    this.size = 5,
  });

  /// The mark under the selected item.
  final SmartMinimalIndicator indicator;

  /// The size of the dot, or twice the thickness of the line.
  final double size;
}

/// Options of the gradient style.
@immutable
class SmartGradientConfig {
  /// Creates the options.
  const SmartGradientConfig({
    this.background,
    this.indicator,
    this.border,
    this.borderWidth = 1.5,
    this.animate = false,
    this.period = const Duration(seconds: 6),
  });

  /// The background. Any [Gradient] works. Defaults to colours of the theme.
  final Gradient? background;

  /// The indicator.
  final Gradient? indicator;

  /// The border. Null draws no border.
  final Gradient? border;

  /// The width of the border.
  final double borderWidth;

  /// Whether a linear background gradient turns. This redraws the background
  /// all the time.
  final bool animate;

  /// The time of one turn.
  final Duration period;
}

/// Options of the shop style.
@immutable
class SmartEcommerceConfig {
  /// Creates the options.
  const SmartEcommerceConfig({this.cartItemId = 'cart', this.cartSize = 56});

  /// The id of the item that is raised. Null raises none.
  final String? cartItemId;

  /// The size of the raised button.
  final double cartSize;
}

/// Options of the neon style.
@immutable
class SmartNeonConfig {
  /// Creates the options.
  const SmartNeonConfig({
    this.glow = 1,
    this.secondaryColor,
    this.animateBorder = true,
    this.period = const Duration(seconds: 5),
  }) : assert(glow >= 0 && glow <= 2);

  /// The strength of the glow, from 0 to 2.
  final double glow;

  /// The second colour of the border. Defaults to pink.
  final Color? secondaryColor;

  /// Whether the light runs around the border. This redraws the background all
  /// the time.
  final bool animateBorder;

  /// The time of one round.
  final Duration period;
}

/// Options of the morphing style.
@immutable
class SmartMorphConfig {
  /// Creates the options.
  const SmartMorphConfig({this.bulge = 10, this.waviness = 0.08})
    : assert(bulge >= 0),
      assert(waviness >= 0 && waviness <= 0.3);

  /// How far the top of the bar rises above the selected item.
  final double bulge;

  /// How uneven the shape of the indicator is, from 0 to 0.3.
  final double waviness;
}
