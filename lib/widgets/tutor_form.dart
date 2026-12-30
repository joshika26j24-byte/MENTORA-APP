import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/tutor.dart';
import '../utils/form_validators.dart';
import 'mentora_card.dart';

/// Collected form values for creating or updating a [Tutor].
class TutorFormData {
  /// Creates a [TutorFormData] bundle.
  const TutorFormData({
    required this.name,
    required this.subject,
    required this.description,
    required this.videoUrl,
  });

  /// Trimmed tutor name.
  final String name;

  /// Trimmed primary subject.
  final String subject;

  /// Trimmed tutor description.
  final String description;

  /// Trimmed video URL (may be empty).
  final String videoUrl;
}

/// Reusable validated form for creating or editing a tutor profile.
class TutorForm extends StatefulWidget {
  /// Creates a [TutorForm].
  const TutorForm({
    super.key,
    this.initialTutor,
    required this.submitLabel,
    required this.submitIcon,
    required this.onSubmit,
    this.resetOnSubmit = false,
  });

  /// Optional tutor used to pre-populate the form when editing.
  final Tutor? initialTutor;

  /// Label displayed on the primary save button.
  final String submitLabel;

  /// Icon displayed on the primary save button.
  final IconData submitIcon;

  /// Callback invoked with validated [TutorFormData].
  final ValueChanged<TutorFormData> onSubmit;

  /// Whether to clear all fields after a successful submission.
  final bool resetOnSubmit;

  @override
  State<TutorForm> createState() => _TutorFormState();
}

class _TutorFormState extends State<TutorForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _subjectController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _videoUrlController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTutor;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _subjectController = TextEditingController(text: initial?.subject ?? '');
    _descriptionController = TextEditingController(
      text: initial?.description ?? '',
    );
    _videoUrlController = TextEditingController(text: initial?.videoUrl ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    _videoUrlController.dispose();
    super.dispose();
  }

  Future<void> _pasteVideoUrl() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final pasted = data?.text?.trim() ?? '';
      if (!mounted) return;
      if (pasted.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Clipboard is empty')),
        );
        return;
      }
      _videoUrlController.value = TextEditingValue(
        text: pasted,
        selection: TextSelection.collapsed(offset: pasted.length),
      );
      _formKey.currentState?.validate();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to read from clipboard.')),
      );
    }
  }

  void _handleSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the highlighted tutor details before saving.'),
        ),
      );
      return;
    }

    final data = TutorFormData(
      name: _nameController.text.trim(),
      subject: _subjectController.text.trim(),
      description: _descriptionController.text.trim(),
      videoUrl: _videoUrlController.text.trim(),
    );

    if (widget.resetOnSubmit) {
      _nameController.clear();
      _subjectController.clear();
      _descriptionController.clear();
      _videoUrlController.clear();
      _formKey.currentState?.reset();
    }

    FocusScope.of(context).unfocus();
    widget.onSubmit(data);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return MentoraCard(
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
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
              validator: FormValidators.validateTutorName,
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
              validator: FormValidators.validateSubject,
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
                helperText: 'At least 10 characters so learners know what to expect',
                alignLabelWithHint: true,
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Icon(
                    Icons.description_outlined,
                    color: colors.primary,
                  ),
                ),
              ),
              validator: FormValidators.validateDescription,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _videoUrlController,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Video URL',
                hintText: 'https://www.youtube.com/watch?v=...',
                helperText: 'Optional http:// or https:// lesson video link',
                prefixIcon: Icon(
                  Icons.ondemand_video_outlined,
                  color: colors.tertiary,
                ),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Paste video URL',
                      onPressed: _pasteVideoUrl,
                      icon: const Icon(Icons.content_paste_rounded),
                    ),
                    IconButton(
                      tooltip: 'Clear video URL',
                      onPressed: () => _videoUrlController.clear(),
                      icon: const Icon(Icons.clear_rounded),
                    ),
                  ],
                ),
              ),
              validator: FormValidators.validateVideoUrl,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _handleSubmit,
              icon: Icon(widget.submitIcon),
              label: Text(widget.submitLabel),
            ),
          ],
        ),
      ),
    );
  }
}
