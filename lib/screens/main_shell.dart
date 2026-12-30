import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../services/mentora_service.dart';
import '../utils/responsive.dart';
import '../widgets/error_state_view.dart';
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isShortLandscape = screenHeight < 480;
    final canPopRoute =
        _currentTab == AppTab.home || Navigator.of(context).canPop();

    return PopScope<Object?>(
      canPop: canPopRoute,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentTab != AppTab.home) {
          _selectTab(AppTab.home);
        }
      },
      child: Scaffold(
        appBar: AppBar(
        toolbarHeight: isShortLandscape ? 48 : kToolbarHeight,
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Text(
            _currentTab.title,
            key: ValueKey<String>(_currentTab.title),
          ),
        ),
      ),
      body: Column(
        children: [
          ListenableBuilder(
            listenable: _service,
            builder: (context, child) {
              final message = _service.errorMessage;
              if (message == null || _service.isLoading) {
                return const SizedBox.shrink();
              }
              return ResponsiveContent(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    ResponsiveLayout.horizontalPadding(context),
                    8,
                    ResponsiveLayout.horizontalPadding(context),
                    0,
                  ),
                  child: Material(
                    color: colors.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 20,
                            color: colors.onErrorContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              message,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onErrorContainer,
                              ),
                            ),
                          ),
                          if (_service.storage != null)
                            TextButton(
                              onPressed: _service.loadFromStorage,
                              child: const Text('Retry'),
                            ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Dismiss error',
                            onPressed: _service.clearError,
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: colors.onErrorContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _service,
              builder: (context, child) {
                final message = _service.errorMessage;
                if (message != null &&
                    !_service.isLoading &&
                    _service.tutors.isEmpty &&
                    _currentTab == AppTab.home) {
                  return ErrorStateView(
                    message: message,
                    onRetry: _service.storage != null
                        ? _service.loadFromStorage
                        : null,
                    onDismiss: _service.clearError,
                  );
                }

                return PageStorage(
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
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1),
          NavigationBar(
            height: isShortLandscape ? 62 : 76,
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
      ),
    );
  }
}
