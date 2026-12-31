# smart_bottom_nav

Animated bottom navigation for Flutter: 13 styles, 16 animations, Liquid Glass,
badges, a controller, and rails for tablets and desktops. It depends on Flutter
and its Material library, `material_ui`.

<p>
  <img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/home.png" width="260" alt="Showcase app in light mode">
  <img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/home_dark.png" width="260" alt="Showcase app in dark mode">
</p>

All pictures here are rendered from the [example app](example).

## Features

- One widget for every style. Change style, animation and theme while running.
- Items can be added, removed, moved, hidden and disabled. The selection is kept
  by id.
- Number, dot, text, icon, progress and custom badges.
- Hides while scrolling or while the keyboard is open, if you want it to.
- Switches between a bar, a floating bar, a rail and a wide rail.
- Screen readers, keyboard, high contrast, reduced motion, large text and right
  to left.

## Install

Requires Flutter 3.47 or later.

```bash
flutter pub add smart_bottom_nav material_ui
```

The colors come from the theme of
[`material_ui`](https://pub.dev/packages/material_ui), the Material library of
Flutter since version 3.50. If your app still imports
`package:flutter/material.dart`, run
`dart fix --apply --code=migrate_design_widgets`, or put a `Theme` from
`material_ui` around the navigation.

## Quick start

```dart
import 'package:smart_bottom_nav/smart_bottom_nav.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true, // Lets the page continue behind the glass.
    body: Center(child: Text('Page $selectedIndex')),
    bottomNavigationBar: SmartBottomNavigationBar(
      currentIndex: selectedIndex,
      onTap: (index) => setState(() => selectedIndex = index),
      style: SmartNavStyle.liquidGlass,
      animation: SmartNavAnimation.spring,
      enableHapticFeedback: true,
      items: const [
        SmartNavItem(
          id: 'home',
          icon: Icons.home_outlined,
          activeIcon: Icons.home,
          label: 'Home',
        ),
        SmartNavItem(id: 'explore', icon: Icons.search, label: 'Explore'),
        SmartNavItem(
          id: 'cart',
          icon: Icons.shopping_cart_outlined,
          label: 'Cart',
          badgeCount: 3,
        ),
        SmartNavItem(
          id: 'profile',
          icon: Icons.person_outline,
          label: 'Profile',
        ),
      ],
    ),
  );
}
```

## Styles

| | |
| --- | --- |
| `liquidGlass`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/styles/liquidGlass.gif" width="320" alt="Liquid Glass"> | `floating`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/styles/floating.gif" width="320" alt="Floating"> |
| `pill`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/styles/pill.gif" width="320" alt="Pill"> | `dynamicIsland`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/styles/dynamicIsland.gif" width="320" alt="Dynamic island"> |
| `curved`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/styles/curved.gif" width="320" alt="Curved"> | `notched`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/styles/notched.gif" width="320" alt="Notched"> |
| `minimal`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/styles/minimal.gif" width="320" alt="Minimal"> | `material3`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/styles/material3.gif" width="320" alt="Material 3"> |
| `gradient`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/styles/gradient.gif" width="320" alt="Gradient"> | `ecommerce`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/styles/ecommerce.gif" width="320" alt="E-commerce"> |
| `neon`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/styles/neon.gif" width="320" alt="Neon"> | `morphing`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/styles/morphing.gif" width="320" alt="Morphing"> |
| `custom`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/styles/custom.gif" width="320" alt="Custom"> | Your own, see [Custom styles](#custom-styles) |

Each style has its own options in `SmartNavConfig`:

```dart
SmartBottomNavigationBar(
  items: items,
  style: SmartNavStyle.notched,
  config: const SmartNavConfig(
    notch: SmartNotchConfig(position: SmartNavActionPosition.end),
  ),
  centerAction: SmartNavAction(
    icon: Icons.add,
    label: 'New post',
    onPressed: openComposer,
  ),
)
```

The dynamic island can show actions for the selected item:

```dart
SmartBottomNavigationBar(
  items: items,
  style: SmartNavStyle.dynamicIsland,
  config: SmartNavConfig(
    island: SmartIslandConfig(
      actionsFor: (selectedId) => [
        if (selectedId == 'home')
          SmartNavAction(
            icon: Icons.edit,
            label: 'Write',
            onPressed: openComposer,
          ),
      ],
    ),
  ),
)
```

## Animations

`spring`, `elastic`, `bounce`, `scale`, `slide`, `fade`, `morph`, `liquid`,
`ripple`, `rotate`, `floating`, `glow`, `expand`, `collapse`, `magnetic` and
`staggered`, or `none`. They work with every style. An item can have its own
with `SmartNavItem.animation`.

| | |
| --- | --- |
| `liquid`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/animations/liquid.gif" width="320" alt="Liquid"> | `elastic`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/animations/elastic.gif" width="320" alt="Elastic"> |
| `expand`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/animations/expand.gif" width="320" alt="Expand"> | `staggered`<br><img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/animations/staggered.gif" width="320" alt="Staggered"> |

See [all animations](https://github.com/MrVannet/smart_bottom_nav/tree/main/screenshots/animations).

```dart
SmartBottomNavigationBar(
  items: items,
  animation: SmartNavAnimation.elastic,
  motion: const SmartNavMotion(
    stiffness: 260,
    damping: 18,
    intensity: 1.2,
    interruption: SmartNavInterruption.blend,
  ),
)
```

`spring`, `elastic`, `magnetic` and `floating` move the indicator with a spring
and use `stiffness` and `damping`. The others use `duration` and `curve`.

## Liquid Glass

```dart
SmartBottomNavigationBar(
  items: items,
  glassConfig: const SmartGlassConfig(
    blur: 20,
    opacity: 0.15,
    borderRadius: 32,
    borderWidth: 1,
    refraction: 0.2,
    reflection: 0.3,
    highlightIntensity: 0.5,
    quality: SmartGlassQuality.auto,
  ),
)
```

Tap an item, or slide a finger along the bar and lift it. The indicator turns
into a clear lens that is larger than the bar, stretches with its speed, enlarges
the items it passes and settles into a flat indicator again. Lifted between
two items, it moves to the closest one. With
`enableHapticFeedback`, it ticks at each item. Styles with the `magnetic`
animation can also be slid along, but have no lens.

The lens bends the items and the page at its edge. This needs Impeller and a
quality above `low`; elsewhere the lens has only its rim and highlights. High
contrast and reduced motion have no lens.

This is **not** Apple's native Liquid Glass, but a Flutter approximation. The bar
itself only blurs the page and draws light on top. `refraction` sets how far the
lens bends, and how strong the coloured bands at the edge of the bar are.

| Quality | What is drawn |
| --- | --- |
| `high` | Blur, and light from a fragment shader |
| `medium` | Blur, and light from gradients |
| `low` | No blur, a nearly opaque surface |
| `auto` | `high` on iOS and macOS, `medium` elsewhere. Goes down one level when most of the last 60 frames were slow |

High contrast always uses a plain surface. `adaptiveContrast` adds tint so that
labels stay readable; without it, `opacity` is used as it is. Use
`SmartLiquidGlass` for glass elsewhere in your app.

## Who owns the selection

Use exactly one of these. The widget asserts that you do not mix them.

| | Owner | Use it when |
| --- | --- | --- |
| `currentIndex` or `currentId` | Your app | You use `setState`, a router or a state management package |
| `controller` | The controller | You navigate or change items from code |
| None | The widget | You only need `onTap` |

`currentId` stays correct when items change. `currentIndex` counts all items,
hidden ones too.

## Controller

```dart
final controller = SmartNavController(initialIndex: 0);

controller.selectIndex(1);
controller.selectItem('profile');
controller.hide();
controller.show();
controller.toggle();
controller.updateBadge('cart', 5);
controller.addListener(() => debugPrint(controller.selectedId));

controller.dispose(); // In the dispose method of your State.
```

`selectIndex` and `selectItem` return false for items that are missing, hidden
or disabled. Calls after `dispose` do nothing.

## Changing items

Pass another list to the widget, or let the controller hold the items:

```dart
final controller = SmartNavController(items: items);

controller.addItem(
  const SmartNavItem(id: 'offers', icon: Icons.sell_outlined, label: 'Offers'),
  index: 1,
);
controller.moveItem(1, 0);
controller.setItemVisible('offers', false);
controller.setItemEnabled('offers', false);
controller.updateItem('offers', (item) => item.copyWith(label: 'Sale'));
controller.removeItem('offers');
```

When the selected item is removed or hidden, the nearest one is selected.

Items can come from an API. You choose which icon names are allowed:

```dart
final fromApi = [
  for (final map in answer)
    SmartNavItem.fromMap(
      map,
      iconFor: (name) => switch (name) {
        'home' => Icons.home_outlined,
        'cart' => Icons.shopping_cart_outlined,
        _ => Icons.circle_outlined,
      },
    ),
];
```

For SVG or Lottie, pass your own widget as `iconWidget` and `activeIconWidget`.

## Badges

```dart
const badges = [
  SmartBadgeConfig(count: 120, maxCount: 99), // 99+
  SmartBadgeConfig.dot(semanticLabel: 'New messages'),
  SmartBadgeConfig.text('New'),
  SmartBadgeConfig.icon(Icons.bolt),
  SmartBadgeConfig.progress(0.6),
  SmartBadgeConfig.custom(child: FlutterLogo(size: 14)),
];
```

Set one as `SmartNavItem.badge`. For a plain number, `badgeCount` is enough.
`SmartBadge` puts a badge on any widget.

## Hiding while scrolling

Give the bar the `ScrollController` of the page:

```dart
SmartBottomNavigationBar(
  items: items,
  scrollController: scrollController,
  scrollBehavior: const SmartNavScrollBehavior(threshold: 24),
)
```

With several scroll views, wrap the page in a `SmartNavScrollObserver` instead.
The bar does not hide on scroll while a screen reader or switch access is on.
Set `canHide: false` to keep it from hiding by itself.

## Themes

Without settings, the bar follows the `ColorScheme` of your app, including dark
mode and Material 3 dynamic colours. Set defaults for the whole app with a theme
extension:

```dart
MaterialApp(
  theme: ThemeData(
    extensions: const [
      SmartNavThemeData(
        style: SmartNavStyle.floating,
        activeColor: Colors.teal,
      ),
    ],
  ),
)
```

`SmartNavTheme` changes a part of the app, and `theme:` a single widget. There
are ready themes: `SmartNavThemeData.light`, `.dark`, `.fromColorScheme`,
`.glass`, `.gradient` and `.highContrast`.

## Tablets and desktops

<img src="https://raw.githubusercontent.com/MrVannet/smart_bottom_nav/main/screenshots/desktop.png" width="560" alt="Wide rail on a desktop">

```dart
SmartAdaptiveNavigation(
  items: items,
  body: page,
  breakpoints: const SmartNavBreakpoints(
    floating: 480,
    rail: 720,
    extendedRail: 1200,
  ),
)
```

Below 480 it is a bar, then a floating bar, a rail and a wide rail. Low windows,
such as a phone in landscape, also get a rail. `layoutFor` lets you decide
yourself, for example for a foldable. `SmartNavigationRail` also works alone.

## GoRouter

```dart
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
)
```

## BLoC and Cubit

```dart
BlocBuilder<TabCubit, String>(
  builder: (context, tab) => SmartBottomNavigationBar(
    currentId: tab,
    onItemSelected: (item) => context.read<TabCubit>().select(item.id),
    items: items,
  ),
)
```

The [example app](example) uses both packages. This package needs neither.

## Custom styles

Builders replace parts of any style. `SmartNavStyle.custom` is a plain base:

```dart
SmartBottomNavigationBar(
  items: items,
  style: SmartNavStyle.custom,
  builders: SmartNavBuilders(
    background: (context, details) =>
        ColoredBox(color: details.palette.background),
    indicator: (context, details) => AnimatedBuilder(
      animation: details.animator,
      builder: (context, _) => Stack(
        children: [
          Positioned.fromRect(
            rect: details.indicatorFrame!.rect.deflate(8),
            child: const DecoratedBox(
              decoration: ShapeDecoration(
                color: Color(0x3300897B),
                shape: StadiumBorder(),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
)
```

There are also builders for items, badges and icon animations, and
`backgroundPainter` for a `CustomPainter`. Taps, focus and semantics are added
for you.

## Accessibility

- Every item is a button with its label, state, badge and position. Selections
  made from code are announced.
- Tab enters the navigation. Arrow keys, Home and End move between items.
- Motion stops when the system asks for less motion.
- High contrast follows the system or `SmartNavThemeData.highContrast`.
- Labels grow with the system text size up to `maxTextScale`, 1.6 by default.
  Long labels shrink by up to a fifth, then end with an ellipsis.
- Khmer and right to left layouts are part of the tests.

Give dots and icon badges a `semanticLabel`. Without one, screen readers cannot
describe them.

## Performance

The animation repaints the bar and does not rebuild your page on each frame. For
the best result:

- Use one blurred surface per page.
- Keep items, configurations and builders `const` or in fields.
- `neon` and animated gradients draw all the time. Turn that off with
  `animateBorder: false` and `animate: false`.

[Measured frame times](https://github.com/MrVannet/smart_bottom_nav/blob/main/docs/performance.md)
and how to repeat them.

## Platforms

Android, iOS, web, macOS, Windows and Linux. What was checked on which platform
is in the
[validation report](https://github.com/MrVannet/smart_bottom_nav/blob/main/docs/validation.md).

## Known limitations

- The glass is an approximation. See [Liquid Glass](#liquid-glass).
- Three to five items fit a phone. More items fit a rail, which scrolls.
- A rail keeps the surface of the glass, gradient, neon and island styles. The
  other styles have a plain surface there.
- The dynamic island does not show `centerAction`.
- `copyWith` cannot set a value back to null.

## API reference

Every public member is documented. Run `dart doc` for the full reference. The
main classes are `SmartBottomNavigationBar`, `SmartNavigationRail`,
`SmartAdaptiveNavigation`, `SmartNavItem`, `SmartNavController`,
`SmartNavConfig`, `SmartGlassConfig`, `SmartNavMotion`, `SmartBadgeConfig` and
`SmartNavThemeData`.

## Contributing

See [CONTRIBUTING.md](https://github.com/MrVannet/smart_bottom_nav/blob/main/CONTRIBUTING.md).
Report bugs in the
[issue tracker](https://github.com/MrVannet/smart_bottom_nav/issues).

## License

MIT. See [LICENSE](LICENSE).
