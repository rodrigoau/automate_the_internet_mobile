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

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(SplashScreen.duration, () {
      if (mounted) Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.smart_toy_outlined, size: 96, color: scheme.onPrimary),
            const SizedBox(height: Gaps.md),
            Text(
              'Automate The Internet',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(color: scheme.onPrimary),
            ).testId('splash_title'),
            const SizedBox(height: Gaps.lg),
            CircularProgressIndicator(
              color: scheme.onPrimary,
              semanticsLabel: 'Loading app',
            ).testId('splash_loading_indicator'),
          ],
        ),
      ),
    );
  }
}
