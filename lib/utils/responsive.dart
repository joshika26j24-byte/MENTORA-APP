import 'package:material_ui/material_ui.dart';

/// Responsive sizing breakpoints and layout helpers for Android phone screens.
abstract final class ResponsiveLayout {
  /// Width threshold distinguishing compact narrow phones (e.g. 320dp).
  static const double compactWidthBreakpoint = 360;

  /// Width threshold for large / landscape phones and phablets.
  static const double wideWidthBreakpoint = 600;

  /// Maximum readable content width on wide or landscape screens.
  static const double maxContentWidth = 680;

  /// Whether the current viewport or text scale should use compact layout stacking.
  static bool isCompact(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return width < compactWidthBreakpoint || scale >= 1.25;
  }

  /// Whether the current viewport is a wide or landscape phone layout.
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideWidthBreakpoint;

  /// Adaptive outer horizontal spacing based on viewport width.
  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < compactWidthBreakpoint) return 12;
    if (width >= wideWidthBreakpoint) return 24;
    return 16;
  }

  /// Adaptive [EdgeInsets] for scrollable screen bodies.
  static EdgeInsets pagePadding(BuildContext context) {
    final h = horizontalPadding(context);
    return EdgeInsets.fromLTRB(h, 16, h, 20);
  }
}

/// Centers content up to [ResponsiveLayout.maxContentWidth] on wide phone views.
class ResponsiveContent extends StatelessWidget {
  /// Creates a [ResponsiveContent] container.
  const ResponsiveContent({
    super.key,
    required this.child,
  });

  /// Content constrained cleanly across narrow, large, and landscape screens.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ResponsiveLayout.maxContentWidth,
        ),
        child: child,
      ),
    );
  }
}
