import 'package:material_ui/material_ui.dart';

import '../models/learning_record.dart';
import '../models/tutor_selection.dart';
import 'mentora_card.dart';

/// Displays a saved [TutorSelection] card inside My Records.
class SavedSelectionCard extends StatelessWidget {
  /// Creates a [SavedSelectionCard].
  const SavedSelectionCard({
    super.key,
    required this.selection,
    this.onTap,
    this.onRemove,
  });

  /// Saved tutor selection displayed by this card.
  final TutorSelection selection;

  /// Optional tap callback, e.g. to open the tutor's profile.
  final VoidCallback? onTap;

  /// Optional callback to remove this saved selection.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasNote = selection.decisionNote.trim().isNotEmpty;

    return MentoraCard(
      onTap: onTap,
      borderColor: colors.primary.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                child: const Icon(Icons.bookmark_rounded, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selection.tutorName,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${selection.subject} • Saved ${formatShortDate(selection.selectedAt)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (onRemove != null)
                IconButton(
                  tooltip: 'Remove ${selection.tutorName} selection',
                  onPressed: onRemove,
                  icon: Icon(
                    Icons.bookmark_remove_outlined,
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              hasNote ? selection.decisionNote : selection.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: hasNote ? colors.onSurface : colors.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
