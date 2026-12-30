import 'package:material_ui/material_ui.dart';

import '../widgets/mentora_card.dart';
import '../widgets/section_header.dart';

/// Landing screen presenting an overview of Mentora learning spaces.
class HomeScreen extends StatelessWidget {
  /// Creates a [HomeScreen].
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
                color: theme.colorScheme.primary,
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
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
