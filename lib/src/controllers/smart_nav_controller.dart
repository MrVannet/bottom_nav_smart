import 'package:flutter/foundation.dart';

import '../models/smart_nav_item.dart';

/// Controls the selection, the visibility and, optionally, the items.
///
/// Without `items`, the widget owns the items and the controller only knows
/// them. With `items`, the controller owns them, and [addItem], [removeItem]
/// and the other item methods change them.
///
/// The selection is kept by id, so it survives adding, removing and moving
/// items. When the selected item is removed or hidden, the nearest item is
/// selected instead.
///
/// Dispose the controller when you no longer need it. Calls after that do
/// nothing.
class SmartNavController extends ChangeNotifier {
  /// Creates a controller. [initialId] wins over [initialIndex].
  SmartNavController({
    int initialIndex = 0,
    String? initialId,
    List<SmartNavItem>? items,
    bool initiallyVisible = true,
    bool initiallyExpanded = true,
  }) : assert(initialIndex >= 0),
       ownsItems = items != null,
       _index = initialIndex,
       _id = initialId,
       _visible = initiallyVisible,
       _expanded = initiallyExpanded {
    if (items != null) _replace(items);
  }

  /// Whether this controller holds the items.
  final bool ownsItems;

  List<SmartNavItem> _items = const [];
  final Map<String, int> _badges = {};
  int _index;
  String? _id;
  bool _visible;
  bool _expanded;
  bool _disposed = false;

  /// The items, with the badge numbers set through [updateBadge].
  List<SmartNavItem> get items => List.unmodifiable([
    for (final item in _items)
      if (_badges[item.id] case final int count)
        item.withBadgeCount(count)
      else
        item,
  ]);

  /// The position of the selected item among all items, hidden ones included.
  /// It is -1 when every item is hidden. Without items, it is the position to
  /// select once there are items.
  int get selectedIndex => _index;

  /// The id of the selected item, or null when it is not known yet.
  String? get selectedId => _id;

  /// The selected item, or null.
  SmartNavItem? get selectedItem =>
      items.where((item) => item.id == _id).firstOrNull;

  /// Whether the bar shows.
  bool get isVisible => _visible;

  /// Whether the dynamic island is open.
  bool get isExpanded => _expanded;

  /// Whether [dispose] was called.
  bool get isDisposed => _disposed;

  /// Selects by position. Returns false for a position that does not exist, or
  /// a hidden or disabled item.
  bool selectIndex(int index) {
    if (_disposed || index < 0) return false;
    if (_items.isEmpty) {
      // Not attached yet: remember the position.
      if (index == _index && _id == null) return true;
      _index = index;
      _id = null;
      notifyListeners();
      return true;
    }
    if (index >= _items.length) return false;
    final item = _items[index];
    if (!item.enabled || !item.visible) return false;
    if (_id != item.id) {
      _index = index;
      _id = item.id;
      notifyListeners();
    }
    return true;
  }

  /// Selects by id. Returns false like [selectIndex].
  bool selectItem(String id) {
    if (_disposed) return false;
    if (_items.isEmpty) {
      if (_id != id) {
        _id = id;
        notifyListeners();
      }
      return true;
    }
    return selectIndex(_items.indexWhere((item) => item.id == id));
  }

  /// Shows the bar.
  void show() => _setVisible(true);

  /// Hides the bar.
  void hide() => _setVisible(false);

  /// Shows or hides the bar.
  void toggle() => _setVisible(!_visible);

  void _setVisible(bool value) {
    if (_disposed || _visible == value) return;
    _visible = value;
    notifyListeners();
  }

  /// Opens the dynamic island.
  void expand() => _setExpanded(true);

  /// Closes the dynamic island.
  void collapse() => _setExpanded(false);

  /// Opens or closes the dynamic island.
  void toggleExpanded() => _setExpanded(!_expanded);

