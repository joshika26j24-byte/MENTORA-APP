import 'package:material_ui/material_ui.dart';

/// Horizontal subject filter chip bar with clear filter controls.
class SubjectFilterBar extends StatelessWidget {
  /// Creates a [SubjectFilterBar].
  const SubjectFilterBar({
    super.key,
    required this.subjects,
    required this.selectedSubject,
    required this.onSelected,
    this.hasActiveFilters = false,
    this.onClearFilters,
  });

  /// Available subject names displayed as filter chips.
  final List<String> subjects;

  /// Currently selected subject, or `null` when showing all subjects.
  final String? selectedSubject;

  /// Callback invoked when a subject chip or "All" is selected.
  final ValueChanged<String?> onSelected;

  /// Whether any board filter (subject or search) is currently active.
  final bool hasActiveFilters;

  /// Callback invoked when the user presses "Clear Filter".
  final VoidCallback? onClearFilters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final showClear = selectedSubject != null || hasActiveFilters;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.filter_list_rounded,
              size: 18,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Filter by Subject',
                style: theme.textTheme.labelMedium,
              ),
            ),
            if (showClear && onClearFilters != null)
              TextButton.icon(
                onPressed: onClearFilters,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                label: const Text('Clear Filter'),
              ),
          ],
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: selectedSubject == null,
                onSelected: (_) => onSelected(null),
              ),
              for (final subject in subjects) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(subject),
                  selected: selectedSubject == subject,
                  onSelected: (selected) =>
                      onSelected(selected ? subject : null),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
