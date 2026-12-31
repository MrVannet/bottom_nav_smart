import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../app/design.dart';
import '../app/samples.dart';
import '../widgets/common.dart';

class ResponsiveScreen extends StatefulWidget {
  const ResponsiveScreen({super.key});

  @override
  State<ResponsiveScreen> createState() => _ResponsiveScreenState();
}

class _ResponsiveScreenState extends State<ResponsiveScreen> {
  static const _windows = <String, Size>{
    'Phone': Size(390, 780),
    'Foldable': Size(650, 760),
    'Tablet': Size(900, 700),
    'Desktop': Size(1280, 760),
  };

  String _window = 'Phone';
  bool _rtl = false;

  @override
  Widget build(BuildContext context) {
    final size = _windows[_window]!;
    return DemoPage(
      title: 'Responsive',
      subtitle: 'One widget. The window decides between bar and rail.',
      children: [
        ChoiceChips(
          values: _windows.keys.toList(),
          selected: _window,
          nameOf: (value) => value,
          onSelected: (value) => setState(() => _window = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Right to left'),
          value: _rtl,
          onChanged: (value) => setState(() => _rtl = value),
        ),
        SizedBox(
          height: 440,
          child: FittedBox(
            child: Container(
              width: size.width,
              height: size.height,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
              ),
              child: MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(size: size, padding: EdgeInsets.zero),
                child: Directionality(
                  textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
                  child: const SmartAdaptiveNavigation(
                    items: sampleItems,
                    style: SmartNavStyle.material3,
                    body: ArtBackground(),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Gaps.s),
        const CodeBlock('''
SmartAdaptiveNavigation(
  breakpoints: const SmartNavBreakpoints(
    floating: 480,
    rail: 720,
    extendedRail: 1200,
  ),
  currentIndex: index,
  onTap: (value) => setState(() => index = value),
  items: items,
  body: page,
)'''),
      ],
    );
  }
}
