import 'package:flutter/material.dart';

import 'core/di/app_scope.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';

class AutomateTheInternetApp extends StatelessWidget {
  const AutomateTheInternetApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: services,
      child: ListenableBuilder(
        listenable: services.settings,
        builder: (context, _) => MaterialApp(
          title: 'Automate The Internet',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: services.settings.themeMode,
          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppRouter.onGenerateRoute,
        ),
      ),
    );
  }
}
