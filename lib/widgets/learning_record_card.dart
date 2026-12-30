import 'package:material_ui/material_ui.dart';

import '../models/learning_record.dart';
import 'mentora_card.dart';

/// Displays a summary card for a [LearningRecord] in My Records.
class LearningRecordCard extends StatelessWidget {
  /// Creates a [LearningRecordCard].
  const LearningRecordCard({
    super.key,
    required this.record,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  /// Learning or decision record rendered by this card.
  final LearningRecord record;

  /// Callback invoked when the card is tapped.
  final VoidCallback? onTap;

  /// Optional callback invoked when the edit action is tapped.
  final VoidCallback? onEdit;

  /// Optional callback invoked when the delete action is tapped.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDecision = record.type == RecordType.decision;

    return MentoraCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDecision
                            ? colors.tertiaryContainer
                            : colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isDecision
                                ? Icons.fact_check_outlined
                                : Icons.menu_book_outlined,
                            size: 13,
                            color: isDecision
                                ? colors.onTertiaryContainer
                                : colors.onSecondaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            record.type.label,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: isDecision
                                  ? colors.onTertiaryContainer
                                  : colors.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatShortDate(record.sessionDate),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (onEdit != null)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Edit ${record.displayTitle}',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
              if (onDelete != null)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Delete ${record.displayTitle}',
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: colors.error,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            record.displayTitle,
            style: theme.textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 14,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      record.tutorName,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.school_outlined,
                    size: 14,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      record.subject,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              if (record.durationMinutes > 0)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.schedule_outlined,
                      size: 14,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${record.durationMinutes} min',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
            ],
          ),
          if (record.notes.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              record.notes,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
