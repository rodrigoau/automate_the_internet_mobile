import 'package:flutter/material.dart';

import '../../../core/automation/test_id.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';

/// Elements created and destroyed at runtime. Ids keep a stable sequence
/// number (`challenges_element_<n>`) even after others are removed, so tests
/// must not rely on list positions.
class AddRemoveTab extends StatefulWidget {
  const AddRemoveTab({super.key});

  @override
  State<AddRemoveTab> createState() => _AddRemoveTabState();
}

class _AddRemoveTabState extends State<AddRemoveTab> {
  static const maxElements = 10;

  final List<int> _elements = [];
  int _nextId = 1;

  void _add() => setState(() => _elements.add(_nextId++));

  void _remove(int id) => setState(() => _elements.remove(id));

  void _clear() => setState(_elements.clear);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isFull = _elements.length >= maxElements;
    return ListView(
      padding: Gaps.pagePadding,
      children: [
        const StatusMessage(
          id: 'challenges_add_remove_instructions',
          message:
              'Add elements, then delete specific ones. Each element keeps '
              'its own id; the button disables at $maxElements.',
        ),
        const SizedBox(height: Gaps.md),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: isFull ? null : _add,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add element'),
              ).actionId('challenges_add_button'),
            ),
            const SizedBox(width: Gaps.sm),
            OutlinedButton(
              onPressed: _elements.isEmpty ? null : _clear,
              child: const Text('Clear all'),
            ).actionId('challenges_clear_button'),
          ],
        ),
        ValueReadout(
          id: 'challenges_element_count',
          label: 'Elements',
          value: '${_elements.length}',
        ),
        const SizedBox(height: Gaps.md),
        if (_elements.isEmpty)
          const EmptyView(
            id: 'challenges_elements_empty',
            icon: Icons.widgets_outlined,
            title: 'No elements yet',
            message: 'Tap "Add element" to create one.',
          )
        else
          for (final id in _elements)
            Padding(
              padding: const EdgeInsets.only(bottom: Gaps.sm),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      '$id',
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  ),
                  title: Text('Element $id').testId('challenges_element_$id'),
                  trailing: IconButton(
                    tooltip: 'Delete element $id',
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: scheme.error,
                    ),
                    onPressed: () => _remove(id),
                  ).actionId('challenges_delete_button_$id'),
                ),
              ),
            ),
      ],
    );
  }
}
