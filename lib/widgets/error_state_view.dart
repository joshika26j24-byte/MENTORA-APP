import 'package:material_ui/material_ui.dart';

import 'mentora_card.dart';

/// Safe fallback view rendered when an operation or widget encounters an error.
class ErrorStateView extends StatelessWidget {
  /// Creates an [ErrorStateView].
  const ErrorStateView({
    super.key,
    this.title = 'Something went wrong',
    this.message = 'An unexpected issue occurred, but your workspace is safe.',
    this.onRetry,
    this.retryLabel = 'Try Again',
    this.onDismiss,
    this.dismissLabel = 'Dismiss',
  });

  /// Short headline describing the error state.
  final String title;

  /// Friendly explanation suitable for end users.
  final String message;

  /// Optional callback invoked when the retry action is tapped.
  final VoidCallback? onRetry;

  /// Label for the retry action button.
  final String retryLabel;

  /// Optional callback invoked when the dismiss/continue action is tapped.
  final VoidCallback? onDismiss;

  /// Label for the dismiss/continue action button.
  final String dismissLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: MentoraCard(
          borderColor: colors.error.withValues(alpha: 0.4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: colors.errorContainer,
                foregroundColor: colors.onErrorContainer,
                child: const Icon(Icons.error_outline_rounded, size: 26),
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
              if (onRetry != null || onDismiss != null) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    if (onRetry != null)
                      FilledButton.icon(
                        onPressed: onRetry,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(retryLabel),
                      ),
                    if (onDismiss != null)
                      OutlinedButton(
                        onPressed: onDismiss,
                        child: Text(dismissLabel),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Safe [ErrorWidget.builder] fallback preventing red crash screens or blank UI.
Widget buildSafeErrorWidget(FlutterErrorDetails details) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Material(
      color: const Color(0xFFF6F8FC),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: const Card(
                color: Color(0xFFFFFFFF),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 36,
                        color: Color(0xFFDC2626),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Display Error Recovered',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 6),
                      Text(
                        'A section failed to render cleanly. Please switch tabs or reopen this screen.',
                        style: TextStyle(color: Color(0xFF475569)),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
