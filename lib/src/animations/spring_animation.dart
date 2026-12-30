import 'package:flutter/physics.dart';

import '../models/smart_nav_motion.dart';

/// A spring with the stiffness and damping of [motion].
SpringSimulation springTo(
  SmartNavMotion motion, {
  required double from,
  required double to,
  double velocity = 0,
}) => SpringSimulation(
  SpringDescription(
    mass: 1,
    stiffness: motion.stiffness,
    damping: motion.damping,
  ),
  from,
  to,
  velocity,
  tolerance: const Tolerance(distance: 0.001, velocity: 0.01),
  snapToEnd: true,
);
