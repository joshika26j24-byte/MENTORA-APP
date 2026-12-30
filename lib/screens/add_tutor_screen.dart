import 'package:material_ui/material_ui.dart';

import '../models/tutor.dart';
import '../services/mentora_service.dart';
import '../utils/responsive.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/section_header.dart';
import '../widgets/tutor_form.dart';

/// Form screen for registering a new tutor profile on Mentora.
class AddTutorScreen extends StatelessWidget {
  /// Creates an [AddTutorScreen].
  const AddTutorScreen({
    super.key,
    this.service,
    this.onTutorAdded,
  });

  /// Optional shared service receiving the created tutor profile.
  final MentoraService? service;

  /// Optional callback invoked after a tutor is successfully added.
  final VoidCallback? onTutorAdded;

  void _handleCreate(BuildContext context, TutorFormData data) {
    final tutor = Tutor(
      id: 'tutor-${DateTime.now().microsecondsSinceEpoch}',
      name: data.name,
      subject: data.subject,
      description: data.description,
      videoUrl: data.videoUrl,
    );

    service?.addTutor(tutor);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${tutor.name} added to Tutor Board')),
    );
    onTutorAdded?.call();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveContent(
      child: ListView(
        key: const PageStorageKey<String>('add_tutor_screen'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: ResponsiveLayout.pagePadding(context),
        children: [
          const AnimatedFadeSlide(
            index: 0,
            child: SectionHeader(
              title: 'Add Tutor',
              subtitle: 'Create a mentor profile for the Tutor Board',
              icon: Icons.person_add_outlined,
            ),
          ),
          const SizedBox(height: 16),
          AnimatedFadeSlide(
            index: 1,
            child: TutorForm(
              submitLabel: 'Save Tutor',
              submitIcon: Icons.person_add_outlined,
              resetOnSubmit: true,
              onSubmit: (data) => _handleCreate(context, data),
            ),
          ),
        ],
      ),
    );
  }
}
