import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../widgets/mentora_card.dart';
import '../widgets/section_header.dart';

/// Landing screen presenting an overview and quick navigation to learning spaces.
class HomeScreen extends StatelessWidget {
  /// Creates a [HomeScreen].
  const HomeScreen({
    super.key,
    this.onNavigate,
  });

  /// Callback invoked to switch smoothly to another top-level destination.
  final ValueChanged<AppTab>? onNavigate;

  static const List<({AppTab tab, String subtitle})> _shortcuts = [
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      key: const PageStorageKey<String>('home_screen'),
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Welcome to MENTORA',
          subtitle: 'Your personal tutoring and study companion',
        ),
        const SizedBox(height: 16),
        MentoraCard(
          child: Row(
            children: [
              Icon(
                Icons.school_outlined,
                size: 32,
                color: colors.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Learning Workspace', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Explore tutors, register mentors, and organize your study records.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const SectionHeader(
          title: 'Quick Navigation',
          subtitle: 'Jump directly to any section',
        ),
        const SizedBox(height: 12),
        for (final item in _shortcuts) ...[
          MentoraCard(
            onTap: onNavigate != null ? () => onNavigate!(item.tab) : null,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Icon(item.tab.selectedIcon),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.tab.label, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        item.subtitle,
                        style: theme.textTheme.bodySmall,
                      ),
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
