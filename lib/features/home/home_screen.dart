import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';

class _Feature {
  const _Feature(this.id, this.title, this.description, this.icon, this.route);

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final String route;
}

const _features = [
  _Feature(
    'auth',
    'Login & Sign up',
    'Credentials, validation, OTP, password reset',
    Icons.lock_outline,
    AppRoutes.login,
  ),
  _Feature(
    'forms',
    'Forms',
    'Inputs, keyboards, pickers and validation',
    Icons.edit_note,
    AppRoutes.forms,
  ),
  _Feature(
    'controls',
    'Controls',
    'Checkboxes, radios, switches, dropdowns, sliders, chips',
    Icons.toggle_on_outlined,
    AppRoutes.controls,
  ),
  _Feature(
    'lists',
    'Lists & Scrolling',
    'Scroll to element, search, swipe, refresh, infinite, reorder',
    Icons.view_list_outlined,
    AppRoutes.lists,
  ),
  _Feature(
    'shop',
    'Shop & Payments',
    'Catalog, cart, checkout and card payment gateway',
    Icons.shopping_cart_outlined,
    AppRoutes.shop,
  ),
  _Feature(
    'waits',
    'Waits & Synchronization',
    'Delayed elements, loaders, countdowns, progress',
    Icons.hourglass_bottom,
    AppRoutes.waits,
  ),
  _Feature(
    'api',
    'API Requests',
    'Mock HTTP requests, responses and errors',
    Icons.cloud_sync_outlined,
    AppRoutes.api,
  ),
  _Feature(
    'navigation',
    'Navigation',
    'Tabs, bottom bar, drawer, back stack, results',
    Icons.alt_route,
    AppRoutes.navigation,
  ),
  _Feature(
    'alerts',
    'Alerts & Dialogs',
    'Dialogs, bottom sheets, snackbars, pickers',
    Icons.notifications_active_outlined,
    AppRoutes.alerts,
  ),
  _Feature(
    'gestures',
    'Gestures',
    'Long press, double tap, swipe, drag & drop, carousel',
    Icons.touch_app_outlined,
    AppRoutes.gestures,
  ),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.services.auth;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Automate The Internet').testId('home_screen_title'),
        actions: [
          ListenableBuilder(
            listenable: auth,
            builder: (context, _) => IconButton(
              tooltip: auth.isLoggedIn ? 'Profile' : 'Login',
              icon: Icon(auth.isLoggedIn ? Icons.account_circle : Icons.login),
              onPressed: () => Navigator.of(context).pushNamed(
                auth.isLoggedIn ? AppRoutes.profile : AppRoutes.login,
              ),
            ).actionId('home_account_button'),
          ),
        ],
      ),
      body: ListView.separated(
        padding: Gaps.pagePadding,
        itemCount: _features.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: Gaps.sm),
        itemBuilder: (context, index) {
          if (index == 0) return const _Header();
          final feature = _features[index - 1];
          return _FeatureCard(feature: feature);
        },
      ).testId('home_feature_list'),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gaps.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Practice playground', style: textTheme.headlineSmall),
          const SizedBox(height: Gaps.xs),
          Text(
            'Every screen is built to train mobile automation with Appium. '
            'All requests are mocked and work offline.',
            style: textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.feature});

  final _Feature feature;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Gaps.md,
          vertical: Gaps.xs,
        ),
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Icon(feature.icon, color: scheme.onPrimaryContainer),
        ),
        title: Text(feature.title),
        subtitle: Text(feature.description),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).pushNamed(feature.route),
      ),
    ).actionId('home_card_${feature.id}');
  }
}
