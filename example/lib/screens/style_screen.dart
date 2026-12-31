import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../app/design.dart';
import '../app/samples.dart';
import '../widgets/common.dart';

/// One style at the bottom of a real page.
class StyleScreen extends StatefulWidget {
  const StyleScreen({super.key, required this.style});

  final SmartNavStyle style;

  @override
  State<StyleScreen> createState() => _StyleScreenState();
}

class _StyleScreenState extends State<StyleScreen> {
  final _controller = SmartNavController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (name, text) = describe(widget.style);
    return DemoPage(
      title: name,
      subtitle: text,
      bar: StyleBar(style: widget.style, controller: _controller),
      children: [
        ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => Container(
            height: 200,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: heroGradient(Theme.of(context).colorScheme),
              borderRadius: BorderRadius.circular(cardRadius),
            ),
            child: Text(
              _controller.selectedItem?.label ?? '',
              style: Theme.of(context).textTheme.displaySmall
                  ?.copyWith(color: Colors.white),
            ),
          ),
        ),
        CodeBlock('''
SmartBottomNavigationBar(
  style: SmartNavStyle.${widget.style.name},
  currentIndex: index,
  onTap: (value) => setState(() => index = value),
  items: items,
)'''),
        for (var i = 0; i < 4; i++)
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(cardRadius),
            ),
          ),
      ],
    );
  }
}
