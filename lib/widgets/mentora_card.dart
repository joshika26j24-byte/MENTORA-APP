import 'package:material_ui/material_ui.dart';

/// Reusable padded card surface with optional tap interaction.
class MentoraCard extends StatelessWidget {
  /// Creates a [MentoraCard].
  const MentoraCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  /// Content displayed inside the card.
  final Widget child;

  /// Inner spacing applied around [child].
  final EdgeInsetsGeometry padding;

  /// Optional callback invoked when the card is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(onTap: onTap, child: content)
          : content,
    );
  }
}
