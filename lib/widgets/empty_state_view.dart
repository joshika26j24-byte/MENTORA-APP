import 'package:material_ui/material_ui.dart';

/// Centered placeholder view for screens with empty or unavailable collections.
class EmptyStateView extends StatelessWidget {
  /// Creates an [EmptyStateView].
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.scrollable = true,
  });

  /// Icon representing the empty collection or section.
  final IconData icon;

  /// Concise heading describing the empty state.
  final String title;

  /// Explanatory message shown under [title].
  final String message;

  /// Optional primary action button label.
  final String? actionLabel;

  /// Callback triggered when the optional primary action button is pressed.
  final VoidCallback? onAction;

  /// Optional secondary action button label.
  final String? secondaryActionLabel;

  /// Callback triggered when the optional secondary action button is pressed.
  final VoidCallback? onSecondaryAction;

  /// Whether to wrap the content in a [SingleChildScrollView].
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final content = Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            child: Icon(icon, size: 26),
          ),
          const SizedBox(height: 12),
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
          if ((actionLabel != null && onAction != null) ||
              (secondaryActionLabel != null &&
                  onSecondaryAction != null)) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                if (actionLabel != null && onAction != null)
                  FilledButton(
                    onPressed: onAction,
                    child: Text(actionLabel!),
                  ),
                if (secondaryActionLabel != null &&
                    onSecondaryAction != null)
                  OutlinedButton(
                    onPressed: onSecondaryAction,
                    child: Text(secondaryActionLabel!),
                  ),
              ],
            ),
          ],
        ],
      ),
    );

    return Center(
      child: scrollable ? SingleChildScrollView(child: content) : content,
    );
  }
}
