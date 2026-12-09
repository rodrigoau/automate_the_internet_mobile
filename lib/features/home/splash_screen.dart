import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';

/// Launch screen with a short artificial delay: practice waiting for the app
/// to be ready (e.g. wait until `home_screen_title` is displayed).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const duration = Duration(milliseconds: 2500);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void initState() {
    super.initState();
    _timer = Timer(SplashScreen.duration, _openHome);
  }

  void _openHome() {
    if (!mounted) return;
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    if (route == null || route.isCurrent) {
      navigator.pushReplacementNamed(AppRoutes.home);
    } else {
      // A deep link opened a screen on top of the splash: swap only the
      // splash for Home so the back button returns to Home.
      navigator.replace(
        oldRoute: route,
        newRoute: AppRouter.onGenerateRoute(
          const RouteSettings(name: AppRoutes.home),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final fade = CurvedAnimation(parent: _intro, curve: Curves.easeOut);
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.brandDeep, AppColors.brand, AppColors.violet],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 3),
              FadeTransition(
                opacity: fade,
                child: ScaleTransition(
                  scale: Tween(begin: 0.8, end: 1.0).animate(fade),
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Icon(
                      Icons.smart_toy_rounded,
                      size: 72,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Gaps.lg),
              FadeTransition(
                opacity: fade,
                child: Column(
                  children: [
                    Text(
                      'Automate The Internet',
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ).testId('splash_title'),
                    const SizedBox(height: Gaps.xs),
                    Text(
                      'Mobile automation playground',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 2),
              const SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                  semanticsLabel: 'Loading app',
                ),
              ).testId('splash_loading_indicator'),
              const SizedBox(height: Gaps.xl),
            ],
          ),
        ),
      ),
    );
  }
}
