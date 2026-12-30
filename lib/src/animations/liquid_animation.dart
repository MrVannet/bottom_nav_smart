import 'dart:math' as math;

import 'package:flutter/animation.dart';

import '../core/smart_nav_geometry.dart';

/// An area whose front runs ahead of its back, like a drop that is pulled.
Rect liquidRect(
  List<Rect> rects, {
  required double from,
  required double to,
  required double travel,
  double intensity = 1,
}) {
  final spread = 0.45 * intensity.clamp(0.0, 1.0);
  double part(double start, double end) =>
      ((travel - start) / (end - start)).clamp(0.0, 1.0);
  final front = Curves.easeOut.transform(part(0, 1 - spread));
  final back = Curves.easeIn.transform(part(spread, 1));
  final joined = SmartNavGeometry.rectAt(
    rects,
    from + (to - from) * front,
  ).expandToInclude(SmartNavGeometry.rectAt(rects, from + (to - from) * back));
  final thin = 0.22 * intensity * math.sin(math.pi * travel);
  return Rect.fromCenter(
    center: joined.center,
    width: joined.width,
    height: joined.height * (1 - thin),
  );
}

/// [rect] under a finger: larger, like a lens, and stretched by its [speed] in
/// items per second. [grip] is how firmly the finger holds it, from 0 to 1.
Rect lensRect(
  Rect rect, {
  required double grip,
  required double speed,
  double intensity = 1,
}) {
  // Large enough to stand out above and below the bar.
  final swell = 0.34 * math.min(intensity, 1.2) * grip;
  final stretch = 0.24 * intensity * grip * (speed.abs() / 12).clamp(0.0, 1.0);
  return Rect.fromCenter(
    center: rect.center,
    width: rect.width * (1 + swell + stretch),
    height: rect.height * (1 + swell - stretch * 0.5),
  );
}

/// [rect], wider and flatter in the middle of its way.
Rect stretchRect(Rect rect, double travel, double amount) {
  final s = math.sin(math.pi * travel) * amount;
  return Rect.fromCenter(
    center: rect.center,
    width: rect.width * (1 + s),
    height: rect.height * (1 - s * 0.45),
  );
}
