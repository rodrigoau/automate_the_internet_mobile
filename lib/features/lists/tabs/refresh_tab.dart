import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/automation/test_id.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common_widgets.dart';

/// Pull-to-refresh: drag the list down, wait for the spinner, assert that
/// the counter and timestamp changed.
class RefreshTab extends StatefulWidget {
  const RefreshTab({super.key});

  @override
  State<RefreshTab> createState() => _RefreshTabState();
}

class _RefreshTabState extends State<RefreshTab> {
  final _random = Random();
  final List<String> _items = ['Initial message'];
  int _refreshCount = 0;
  DateTime? _lastUpdated;

  Future<void> _refresh() async {
    await Future<void>.delayed(
      Duration(milliseconds: 1500 + _random.nextInt(1500)),
    );
    if (!mounted) return;
    setState(() {
      _refreshCount++;
      _lastUpdated = DateTime.now();
      _items.insert(0, 'New message #$_refreshCount');
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        // Always scrollable so the pull gesture works with few items.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const StatusMessage(
            id: 'lists_refresh_instructions',
            message: 'Pull down to refresh. It takes 1.5-3 seconds.',
          ),
          ValueReadout(
            id: 'lists_refresh_count',
            label: 'Refresh count',
            value: '$_refreshCount',
          ),
          ValueReadout(
            id: 'lists_refresh_last_updated',
            label: 'Last updated',
            value: _lastUpdated == null ? 'never' : formatTime(_lastUpdated!),
          ),
          const SizedBox(height: 8),
          for (final (index, item) in _items.indexed)
            Card(
              margin: const EdgeInsets.only(top: 8),
              child: ListTile(
                leading: const Icon(Icons.message_outlined),
                title: Text(item),
              ),
            ).actionId('lists_refresh_item_$index'),
        ],
      ).testId('lists_refresh_list'),
    );
  }
}
