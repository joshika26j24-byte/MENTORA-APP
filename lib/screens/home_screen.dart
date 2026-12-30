import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../services/mentora_service.dart';
import '../theme/app_colors.dart';
import '../utils/responsive.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/loading_state_view.dart';
import '../widgets/mentora_card.dart';
import '../widgets/mentora_logo.dart';
import '../widgets/section_header.dart';
import '../widgets/tutor_summary_card.dart';

/// Landing screen with welcome banner, Tutor Board summary, and navigation options.
class HomeScreen extends StatelessWidget {
  /// Creates a [HomeScreen].
  const HomeScreen({
    super.key,
    this.service,
    this.onNavigate,
  });

  /// Shared Mentora service providing tutor summary counts.
  final MentoraService? service;

  /// Callback invoked to switch smoothly to another top-level destination.
  final ValueChanged<AppTab>? onNavigate;

  static const List<({AppTab tab, String subtitle})> _navigationOptions = [
    (
      tab: AppTab.tutorBoard,
      subtitle: 'Browse available tutors and subjects',
    ),
    (
      tab: AppTab.addTutor,
      subtitle: 'Register a new mentor profile',
    ),
    (
      tab: AppTab.myRecords,
      subtitle: 'Review your mentoring sessions and progress',
    ),
  ];

  Widget _buildWelcomeBanner(BuildContext context) {
    final theme = Theme.of(context);
    final compact = ResponsiveLayout.isCompact(context);

    return Container(
      padding: EdgeInsets.all(compact ? 16 : 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.secondary],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stackBanner = constraints.maxWidth < 275;
          final textBlock = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome to MENTORA',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Connect with mentors, manage tutor profiles, and track learning records.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.92),
                ),
              ),
            ],
          );

          if (stackBanner) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MentoraLogo(size: 48, showAccentRing: false),
                const SizedBox(height: 12),
                textBlock,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              MentoraLogo(
                size: compact ? 48 : 58,
                showAccentRing: false,
              ),
              const SizedBox(width: 14),
              Expanded(child: textBlock),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTutorSummary() {
    final activeService = service;
    if (activeService == null) {
      return TutorSummaryCard(
        tutorCount: 0,
        subjectCount: 0,
        videoCount: 0,
        subjects: const [],
        onViewBoard:
            onNavigate != null ? () => onNavigate!(AppTab.tutorBoard) : null,
      );
    }

    return ListenableBuilder(
      listenable: activeService,
      builder: (context, child) {
        final subjects = activeService.distinctSubjects;
        return TutorSummaryCard(
          tutorCount: activeService.totalTutors,
          subjectCount: subjects.length,
          videoCount: activeService.tutorsWithVideoCount,
          subjects: subjects,
          onViewBoard:
              onNavigate != null ? () => onNavigate!(AppTab.tutorBoard) : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeService = service;
    if (activeService == null) {
      return _buildHomeBody(context);
    }

    return ListenableBuilder(
      listenable: activeService,
      builder: (context, child) {
        if (activeService.isLoading) {
          return const LoadingStateView(
            title: 'Loading Mentora...',
            message: 'Fetching your tutors and workspace summary.',
          );
        }
        return _buildHomeBody(context);
      },
    );
  }

  Widget _buildHomeBody(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ResponsiveContent(
      child: ListView(
        key: const PageStorageKey<String>('home_screen'),
        padding: ResponsiveLayout.pagePadding(context),
        children: [
          AnimatedFadeSlide(
            index: 0,
            child: _buildWelcomeBanner(context),
          ),
          const SizedBox(height: 18),
          AnimatedFadeSlide(
            index: 1,
            child: _buildTutorSummary(),
          ),
          const SizedBox(height: 22),
          const AnimatedFadeSlide(
            index: 2,
            child: SectionHeader(
              title: 'Quick Navigation',
              subtitle: 'Jump directly to any section',
              icon: Icons.explore_outlined,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < _navigationOptions.length; i++) ...[
            AnimatedFadeSlide(
              index: 3 + i,
              child: MentoraCard(
                onTap: onNavigate != null
                    ? () => onNavigate!(_navigationOptions[i].tab)
                    : null,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      child: Icon(_navigationOptions[i].tab.selectedIcon),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _navigationOptions[i].tab.label,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _navigationOptions[i].subtitle,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
