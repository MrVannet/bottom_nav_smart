import 'package:flutter/widgets.dart';

import '../core/enums.dart';
import 'smart_animation_engine.dart';

/// Runs the animations of one navigation widget.
///
/// It keeps one controller for the indicator, one for effects that run once,
/// and one per item, and reuses them for every selection.
class SmartNavAnimator extends ChangeNotifier {
  /// Creates an animator.
  SmartNavAnimator(this._vsync)
    : position = AnimationController.unbounded(vsync: _vsync),
      pulse = AnimationController(vsync: _vsync, value: 1) {
    position
      ..addListener(notifyListeners)
      ..addStatusListener(_onStatus);
    pulse.addListener(notifyListeners);
  }

  final TickerProvider _vsync;

  /// The place of the indicator, counted in items.
  final AnimationController position;

  /// Runs from 0 to 1 once per selection.
  final AnimationController pulse;

  final Map<String, AnimationController> _items = {};
  List<String> _ids = const [];
  double _from = 0;
  double _to = 0;
  int _selected = -1;
  int? _pending;
  bool _dragging = false;
  SmartAnimationEngine _engine = const SmartAnimationEngine(
    animation: SmartNavAnimation.none,
  );

  /// Where the current movement started.
  double get from => _from;

  /// Where the current movement ends.
  double get to => _to;

  /// Whether a finger or pointer holds the indicator.
  bool get isDragging => _dragging;

  /// How far the item with [id] is selected.
  Animation<double> progress(String id) =>
      _items[id] ?? const AlwaysStoppedAnimation(0);

  /// Applies the shown items and the selection, -1 for none.
  void update({
    required List<String> ids,
    required int selected,
    required SmartAnimationEngine engine,
  }) {
    _engine = engine;
    final previousId = _idAt(_selected);
    final firstBuild = _ids.isEmpty;
    final sameItem = selected >= 0 && previousId == _elementAt(ids, selected);
    for (final id in _items.keys.toList()) {
      if (!ids.contains(id)) _items.remove(id)!.dispose();
    }
    for (final (i, id) in ids.indexed) {
      _items[id] ??= AnimationController(
        vsync: _vsync,
        value: i == selected ? 1 : 0,
      )..addListener(notifyListeners);
    }
    final moved = !_equal(ids, _ids);
    _ids = List.of(ids);
    if (selected < 0) {
      _selected = -1;
      _pending = null;
      _driveItems();
      return;
    }
    if (firstBuild || _selected < 0 || (sameItem && moved)) {
      // The item itself changed place, or there was no indicator to move.
      _pending = null;
      _selected = selected;
      _jump();
      _driveItems();
    } else if (selected != _selected || !sameItem) {
      // Another item can also take the place of a removed one.
      _select(selected);
    } else if (_pending != null) {
      // The app went back to the item that the animation is moving to.
      _pending = null;
    }
  }

  String? _idAt(int index) => _elementAt(_ids, index);

  static String? _elementAt(List<String> list, int index) =>
      index < 0 || index >= list.length ? null : list[index];

  static bool _equal(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _select(int selected) {
    if (position.isAnimating && !_dragging) {
      switch (_engine.motion.interruption) {
        case SmartNavInterruption.blend:
          break;
        case SmartNavInterruption.restart:
          position.value = _to;
          for (final (i, id) in _ids.indexed) {
            _items[id]!.value = i == _selected ? 1 : 0;
          }
        case SmartNavInterruption.finish:
          _pending = selected;
          return;
      }
    }
    _go(selected);
  }

  void _go(int selected) {
    _pending = null;
    _dragging = false;
    _selected = selected;
    _from = position.value;
    _to = selected.toDouble();
    _engine.drive(position, _to);
    if (_engine.isStill) {
      pulse.value = 1;
    } else {
      pulse
        ..duration = _engine.motion.duration * 1.4
        ..forward(from: 0);
    }
    _driveItems();
  }

  void _jump() {
    _dragging = false;
    _from = _to = _selected.toDouble();
    position.value = _to;
  }

  void _driveItems() {
    for (final (i, id) in _ids.indexed) {
      final controller = _items[id]!;
      final target = i == _selected ? 1.0 : 0.0;
      if (controller.value == target && !controller.isAnimating) continue;
      _engine.driveItem(controller, i == _selected);
    }
  }

  void _onStatus(AnimationStatus status) {
    if (!status.isCompleted) return;
    if (_pending case final int next when next < _ids.length) _go(next);
  }

  /// Moves the indicator with a finger or pointer.
  void drag(double to) {
    if (_ids.isEmpty || _selected < 0) return;
    _dragging = true;
    _pending = null;
    _from = _to = to;
    position.value = to;
  }

  /// Lets the indicator go back to the selected item.
  void release() {
    if (!_dragging) return;
    _dragging = false;
    if (_selected < 0) return;
    _from = position.value;
    _to = _selected.toDouble();
    _engine.drive(position, _to);
  }

  @override
  void dispose() {
    position.dispose();
    pulse.dispose();
    for (final controller in _items.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
