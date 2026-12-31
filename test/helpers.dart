import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

const items = [
  SmartNavItem(
    id: 'home',
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
    label: 'Home',
  ),
  SmartNavItem(id: 'explore', icon: Icons.search_rounded, label: 'Explore'),
  SmartNavItem(
    id: 'cart',
    icon: Icons.shopping_cart_outlined,
    activeIcon: Icons.shopping_cart_rounded,
    label: 'Cart',
    badgeCount: 3,
  ),
  SmartNavItem(
    id: 'inbox',
    icon: Icons.mail_outline_rounded,
    label: 'Inbox',
    badge: SmartBadgeConfig.dot(semanticLabel: 'New messages'),
  ),
  SmartNavItem(
    id: 'profile',
    icon: Icons.person_outline_rounded,
    label: 'Profile',
  ),
];

const khmerItems = [
  SmartNavItem(id: 'home', icon: Icons.home_outlined, label: 'ទំព័រដើម'),
  SmartNavItem(id: 'explore', icon: Icons.search_rounded, label: 'ស្វែងរក'),
  SmartNavItem(
    id: 'cart',
    icon: Icons.shopping_cart_outlined,
    label: 'កន្ត្រកទំនិញ',
    badgeCount: 12,
  ),
  SmartNavItem(
    id: 'profile',
    icon: Icons.person_outline_rounded,
    label: 'គណនីរបស់ខ្ញុំ',
  ),
];

/// Items without a badge or other extras.
List<SmartNavItem> plain(int count) => [
  for (var i = 0; i < count; i++)
    SmartNavItem(id: 'i$i', icon: Icons.circle_outlined, label: 'Item $i'),
];

ThemeData appTheme([Brightness brightness = Brightness.light]) => ThemeData(
  brightness: brightness,
  colorSchemeSeed: const Color(0xFF4F46E5),
  fontFamily: 'Roboto',
  fontFamilyFallback: const ['NotoSansKhmer'],
);

/// An app with [bar] at the bottom of a colourful page.
Widget app(
  Widget bar, {
  ThemeData? theme,
  TextDirection direction = TextDirection.ltr,
  Widget? body,
  MediaQueryData Function(MediaQueryData data)? media,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: theme ?? appTheme(),
  builder: (context, child) => MediaQuery(
    data: (media ?? (data) => data)(MediaQuery.of(context)),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: Scaffold(
    extendBody: true,
    body: body ?? const ColourfulPage(),
    bottomNavigationBar: bar,
  ),
);

class ColourfulPage extends StatelessWidget {
  const ColourfulPage({super.key});

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFF818CF8), Color(0xFFF472B6), Color(0xFFFBBF24)],
      ),
    ),
    child: SizedBox.expand(),
  );
}

/// Keeps the selection in a [State], like an app does.
class Host extends StatefulWidget {
  const Host({
    super.key,
    this.list = items,
    this.start = 0,
    required this.build,
  });

  final List<SmartNavItem> list;
  final int start;
  final Widget Function(int index, ValueChanged<int> onTap) build;

  @override
  State<Host> createState() => HostState();
}

class HostState extends State<Host> {
  late int index = widget.start;
  final List<int> taps = [];

  @override
  Widget build(BuildContext context) => widget.build(index, (value) {
    taps.add(value);
    setState(() => index = value);
  });
}

extension Pumps on WidgetTester {
  /// Finishes the selection animation. Loops that never end are allowed.
  Future<void> settle() async {
    await pump();
    for (var i = 0; i < 25; i++) {
      await pump(const Duration(milliseconds: 60));
    }
  }

  void useSize(Size size) {
    view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(view.reset);
  }
}

const still = SmartNavConfig(neon: SmartNeonConfig(animateBorder: false));
