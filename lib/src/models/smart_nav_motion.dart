import 'package:flutter/widgets.dart';

import '../core/enums.dart';

/// Timing and strength of the animations.
@immutable
class SmartNavMotion {
  /// Creates a motion.
  const SmartNavMotion({
    this.duration = const Duration(milliseconds: 420),
    this.reverseDuration,
    this.curve = Curves.easeInOutCubicEmphasized,
    this.reverseCurve,
    this.stiffness = 320,
    this.damping = 26,
    this.intensity = 1,
    this.interruption = SmartNavInterruption.blend,
    this.respectReducedMotion = true,
  }) : assert(stiffness > 0),
       assert(damping > 0),
       assert(intensity >= 0 && intensity <= 2);

  /// How long an item takes to become selected. Springs ignore it.
  final Duration duration;

  /// How long an item takes to lose the selection. Defaults to [duration].
  final Duration? reverseDuration;

  /// The curve of animations that are not springs.
  final Curve curve;

  /// The curve while losing the selection. Defaults to [curve].
  final Curve? reverseCurve;

  /// How hard the spring pulls. Higher is faster.
  final double stiffness;

  /// How much the spring is slowed. Lower swings more.
  final double damping;

  /// The strength of stretching, scaling and similar effects, from 0 to 2.
  final double intensity;

  /// What happens when the selection changes during an animation.
  final SmartNavInterruption interruption;

  /// Whether motion stops when the system asks for less motion.
  final bool respectReducedMotion;

  /// A copy with other values.
  SmartNavMotion copyWith({
    Duration? duration,
    Duration? reverseDuration,
    Curve? curve,
    Curve? reverseCurve,
    double? stiffness,
    double? damping,
    double? intensity,
    SmartNavInterruption? interruption,
    bool? respectReducedMotion,
  }) => SmartNavMotion(
    duration: duration ?? this.duration,
    reverseDuration: reverseDuration ?? this.reverseDuration,
    curve: curve ?? this.curve,
    reverseCurve: reverseCurve ?? this.reverseCurve,
    stiffness: stiffness ?? this.stiffness,
    damping: damping ?? this.damping,
    intensity: intensity ?? this.intensity,
    interruption: interruption ?? this.interruption,
    respectReducedMotion: respectReducedMotion ?? this.respectReducedMotion,
  );

  @override
  bool operator ==(Object other) =>
      other is SmartNavMotion &&
      other.duration == duration &&
      other.reverseDuration == reverseDuration &&
      other.curve == curve &&
      other.reverseCurve == reverseCurve &&
      other.stiffness == stiffness &&
      other.damping == damping &&
      other.intensity == intensity &&
      other.interruption == interruption &&
      other.respectReducedMotion == respectReducedMotion;

  @override
  int get hashCode => Object.hash(
    duration,
    reverseDuration,
    curve,
    reverseCurve,
    stiffness,
    damping,
    intensity,
    interruption,
    respectReducedMotion,
  );
}
