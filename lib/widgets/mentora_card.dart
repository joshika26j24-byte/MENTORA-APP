import 'package:material_ui/material_ui.dart';

/// Reusable padded Material 3 card surface with optional tap interaction and accent border.
class MentoraCard extends StatelessWidget {
  /// Creates a [MentoraCard].
  const MentoraCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.borderColor,
    this.backgroundColor,
  });

  /// Content displayed inside the card.
  final Widget child;

  /// Inner spacing applied around [child].
  final EdgeInsetsGeometry padding;

  /// Optional callback invoked when the card is tapped.
  final VoidCallback? onTap;

  /// Optional custom outline color; defaults to the theme's `outlineVariant`.
  final Color? borderColor;

  /// Optional background color override; defaults to the theme's `surface`.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final borderRadius = BorderRadius.circular(16);
    final content = Padding(padding: padding, child: child);

    return Card(
      color: backgroundColor ?? colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(color: borderColor ?? colors.outlineVariant),
      ),
      child: onTap != null
          ? InkWell(
              borderRadius: borderRadius,
              onTap: onTap,
              child: content,
            )
          : content,
    );
  }
}
