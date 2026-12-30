import 'package:material_ui/material_ui.dart';

import '../models/learning_record.dart';
import '../models/tutor_selection.dart';
import '../routes/app_routes.dart';
import '../services/external_url_launcher.dart';
import '../services/mentora_service.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/learning_record_card.dart';
import '../widgets/mentora_card.dart';
import '../widgets/saved_selection_card.dart';
import '../widgets/section_header.dart';
import 'tutor_profile_screen.dart';

/// Displays saved tutor selections and personal learning or decision records.
class MyRecordsScreen extends StatelessWidget {
  /// Creates a [MyRecordsScreen].
  const MyRecordsScreen({
    super.key,
    this.service,
    this.onBrowseTutors,
    this.urlLauncher,
  });

  /// Shared Mentora service providing saved selections and learning records.
  final MentoraService? service;

  /// Optional callback to navigate to the Tutor Board when no selections exist.
  final VoidCallback? onBrowseTutors;

  /// Optional URL launcher passed when opening a saved tutor's profile.
  final ExternalUrlLauncher? urlLauncher;

  void _openSelectedTutor(
    BuildContext context,
    MentoraService activeService,
    TutorSelection selection,
  ) {
    final tutor = activeService.findTutorById(selection.tutorId);
    if (tutor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${selection.tutorName} is no longer on the Tutor Board.'),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      AppRoutes.smoothRoute<void>(
        TutorProfileScreen(
          tutor: tutor,
          service: activeService,
          urlLauncher: urlLauncher,
        ),
      ),
    );
  }

  void _removeSelection(
    BuildContext context,
    MentoraService activeService,
    TutorSelection selection,
  ) {
    activeService.removeTutorSelection(selection.tutorId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${selection.tutorName} removed from saved selections'),
      ),
    );
  }

  Widget _buildContent(BuildContext context, MentoraService? activeService) {
    final selections = activeService?.savedSelections ?? const <TutorSelection>[];
    final records = activeService?.records ?? const <LearningRecord>[];

    return ListView(
      key: const PageStorageKey<String>('my_records_screen'),
      padding: const EdgeInsets.all(16),
      children: [
        SectionHeader(
          title: 'My Records',
          subtitle:
              '${selections.length} saved selections • ${records.length} records',
        ),
        const SizedBox(height: 18),
        SectionHeader(
          title: 'Saved Tutor Selections',
          subtitle: 'Shortlisted tutors for informed decision-making',
          trailing: onBrowseTutors != null
              ? TextButton(
                  onPressed: onBrowseTutors,
                  child: const Text('Browse'),
                )
              : null,
        ),
        const SizedBox(height: 10),
        if (selections.isEmpty)
          MentoraCard(
            child: EmptyStateView(
              icon: Icons.bookmark_border_rounded,
              title: 'No saved tutor selections yet',
              message:
                  'Select tutors on the Tutor Board to compare and review them here.',
              actionLabel: onBrowseTutors != null ? 'Browse Tutors' : null,
              onAction: onBrowseTutors,
            ),
          )
        else
          for (final selection in selections) ...[
            SavedSelectionCard(
              selection: selection,
              onTap: activeService != null
                  ? () => _openSelectedTutor(context, activeService, selection)
                  : null,
              onRemove: activeService != null
                  ? () => _removeSelection(context, activeService, selection)
                  : null,
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 20),
        const SectionHeader(
          title: 'Learning & Decision Records',
          subtitle: 'Session logs and tutor decision notes',
        ),
        const SizedBox(height: 10),
        if (records.isEmpty)
          const MentoraCard(
            child: EmptyStateView(
              icon: Icons.history_edu_outlined,
              title: 'No learning records yet',
              message:
                  'Your completed study logs and decision records will appear here.',
            ),
          )
        else
          for (final record in records) ...[
            LearningRecordCard(record: record),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeService = service;
    if (activeService == null) {
      return _buildContent(context, null);
    }

    return ListenableBuilder(
      listenable: activeService,
      builder: (context, child) => _buildContent(context, activeService),
    );
  }
}
