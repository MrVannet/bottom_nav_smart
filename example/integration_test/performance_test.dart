import 'package:example/app/showcase_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

// Measures build and raster times of the selection animation of each style.
// Run: flutter drive --profile --driver test_driver/performance_driver.dart \
//   --target integration_test/performance_test.dart -d <device>
// Add --dart-define=STYLES=neon,pill to measure only some styles.
// 'slide' is a finger that slides along the Liquid Glass bar.
// Keep the window visible: desktops slow down windows that are covered.
const _styles = String.fromEnvironment('STYLES');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  for (final style in SmartNavStyle.values) {
    if (_styles.isNotEmpty && !_styles.split(',').contains(style.name)) {
      continue;
    }
    testWidgets('performance ${style.name}', (tester) async {
      await tester.pumpWidget(
        ShowcaseApp(key: UniqueKey(), initialLocation: '/styles/${style.name}'),
      );
      await Future<void>.delayed(const Duration(milliseconds: 900));
      final controller = tester
          .widget<SmartBottomNavigationBar>(
            find.byType(SmartBottomNavigationBar).last,
          )
          .controller!;
      await binding.watchPerformance(() async {
        for (final index in [4, 1, 3, 0, 2]) {
          controller.selectIndex(index);
          await Future<void>.delayed(const Duration(milliseconds: 550));
        }
      }, reportKey: style.name);
    });
  }

  if (_styles.isNotEmpty && !_styles.split(',').contains('slide')) return;
  testWidgets('performance slide', (tester) async {
    await tester.pumpWidget(
      ShowcaseApp(key: UniqueKey(), initialLocation: '/styles/liquidGlass'),
    );
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final finder = find.byType(SmartBottomNavigationBar).last;
    final controller = tester
        .widget<SmartBottomNavigationBar>(finder)
        .controller!;
    final selected = <String?>[];
    Offset at(IconData icon) => tester.getCenter(find.byIcon(icon).last);
    final left = at(Icons.home_rounded);
    final right = at(Icons.person_outline_rounded);
    await binding.watchPerformance(() async {
      for (final (from, to) in [(left, right), (right, left)]) {
        final finger = await tester.startGesture(from);
        for (var i = 1; i <= 144; i++) {
          await Future<void>.delayed(const Duration(microseconds: 8333));
          await finger.moveTo(Offset.lerp(from, to, i / 144)!);
        }
        await finger.up();
        await Future<void>.delayed(const Duration(milliseconds: 500));
        selected.add(controller.selectedId);
      }
    }, reportKey: 'slide');
    expect(selected, ['profile', 'home']);
  });
}
