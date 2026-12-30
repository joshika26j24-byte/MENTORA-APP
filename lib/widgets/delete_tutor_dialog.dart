import 'package:material_ui/material_ui.dart';

/// Shows a reusable destructive-action confirmation dialog.
Future<bool> showConfirmDeleteDialog(
  BuildContext context, {
  required String title,
  required String message,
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
      title: Text(title),
      content: Text(message),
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

/// Prompts the user to confirm deletion of [tutorName].
Future<bool> showDeleteTutorDialog(
  BuildContext context, {
  required String tutorName,
}) {
  return showConfirmDeleteDialog(
    context,
    title: 'Delete Tutor?',
    message:
        'Remove $tutorName from the Tutor Board? This action cannot be undone.',
  );
}
