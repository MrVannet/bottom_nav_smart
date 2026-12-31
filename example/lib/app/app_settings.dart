import 'package:material_ui/material_ui.dart';

import 'design.dart';

/// Theme mode and colour of the showcase.
class AppSettings extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  Color _seed = seeds.values.first;

  ThemeMode get mode => _mode;
  set mode(ThemeMode value) {
    _mode = value;
    notifyListeners();
  }

  Color get seed => _seed;
  set seed(Color value) {
    _seed = value;
    notifyListeners();
  }
}

class SettingsScope extends InheritedNotifier<AppSettings> {
  const SettingsScope({
    super.key,
    required AppSettings settings,
    required super.child,
  }) : super(notifier: settings);

  static AppSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()!.notifier!;
}
