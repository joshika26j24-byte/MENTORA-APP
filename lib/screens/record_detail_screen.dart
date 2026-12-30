import 'package:material_ui/material_ui.dart';

import '../models/learning_record.dart';
import '../routes/app_routes.dart';
import '../services/mentora_service.dart';
import '../utils/responsive.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/delete_tutor_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/loading_state_view.dart';
import '../widgets/mentora_card.dart';
import '../widgets/section_header.dart';
import '../widgets/unavailable_banner.dart';
import 'record_form_screen.dart';

/// Displays complete details for a learning or decision [LearningRecord].
class RecordDetailScreen extends StatefulWidget {
  /// Creates a [RecordDetailScreen].
  const RecordDetailScreen({
    super.key,
    required this.record,
    this.service,
  });

  /// Initial record to display.
  final LearningRecord record;

  /// Optional shared service enabling live updates, editing, and deletion.
  final MentoraService? service;

  @override
  State<RecordDetailScreen> createState() => _RecordDetailScreenState();
}

class _RecordDetailScreenState extends State<RecordDetailScreen> {
  bool _isDeleted = false;

  void _openEdit(BuildContext context, LearningRecord current) {
    Navigator.of(context).push(
      AppRoutes.smoothRoute<LearningRecord>(
        RecordFormScreen(initialRecord: current, service: widget.service),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    LearningRecord current,
  ) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Delete Record?',
      message:
          'Remove "${current.displayTitle}" from My Records? This action cannot be undone.',
    );
    if (!confirmed || !context.mounted) return;
    _isDeleted = true;
    widget.service?.deleteRecord(current.id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Record deleted')),
    );
    Navigator.of(context).pop();
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }

  Widget _buildScaffold(BuildContext context, LearningRecord current) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDecision = current.type == RecordType.decision;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Details'),
        actions: [
          IconButton(
            tooltip: 'Edit Record',
            onPressed: () => _openEdit(context, current),
            icon: const Icon(Icons.edit_outlined),
          ),
          if (widget.service != null)
            IconButton(
              tooltip: 'Delete Record',
              onPressed: () => _confirmDelete(context, current),
              icon: Icon(
                Icons.delete_outline_rounded,
                color: colors.error,
              ),
            ),
        ],
      ),
      body: ResponsiveContent(
        child: ListView(
          padding: ResponsiveLayout.pagePadding(context),
          children: [
          AnimatedFadeSlide(
            index: 0,
            child: MentoraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                        child: Text(
                          current.type.label,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: isDecision
                                ? colors.onTertiaryContainer
                                : colors.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        formatShortDate(current.sessionDate),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    current.displayTitle,
                    style: theme.textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          AnimatedFadeSlide(
            index: 1,
            child: MentoraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Session & Decision Details',
                    icon: Icons.info_outline_rounded,
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    context,
                    label: 'Tutor',
                    value: current.tutorName.trim().isNotEmpty
                        ? current.tutorName
                        : 'Tutor not specified',
                  ),
                  _buildDetailRow(
                    context,
                    label: 'Subject',
                    value: current.subject.trim().isNotEmpty
                        ? current.subject
                        : 'Subject not specified',
                  ),
                  if (current.durationMinutes > 0)
                    _buildDetailRow(
                      context,
                      label: 'Duration',
                      value: '${current.durationMinutes} minutes',
                    ),
                  Text('Notes', style: theme.textTheme.labelMedium),
                  const SizedBox(height: 6),
                  if (current.notes.trim().isEmpty)
                    const UnavailableBanner(
                      icon: Icons.notes_outlined,
                      message: 'No study or decision notes recorded yet.',
                    )
                  else
                    Text(
                      current.notes,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeService = widget.service;
    if (activeService == null) {
      return _buildScaffold(context, widget.record);
    }

    return ListenableBuilder(
      listenable: activeService,
      builder: (context, child) {
        if (activeService.isLoading) {
          return Scaffold(
            appBar: AppBar(title: const Text('Record Details')),
            body: const LoadingStateView(
              title: 'Loading Record Details...',
              message: 'Fetching session notes and record details.',
            ),
          );
        }
        final persistedRecord = activeService.findRecordById(widget.record.id);
        if (persistedRecord == null && !_isDeleted) {
          return Scaffold(
            appBar: AppBar(title: const Text('Record Details')),
            body: EmptyStateView(
              icon: Icons.note_outlined,
              title: 'Record Unavailable',
              message:
                  'This learning or decision record was removed or is no longer available.',
              actionLabel: 'Go Back',
              onAction: () => Navigator.of(context).pop(),
            ),
          );
        }
        return _buildScaffold(context, persistedRecord ?? widget.record);
      },
    );
  }
}
