import 'package:material_ui/material_ui.dart';

import 'app_settings.dart';
import 'design.dart';
import 'router.dart';

class ShowcaseApp extends StatefulWidget {
  const ShowcaseApp({super.key, this.initialLocation, this.fontFamily});

  final String? initialLocation;
  final String? fontFamily;

  @override
  State<ShowcaseApp> createState() => _ShowcaseAppState();
}

class _ShowcaseAppState extends State<ShowcaseApp> {
  final _settings = AppSettings();
  late final _router = createRouter(widget.initialLocation ?? '/');

  @override
  void dispose() {
    _router.dispose();
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SettingsScope(
    settings: _settings,
    child: ListenableBuilder(
      listenable: _settings,
      builder: (context, _) => MaterialApp.router(
        title: 'Smart Bottom Nav',
        debugShowCheckedModeBanner: false,
        themeMode: _settings.mode,
        theme: buildTheme(
          _settings.seed,
          Brightness.light,
          fontFamily: widget.fontFamily,
        ),
        darkTheme: buildTheme(
          _settings.seed,
          Brightness.dark,
          fontFamily: widget.fontFamily,
        ),
        routerConfig: _router,
      ),
    ),
  );
}
