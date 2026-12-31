import 'package:example/app/showcase_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

// Run: flutter test integration_test/app_test.dart -d <device>
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 45; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Future<void> open(WidgetTester tester, String path) async {
    await tester.pumpWidget(
      ShowcaseApp(key: UniqueKey(), initialLocation: path),
    );
    await settle(tester);
  }

  testWidgets('visits all tabs', (tester) async {
    await open(tester, '/');
    for (final tab in ['Styles', 'Motion', 'Glass', 'Home']) {
      // The pages show navigation of their own. The one of the app is a rail
      // before the page in wide windows, and a bar after the page in others.
      final wide = find.byType(SmartNavigationRail).evaluate().isNotEmpty;
      final label = find.text(tab);
      await tester.tap(wide ? label.first : label.last);
      await settle(tester);
      expect(tester.takeException(), isNull);
    }
    expect(find.text('Smart Bottom Nav'), findsOneWidget);
  });

  testWidgets('selects every item in every style', (tester) async {
    for (final style in SmartNavStyle.values) {
      await open(tester, '/styles/${style.name}');
      final bar = tester.widget<SmartBottomNavigationBar>(
        find.byType(SmartBottomNavigationBar).last,
      );
      for (final icon in [
        Icons.search_rounded,
        Icons.shopping_cart_outlined,
        Icons.mail_outline_rounded,
        Icons.person_outline_rounded,
      ]) {
        await tester.tap(find.byIcon(icon).last);
        await tester.pump(const Duration(milliseconds: 60));
      }
      await settle(tester);
      expect(bar.controller!.selectedId, 'profile', reason: '$style');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('edits items', (tester) async {
    await open(tester, '/demo/items');
    await tester.tap(find.byTooltip('Remove Explore'));
    await settle(tester);
    expect(find.text('Explore'), findsNothing);
  });

  testWidgets('hides the bar while scrolling', (tester) async {
    await open(tester, '/demo/scroll');
    final bar = find.byType(SmartBottomNavigationBar).last;
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await settle(tester);
    expect(tester.getSize(bar).height, 0);
    await tester.drag(find.byType(ListView), const Offset(0, 200));
    await settle(tester);
    expect(tester.getSize(bar).height, greaterThan(40));
  });
}
