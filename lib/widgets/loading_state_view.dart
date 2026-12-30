import 'package:material_ui/material_ui.dart';

import 'mentora_card.dart';

/// Centered Material 3 loading indicator shown while Mentora data is loading.
class LoadingStateView extends StatelessWidget {
  /// Creates a [LoadingStateView].
  const LoadingStateView({
    super.key,
    this.title = 'Loading your workspace...',
    this.message = 'Preparing tutors, saved selections, and learning records.',
  });

  /// Primary loading heading.
  final String title;

  /// Supporting explanation displayed under the spinner.
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: MentoraCard(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
