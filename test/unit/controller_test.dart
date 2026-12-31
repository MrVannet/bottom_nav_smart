import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../helpers.dart';

void main() {
  late SmartNavController controller;
  late int notified;

  SmartNavController create({int index = 0, List<SmartNavItem>? list}) {
    controller = SmartNavController(initialIndex: index, items: list ?? items);
    notified = 0;
    controller.addListener(() => notified++);
    addTearDown(controller.dispose);
    return controller;
  }

  test('selects by position and by id, and notifies once', () {
    create();
    expect(controller.selectIndex(1), isTrue);
    expect(controller.selectedId, 'explore');
    expect(controller.selectItem('profile'), isTrue);
    expect(controller.selectedIndex, 4);
    expect(controller.selectedItem!.label, 'Profile');
    expect(notified, 2);
    expect(controller.selectItem('profile'), isTrue);
    expect(notified, 2);
  });

  test('refuses invalid, unknown, hidden and disabled items', () {
    create();
    controller
      ..setItemEnabled('explore', false)
      ..setItemVisible('cart', false);
    notified = 0;
    expect(controller.selectIndex(-1), isFalse);
    expect(controller.selectIndex(99), isFalse);
    expect(controller.selectItem('nothing'), isFalse);
    expect(controller.selectItem('explore'), isFalse);
    expect(controller.selectItem('cart'), isFalse);
    expect(controller.selectedId, 'home');
    expect(notified, 0);
  });

  test('an initial position that is too large selects the last item', () {
    expect(create(index: 50).selectedId, 'profile');
  });

  test('keeps the selected id when items are added and moved', () {
    create(index: 2);
    controller.addItem(
      const SmartNavItem(id: 'new', icon: Icons.add, label: 'New'),
      index: 0,
    );
    expect((controller.selectedId, controller.selectedIndex), ('cart', 3));
    controller.moveItem(3, 0);
    expect((controller.selectedId, controller.selectedIndex), ('cart', 0));
    expect(controller.items.map((item) => item.id).take(2), ['cart', 'new']);
    expect(() => controller.moveItem(40, 0), throwsRangeError);
  });

  test('selects a neighbour when the selected item goes away', () {
    create(index: 2);
    expect(controller.removeItem('cart'), isTrue);
    expect(controller.selectedId, 'inbox');
    controller.setItemVisible('inbox', false);
    expect(controller.selectedId, 'profile');
    expect(controller.removeItem('nothing'), isFalse);
    expect(controller.updateItem('nothing', (item) => item), isFalse);
  });

  test('has no selection when every item is hidden', () {
    create(list: plain(1));
    controller.setItemVisible('i0', false);
    expect((controller.selectedIndex, controller.selectedId), (-1, null));
    controller.setItemVisible('i0', true);
    expect(controller.selectedId, 'i0');
  });

  test('keeps the selection while the items are loaded again', () {
    create(index: 3);
    controller.setItems(const []);
    expect(controller.selectedItem, isNull);
    controller.setItems(items);
    expect(controller.selectedId, 'inbox');
  });

  test('remembers a selection made before there are items', () {
    final early = SmartNavController()..selectIndex(2);
    addTearDown(early.dispose);
    expect(early.selectIndex(2), isTrue);
    expect(early.syncItems(items), isFalse);
    expect(early.selectedId, 'cart');
    final byId = SmartNavController()
      ..selectItem('profile')
      ..syncItems(items);
    addTearDown(byId.dispose);
    expect(byId.selectedIndex, 4);
  });

  test('sets, clears and removes badges', () {
    create();
    controller
      ..updateBadge('cart', 7)
      ..updateBadge('cart', 7);
    expect(notified, 1);
    expect(controller.items[2].effectiveBadge.count, 7);
    controller
      ..clearBadge('cart')
      ..clearBadge('cart');
    expect(notified, 2);
    expect(controller.items[2].effectiveBadge.count, 3);
    controller.updateBadge('inbox', 2);
    expect(controller.items[3].effectiveBadge.type, SmartBadgeType.count);
  });

  test('shows, hides and expands', () {
    create();
    controller
      ..hide()
      ..hide();
    expect((controller.isVisible, notified), (false, 1));
    controller
      ..toggle()
      ..collapse()
      ..toggleExpanded()
      ..show()
      ..expand();
    expect((controller.isVisible, controller.isExpanded), (true, true));
    expect(notified, 4);
  });

  test('items can only be changed by their owner', () {
    final other = SmartNavController();
    addTearDown(other.dispose);
    expect(() => other.addItem(items.first), throwsStateError);
    expect(() => other.removeItem('home'), throwsStateError);
  });

  test('ids must be unique', () {
    expect(
      () => SmartNavController(items: [items.first, items.first]),
      throwsAssertionError,
    );
  });

  test('does nothing after dispose', () {
    final controller = SmartNavController(items: items)
      ..dispose()
      ..dispose()
      ..show()
      ..hide()
      ..collapse()
      ..updateBadge('cart', 1)
      ..setItems(const []);
    expect(controller.isDisposed, isTrue);
    expect(controller.selectIndex(1), isFalse);
    expect(controller.selectItem('cart'), isFalse);
    expect(controller.items.length, 5);
  });
}
