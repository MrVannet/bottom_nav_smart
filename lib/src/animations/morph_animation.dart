import 'dart:math' as math;
import 'dart:ui';

/// [rect], shrunk to a drop in the middle of its way.
Rect dropRect(Rect rect, double travel, double amount) {
  final s = (math.sin(math.pi * travel) * amount).clamp(0.0, 0.9);
  final side = math.min(rect.width, rect.height) * (1 - s * 0.6);
  return Rect.fromCenter(
    center: rect.center,
    width: lerpDouble(rect.width, side, s)!,
    height: lerpDouble(rect.height, side, s)!,
  );
}

/// A closed, wavy shape inside [rect].
///
/// The number of waves depends on [position], so the shape changes while the
/// selection moves from one item to the next.
Path wavyPath(Rect rect, double position, double waviness) {
  const steps = 72;
  final low = position.floorToDouble();
  final t = position - low;
  double wave(double index, double angle) =>
      math.cos((3 + index.abs() % 4) * angle + index);
  final path = Path();
  for (var i = 0; i < steps; i++) {
    final angle = 2 * math.pi * i / steps;
    final mixed = wave(low, angle) * (1 - t) + wave(low + 1, angle) * t;
    final r = (1 + waviness * mixed) / (1 + waviness);
    final x = rect.center.dx + math.cos(angle) * r * rect.width / 2;
    final y = rect.center.dy + math.sin(angle) * r * rect.height / 2;
    i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
  }
  return path..close();
}
