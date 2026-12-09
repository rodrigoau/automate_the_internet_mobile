import 'package:flutter/material.dart';

import '../automation/test_id.dart';
import '../widgets/common_widgets.dart';
import '../../data/models/models.dart';
import '../../features/alerts/alerts_screen.dart';
import '../../features/api/api_playground_screen.dart';
import '../../features/api/users_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/auth/profile_screen.dart';
import '../../features/auth/reset_password_screen.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/challenges/challenges_screen.dart';
import '../../features/controls/controls_screen.dart';
import '../../features/device/device_screen.dart';
import '../../features/forms/form_result_screen.dart';
import '../../features/forms/forms_screen.dart';
import '../../features/gestures/gestures_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/home/splash_screen.dart';
import '../../features/lists/lists_screen.dart';
import '../../features/navigation/navigation_screens.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/shop/cart_screen.dart';
import '../../features/shop/order_result_screen.dart';
import '../../features/shop/payment_screen.dart';
import '../../features/shop/product_detail_screen.dart';
import '../../features/shop/products_screen.dart';
import '../../features/shop/shipping_screen.dart';
import '../../features/shop/three_ds_screen.dart';
import '../../features/waits/waits_screen.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const home = '/home';
  static const settings = '/settings';

  static const login = '/auth/login';
  static const signup = '/auth/signup';
  static const forgotPassword = '/auth/forgot-password';
  static const otp = '/auth/otp';
  static const resetPassword = '/auth/reset-password';
  static const profile = '/auth/profile';

  static const forms = '/forms';
  static const formResult = '/forms/result';
  static const controls = '/controls';
  static const lists = '/lists';
  static const waits = '/waits';
  static const api = '/api';
  static const users = '/api/users';
  static const alerts = '/alerts';
  static const gestures = '/gestures';
  static const challenges = '/challenges';
  static const device = '/device';

  static const navigation = '/navigation';
  static const navTabs = '/navigation/tabs';
  static const navBottom = '/navigation/bottom';
  static const navStack = '/navigation/stack';
  static const navPicker = '/navigation/picker';

  static const shop = '/shop';
  static const productDetail = '/shop/product';
  static const cart = '/shop/cart';
  static const shipping = '/shop/shipping';
  static const payment = '/shop/payment';
  static const threeDs = '/shop/3ds';
  static const orderResult = '/shop/result';
}

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final Widget page = switch (settings.name) {
      AppRoutes.splash => const SplashScreen(),
      AppRoutes.home => const HomeScreen(),
      AppRoutes.settings => const SettingsScreen(),
      AppRoutes.login => const LoginScreen(),
      AppRoutes.signup => const SignupScreen(),
      AppRoutes.forgotPassword => const ForgotPasswordScreen(),
      AppRoutes.otp when args is OtpArgs => OtpScreen(args: args),
      AppRoutes.resetPassword when args is String => ResetPasswordScreen(
        email: args,
      ),
      AppRoutes.profile => const ProfileScreen(),
      AppRoutes.forms => const FormsScreen(),
      AppRoutes.formResult when args is Map<String, String> => FormResultScreen(
        values: args,
      ),
      AppRoutes.controls => const ControlsScreen(),
      AppRoutes.lists => const ListsScreen(),
      AppRoutes.waits => const WaitsScreen(),
      AppRoutes.api => const ApiPlaygroundScreen(),
      AppRoutes.users => const UsersScreen(),
      AppRoutes.alerts => const AlertsScreen(),
      AppRoutes.gestures => const GesturesScreen(),
      AppRoutes.challenges => const ChallengesScreen(),
      AppRoutes.device => const DeviceScreen(),
      AppRoutes.navigation => const NavigationHubScreen(),
      AppRoutes.navTabs => const TabsScreen(),
      AppRoutes.navBottom => const BottomNavScreen(),
      AppRoutes.navStack => StackLevelScreen(level: args as int? ?? 1),
      AppRoutes.navPicker => const ColorPickerScreen(),
      AppRoutes.shop => const ProductsScreen(),
      AppRoutes.productDetail when args is Product => ProductDetailScreen(
        product: args,
      ),
      AppRoutes.cart => const CartScreen(),
      AppRoutes.shipping => const ShippingScreen(),
      AppRoutes.payment => const PaymentScreen(),
      AppRoutes.threeDs when args is String => ThreeDsScreen(paymentId: args),
      AppRoutes.orderResult when args is OrderOutcome => OrderResultScreen(
        result: args,
      ),
      _ => _NotFoundScreen(name: settings.name),
    };
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => page,
      fullscreenDialog: settings.name == AppRoutes.navPicker,
    );
  }
}

/// Shown for unknown routes or deep links that miss their arguments.
class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen({this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: EmptyView(
        id: 'not_found_title',
        icon: Icons.explore_off_outlined,
        title: 'Page not found',
        message: 'No screen is available for "$name".',
        action: FilledButton(
          onPressed: () =>
              Navigator.of(context)
                  .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false),
          child: const Text('Go to home'),
        ).actionId('not_found_home_button'),
      ),
    );
  }
}
