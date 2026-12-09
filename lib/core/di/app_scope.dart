import 'package:flutter/widgets.dart';

import '../../data/network/mock_backend.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/cart_controller.dart';
import '../../data/repositories/settings_controller.dart';
import '../../data/repositories/shop_repository.dart';
import '../../data/repositories/user_repository.dart';

/// Composition root: builds every service once and hands them to the tree.
class AppServices {
  AppServices({MockBackend? backend}) : backend = backend ?? MockBackend() {
    auth = AuthRepository(this.backend);
    shop = ShopRepository(this.backend);
    users = UserRepository(this.backend);
  }

  final MockBackend backend;
  late final AuthRepository auth;
  late final ShopRepository shop;
  late final UserRepository users;
  final CartController cart = CartController();
  final SettingsController settings = SettingsController();

  /// Restores the app to a fresh-install state (Settings > Reset app data).
  void resetAll() {
    if (auth.isLoggedIn) auth.logout();
    cart.clear();
    settings.reset();
    backend
      ..baseLatencyMs = 1200
      ..randomLatency = false
      ..forceServerError = false
      ..offline = false
      ..clearLog();
  }
}

/// Lightweight dependency injection without third-party packages.
/// Widgets that need to rebuild on changes wrap reads in [ListenableBuilder].
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in the widget tree');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}

extension AppScopeContext on BuildContext {
  AppServices get services => AppScope.of(this);
}
