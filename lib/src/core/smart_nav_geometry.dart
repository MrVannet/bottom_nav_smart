import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Where the items are inside the bar or rail.
@immutable
class SmartNavGeometry {
  /// Places [rest].length items next to each other between [start] and
  /// [start] + [extent].
  const SmartNavGeometry({
    required this.rest,
    required this.grown,
    required this.start,
    required this.extent,
    required this.cross,
    this.crossStart = 0,
    this.gapIndex = -1,
    this.gap = 0,
    this.mirrored = false,
    this.vertical = false,
  });

  /// The size of each item along the bar while not selected.
  final List<double> rest;

  /// The size of each item along the bar while selected.
  final List<double> grown;

  /// Where the first item starts.
  final double start;

  /// The room for all items and the gap.
  final double extent;

  /// The size of the items across the bar.
  final double cross;

  /// Where the items start across the bar.
  final double crossStart;

  /// The gap is before the item with this index. -1 for no gap.
  final int gapIndex;

  /// The size of the gap.
  final double gap;

  /// Whether the first item is at the right.
  final bool mirrored;

  /// Whether the items are below each other.
  final bool vertical;

  /// The number of items.
  int get count => rest.length;

  /// The areas of all items. [progress] is how far each item is selected.
  List<Rect> rects(double Function(int index) progress) {
    final sizes = [
      for (var i = 0; i < count; i++)
        lerpDouble(rest[i], grown[i], progress(i).clamp(0, 1))!,
    ];
    final total = sizes.fold(0.0, (a, b) => a + b);
    final scale = total <= 0 ? 1.0 : (extent - gap) / total;
    var offset = 0.0;
    return [
      for (var i = 0; i < count; i++)
        () {
          if (i == gapIndex) offset += gap;
          final size = sizes[i] * scale;
          final rect = _rect(offset, size);
          offset += size;
          return rect;
        }(),
    ];
  }

  Rect _rect(double offset, double size) {
    if (vertical) {
      return Rect.fromLTWH(crossStart, start + offset, cross, size);
    }
    final x = mirrored ? extent - offset - size : offset;
    return Rect.fromLTWH(start + x, crossStart, size, cross);
  }

  /// The centre of the gap along the bar.
  double gapCenter(List<Rect> rects) {
    if (count == 0) return start + extent / 2;
    if (gapIndex >= count) {
      final last = rects.last;
      return mirrored ? last.left - gap / 2 : last.right + gap / 2;
    }
    final next = rects[math.max(0, gapIndex)];
    return mirrored ? next.right + gap / 2 : next.left - gap / 2;
  }

  /// The area at a position between two items. Slightly beyond the first and
  /// last item for a spring that overshoots.
  static Rect rectAt(List<Rect> rects, double position) {
    if (rects.isEmpty) return Rect.zero;
    final last = rects.length - 1;
    final low = position.floor().clamp(0, last);
    final high = math.min(low + 1, last);
    final rect = Rect.lerp(
      rects[low],
      rects[high],
      (position - low).clamp(0.0, 1.0),
    )!;
    final beyond = position < 0 ? position : math.max(0.0, position - last);
    if (beyond == 0) return rect;
    final next = rects.length < 2
        ? Offset(rect.width, 0)
        : rects[1].center - rects[0].center;
    return rect.shift(next * beyond.clamp(-0.12, 0.12));
  }

  /// The position, between the items, that is closest to [point].
  static double positionAt(List<Rect> rects, Offset point, bool vertical) {
    if (rects.length < 2) return 0;
    double along(Offset o) => vertical ? o.dy : o.dx;
    final target = along(point);
    var best = 0.0;
    var bestDistance = double.infinity;
    for (var i = 0; i < rects.length - 1; i++) {
      final a = along(rects[i].center);
      final b = along(rects[i + 1].center);
      if (a == b) continue;
      final t = ((target - a) / (b - a)).clamp(0.0, 1.0);
      final distance = (a + (b - a) * t - target).abs();
      if (distance < bestDistance) {
        bestDistance = distance;
        best = i + t;
      }
    }
    return best;
  }
}
