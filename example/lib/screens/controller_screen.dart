import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../app/design.dart';
import '../app/samples.dart';
import '../widgets/common.dart';

class ControllerScreen extends StatefulWidget {
  const ControllerScreen({super.key});

  @override
  State<ControllerScreen> createState() => _ControllerScreenState();
}

class _ControllerScreenState extends State<ControllerScreen> {
  final _controller = SmartNavController();
  int _cart = 3;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DemoPage(
    title: 'Controller',
    bar: SmartBottomNavigationBar(
      items: sampleItems,
      controller: _controller,
      style: SmartNavStyle.dynamicIsland,
    ),
    children: [
      ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => Section(
          title: 'State',
          child: Text(
            'selectedId: ${_controller.selectedId}\n'
            'selectedIndex: ${_controller.selectedIndex}\n'
            'isVisible: ${_controller.isVisible}\n'
            'isExpanded: ${_controller.isExpanded}',
          ),
        ),
      ),
      Wrap(
        spacing: Gaps.s,
        runSpacing: Gaps.s,
        children: [
          for (final (label, action) in [
            ('selectIndex(1)', () => _controller.selectIndex(1)),
            ("selectItem('profile')", () => _controller.selectItem('profile')),
            ('show()', _controller.show),
            ('hide()', _controller.hide),
            ('toggle()', _controller.toggle),
            ('toggleExpanded()', _controller.toggleExpanded),
            (
              "updateBadge('cart', …)",
              () => _controller.updateBadge('cart', ++_cart),
            ),
          ])
            FilledButton.tonal(onPressed: action, child: Text(label)),
        ],
      ),
      const CodeBlock('''
final controller = SmartNavController(initialIndex: 0);

controller.selectItem('profile');
controller.hide();
controller.updateBadge('cart', 5);

@override
void dispose() {
  controller.dispose();
  super.dispose();
}'''),
    ],
  );
}
