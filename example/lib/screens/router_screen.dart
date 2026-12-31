import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';

class RouterScreen extends StatelessWidget {
  const RouterScreen({super.key});

  @override
  Widget build(BuildContext context) => DemoPage(
    title: 'GoRouter',
    subtitle:
        'This showcase is the example. Its four tabs are branches of a '
        'StatefulShellRoute, so each tab keeps its page and scroll position.',
    children: [
      FilledButton.icon(
        onPressed: () => context.go('/motion'),
        icon: const Icon(Icons.arrow_forward_rounded),
        label: const Text("context.go('/motion')"),
      ),
      const CodeBlock('''
StatefulShellRoute.indexedStack(
  builder: (context, state, shell) => SmartAdaptiveNavigation(
    body: shell,
    currentIndex: shell.currentIndex,
    onTap: (index) => shell.goBranch(
      index,
      initialLocation: index == shell.currentIndex,
    ),
    items: items,
  ),
  branches: branches,
)'''),
    ],
  );
}
