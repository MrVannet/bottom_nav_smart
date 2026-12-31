import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../app/design.dart';
import '../app/samples.dart';
import '../widgets/common.dart';
import 'home_screen.dart';

/// Style, animation, labels and colours together.
class PlaygroundScreen extends StatefulWidget {
  const PlaygroundScreen({super.key});

  @override
  State<PlaygroundScreen> createState() => _PlaygroundScreenState();
}

class _PlaygroundScreenState extends State<PlaygroundScreen> {
  SmartNavStyle _style = SmartNavStyle.floating;
  SmartNavAnimation? _animation;
  SmartNavLabelBehavior? _labels;
  bool? _floating;
  Color _seed = seeds.values.first;
  bool _dark = false;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: _dark ? Brightness.dark : Brightness.light,
    );
    final lines = [
      '  style: SmartNavStyle.${_style.name},',
      if (_animation != null)
        '  animation: SmartNavAnimation.${_animation!.name},',
      if (_floating != null) '  floating: $_floating,',
      if (_labels != null)
        '  config: const SmartNavConfig(\n'
            '    labelBehavior: SmartNavLabelBehavior.${_labels!.name},\n'
            '  ),',
      '  theme: SmartNavThemeData.${_dark ? 'dark' : 'light'}(\n'
          '    seed: const Color(0x'
          '${_seed.toARGB32().toRadixString(16).toUpperCase()}),\n'
          '  ),',
    ];
    return DemoPage(
      title: 'Playground',
      children: [
        Theme(
          data: Theme.of(context).copyWith(colorScheme: scheme),
          child: PreviewStage(
            bar: SmartBottomNavigationBar(
              items: sampleItems,
              style: _style,
              animation: _animation,
              floating: _floating,
              config: SmartNavConfig(labelBehavior: _labels),
              centerAction: _style == SmartNavStyle.notched
                  ? SmartNavAction(
                      label: 'Create',
                      icon: Icons.add_rounded,
                      onPressed: () {},
                    )
                  : null,
            ),
          ),
        ),
        Section(
          title: 'Style',
          child: ChoiceChips(
            values: SmartNavStyle.values,
            selected: _style,
            nameOf: (value) => describe(value).$1,
            onSelected: (value) => setState(() => _style = value),
          ),
        ),
        Section(
          title: 'Animation',
          child: ChoiceChips<SmartNavAnimation?>(
            values: const [null, ...SmartNavAnimation.values],
            selected: _animation,
            nameOf: (value) => value?.name ?? 'of the style',
            onSelected: (value) => setState(() => _animation = value),
          ),
        ),
        Section(
          title: 'Labels',
          child: ChoiceChips<SmartNavLabelBehavior?>(
            values: const [null, ...SmartNavLabelBehavior.values],
            selected: _labels,
            nameOf: (value) => value?.name ?? 'of the style',
            onSelected: (value) => setState(() => _labels = value),
          ),
        ),
        Section(
          title: 'Position',
          child: ChoiceChips<bool?>(
            values: const [null, true, false],
            selected: _floating,
            nameOf: (value) => switch (value) {
              null => 'of the style',
              true => 'floating',
              false => 'docked',
            },
            onSelected: (value) => setState(() => _floating = value),
          ),
        ),
        Section(
          title: 'Colour',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SeedPicker(
                selected: _seed,
                onSelected: (color) => setState(() => _seed = color),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dark'),
                value: _dark,
                onChanged: (value) => setState(() => _dark = value),
              ),
            ],
          ),
        ),
        CodeBlock(
          'SmartBottomNavigationBar(\n${lines.join('\n')}\n  items: items,\n)',
        ),
      ],
    );
  }
}
