import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../models/smart_nav_config.dart';
import '../themes/smart_nav_palette.dart';
import 'smart_nav_details.dart';

/// The measurements of a style.
@immutable
class SmartNavStyleSpec {
  /// Creates the measurements.
  const SmartNavStyleSpec({
    this.floating = false,
    this.horizontal = false,
    this.labelBehavior = SmartNavLabelBehavior.always,
    this.animation = SmartNavAnimation.spring,
    this.minHeight = 64,
    this.radius = 28,
    this.elevation = 8,
    this.iconBox,
    this.lift = 0,
    this.iconOnIndicator = false,
    this.labelOnIndicator = false,
    this.raisedId,
    this.raisedSize = 0,
    this.ripple = false,
    this.lens = false,
  });

  /// Whether it floats unless told otherwise.
  final bool floating;

  /// Whether the label is next to the icon and the selected item is wider.
  final bool horizontal;

  /// When labels show.
  final SmartNavLabelBehavior labelBehavior;

  /// The animation unless told otherwise.
  final SmartNavAnimation animation;

  /// The least height.
  final double minHeight;

  /// The corner radius while floating.
  final double radius;

  /// The strength of the shadow.
  final double elevation;

  /// The room for each icon. Null for the size of the icon.
  final Size? iconBox;

  /// How far the selected icon rises.
  final double lift;

  /// Whether the selected icon is on the indicator.
  final bool iconOnIndicator;

  /// Whether the selected label is on the indicator.
  final bool labelOnIndicator;

  /// The id of an item drawn as a raised button.
  final String? raisedId;

  /// The size of that button.
  final double raisedSize;

  /// Whether taps show a Material ripple.
  final bool ripple;

  /// Whether the indicator becomes a lens while it moves, and a finger can
  /// slide it.
  final bool lens;
}

/// Draws one style. The behaviour is the same for all styles.
@immutable
abstract class SmartNavStyleDelegate {
  /// Creates a style.
  const SmartNavStyleDelegate();

  /// The measurements.
  SmartNavStyleSpec spec(SmartNavConfig config);

  /// The colours, before the theme is applied.
  SmartNavPalette palette(ColorScheme scheme) => SmartNavPalette.of(scheme);

  /// The surface.
  Widget background(BuildContext context, SmartNavDetails details);

  /// The mark of the selected item, drawn between surface and items.
  Widget? indicator(BuildContext context, SmartNavDetails details);

  /// A layer above the items.
  Widget? overlay(BuildContext context, SmartNavDetails details) => null;
}
