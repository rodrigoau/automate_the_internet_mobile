import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import 'tabs/add_remove_tab.dart';
import 'tabs/data_table_tab.dart';
import 'tabs/dynamic_content_tab.dart';
import 'tabs/dynamic_controls_tab.dart';
import 'tabs/overlays_tab.dart';

/// Classic "tricky element" scenarios adapted to mobile: elements created and
/// destroyed at runtime, controls that change state asynchronously, content
/// that differs on every load, a sortable/paginated table and overlays that
/// block or intercept taps.
class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  static const _tabs = [
    ('add_remove', 'Elements', Icons.add_box_outlined, AddRemoveTab()),
    ('controls', 'Controls', Icons.tune_rounded, DynamicControlsTab()),
    ('content', 'Content', Icons.shuffle_rounded, DynamicContentTab()),
    ('table', 'Table', Icons.table_chart_outlined, DataTableTab()),
    ('overlays', 'Overlays', Icons.layers_outlined, OverlaysTab()),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dynamic Elements'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final (id, label, icon, _) in _tabs)
                Tab(
                  icon: Icon(icon),
                  child: Text(label).testId('challenges_tab_$id'),
                ),
            ],
          ),
        ),
        body: TabBarView(
          physics: const NeverScrollableScrollPhysics(),
          children: [for (final (_, _, _, page) in _tabs) page],
        ),
      ),
    );
  }
}
