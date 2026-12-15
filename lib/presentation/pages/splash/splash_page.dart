import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/l10n_extensions.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../widgets/app_logo.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  )..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(AppConstants.splashDuration, _next);
  }

  void _next() {
    if (!mounted) return;
    // New install: ask for the language first.
    if (!context.read<LocaleProvider>().isConfirmed) {
      Navigator.pushReplacementNamed(context, AppRoutes.language);
      return;
    }
    final loggedIn = context.read<AuthProvider>().isLoggedIn;
    Navigator.pushReplacementNamed(context, loggedIn ? AppRoutes.dashboard : AppRoutes.login);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Stack(
          alignment: Alignment.center,
          children: [
            const _PulsingRings(),
            SafeArea(
              child: Column(
                children: [
                  const Spacer(),
                  FadeTransition(
                    opacity: fade,
                    child: ScaleTransition(
                      scale: Tween(begin: 0.9, end: 1.0).animate(fade),
                      child: Column(
                        children: [
                          const AppLogo(size: 112),
                          const SizedBox(height: 24),
                          const Text(
                            AppStrings.appName,
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.l10n.tagline,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.textOnPrimaryMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  const _LoadingDots(),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.version(AppStrings.appVersion),
                    style: const TextStyle(fontSize: 12, color: AppColors.textOnPrimaryMuted),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three background rings that grow from small to slightly bigger and back.
/// Each ring starts a little later than the one inside it, so the motion
/// flows outward like a soft wave. Growth is kept small on purpose.
class _PulsingRings extends StatefulWidget {
  const _PulsingRings();

  @override
  State<_PulsingRings> createState() => _PulsingRingsState();
}

class _PulsingRingsState extends State<_PulsingRings> with SingleTickerProviderStateMixin {
  static const List<double> _sizes = [260, 380, 500]; // 60 px gap between rings
  static const double _minScale = 0.88; // smallest
  static const double _maxScale = 1.0; // biggest (never grows past its size)

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          // OverflowBox lets the rings keep their real size beyond the screen width.
          return OverflowBox(
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [for (var i = _sizes.length - 1; i >= 0; i--) _buildRing(i)],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRing(int i) {
    // 0..1..0 wave, delayed a bit for each outer ring.
    final phase = (_c.value - i * 0.15) * 2 * math.pi;
    final v = (1 - math.cos(phase)) / 2;
    return _Ring(
      size: _sizes[i],
      scale: _minScale + (_maxScale - _minScale) * v,
      opacity: 0.12 - i * 0.03 + 0.03 * v,
    );
  }
}

class _Ring extends StatelessWidget {
  final double size;
  final double scale;
  final double opacity;

  const _Ring({required this.size, required this.scale, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: opacity), width: 1.2),
        ),
      ),
    );
  }
}

/// Three dots where the active one grows into a pill, cycling.
class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) {
        final active = (_c.value * 3).floor() % 3;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final on = i == active;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: on ? 24 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: on ? AppColors.accent : AppColors.primaryMuted,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        );
      },
    );
  }
}
