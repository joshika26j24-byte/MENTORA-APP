import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Branded educational emblem widget for Mentora.
class MentoraLogo extends StatelessWidget {
  /// Creates a [MentoraLogo] at the specified square [size].
  const MentoraLogo({
    super.key,
    this.size = 76,
    this.showAccentRing = true,
  });

  /// Outer width and height of the emblem.
  final double size;

  /// Whether to render a subtle concentric outer accent ring.
  final bool showAccentRing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(size * 0.28);

    final badge = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.secondary],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.24),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.school_rounded,
            size: size * 0.52,
            color: Colors.white,
          ),
          Positioned(
            top: size * 0.16,
            right: size * 0.16,
            child: Container(
              width: size * 0.14,
              height: size * 0.14,
              decoration: BoxDecoration(
                color: AppColors.tertiary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );

    if (!showAccentRing) return badge;

    return Container(
      padding: EdgeInsets.all(size * 0.1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.18),
          width: 1.5,
        ),
      ),
      child: badge,
    );
  }
}
