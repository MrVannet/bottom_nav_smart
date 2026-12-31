import 'dart:math' as math;

import 'package:flutter/physics.dart';

/// Follows a [target] that keeps moving, such as a finger.
///
/// One simulation runs for the whole gesture. Starting an animation for every
/// movement of the finger would stall, because an animation does not move in
/// its first frame.
class FollowSimulation extends Simulation {
  /// Starts at [start] and moves to [target].
  FollowSimulation({required double start, required this.target}) : _x = start;

  /// The time in seconds in which about two thirds of the distance are made.
  static const double _lag = 0.028;

  /// Where to go. It can change at any time.
  double target;

  double _x;
  double _velocity = 0;
  double _time = 0;

  @override
  double x(double time) {
    final elapsed = time - _time;
    if (elapsed > 0) {
      _time = time;
      // The same path at every frame rate.
      final next = target + (_x - target) * math.exp(-elapsed / _lag);
      _velocity = (next - _x) / elapsed;
      _x = next;
    }
    return _x;
  }

  @override
  double dx(double time) => _velocity;

  // The finger may move again. Letting go ends it.
  @override
  bool isDone(double time) => false;
}
