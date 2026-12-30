import 'package:material_ui/material_ui.dart';

import '../models/tutor.dart';
import '../routes/app_routes.dart';
import '../services/external_url_launcher.dart';
import '../services/mentora_service.dart';
import '../widgets/delete_tutor_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/section_header.dart';
import '../widgets/tutor_profile_card.dart';
import 'tutor_profile_screen.dart';

/// Displays the directory of tutor profiles in clean Material 3 cards.
class TutorBoardScreen extends StatelessWidget {
  /// Creates a [TutorBoardScreen].
  const TutorBoardScreen({
    super.key,
    this.service,
    this.onAddTutor,
    this.urlLauncher,
  });

  /// Shared Mentora service supplying registered tutor profiles.
  final MentoraService? service;

  /// Optional callback to navigate to the Add Tutor screen when empty.
  final VoidCallback? onAddTutor;

  /// Optional URL launcher passed to opened tutor profiles.
  final ExternalUrlLauncher? urlLauncher;

  Future<void> _confirmDelete(BuildContext context, Tutor tutor) async {
    final confirmed = await showDeleteTutorDialog(
      context,
      tutorName: tutor.name,
    );
    if (!confirmed || !context.mounted) return;
    service?.deleteTutor(tutor.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${tutor.name} deleted')),
    );
  }

  Widget _buildBoard(List<Tutor> tutors) {
    if (tutors.isEmpty) {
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

    return ListView.separated(
      key: const PageStorageKey<String>('tutor_board_screen'),
      padding: const EdgeInsets.all(16),
      itemCount: tutors.length + 1,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == 0) {
          return SectionHeader(
            title: 'Tutor Board',
            subtitle: '${tutors.length} mentors available across subjects',
          );
        }
        final tutor = tutors[index - 1];
        return TutorProfileCard(
          tutor: tutor,
          onTap: () => Navigator.of(context).push(
            AppRoutes.smoothRoute<void>(
              TutorProfileScreen(
                tutor: tutor,
                service: service,
                urlLauncher: urlLauncher,
              ),
            ),
          ),
          onDelete: service != null ? () => _confirmDelete(context, tutor) : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeService = service;
    if (activeService == null) {
      return _buildBoard(const []);
    }

    return ListenableBuilder(
      listenable: activeService,
      builder: (context, child) => _buildBoard(activeService.tutors),
    );
  }
}
