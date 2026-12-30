import 'package:material_ui/material_ui.dart';

import '../models/tutor.dart';
import '../services/mentora_service.dart';
import '../utils/form_validators.dart';
import '../widgets/mentora_card.dart';
import '../widgets/section_header.dart';

/// Form screen for registering a new tutor profile on Mentora.
class AddTutorScreen extends StatefulWidget {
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

  @override
  State<AddTutorScreen> createState() => _AddTutorScreenState();
}

class _AddTutorScreenState extends State<AddTutorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _videoUrlController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    _videoUrlController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final tutor = Tutor(
      id: 'tutor-${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      subject: _subjectController.text.trim(),
      description: _descriptionController.text.trim(),
      videoUrl: _videoUrlController.text.trim(),
    );

    widget.service?.addTutor(tutor);
    _formKey.currentState?.reset();
    _nameController.clear();
    _subjectController.clear();
    _descriptionController.clear();
    _videoUrlController.clear();

    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${tutor.name} added to Tutor Board')),
    );
    widget.onTutorAdded?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListView(
      key: const PageStorageKey<String>('add_tutor_screen'),
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Add Tutor',
          subtitle: 'Create a mentor profile for the Tutor Board',
        ),
        const SizedBox(height: 16),
        MentoraCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Tutor Name',
                    hintText: 'e.g. Dr. Priya Sharma',
                    prefixIcon: Icon(
                      Icons.person_outline_rounded,
                      color: colors.primary,
                    ),
                  ),
                  validator: (value) => FormValidators.validateRequired(
                    value,
                    fieldName: 'Tutor Name',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _subjectController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Subject',
                    hintText: 'e.g. Chemistry',
                    prefixIcon: Icon(
                      Icons.menu_book_outlined,
                      color: colors.secondary,
                    ),
                  ),
                  validator: (value) => FormValidators.validateRequired(
                    value,
                    fieldName: 'Subject',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    hintText:
                        'Describe teaching background, topics, and focus areas',
                    alignLabelWithHint: true,
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(bottom: 40),
                      child: Icon(
                        Icons.description_outlined,
                        color: colors.primary,
                      ),
                    ),
                  ),
                  validator: (value) => FormValidators.validateRequired(
                    value,
                    fieldName: 'Description',
                    minLength: 10,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _videoUrlController,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: 'Video URL',
                    hintText: 'https://www.youtube.com/watch?v=...',
                    prefixIcon: Icon(
                      Icons.ondemand_video_outlined,
                      color: colors.tertiary,
                    ),
                    suffixIcon: IconButton(
                      tooltip: 'Clear video URL',
                      onPressed: () => _videoUrlController.clear(),
                      icon: const Icon(Icons.clear_rounded),
                    ),
                  ),
                  validator: FormValidators.validateVideoUrl,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _submitForm,
                  icon: const Icon(Icons.person_add_outlined),
                  label: const Text('Save Tutor'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
