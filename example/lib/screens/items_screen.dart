import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../app/design.dart';
import '../app/samples.dart';
import '../widgets/common.dart';

/// Changes items and badges while the bar shows.
class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  // The controller owns the items here.
  final _controller = SmartNavController(items: sampleItems);
  int _added = 0;

  static const _icons = [
    Icons.star_outline_rounded,
    Icons.bolt_rounded,
    Icons.music_note_rounded,
    Icons.map_outlined,
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final number = ++_added;
    _controller.addItem(
      SmartNavItem(
        id: 'new$number',
        icon: _icons[number % _icons.length],
        label: 'New $number',
      ),
    );
  }

  Future<void> _rename(SmartNavItem item) async {
    final text = TextEditingController(text: item.label);
    final label = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename item'),
        content: TextField(
          controller: text,
          autofocus: true,
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, text.text),
            child: const Text('Rename'),
          ),
        ],
      ),
    );
    if (label != null && label.trim().isNotEmpty) {
      _controller.updateItem(
        item.id,
        (item) => item.copyWith(label: label.trim()),
      );
    }
  }

  SmartBadgeConfig _badge(SmartBadgeType type) => switch (type) {
    SmartBadgeType.count => const SmartBadgeConfig(count: 1),
    SmartBadgeType.dot => const SmartBadgeConfig.dot(semanticLabel: 'New'),
    SmartBadgeType.text => const SmartBadgeConfig.text('New'),
    SmartBadgeType.icon => const SmartBadgeConfig.icon(Icons.check_rounded),
    SmartBadgeType.custom => const SmartBadgeConfig.custom(
      semanticLabel: 'Hot',
      child: Icon(
        Icons.local_fire_department,
        size: 16,
        color: Color(0xFFEA580C),
      ),
    ),
    SmartBadgeType.progress => const SmartBadgeConfig.progress(0.7),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final items = _controller.items;
      return DemoPage(
        title: 'Item editor',
        subtitle:
            'Drag to reorder. The selected item stays selected, because it is '
            'known by its id.',
        bar: SmartBottomNavigationBar(
          controller: _controller,
          style: SmartNavStyle.pill,
        ),
        children: [
          Card(
            child: ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onReorderItem: _controller.moveItem,
              children: [for (final item in items) _row(item)],
            ),
          ),
          Row(
            children: [
              FilledButton.icon(
                onPressed: items.length < 7 ? _add : null,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add item'),
              ),
              const SizedBox(width: Gaps.s),
              TextButton(
                onPressed: () => _controller.setItems(sampleItems),
                child: const Text('Reset'),
              ),
            ],
          ),
          const CodeBlock('''
final controller = SmartNavController(items: items);

controller.addItem(item);
controller.removeItem('cart');
controller.moveItem(0, 2);
controller.setItemVisible('inbox', false);
controller.updateItem('home', (item) => item.copyWith(label: 'Start'));
controller.updateBadge('cart', 5);'''),
        ],
      );
    },
  );

  Widget _row(SmartNavItem item) => ListTile(
    key: ValueKey(item.id),
    selected: item.id == _controller.selectedId,
    leading: Icon(item.icon),
    title: Text(item.label),
    subtitle: Wrap(
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: item.visible ? 'Hide ${item.label}' : 'Show ${item.label}',
          onPressed: () => _controller.setItemVisible(item.id, !item.visible),
          icon: Icon(
            item.visible
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: item.enabled
              ? 'Disable ${item.label}'
              : 'Enable ${item.label}',
          onPressed: () => _controller.setItemEnabled(item.id, !item.enabled),
          icon: Icon(
            item.enabled ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: 'Add one to the badge of ${item.label}',
          onPressed: () => _controller.updateBadge(
            item.id,
            (item.effectiveBadge.count ?? 0) + 1,
          ),
          icon: const Icon(Icons.exposure_plus_1_rounded),
        ),
        PopupMenuButton<SmartBadgeType>(
          tooltip: 'Badge of ${item.label}',
          icon: const Icon(Icons.new_releases_outlined),
          onSelected: (type) => _controller
            ..clearBadge(item.id)
            ..updateItem(item.id, (item) => item.copyWith(badge: _badge(type))),
          itemBuilder: (context) => [
            for (final type in SmartBadgeType.values)
              PopupMenuItem(value: type, child: Text(type.name)),
          ],
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: 'Rename ${item.label}',
          onPressed: () => _rename(item),
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: 'Remove ${item.label}',
          onPressed: () => _controller.removeItem(item.id),
          icon: const Icon(Icons.delete_outline_rounded),
        ),
      ],
    ),
  );
}
