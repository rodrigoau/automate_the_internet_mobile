import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// Entry point for navigation patterns: drawer, tabs, bottom bar, back stack
/// and screens that return a result.
class NavigationHubScreen extends StatefulWidget {
  const NavigationHubScreen({super.key});

  @override
  State<NavigationHubScreen> createState() => _NavigationHubScreenState();
}

class _NavigationHubScreenState extends State<NavigationHubScreen> {
  String? _pickedColor;

  Future<void> _pickColor() async {
    final color = await Navigator.of(context)
        .pushNamed<String>(AppRoutes.navPicker);
    if (mounted) setState(() => _pickedColor = color ?? 'cancelled');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Navigation'),
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: 'Open menu',
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ).actionId('nav_drawer_button'),
        ),
      ),
      drawer: const _AppDrawer(),
      body: ListView(
        padding: Gaps.pagePadding,
        children: [
          const StatusMessage(
            id: 'nav_instructions',
            message:
                'Use the menu (top-left) or the buttons below. '
                'The Android back button works everywhere.',
          ),
          const SizedBox(height: Gaps.md),
          _NavTile(
            id: 'nav_open_tabs',
            icon: Icons.tab,
            title: 'Top tabs',
            subtitle: 'Swipeable TabBar',
            route: AppRoutes.navTabs,
          ),
          _NavTile(
            id: 'nav_open_bottom',
            icon: Icons.space_dashboard_outlined,
            title: 'Bottom navigation',
            subtitle: 'State kept per tab',
            route: AppRoutes.navBottom,
          ),
          _NavTile(
            id: 'nav_open_stack',
            icon: Icons.layers_outlined,
            title: 'Back stack',
            subtitle: 'Push up to 5 levels, pop back to start',
            route: AppRoutes.navStack,
            arguments: 1,
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Screen that returns a result'),
              subtitle: const Text('Full-screen dialog picker'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickColor,
            ),
          ).actionId('nav_open_picker'),
          ValueReadout(
            id: 'nav_picked_color_value',
            label: 'Picked color',
            value: _pickedColor ?? 'none',
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    this.arguments,
  });

  final String id;
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final Object? arguments;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Gaps.sm),
      child: Card(
        child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () =>
              Navigator.of(context).pushNamed(route, arguments: arguments),
        ),
      ).actionId(id),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context) {
    void go(String route, {Object? arguments}) {
      Navigator.of(context)
        ..pop()
        ..pushNamed(route, arguments: arguments);
    }

    return NavigationDrawer(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 16, 16, 10),
          child: Text(
            'Practice menu',
            style: Theme.of(context).textTheme.titleSmall,
          ).testId('nav_drawer_title'),
        ),
        ListTile(
          leading: const Icon(Icons.home_outlined),
          title: const Text('Home'),
          onTap: () =>
              Navigator.of(context)
                  .popUntil(ModalRoute.withName(AppRoutes.home)),
        ).actionId('nav_drawer_item_home'),
        ListTile(
          leading: const Icon(Icons.tab),
          title: const Text('Top tabs'),
          onTap: () => go(AppRoutes.navTabs),
        ).actionId('nav_drawer_item_tabs'),
        ListTile(
          leading: const Icon(Icons.space_dashboard_outlined),
          title: const Text('Bottom navigation'),
          onTap: () => go(AppRoutes.navBottom),
        ).actionId('nav_drawer_item_bottom'),
        ListTile(
          leading: const Icon(Icons.layers_outlined),
          title: const Text('Back stack'),
          onTap: () => go(AppRoutes.navStack, arguments: 1),
        ).actionId('nav_drawer_item_stack'),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.close),
          title: const Text('Close menu'),
          onTap: () => Navigator.of(context).pop(),
        ).actionId('nav_drawer_item_close'),
      ],
    );
  }
}

// ------------------------------------------------------------------- tabs

class TabsScreen extends StatelessWidget {
  const TabsScreen({super.key});

