import 'package:flutter/widgets.dart';

import '../core/enums.dart';

/// The window sizes at which the layout changes.
@immutable
class SmartNavBreakpoints {
  /// Creates breakpoints in logical pixels.
  const SmartNavBreakpoints({
    this.floating = 480,
    this.rail = 720,
    this.extendedRail = 1200,
    this.compactHeight = 440,
  }) : assert(floating <= rail && rail <= extendedRail);

  /// From this width the bar floats.
  final double floating;

  /// From this width a rail is used.
  final double rail;

  /// From this width the rail shows labels next to the icons.
  final double extendedRail;

  /// Below this height a rail is used, such as on a phone in landscape.
  final double compactHeight;

  /// The layout for a window of [size].
  SmartNavLayoutType layoutFor(Size size) {
    if (size.width >= extendedRail && size.height >= compactHeight) {
      return SmartNavLayoutType.extendedRail;
    }
    if (size.width >= rail ||
        (size.height < compactHeight && size.width > size.height)) {
      return SmartNavLayoutType.rail;
    }
    return size.width >= floating
        ? SmartNavLayoutType.floatingBar
        : SmartNavLayoutType.bottomBar;
  }
}
