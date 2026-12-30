import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state_view.dart';
import '../widgets/section_header.dart';

/// Displays the directory of available tutors.
class TutorBoardScreen extends StatelessWidget {
  /// Creates a [TutorBoardScreen].
  const TutorBoardScreen({
    super.key,
    this.onAddTutor,
  });

  /// Optional callback to navigate to the Add Tutor screen.
  final VoidCallback? onAddTutor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Tutor Board',
            subtitle: 'Browse available mentors and subjects',
          ),
          Expanded(
            child: EmptyStateView(
              icon: Icons.school_outlined,
              title: 'No tutors listed yet',
              message: 'Tutors added to Mentora will appear on this board.',
              actionLabel: onAddTutor != null ? 'Register Tutor' : null,
              onAction: onAddTutor,
            ),
          ),
        ],
      ),
    );
  }
}
