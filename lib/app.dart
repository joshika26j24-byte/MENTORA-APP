import 'package:material_ui/material_ui.dart';

import 'routes/app_routes.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

/// Root widget for the Mentora application.
class MentoraApp extends StatelessWidget {
  /// Creates a [MentoraApp].
  const MentoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MENTORA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
      onGenerateRoute: (settings) {
        final tab = AppRoutes.tabFromRoute(settings.name);
        return AppRoutes.smoothRoute<void>(
          MainShell(initialTab: tab),
          settings: settings,
        );
      },
    );
  }
}
