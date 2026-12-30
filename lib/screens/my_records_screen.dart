import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state_view.dart';
import '../widgets/section_header.dart';

/// Displays saved mentoring sessions and personal study records.
class MyRecordsScreen extends StatelessWidget {
  /// Creates a [MyRecordsScreen].
  const MyRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader(
            title: 'My Records',
            subtitle: 'Track your mentoring sessions and progress',
          ),
          Expanded(
            child: EmptyStateView(
              icon: Icons.history_edu_outlined,
              title: 'No learning records yet',
              message: 'Your completed sessions and study notes will appear here.',
            ),
          ),
        ],
      ),
    );
  }
}
