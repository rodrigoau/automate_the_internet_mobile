import 'package:flutter/material.dart';

import '../../../core/automation/test_id.dart';
import '../../../core/widgets/common_widgets.dart';

/// 100 lazily built rows: items off-screen do not exist in the UI tree until
/// scrolled into view, so tests must scroll to find them.
class ScrollTab extends StatelessWidget {
  const ScrollTab({super.key});

  static const itemCount = 100;
  static const hiddenItem = 87;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView.builder(
      itemCount: itemCount + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: StatusMessage(
              id: 'lists_scroll_instructions',
              message: 'Scroll down to find item #$hiddenItem and tap it.',
            ),
          );
        }
        final number = index;
        final isTarget = number == hiddenItem;
        return ListTile(
          tileColor: isTarget ? scheme.tertiaryContainer : null,
          leading: CircleAvatar(child: Text('$number')),
          title: Text(isTarget ? 'You found me!' : 'Item $number'),
          subtitle: Text('Row $number of $itemCount'),
          onTap: () => context.showSnack(
            isTarget ? 'Target item tapped!' : 'Tapped item $number',
            id: 'lists_scroll_snackbar',
          ),
        ).actionId('lists_scroll_item_$number');
      },
    ).testId('lists_scroll_list');
  }
}
