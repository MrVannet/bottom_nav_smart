import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/smart_nav_config.dart';
import '../../painters/gradient_border_painter.dart';
import '../../painters/surface_painter.dart';
import '../../themes/smart_nav_palette.dart';
import '../../widgets/ambient_loop.dart';
import '../../widgets/smart_indicator.dart';
import '../smart_nav_details.dart';
import '../smart_nav_style_delegate.dart';

/// A gradient surface, which can turn, with an optional gradient border.
class GradientStyle extends SmartNavStyleDelegate {
  /// Creates the style.
  const GradientStyle();

  @override
  SmartNavStyleSpec spec(SmartNavConfig config) => const SmartNavStyleSpec(
    floating: true,
    animation: SmartNavAnimation.elastic,
    elevation: 10,
    iconOnIndicator: true,
    labelOnIndicator: true,
  );

  @override
  SmartNavPalette palette(ColorScheme scheme) {
    final dark = scheme.brightness == Brightness.dark;
    final onColor = dark ? scheme.onPrimaryContainer : scheme.onPrimary;
    return SmartNavPalette.of(scheme).copyWith(
      background: dark ? scheme.primaryContainer : scheme.primary,
      active: onColor,
      inactive: onColor,
      indicator: dark ? const Color(0x1FFFFFFF) : const Color(0x33000000),
      onIndicator: onColor,
      focus: onColor,
    );
  }

  /// The gradient of [details]: the configured one, or colours of [scheme].
  static Gradient gradientOf(ColorScheme scheme, SmartNavDetails details) {
    final dark = scheme.brightness == Brightness.dark;
    return details.config.gradient.background ??
        LinearGradient(
          colors: dark
              ? [scheme.primaryContainer, scheme.tertiaryContainer]
              : [scheme.primary, scheme.tertiary],
        );
  }

  @override
  Widget background(BuildContext context, SmartNavDetails details) {
    final config = details.config.gradient;
    if (details.highContrast) {
      return CustomPaint(painter: SurfacePainter.plain(details));
    }
    final gradient = gradientOf(Theme.of(context).colorScheme, details);
    Widget surface(double turn) => CustomPaint(
      painter: SurfacePainter.plain(
        details,
        gradient: gradient is LinearGradient && turn > 0
            ? LinearGradient(
                begin: gradient.begin,
                end: gradient.end,
                colors: gradient.colors,
                stops: gradient.stops,
                tileMode: gradient.tileMode,
                transform: GradientRotation(turn * 2 * math.pi),
              )
            : gradient,
      ),
      foregroundPainter: config.border == null
          ? null
          : GradientBorderPainter(
              gradient: config.border!,
              width: config.borderWidth,
              radius: details.radius,
            ),
    );
    return RepaintBoundary(
      child: AmbientLoop(
        enabled: config.animate && !details.engine.reduced,
        period: config.period,
        builder: (context, turn) => surface(turn),
      ),
    );
  }

  @override
  Widget indicator(BuildContext context, SmartNavDetails details) =>
      SmartIndicator.box(
        details: details,
        gradient: details.highContrast
            ? null
            : details.config.gradient.indicator,
      );
}
