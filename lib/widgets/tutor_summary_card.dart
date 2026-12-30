import 'package:material_ui/material_ui.dart';

import 'mentora_card.dart';
import 'unavailable_banner.dart';

/// Displays an overview of registered tutors, subjects, and linked videos.
class TutorSummaryCard extends StatelessWidget {
  /// Creates a [TutorSummaryCard].
  const TutorSummaryCard({
    super.key,
    required this.tutorCount,
    required this.subjectCount,
    required this.videoCount,
    required this.subjects,
    this.onViewBoard,
  });

  /// Total number of tutors on the Tutor Board.
  final int tutorCount;

  /// Number of distinct subjects covered.
  final int subjectCount;

  /// Number of tutors with a linked video URL.
  final int videoCount;

  /// Distinct subject names shown as summary tags.
  final List<String> subjects;

  /// Optional callback invoked when the user taps to open the Tutor Board.
  final VoidCallback? onViewBoard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return MentoraCard(
      onTap: onViewBoard,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 290 || textScale >= 1.25;
          final metrics = [
            _SummaryMetricTile(
              label: 'Tutors',
              value: '$tutorCount',
              icon: Icons.people_outline_rounded,
              tint: colors.primary,
            ),
            _SummaryMetricTile(
              label: 'Subjects',
              value: '$subjectCount',
              icon: Icons.menu_book_outlined,
              tint: colors.secondary,
            ),
            _SummaryMetricTile(
              label: 'Videos',
              value: '$videoCount',
              icon: Icons.ondemand_video_outlined,
              tint: colors.tertiary,
            ),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.analytics_outlined,
                            color: colors.onPrimaryContainer,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Tutor Board Summary',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    if (onViewBoard != null)
                      TextButton.icon(
                        onPressed: onViewBoard,
                        icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                        label: const Text('View Board'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (isNarrow)
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: metrics
                      .map(
                        (tile) => SizedBox(
                          width: (constraints.maxWidth - 10) / 2,
                          child: tile,
                        ),
                      )
                      .toList(),
                )
              else
                Row(
                  children: [
                    for (var i = 0; i < metrics.length; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(child: metrics[i]),
                    ],
                  ],
                ),
              if (subjects.isEmpty) ...[
                const SizedBox(height: 14),
                const UnavailableBanner(
                  icon: Icons.auto_stories_outlined,
                  message:
                      'No subjects available yet. Add a tutor to populate your summary.',
                ),
              ] else ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: subjects
                      .take(4)
                      .map(
                        (subject) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color:
                                  colors.outlineVariant.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_stories_outlined,
                                size: 13,
                                color: colors.secondary,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  subject,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colors.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SummaryMetricTile extends StatelessWidget {
  const _SummaryMetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: tint),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(color: colors.onSurface),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
