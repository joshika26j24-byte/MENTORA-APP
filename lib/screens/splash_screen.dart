import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../services/mentora_service.dart';
import '../widgets/mentora_logo.dart';
import 'main_shell.dart';

/// Animated startup splash screen displaying the Mentora brand before entering the app.
class SplashScreen extends StatefulWidget {
  /// Creates a [SplashScreen] that transitions after [delay].
  const SplashScreen({
    super.key,
    this.delay = const Duration(milliseconds: 1400),
    this.service,
    this.nextPageBuilder,
  });

  /// Duration before smoothly transitioning to the main shell.
  final Duration delay;

  /// Optional shared service forwarded into [MainShell].
  final MentoraService? service;

  /// Optional custom destination builder, primarily for testing.
  final WidgetBuilder? nextPageBuilder;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _controller.forward();
    _navigationTimer = Timer(widget.delay, _navigateNext);
  }

  void _navigateNext() {
    if (!mounted) return;
    final destination =
        widget.nextPageBuilder?.call(context) ??
        MainShell(service: widget.service);
    Navigator.of(context).pushReplacement(
      AppRoutes.smoothRoute<void>(destination),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.primaryContainer.withValues(alpha: 0.35),
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MentoraLogo(
                        size: MediaQuery.sizeOf(context).height < 500 ? 68 : 88,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'MENTORA',
                        style: theme.textTheme.displaySmall?.copyWith(
                          letterSpacing: 2.2,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Personal Tutoring & Study Hub',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: 120,
                        child: LinearProgressIndicator(
                          borderRadius: BorderRadius.circular(8),
                          minHeight: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