  static const _tabs = [
    ('overview', 'Overview', Icons.info_outline),
    ('specs', 'Specs', Icons.list_alt),
    ('reviews', 'Reviews', Icons.reviews_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Top tabs'),
          bottom: TabBar(
            tabs: [
              for (final (id, label, icon) in _tabs)
                Tab(icon: Icon(icon), child: Text(label).testId('nav_tab_$id')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final (id, label, icon) in _tabs)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 64),
                    const SizedBox(height: Gaps.md),
                    Text(
                      '$label content',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ).testId('nav_tab_${id}_content'),
                    const SizedBox(height: Gaps.sm),
                    const Text('Swipe left/right or tap a tab'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------- bottom nav bar

class BottomNavScreen extends StatefulWidget {
  const BottomNavScreen({super.key});

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  static const _destinations = [
    ('feed', 'Feed', Icons.dynamic_feed_outlined, Icons.dynamic_feed),
    ('search', 'Search', Icons.search, Icons.search),
    ('inbox', 'Inbox', Icons.mail_outline, Icons.mail),
    ('account', 'Account', Icons.person_outline, Icons.person),
  ];

  int _index = 0;
  final List<int> _counters = List.filled(_destinations.length, 0);

  @override
  Widget build(BuildContext context) {
    final (id, label, _, _) = _destinations[_index];
    return Scaffold(
      appBar: AppBar(title: Text(label).testId('nav_bottom_title')),
      // IndexedStack keeps every page alive, so each counter keeps its value.
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < _destinations.length; i++)
            _CounterPage(
              id: _destinations[i].$1,
              icon: _destinations[i].$4,
              count: _counters[i],
              onIncrement: () => setState(() => _counters[i]++),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final (destId, destLabel, outline, filled) in _destinations)
            NavigationDestination(
              icon: destId == 'inbox'
                  ? Badge(label: const Text('3'), child: Icon(outline))
                  : Icon(outline),
              selectedIcon: Icon(filled),
              label: destLabel,
            ).testId('nav_bottom_$destId'),
        ],
      ),
      floatingActionButton: id == 'feed'
          ? FloatingActionButton(
              tooltip: 'New post',
              onPressed: () =>
                  context.showSnack('New post created', id: 'nav_fab_message'),
              child: const Icon(Icons.add),
            ).actionId('nav_bottom_fab')
          : null,
    );
  }
}

class _CounterPage extends StatelessWidget {
  const _CounterPage({
    required this.id,
    required this.icon,
    required this.count,
    required this.onIncrement,
  });

  final String id;
  final IconData icon;
  final int count;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64),
          const SizedBox(height: Gaps.md),
          Text(
            'Taps on this tab: $count',
            style: Theme.of(context).textTheme.titleLarge,
          ).testId('nav_bottom_${id}_count'),
          const SizedBox(height: Gaps.md),
          FilledButton.tonal(
            onPressed: onIncrement,
            child: const Text('Tap me'),
          ).actionId('nav_bottom_${id}_button'),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- back stack

class StackLevelScreen extends StatelessWidget {
  const StackLevelScreen({super.key, required this.level});

  static const maxLevel = 5;

  final int level;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Level $level')),
      body: Padding(
        padding: const EdgeInsets.all(Gaps.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Text(
              'You are on level $level of $maxLevel',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ).testId('nav_stack_level_text'),
            const SizedBox(height: Gaps.lg),
            FilledButton(
              onPressed: level < maxLevel
                  ? () =>
                        Navigator.of(context)
                            .pushNamed(AppRoutes.navStack, arguments: level + 1)
                  : null,
              child: const Text('Go deeper'),
            ).actionId('nav_stack_push_button'),
            const SizedBox(height: Gaps.sm),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Go back one level'),
            ).actionId('nav_stack_pop_button'),
            const SizedBox(height: Gaps.sm),
            TextButton(
              onPressed: () =>
                  Navigator.of(context)
                      .popUntil(ModalRoute.withName(AppRoutes.navigation)),
              child: const Text('Back to Navigation'),
            ).actionId('nav_stack_root_button'),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------- result returning

class ColorPickerScreen extends StatelessWidget {
  const ColorPickerScreen({super.key});

  static const _colors = [
    ('Red', Colors.red),
    ('Green', Colors.green),
    ('Blue', Colors.blue),
    ('Orange', Colors.orange),
    ('Purple', Colors.purple),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick a color'),
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ).actionId('nav_picker_close_button'),
      ),
      body: ListView(
        children: [
          for (final (name, color) in _colors)
            ListTile(
              leading: CircleAvatar(backgroundColor: color),
              title: Text(name),
              onTap: () => Navigator.of(context).pop(name),
            ).actionId('nav_picker_${name.toLowerCase()}'),
        ],
      ),
    );
  }
}
