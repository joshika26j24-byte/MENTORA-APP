import 'package:material_ui/material_ui.dart';

import '../models/tutor.dart';
import '../services/mentora_service.dart';
import '../utils/responsive.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/section_header.dart';
import '../widgets/tutor_form.dart';

/// Screen for editing an existing [Tutor]'s details and video URL.
class EditTutorScreen extends StatelessWidget {
  /// Creates an [EditTutorScreen] pre-filled with [tutor].
  const EditTutorScreen({
    super.key,
    required this.tutor,
    this.service,
  });

  /// Existing tutor profile being edited.
  final Tutor tutor;

  /// Optional shared service that persists updated tutor fields.
  final MentoraService? service;

  void _handleSave(BuildContext context, TutorFormData data) {
    final updated = tutor.copyWith(
      name: data.name,
      subject: data.subject,
      description: data.description,
      videoUrl: data.videoUrl,
    );

    service?.updateTutor(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${updated.name} updated')),
    );
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Tutor')),
      body: ResponsiveContent(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: ResponsiveLayout.pagePadding(context),
          children: [
            AnimatedFadeSlide(
              index: 0,
              child: SectionHeader(
                title: 'Update Tutor Details',
                subtitle: 'Modify information or video URL for ${tutor.name}',
                icon: Icons.edit_note_rounded,
              ),
            ),
            const SizedBox(height: 16),
            AnimatedFadeSlide(
              index: 1,
              child: TutorForm(
                initialTutor: tutor,
                submitLabel: 'Save Changes',
                submitIcon: Icons.save_outlined,
                onSubmit: (data) => _handleSave(context, data),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
