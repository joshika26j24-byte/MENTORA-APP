import 'package:material_ui/material_ui.dart';

import '../models/tutor.dart';
import 'mentora_card.dart';

/// Displays a summary card for a [Tutor] on the Tutor Board.
class TutorProfileCard extends StatelessWidget {
  /// Creates a [TutorProfileCard].
  const TutorProfileCard({
    super.key,
    required this.tutor,
    this.isSelected = false,
    this.onTap,
    this.onToggleSelect,
    this.onDelete,
  });

  /// Tutor data rendered by this card.
  final Tutor tutor;

  /// Whether this tutor is saved in the learner's selections.
  final bool isSelected;

  /// Callback invoked when the card is tapped.
  final VoidCallback? onTap;

  /// Optional callback invoked when the selection bookmark button is tapped.
  final VoidCallback? onToggleSelect;

  /// Optional callback invoked when the card's delete button is pressed.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasVideo = tutor.videoUrl.trim().isNotEmpty;

    return MentoraCard(
      onTap: onTap,
      borderColor: isSelected
          ? colors.primary.withValues(alpha: 0.45)
          : colors.outlineVariant,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 310;

          final actionButtons = <Widget>[
            if (onToggleSelect != null)
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: isSelected
                    ? 'Remove selection for ${tutor.name}'
                    : 'Save selection for ${tutor.name}',
                onPressed: onToggleSelect,
                icon: Icon(
                  isSelected
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color:
                      isSelected ? colors.primary : colors.onSurfaceVariant,
                ),
              ),
            if (onDelete != null)
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Delete ${tutor.name}',
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: colors.error,
                ),
              ),
          ];

          final videoStatusBadge = Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: hasVideo
                  ? colors.primaryContainer.withValues(alpha: 0.45)
                  : colors.surfaceContainerHighest.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  hasVideo
                      ? Icons.ondemand_video_rounded
                      : Icons.video_call_outlined,
                  size: 16,
                  color: hasVideo ? colors.primary : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    hasVideo ? 'Video lesson linked' : 'No video URL yet',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color:
                          hasVideo ? colors.primary : colors.onSurfaceVariant,
                      fontWeight:
                          hasVideo ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: isCompact ? 21 : 24,
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.onPrimaryContainer,
                    child: Text(
                      tutor.initials,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tutor.name,
                          style: theme.textTheme.titleMedium,
                          maxLines: isCompact ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colors.secondaryContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.menu_book_outlined,
                                    size: 12,
                                    color: colors.onSecondaryContainer,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      tutor.subject,
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: colors.onSecondaryContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (tutor.experienceYears > 0)
                              Text(
                                '${tutor.experienceYears} yrs exp',
                                style: theme.textTheme.bodySmall,
                              ),
                            if (isSelected)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Selected',
                                  style:
                                      theme.textTheme.labelMedium?.copyWith(
                                    color: colors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!isCompact) ...actionButtons,
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                tutor.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              if (isCompact && actionButtons.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    videoStatusBadge,
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: actionButtons,
                    ),
                  ],
                )
              else
                videoStatusBadge,
            ],
          );
        },
      ),
    );
  }
}
