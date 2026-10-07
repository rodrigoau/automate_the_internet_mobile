import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import 'tabs/expand_tab.dart';
import 'tabs/infinite_tab.dart';
import 'tabs/refresh_tab.dart';
import 'tabs/reorder_tab.dart';
import 'tabs/scroll_tab.dart';
import 'tabs/search_tab.dart';
import 'tabs/swipe_tab.dart';

class ListsScreen extends StatelessWidget {
  const ListsScreen({super.key});

  static const _tabs = [
    ('scroll', 'Scroll', Icons.swap_vert, ScrollTab()),
    ('search', 'Search', Icons.search, SearchTab()),
    ('swipe', 'Swipe', Icons.swipe, SwipeTab()),
    ('refresh', 'Refresh', Icons.refresh, RefreshTab()),
    ('infinite', 'Infinite', Icons.all_inclusive, InfiniteTab()),
    ('reorder', 'Reorder', Icons.reorder, ReorderTab()),
    ('expand', 'Expand', Icons.expand, ExpandTab()),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Lists & Scrolling'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final (id, label, icon, _) in _tabs)
                Tab(
                  icon: Icon(icon),
                  child: Text(label).testId('lists_tab_$id'),
                ),
            ],
          ),
        ),
        body: TabBarView(
          // Horizontal page swipes would fight with swipe-to-dismiss.
          physics: const NeverScrollableScrollPhysics(),
          children: [for (final (_, _, _, page) in _tabs) page],
        ),
      ),
    );
  }
}
