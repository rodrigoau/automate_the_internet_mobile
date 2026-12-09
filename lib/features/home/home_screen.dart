import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

enum _Category {
  all('All'),
  inputs('Inputs'),
  flows('Flows'),
  data('Data'),
  device('Device');

  const _Category(this.label);

  final String label;
}

class _Feature {
  const _Feature(
    this.id,
    this.title,
    this.description,
    this.icon,
    this.route,
    this.color,
    this.category, {
    this.isNew = false,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final String route;
  final Color color;
  final _Category category;
  final bool isNew;

  bool matches(String query) {
    final q = query.toLowerCase();
    return title.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q);
  }
}

const _features = [
  _Feature(
    'auth',
    'Login & Sign up',
    'Credentials, validation, OTP, password reset',
    Icons.lock_rounded,
    AppRoutes.login,
    AppColors.indigo,
    _Category.inputs,
  ),
  _Feature(
    'forms',
    'Forms',
    'Inputs, keyboards, pickers and validation',
    Icons.edit_note_rounded,
    AppRoutes.forms,
    AppColors.violet,
    _Category.inputs,
  ),
  _Feature(
    'controls',
    'Controls',
    'Checkboxes, radios, switches, dropdowns, sliders, chips',
    Icons.toggle_on_rounded,
    AppRoutes.controls,
    AppColors.sky,
    _Category.inputs,
  ),
  _Feature(
    'lists',
    'Lists & Scrolling',
    'Scroll to element, search, swipe, refresh, infinite, reorder',
    Icons.view_list_rounded,
    AppRoutes.lists,
    AppColors.tealAccent,
    _Category.data,
  ),
  _Feature(
    'shop',
    'Shop & Payments',
    'Catalog, cart, checkout and card payment gateway',
    Icons.shopping_bag_rounded,
    AppRoutes.shop,
    AppColors.coralAccent,
    _Category.flows,
  ),
  _Feature(
    'waits',
    'Waits & Synchronization',
    'Delayed elements, loaders, countdowns, progress',
    Icons.hourglass_bottom_rounded,
    AppRoutes.waits,
    AppColors.amber,
    _Category.data,
  ),
  _Feature(
    'api',
    'API Requests',
    'Mock HTTP requests, responses and errors',
    Icons.cloud_sync_rounded,
    AppRoutes.api,
    AppColors.blue,
    _Category.data,
  ),
  _Feature(
    'navigation',
    'Navigation',
    'Tabs, bottom bar, drawer, back stack, results',
    Icons.alt_route_rounded,
    AppRoutes.navigation,
    AppColors.emerald,
    _Category.flows,
  ),
  _Feature(
    'alerts',
    'Alerts & Dialogs',
    'Dialogs, bottom sheets, snackbars, pickers',
    Icons.notifications_active_rounded,
    AppRoutes.alerts,
    AppColors.rose,
    _Category.flows,
  ),
  _Feature(
    'gestures',
    'Gestures',
    'Long press, double tap, swipe, drag & drop, carousel',
    Icons.touch_app_rounded,
    AppRoutes.gestures,
    AppColors.fuchsia,
    _Category.device,
  ),
  _Feature(
    'challenges',
    'Dynamic Elements',
    'Add/remove, dynamic controls, data table, overlays',
    Icons.extension_rounded,
    AppRoutes.challenges,
    AppColors.orange,
    _Category.data,
    isNew: true,
  ),
  _Feature(
    'device',
    'Device & System',
    'Permissions, clipboard, deep links, lifecycle, intents',
    Icons.phone_android_rounded,
    AppRoutes.device,
    AppColors.slate,
    _Category.device,
    isNew: true,
  ),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  _Category _category = _Category.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<_Feature> get _visible => [
    for (final f in _features)
      if ((_category == _Category.all || f.category == _category) &&
          f.matches(_search.text.trim()))
        f,
  ];

  void _open(_Feature feature) {
    context.services.settings.markVisited(feature.id);
    Navigator.of(context).pushNamed(feature.route);
  }

  @override
  Widget build(BuildContext context) {
    final services = context.services;
    final auth = services.auth;
    final visible = _visible;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Automate The Internet').testId('home_screen_title'),
        actions: [
          ListenableBuilder(
            listenable: auth,
            builder: (context, _) => IconButton(
              tooltip: auth.isLoggedIn ? 'Profile' : 'Login',
              icon: Icon(
                auth.isLoggedIn
                    ? Icons.account_circle_rounded
                    : Icons.login_rounded,
              ),
              onPressed: () => Navigator.of(context).pushNamed(
                auth.isLoggedIn ? AppRoutes.profile : AppRoutes.login,
              ),
            ).actionId('home_account_button'),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
          ).actionId('home_settings_button'),
          const SizedBox(width: Gaps.xs),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(Gaps.md, Gaps.sm, Gaps.md, 0),
            sliver: SliverList.list(
              children: [
                ListenableBuilder(
                  listenable: Listenable.merge([auth, services.settings]),
                  builder: (context, _) => _HeroCard(
                    userName: auth.currentUser?.name,
                    visited: services.settings.visitedModules
                        .where((id) => _features.any((f) => f.id == id))
                        .length,
                    total: _features.length,
                  ),
                ),
                const SizedBox(height: Gaps.md),
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search modules',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(_search.clear),
                          ).actionId('home_search_clear_button'),
                  ),
                ).testId('home_search_input'),
                const SizedBox(height: Gaps.sm),
                // Few chips: build them all (not lazily) so every filter
                // exists in the UI tree, even if it needs a horizontal scroll.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final category in _Category.values)
                        Padding(
                          padding: const EdgeInsets.only(right: Gaps.sm),
                          child: ChoiceChip(
                            showCheckmark: false,
                            label: Text(category.label),
                            selected: _category == category,
                            onSelected: (_) =>
                                setState(() => _category = category),
                          ).actionId('home_filter_${category.name}'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: Gaps.sm),
                Text(
                  '${visible.length} modules',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ).testId('home_results_count'),
                const SizedBox(height: Gaps.sm),
              ],
            ),
          ),
          if (visible.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyView(
                id: 'home_search_empty',
                icon: Icons.search_off_rounded,
                title: 'No modules found',
                message: 'Try another search term or category.',
                action: TextButton(
                  onPressed: () => setState(() {
                    _search.clear();
                    _category = _Category.all;
                  }),
                  child: const Text('Clear filters'),
                ).actionId('home_clear_filters_button'),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(Gaps.md, 0, Gaps.md, Gaps.lg),
              sliver: ListenableBuilder(
                listenable: services.settings,
                builder: (context, _) => SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    // Fixed icon area + text area that grows with font scale.
                    mainAxisExtent:
                        86 + MediaQuery.textScalerOf(context).scale(74),
                  ),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final feature = visible[index];
                    return _FeatureCard(
                      feature: feature,
                      visited: services.settings.visitedModules.contains(
                        feature.id,
                      ),
                      onTap: () => _open(feature),
                    );
                  },
                ),
              ),
            ),
        ],
      ).testId('home_feature_list'),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.userName,
    required this.visited,
    required this.total,
  });

  final String? userName;
  final int visited;
  final int total;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const white = Colors.white;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.brandGradient,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.brand.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  userName == null ? 'Hello, tester' : 'Hi, $userName',
                  style: textTheme.titleLarge?.copyWith(color: white),
                ).testId('home_greeting'),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.wifi_off_rounded, size: 14, color: white),
                    SizedBox(width: 4),
                    Text(
                      'Offline ready',
                      style: TextStyle(color: white, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gaps.xs),
          Text(
            'Practice playground for Appium. Every request is mocked.',
            style: textTheme.bodyMedium?.copyWith(
              color: white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: Gaps.md),
          Row(
            children: [
              Text(
                'Explored',
                style: textTheme.labelLarge?.copyWith(color: white),
              ),
              const Spacer(),
              Text(
                '$visited / $total',
                style: textTheme.labelLarge?.copyWith(color: white),
              ).testId('home_progress_value'),
            ],
          ),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(end: total == 0 ? 0 : visited / total),
            duration: const Duration(milliseconds: 500),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 8,
              color: white,
              backgroundColor: white.withValues(alpha: 0.25),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.feature,
    required this.visited,
    required this.onTap,
  });

  final _Feature feature;
  final bool visited;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AccentIcon(icon: feature.icon, color: feature.color),
                  const Spacer(),
                  if (feature.isNew)
                    _Pill(label: 'NEW', color: scheme.tertiary)
                  else if (visited)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: context.palette.success,
                      semanticLabel: 'Visited',
                    ),
                ],
              ),
              const Spacer(),
              Text(
                feature.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                feature.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    ).actionId('home_card_${feature.id}');
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
