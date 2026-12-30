import 'package:material_ui/material_ui.dart';

import 'routes/app_routes.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';
import 'services/mentora_service.dart';
import 'theme/app_theme.dart';

/// Root widget for the Mentora application.
class MentoraApp extends StatefulWidget {
  /// Creates a [MentoraApp] optionally backed by a shared [service].
  const MentoraApp({super.key, this.service});

  /// Shared persistent service instance initialized at startup.
  final MentoraService? service;

  @override
  State<MentoraApp> createState() => _MentoraAppState();
}

class _MentoraAppState extends State<MentoraApp> {
  MentoraService? _fallbackService;

  MentoraService get _activeService =>
      widget.service ?? (_fallbackService ??= MentoraService());

  @override
  void dispose() {
    _fallbackService?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeService = _activeService;

    return MaterialApp(
      title: 'MENTORA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: SplashScreen(service: activeService),
      builder: (context, child) =>
          child ?? MainShell(service: activeService),
      onGenerateRoute: (settings) {
        final tab = AppRoutes.tabFromRoute(settings.name);
        return AppRoutes.smoothRoute<void>(
          MainShell(initialTab: tab, service: activeService),
          settings: settings,
        );
      },
      onUnknownRoute: (settings) => AppRoutes.smoothRoute<void>(
        MainShell(service: activeService),
        settings: settings,
      ),
    );
  }
}