  void _setExpanded(bool value) {
    if (_disposed || _expanded == value) return;
    _expanded = value;
    notifyListeners();
  }

  /// Sets the number on a badge. It wins over the number of the item until
  /// [clearBadge] is called.
  void updateBadge(String id, int count) {
    if (_disposed || _badges[id] == count) return;
    _badges[id] = count;
    notifyListeners();
  }

  /// Goes back to the number of the item itself.
  void clearBadge(String id) {
    if (_disposed || _badges.remove(id) == null) return;
    notifyListeners();
  }

  /// Replaces all items.
  void setItems(List<SmartNavItem> items) {
    if (!_canEdit()) return;
    _replace(items);
    notifyListeners();
  }

  /// Adds [item] at [index], or at the end.
  void addItem(SmartNavItem item, {int? index}) => setItems(
    [..._items]..insert((index ?? _items.length).clamp(0, _items.length), item),
  );

  /// Removes an item. Returns false when it does not exist.
  bool removeItem(String id) {
    if (!_canEdit() || !_items.any((item) => item.id == id)) return false;
    _badges.remove(id);
    setItems([
      for (final item in _items)
        if (item.id != id) item,
    ]);
    return true;
  }

  /// Moves an item, so that it ends up at [newIndex].
  void moveItem(int oldIndex, int newIndex) {
    if (!_canEdit()) return;
    RangeError.checkValidIndex(oldIndex, _items, 'oldIndex');
    final list = [..._items];
    final item = list.removeAt(oldIndex);
    setItems(list..insert(newIndex.clamp(0, list.length), item));
  }

  /// Replaces an item by what [update] returns. Returns false when it does not
  /// exist.
  bool updateItem(String id, SmartNavItem Function(SmartNavItem item) update) {
    if (!_canEdit() || !_items.any((item) => item.id == id)) return false;
    setItems([for (final item in _items) item.id == id ? update(item) : item]);
    return true;
  }

  /// Shows or hides an item.
  bool setItemVisible(String id, bool visible) =>
      updateItem(id, (item) => item.copyWith(visible: visible));

  /// Enables or disables an item.
  bool setItemEnabled(String id, bool enabled) =>
      updateItem(id, (item) => item.copyWith(enabled: enabled));

  bool _canEdit() {
    if (!ownsItems) {
      throw StateError(
        'The widget owns the items. Pass items to SmartNavController to '
        'change them through the controller.',
      );
    }
    return !_disposed;
  }

  void _replace(List<SmartNavItem> items) {
    assert(
      items.map((item) => item.id).toSet().length == items.length,
      'Item ids must be unique.',
    );
    _items = List.of(items);
    // Keep the selection for when the items arrive or come back.
    if (_items.isEmpty) return;
    final id = _id;
    var index = id == null ? _index : _items.indexWhere((i) => i.id == id);
    if (index < 0) index = _index;
    index = index.clamp(0, _items.length - 1);
    if (!_items[index].visible) index = _nearest(index);
    _index = index;
    _id = index < 0 ? null : _items[index].id;
  }

  int _nearest(int from) {
    for (var distance = 1; distance < _items.length; distance++) {
      for (final i in [from + distance, from - distance]) {
        if (i >= 0 &&
            i < _items.length &&
            _items[i].visible &&
            _items[i].enabled) {
          return i;
        }
      }
    }
    return -1;
  }

  /// Tells a controller that does not own items which ones the widget shows.
  /// Returns whether the selection changed. Does not notify. Called by the
  /// navigation widgets.
  @internal
  bool syncItems(List<SmartNavItem> items) {
    if (_disposed || ownsItems) return false;
    final (index, id) = (_index, _id);
    _replace(items);
    // Finding the id of the initial position is not a change.
    return _index != index || (id != null && _id != id);
  }

  /// Lets the navigation widgets report a change after the frame.
  @internal
  void notifyAfterSync() => notifyListeners();

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    super.dispose();
  }
}
