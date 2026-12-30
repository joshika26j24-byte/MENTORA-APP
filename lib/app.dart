import 'package:material_ui/material_ui.dart';

import 'routes/app_routes.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';
import 'services/mentora_service.dart';
import 'theme/app_theme.dart';

/// Root widget for the Mentora application.
class MentoraApp extends StatelessWidget {
  /// Creates a [MentoraApp] optionally backed by a shared [service].
  const MentoraApp({super.key, this.service});

  /// Shared persistent service instance initialized at startup.
  final MentoraService? service;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MENTORA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: SplashScreen(service: service),
      builder: (context, child) =>
          child ?? MainShell(service: service),
      onGenerateRoute: (settings) {
        final tab = AppRoutes.tabFromRoute(settings.name);
        return AppRoutes.smoothRoute<void>(
          MainShell(initialTab: tab, service: service),
          settings: settings,
        );
      },
      onUnknownRoute: (settings) => AppRoutes.smoothRoute<void>(
        MainShell(service: service),
        settings: settings,
      ),
    );
  }
}
