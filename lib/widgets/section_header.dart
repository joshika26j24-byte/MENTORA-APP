import 'package:material_ui/material_ui.dart';

/// Displays a consistent section title with an optional icon, subtitle, and trailing action.
class SectionHeader extends StatelessWidget {
  /// Creates a [SectionHeader].
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.trailing,
  });

  /// Primary heading text for the section.
  final String title;

  /// Optional supporting subtitle shown below [title].
  final String? subtitle;

  /// Optional leading icon displayed in a subtle rounded badge.
  final IconData? icon;

  /// Optional tint override for [icon]; defaults to `colorScheme.primary`.
  final Color? iconColor;

  /// Optional widget aligned to the trailing edge of the header.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final activeColor = iconColor ?? colorScheme.primary;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackTrailing =
            trailing != null &&
            (constraints.maxWidth < 330 || textScale >= 1.25);

        final titleBlock = Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: activeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: activeColor),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleLarge),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null && !stackTrailing) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        );

        if (!stackTrailing) return titleBlock;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            titleBlock,
            const SizedBox(height: 8),
            trailing!,
          ],
        );
      },
    );
  }
}
