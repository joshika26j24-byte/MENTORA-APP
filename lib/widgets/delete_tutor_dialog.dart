import 'package:material_ui/material_ui.dart';

/// Prompts the user to confirm deletion of [tutorName].
Future<bool> showDeleteTutorDialog(
  BuildContext context, {
  required String tutorName,
}) async {
  final colors = Theme.of(context).colorScheme;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Icon(
        Icons.delete_outline_rounded,
        color: colors.error,
        size: 28,
      ),
      title: const Text('Delete Tutor?'),
      content: Text(
        'Remove $tutorName from the Tutor Board? This action cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  return confirmed ?? false;
}
