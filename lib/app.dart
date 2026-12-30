import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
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
      home: Scaffold(
        appBar: AppBar(title: const Text('MENTORA')),
        body: const HomeScreen(),
      ),
    );
  }
}
