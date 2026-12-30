import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../services/mentora_service.dart';
import 'add_tutor_screen.dart';
import 'home_screen.dart';
import 'my_records_screen.dart';
import 'tutor_board_screen.dart';

/// Top-level navigation shell connecting Mentora's four primary screens.
class MainShell extends StatefulWidget {
  /// Creates a [MainShell] starting on [initialTab].
  const MainShell({
    super.key,
    this.initialTab = AppTab.home,
    this.service,
  });

  /// Initial destination shown when the shell mounts.
  final AppTab initialTab;

  /// Optional shared service instance; a default instance is created if omitted.
  final MentoraService? service;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final PageStorageBucket _storageBucket = PageStorageBucket();
  late MentoraService _service;
  late AppTab _currentTab;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? MentoraService();
    _currentTab = widget.initialTab;
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.service != null && widget.service != oldWidget.service) {
      _service = widget.service!;
    }
  }

  void _selectTab(AppTab tab) {
    if (tab == _currentTab) return;
    setState(() => _currentTab = tab);
  }

  Widget _buildActiveScreen() {
    final Widget screen = switch (_currentTab) {
      AppTab.home => HomeScreen(
          service: _service,
          onNavigate: _selectTab,
        ),
      AppTab.tutorBoard => TutorBoardScreen(
          service: _service,
          onAddTutor: () => _selectTab(AppTab.addTutor),
        ),
      AppTab.addTutor => AddTutorScreen(
          service: _service,
          onTutorAdded: () => _selectTab(AppTab.tutorBoard),
        ),
      AppTab.myRecords => MyRecordsScreen(
          service: _service,
          onBrowseTutors: () => _selectTab(AppTab.tutorBoard),
        ),
    };
    return KeyedSubtree(
      key: ValueKey<AppTab>(_currentTab),
      child: screen,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Text(
            _currentTab.title,
            key: ValueKey<String>(_currentTab.title),
          ),
        ),
      ),
      body: PageStorage(
        bucket: _storageBucket,
        child: AnimatedSwitcher(
          duration: AppRoutes.transitionDuration,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final slide = Tween<Offset>(
              begin: const Offset(0, 0.025),
              end: Offset.zero,
            ).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: slide, child: child),
            );
          },
          child: _buildActiveScreen(),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1),
          NavigationBar(
            selectedIndex: _currentTab.index,
            onDestinationSelected: (index) => _selectTab(AppTab.values[index]),
            destinations: AppTab.values
                .map(
                  (tab) => NavigationDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selectedIcon),
                    label: tab.label,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
