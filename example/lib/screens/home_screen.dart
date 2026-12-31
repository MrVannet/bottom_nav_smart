import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../app/app_settings.dart';
import '../app/design.dart';
import '../app/samples.dart';
import '../widgets/common.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _demos = [
    ('/demo/playground', Icons.tune_rounded, 'Playground', 'Mix everything'),
    ('/demo/items', Icons.edit_note_rounded, 'Item editor', 'Items and badges'),
    ('/demo/scroll', Icons.swap_vert_rounded, 'Scrolling', 'Hide and show'),
    (
      '/demo/controller',
      Icons.gamepad_outlined,
      'Controller',
      'Navigate from code',
    ),
    (
      '/demo/responsive',
      Icons.devices_rounded,
      'Responsive',
      'Bar, rail, wide rail',
    ),
    ('/demo/router', Icons.route_rounded, 'GoRouter', 'Tabs with history'),
    ('/demo/bloc', Icons.account_tree_outlined, 'BLoC and Cubit', 'Shop state'),
  ];

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);
    return DemoPage(
      isTab: true,
      title: 'Smart Bottom Nav',
      subtitle: 'Thirteen navigation styles, one simple widget.',
      children: [
        const PreviewStage(
          height: 260,
          bar: StyleBar(style: SmartNavStyle.liquidGlass),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 560 ? 3 : 2;
            final width =
                (constraints.maxWidth - Gaps.m * (columns - 1)) / columns;
            return Wrap(
              spacing: Gaps.m,
              runSpacing: Gaps.m,
              children: [
                for (final (path, icon, title, text) in _demos)
                  SizedBox(
                    width: width,
                    child: _DemoCard(
                      icon: icon,
                      title: title,
                      text: text,
                      onTap: () => context.push(path),
                    ),
                  ),
              ],
            );
          },
        ),
        Section(
          title: 'Appearance',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_outlined),
                    label: Text('Light'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_outlined),
                    label: Text('Dark'),
                  ),
                  ButtonSegment(value: ThemeMode.system, label: Text('System')),
                ],
                selected: {settings.mode},
                showSelectedIcon: false,
                onSelectionChanged: (value) => settings.mode = value.single,
              ),
              const SizedBox(height: Gaps.m),
              SeedPicker(
                selected: settings.seed,
                onSelected: (color) => settings.seed = color,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SeedPicker extends StatelessWidget {
  const SeedPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final Color selected;
  final ValueChanged<Color> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Gaps.xs,
    children: [
      for (final MapEntry(key: name, value: color) in seeds.entries)
        IconButton(
          tooltip: name,
          isSelected: color == selected,
          onPressed: () => onSelected(color),
          icon: Icon(Icons.circle, color: color, size: 32),
          selectedIcon: Icon(Icons.check_circle, color: color, size: 32),
        ),
    ],
  );
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({
    required this.icon,
    required this.title,
    required this.text,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(height: Gaps.l),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
