import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../core/enums.dart';

/// The look of the glass.
///
/// This is an approximation drawn by Flutter, not a native material.
@immutable
class SmartGlassConfig {
  /// Creates a glass look.
  const SmartGlassConfig({
    this.blur = 20,
    this.opacity = 0.15,
    this.borderRadius = 32,
    this.borderWidth = 1,
    this.refraction = 0.2,
    this.reflection = 0.3,
    this.highlightIntensity = 0.5,
    this.tint,
    this.dynamicLighting = true,
    this.adaptiveContrast = true,
    this.quality = SmartGlassQuality.auto,
  }) : assert(blur >= 0),
       assert(opacity >= 0 && opacity <= 1),
       assert(refraction >= 0 && refraction <= 1),
       assert(reflection >= 0 && reflection <= 1),
       assert(highlightIntensity >= 0 && highlightIntensity <= 1);

  /// How strongly the page behind is blurred.
  final double blur;

  /// How much [tint] covers the page behind, from 0 to 1.
  final double opacity;

  /// The corner radius while floating.
  final double borderRadius;

  /// The width of the bright edge.
  final double borderWidth;

  /// The strength of the coloured bands at the edge, from 0 to 1.
  ///
  /// They imitate refraction. It also sets how far the clear lens over a moving
  /// selection bends what is behind it. The bar itself bends nothing.
  final double refraction;

  /// The strength of the light along the edges, from 0 to 1.
  final double reflection;

  /// The strength of the bright spot, from 0 to 1.
  final double highlightIntensity;

  /// The colour of the glass. Defaults to the background of the theme.
  final Color? tint;

  /// Whether the bright spot follows the selected item.
  final bool dynamicLighting;

  /// Whether to add tint, so that labels stay readable on busy pages.
  final bool adaptiveContrast;

  /// How much work the glass does.
  final SmartGlassQuality quality;

  /// The opacity of the tint after [adaptiveContrast].
  double get effectiveOpacity =>
      adaptiveContrast ? opacity + (1 - opacity) * 0.4 : opacity;

  /// A copy with other values.
  SmartGlassConfig copyWith({
    double? blur,
    double? opacity,
    double? borderRadius,
    double? borderWidth,
    double? refraction,
    double? reflection,
    double? highlightIntensity,
    Color? tint,
    bool? dynamicLighting,
    bool? adaptiveContrast,
    SmartGlassQuality? quality,
  }) => SmartGlassConfig(
    blur: blur ?? this.blur,
    opacity: opacity ?? this.opacity,
    borderRadius: borderRadius ?? this.borderRadius,
    borderWidth: borderWidth ?? this.borderWidth,
    refraction: refraction ?? this.refraction,
    reflection: reflection ?? this.reflection,
    highlightIntensity: highlightIntensity ?? this.highlightIntensity,
    tint: tint ?? this.tint,
    dynamicLighting: dynamicLighting ?? this.dynamicLighting,
    adaptiveContrast: adaptiveContrast ?? this.adaptiveContrast,
    quality: quality ?? this.quality,
  );

  /// Blends two looks.
  static SmartGlassConfig lerp(
    SmartGlassConfig a,
    SmartGlassConfig b,
    double t,
  ) {
    double mix(double x, double y) => lerpDouble(x, y, t)!;
    final near = t < 0.5 ? a : b;
    return SmartGlassConfig(
      blur: mix(a.blur, b.blur),
      opacity: mix(a.opacity, b.opacity),
      borderRadius: mix(a.borderRadius, b.borderRadius),
      borderWidth: mix(a.borderWidth, b.borderWidth),
      refraction: mix(a.refraction, b.refraction),
      reflection: mix(a.reflection, b.reflection),
      highlightIntensity: mix(a.highlightIntensity, b.highlightIntensity),
      tint: Color.lerp(a.tint, b.tint, t),
      dynamicLighting: near.dynamicLighting,
      adaptiveContrast: near.adaptiveContrast,
      quality: near.quality,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SmartGlassConfig &&
      other.blur == blur &&
      other.opacity == opacity &&
      other.borderRadius == borderRadius &&
      other.borderWidth == borderWidth &&
      other.refraction == refraction &&
      other.reflection == reflection &&
      other.highlightIntensity == highlightIntensity &&
      other.tint == tint &&
      other.dynamicLighting == dynamicLighting &&
      other.adaptiveContrast == adaptiveContrast &&
      other.quality == quality;

  @override
  int get hashCode => Object.hash(
    blur,
    opacity,
    borderRadius,
    borderWidth,
    refraction,
    reflection,
    highlightIntensity,
    tint,
    dynamicLighting,
    adaptiveContrast,
    quality,
  );
}
