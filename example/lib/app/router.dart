import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../screens/animation_screen.dart';
import '../screens/bloc_screen.dart';
import '../screens/controller_screen.dart';
import '../screens/gallery_screen.dart';
import '../screens/glass_screen.dart';
import '../screens/home_screen.dart';
import '../screens/items_screen.dart';
import '../screens/playground_screen.dart';
import '../screens/responsive_screen.dart';
import '../screens/router_screen.dart';
import '../screens/scroll_screen.dart';
import '../screens/style_screen.dart';

/// The whole showcase is the GoRouter example: every tab is a branch with its
/// own history, and the URL decides which item is selected.
GoRouter createRouter(String location) => GoRouter(
  initialLocation: location,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        _branch('/', const HomeScreen()),
        _branch('/styles', const GalleryScreen()),
        _branch('/motion', const AnimationScreen()),
        _branch('/glass', const GlassScreen()),
      ],
    ),
    for (final style in SmartNavStyle.values)
      _page('/styles/${style.name}', StyleScreen(style: style)),
    _page('/demo/playground', const PlaygroundScreen()),
    _page('/demo/items', const ItemsScreen()),
    _page('/demo/scroll', const ScrollScreen()),
    _page('/demo/controller', const ControllerScreen()),
    _page('/demo/responsive', const ResponsiveScreen()),
    _page('/demo/router', const RouterScreen()),
    _page('/demo/bloc', const BlocScreen()),
  ],
);

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, state) => screen)],
);

GoRoute _page(String path, Widget screen) => GoRoute(
  path: path,
  pageBuilder: (context, state) => CustomTransitionPage(
    key: state.pageKey,
    child: screen,
    transitionDuration: const Duration(milliseconds: 320),
    transitionsBuilder: (context, animation, _, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  ),
);

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => SmartAdaptiveNavigation(
    body: shell,
    currentIndex: shell.currentIndex,
    // A tap on the selected tab goes back to its first page.
    onTap: (index) =>
        shell.goBranch(index, initialLocation: index == shell.currentIndex),
    enableHapticFeedback: true,
    items: const [
      SmartNavItem(
        id: 'home',
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Home',
      ),
      SmartNavItem(
        id: 'styles',
        icon: Icons.style_outlined,
        activeIcon: Icons.style_rounded,
        label: 'Styles',
      ),
      SmartNavItem(
        id: 'motion',
        icon: Icons.animation_rounded,
        label: 'Motion',
      ),
      SmartNavItem(id: 'glass', icon: Icons.blur_on_rounded, label: 'Glass'),
    ],
  );
}
