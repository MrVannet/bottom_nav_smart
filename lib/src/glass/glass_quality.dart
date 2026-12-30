import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../core/enums.dart';

/// Chooses the quality of [SmartGlassQuality.auto] and lowers it on devices
/// that draw too slowly.
///
/// It looks at how long the raster thread needs for each frame. When more than
/// half of the last 60 frames took longer than [budget], the quality goes down
/// one level. It does not go up again until the app restarts or [reset] is
/// called, so that the glass does not flicker between levels.
class SmartGlassQualityMonitor extends ValueNotifier<SmartGlassQuality> {
  /// Creates a monitor. Apps normally use [instance].
  SmartGlassQualityMonitor({this.budget = const Duration(milliseconds: 18)})
    : super(_initial());

  /// The monitor that every glass surface shares.
  static final SmartGlassQualityMonitor instance = SmartGlassQualityMonitor();

  /// The longest raster time of a frame that counts as smooth.
  final Duration budget;

  static const _window = 60;
  final List<bool> _slow = [];
  int _users = 0;

  static SmartGlassQuality _initial() => switch (defaultTargetPlatform) {
    _ when kIsWeb => SmartGlassQuality.medium,
    TargetPlatform.iOS || TargetPlatform.macOS => SmartGlassQuality.high,
    _ => SmartGlassQuality.medium,
  };

  /// Starts measuring for one more surface.
  void attach() {
    if (_users++ == 0) {
      SchedulerBinding.instance.addTimingsCallback(_onTimings);
    }
  }

  /// Stops measuring for one surface.
  void detach() {
    if (--_users == 0) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    }
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      addRasterTime(timing.rasterDuration);
    }
  }

  /// Counts one frame.
  @visibleForTesting
  void addRasterTime(Duration time) {
    if (value == SmartGlassQuality.low) return;
    _slow.add(time > budget);
    if (_slow.length < _window) return;
    if (_slow.where((slow) => slow).length > _window / 2) {
      _slow.clear();
      value = value == SmartGlassQuality.high
          ? SmartGlassQuality.medium
          : SmartGlassQuality.low;
    } else {
      _slow.removeAt(0);
    }
  }

  /// Goes back to the level of the platform.
  void reset() {
    _slow.clear();
    value = _initial();
  }

  /// The level to draw: [wanted], without `auto`, and `low` when the user
  /// asked for more contrast.
  SmartGlassQuality resolve(
    SmartGlassQuality wanted, {
    bool highContrast = false,
  }) => highContrast
      ? SmartGlassQuality.low
      : wanted == SmartGlassQuality.auto
      ? value
      : wanted;
}
