import 'package:material_ui/material_ui.dart';

/// Educational Material 3 color tokens for light and dark themes.
abstract final class AppColors {
  /// Primary academic indigo-blue brand color.
  static const Color primary = Color(0xFF284B9B);

  /// Secondary scholarly teal accent color.
  static const Color secondary = Color(0xFF0E7C7B);

  /// Tertiary warm amber highlight color.
  static const Color tertiary = Color(0xFFD97706);

  /// Soft cool-tinted canvas background for light mode.
  static const Color lightBackground = Color(0xFFF6F8FC);

  /// Elevated card surface for light mode.
  static const Color lightSurface = Color(0xFFFFFFFF);

  /// Subtle container surface for light mode.
  static const Color lightSurfaceContainer = Color(0xFFEEF2F8);

  /// Primary text color on light surfaces.
  static const Color lightOnSurface = Color(0xFF0F172A);

  /// Muted secondary text color on light surfaces.
  static const Color lightOnSurfaceVariant = Color(0xFF475569);

  /// Subtle border outline for light surfaces.
  static const Color lightOutline = Color(0xFFCBD5E1);

  /// Deep slate canvas background for dark mode.
  static const Color darkBackground = Color(0xFF0B1120);

  /// Card surface for dark mode.
  static const Color darkSurface = Color(0xFF131C31);

  /// Subtle container surface for dark mode.
  static const Color darkSurfaceContainer = Color(0xFF1E293B);

  /// Primary text color on dark surfaces.
  static const Color darkOnSurface = Color(0xFFF1F5F9);

  /// Muted secondary text color on dark surfaces.
  static const Color darkOnSurfaceVariant = Color(0xFF94A3B8);

  /// Subtle border outline for dark surfaces.
  static const Color darkOutline = Color(0xFF334155);

  /// Semantic error color.
  static const Color error = Color(0xFFDC2626);

  /// Consistent light [ColorScheme] for Mentora.
  static ColorScheme get lightScheme => _buildScheme(
        brightness: Brightness.light,
        surface: lightSurface,
        surfaceContainerHighest: lightSurfaceContainer,
        onSurface: lightOnSurface,
        onSurfaceVariant: lightOnSurfaceVariant,
        outlineVariant: lightOutline,
      );

  /// Consistent dark [ColorScheme] for Mentora.
  static ColorScheme get darkScheme => _buildScheme(
        brightness: Brightness.dark,
        surface: darkSurface,
        surfaceContainerHighest: darkSurfaceContainer,
        onSurface: darkOnSurface,
        onSurfaceVariant: darkOnSurfaceVariant,
        outlineVariant: darkOutline,
      );

  static ColorScheme _buildScheme({
    required Brightness brightness,
    required Color surface,
    required Color surfaceContainerHighest,
    required Color onSurface,
    required Color onSurfaceVariant,
    required Color outlineVariant,
  }) {
    final isDark = brightness == Brightness.dark;
    final activeSecondary = isDark ? const Color(0xFF4FD1C5) : secondary;
    final activeTertiary = isDark ? const Color(0xFFFBBF24) : tertiary;

    final base = ColorScheme.fromSeed(
      seedColor: primary,
      secondary: activeSecondary,
      tertiary: activeTertiary,
      error: error,
      brightness: brightness,
    );

    return base.copyWith(
      surface: surface,
      surfaceContainerHighest: surfaceContainerHighest,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      outlineVariant: outlineVariant,
      secondaryContainer:
          isDark ? const Color(0xFF0F4C4C) : base.secondaryContainer,
      onSecondaryContainer:
          isDark ? const Color(0xFF9DF2F0) : base.onSecondaryContainer,
      tertiaryContainer:
          isDark ? const Color(0xFF5C3A06) : base.tertiaryContainer,
      onTertiaryContainer:
          isDark ? const Color(0xFFFDE68A) : base.onTertiaryContainer,
    );
  }
}
