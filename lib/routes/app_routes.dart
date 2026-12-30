import 'package:material_ui/material_ui.dart';

/// Top-level navigation destinations in Mentora.
enum AppTab {
  /// Home overview screen.
  home(
    routeName: '/',
    label: 'Home',
    title: 'MENTORA',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),

  /// Tutor Board directory screen.
  tutorBoard(
    routeName: '/tutor-board',
    label: 'Tutor Board',
    title: 'Tutor Board',
    icon: Icons.school_outlined,
    selectedIcon: Icons.school_rounded,
  ),

  /// Add Tutor creation screen.
  addTutor(
    routeName: '/add-tutor',
    label: 'Add Tutor',
    title: 'Add Tutor',
    icon: Icons.person_add_outlined,
    selectedIcon: Icons.person_add_rounded,
  ),

  /// My Records history screen.
  myRecords(
    routeName: '/my-records',
    label: 'My Records',
    title: 'My Records',
    icon: Icons.history_edu_outlined,
    selectedIcon: Icons.history_edu_rounded,
  );

  const AppTab({
    required this.routeName,
    required this.label,
    required this.title,
    required this.icon,
    required this.selectedIcon,
  });

  /// Named route associated with this tab.
  final String routeName;

  /// Label displayed inside the bottom navigation bar.
  final String label;

  /// Title displayed in the app bar when active.
  final String title;

  /// Unselected icon for this destination.
  final IconData icon;

  /// Selected icon for this destination.
  final IconData selectedIcon;
}

/// Route resolution and smooth page transition helpers for Mentora.
abstract final class AppRoutes {
  /// Transition duration used across screen and tab animations.
  static const Duration transitionDuration = Duration(milliseconds: 240);

  /// Resolves a route name to an [AppTab], defaulting to [AppTab.home].
  static AppTab tabFromRoute(String? routeName) {
    for (final tab in AppTab.values) {
      if (tab.routeName == routeName) return tab;
    }
    return AppTab.home;
  }

  /// Creates a [PageRoute] with a smooth fade and subtle slide transition.
  static PageRoute<T> smoothRoute<T>(
    Widget page, {
    RouteSettings? settings,
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: transitionDuration,
      reverseTransitionDuration: transitionDuration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final offsetTween = Tween<Offset>(
          begin: const Offset(0.04, 0),
          end: Offset.zero,
        ).animate(curved);

        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: offsetTween,
            child: child,
          ),
        );
      },
    );
  }
}
