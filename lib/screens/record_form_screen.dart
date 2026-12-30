import 'package:material_ui/material_ui.dart';

import '../models/learning_record.dart';
import '../services/mentora_service.dart';
import '../utils/form_validators.dart';
import '../utils/responsive.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/mentora_card.dart';
import '../widgets/section_header.dart';

/// Form screen for adding or editing a learning or decision record.
class RecordFormScreen extends StatefulWidget {
  /// Creates a [RecordFormScreen], pre-filled if [initialRecord] is supplied.
  const RecordFormScreen({
    super.key,
    this.initialRecord,
    this.service,
  });

  /// Existing record being edited, or `null` when creating a new record.
  final LearningRecord? initialRecord;

  /// Shared service persisting the created or updated record.
  final MentoraService? service;

  @override
  State<RecordFormScreen> createState() => _RecordFormScreenState();
}

class _RecordFormScreenState extends State<RecordFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _tutorNameController;
  late final TextEditingController _subjectController;
  late final TextEditingController _durationController;
  late final TextEditingController _notesController;
  late RecordType _selectedType;
  late DateTime _selectedDate;

  bool get _isEditing => widget.initialRecord != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialRecord;
    _selectedType = initial?.type ?? RecordType.learning;
    _selectedDate = initial?.sessionDate ?? DateTime.now();
    _titleController = TextEditingController(text: initial?.title ?? '');
    _tutorNameController = TextEditingController(
      text: initial?.tutorName ?? '',
    );
    _subjectController = TextEditingController(text: initial?.subject ?? '');
    _durationController = TextEditingController(
      text: (initial != null && initial.durationMinutes > 0)
          ? '${initial.durationMinutes}'
          : '',
    );
    _notesController = TextEditingController(text: initial?.notes ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _tutorNameController.dispose();
    _subjectController.dispose();
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    try {
      final picked = await showDatePicker(
        context: context,
        initialDate: _selectedDate,
        firstDate: DateTime(2020),
        lastDate: DateTime(2035),
      );
      if (picked == null || !mounted) return;
      setState(() => _selectedDate = picked);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open date picker.')),
      );
    }
  }

  void _saveRecord() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the highlighted fields before saving.'),
        ),
      );
      return;
    }

    final parsedMinutes =
        int.tryParse(_durationController.text.trim()) ?? 0;
    final record = LearningRecord(
      id: widget.initialRecord?.id ??
          'rec-${DateTime.now().microsecondsSinceEpoch}',
      type: _selectedType,
      title: _titleController.text.trim(),
      tutorName: _tutorNameController.text.trim(),
      subject: _subjectController.text.trim(),
      sessionDate: _selectedDate,
      durationMinutes: parsedMinutes,
      notes: _notesController.text.trim(),
    );

    if (_isEditing) {
      widget.service?.updateRecord(record);
    } else {
      widget.service?.addRecord(record);
    }

    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'Record updated' : 'Record added to My Records',
        ),
      ),
    );
    Navigator.of(context).pop(record);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final quickTutors = widget.service?.tutors ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Record' : 'Add Record'),
      ),
      body: ResponsiveContent(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: ResponsiveLayout.pagePadding(context),
          children: [
          AnimatedFadeSlide(
            index: 0,
            child: SectionHeader(
              title: _isEditing
                  ? 'Update Record Details'
                  : 'New Learning or Decision Record',
              subtitle:
                  'Track study sessions or document tutor selection decisions',
              icon: _isEditing ? Icons.edit_note_rounded : Icons.note_add_outlined,
            ),
          ),
          const SizedBox(height: 16),
          AnimatedFadeSlide(
            index: 1,
            child: MentoraCard(
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<RecordType>(
                    segments: const [
                      ButtonSegment<RecordType>(
                        value: RecordType.learning,
                        label: Text('Learning'),
                        icon: Icon(Icons.menu_book_outlined),
                      ),
                      ButtonSegment<RecordType>(
                        value: RecordType.decision,
                        label: Text('Decision'),
                        icon: Icon(Icons.fact_check_outlined),
                      ),
                    ],
                    selected: {_selectedType},
                    onSelectionChanged: (selection) {
                      setState(() => _selectedType = selection.first);
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleController,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: 'Record Title',
                      hintText: _selectedType == RecordType.decision
                          ? 'e.g. Final Calculus Tutor Choice'
                          : 'e.g. Derivatives Practice Session',
                      prefixIcon: Icon(
                        Icons.title_rounded,
                        color: colors.primary,
                      ),
                    ),
                    validator: (value) => FormValidators.validateRequired(
                      value,
                      fieldName: 'a record title',
                      minLength: 2,
                      maxLength: 80,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (!_isEditing && quickTutors.isNotEmpty) ...[
                    Text(
                      'Quick-fill from Tutor Board',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final tutor in quickTutors) ...[
                            ActionChip(
                              label: Text(tutor.name),
                              onPressed: () {
                                _tutorNameController.text = tutor.name;
                                _subjectController.text = tutor.subject;
                              },
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _tutorNameController,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Tutor Name',
                      hintText: 'e.g. Dr. Ananya Rao',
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
                      hintText: 'e.g. Mathematics',
                      prefixIcon: Icon(
                        Icons.school_outlined,
                        color: colors.secondary,
                      ),
                    ),
                    validator: FormValidators.validateSubject,
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final stackDateMinutes =
                          constraints.maxWidth < 330 ||
                          MediaQuery.textScalerOf(context).scale(1) >= 1.25;
                      final dateButton = OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(
                          'Date: ${formatShortDate(_selectedDate)}',
                        ),
                      );
                      final minutesField = TextFormField(
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Minutes (optional)',
                          hintText: '45',
                        ),
                        validator: FormValidators.validateOptionalMinutes,
                      );

                      if (stackDateMinutes) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            dateButton,
                            const SizedBox(height: 12),
                            minutesField,
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: dateButton),
                          const SizedBox(width: 12),
                          Expanded(child: minutesField),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: 'Notes',
                      hintText: _selectedType == RecordType.decision
                          ? 'Summarize why this tutor or option fits your goal'
                          : 'Record key topics covered and next steps',
                      alignLabelWithHint: true,
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(bottom: 56),
                        child: Icon(
                          Icons.notes_rounded,
                          color: colors.primary,
                        ),
                      ),
                    ),
                    validator: (value) => FormValidators.validateRequired(
                      value,
                      fieldName: 'notes',
                      minLength: 5,
                      maxLength: 500,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _saveRecord,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(_isEditing ? 'Save Changes' : 'Save Record'),
                  ),
                ],
              ),
            ),
          ),
        ),
        ],
      ),
    ),
    );
  }
}
