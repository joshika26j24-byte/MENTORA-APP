import 'package:material_ui/material_ui.dart';

/// Smoothly fades and slides its [child] into view when first mounted.
class AnimatedFadeSlide extends StatelessWidget {
  /// Creates an [AnimatedFadeSlide] wrapper.
  const AnimatedFadeSlide({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 280),
    this.offsetY = 12,
    this.index = 0,
  });

  /// Child widget animated into place.
  final Widget child;

  /// Base animation duration.
  final Duration duration;

  /// Vertical pixel travel distance at the start of the entrance.
  final double offsetY;

  /// Optional list index used to stagger entrance timing gently.
  final int index;

  @override
  Widget build(BuildContext context) {
    final staggeredMs = (index.clamp(0, 6)) * 35;
    final totalDuration = Duration(
      milliseconds: duration.inMilliseconds + staggeredMs,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: totalDuration,
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, value, animatedChild) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * offsetY),
            child: animatedChild,
          ),
        );
      },
    );
  }
}
