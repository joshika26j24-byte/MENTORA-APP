import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../services/mentora_service.dart';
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
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primary, colors.secondary],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const MentoraLogo(size: 56, showAccentRing: false),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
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
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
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
        onViewBoard: onNavigate != null ? () => onNavigate!(AppTab.tutorBoard) : null,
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      key: const PageStorageKey<String>('home_screen'),
      padding: const EdgeInsets.all(16),
      children: [
        _buildWelcomeBanner(context),
        const SizedBox(height: 18),
        _buildTutorSummary(),
        const SizedBox(height: 22),
        const SectionHeader(
          title: 'Quick Navigation',
          subtitle: 'Jump directly to any section',
        ),
        const SizedBox(height: 12),
        for (final option in _navigationOptions) ...[
          MentoraCard(
            onTap: onNavigate != null ? () => onNavigate!(option.tab) : null,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Icon(option.tab.selectedIcon),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(option.tab.label, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(option.subtitle, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
