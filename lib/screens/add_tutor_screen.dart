import 'package:material_ui/material_ui.dart';

import '../widgets/mentora_card.dart';
import '../widgets/section_header.dart';

/// Screen structured for creating and registering a new tutor profile.
class AddTutorScreen extends StatelessWidget {
  /// Creates an [AddTutorScreen].
  const AddTutorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      key: const PageStorageKey<String>('add_tutor_screen'),
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Add Tutor',
          subtitle: 'Set up a new mentor profile',
        ),
        const SizedBox(height: 16),
        MentoraCard(
          child: Row(
            children: [
              Icon(
                Icons.person_add_outlined,
                size: 32,
                color: theme.colorScheme.secondary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tutor Profile Setup', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Tutor registration fields will be placed here.',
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
