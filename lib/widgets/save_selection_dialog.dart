import 'package:material_ui/material_ui.dart';

/// Prompts the user to save or update a tutor selection with an optional note.
Future<String?> showSaveSelectionDialog(
  BuildContext context, {
  required String tutorName,
  String initialNote = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => _SaveSelectionDialog(
      tutorName: tutorName,
      initialNote: initialNote,
    ),
  );
}

class _SaveSelectionDialog extends StatefulWidget {
  const _SaveSelectionDialog({
    required this.tutorName,
    required this.initialNote,
  });

  final String tutorName;
  final String initialNote;

  @override
  State<_SaveSelectionDialog> createState() => _SaveSelectionDialogState();
}

class _SaveSelectionDialogState extends State<_SaveSelectionDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: Icon(
        Icons.bookmark_add_outlined,
        color: Theme.of(context).colorScheme.primary,
        size: 28,
      ),
      title: const Text('Save Tutor Selection'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Save ${widget.tutorName} to compare options and make an informed choice.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Decision Note (optional)',
              hintText: 'e.g. Clear teaching style and matching subject focus',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Save Selection'),
        ),
      ],
    );
  }
}
