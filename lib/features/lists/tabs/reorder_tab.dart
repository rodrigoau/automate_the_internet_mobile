import 'package:flutter/material.dart';

import '../../../core/automation/test_id.dart';
import '../../../core/widgets/common_widgets.dart';

/// Drag the handle of a row to reorder (long-press + move gesture).
class ReorderTab extends StatefulWidget {
  const ReorderTab({super.key});

  @override
  State<ReorderTab> createState() => _ReorderTabState();
}

class _ReorderTabState extends State<ReorderTab> {
  final List<String> _tasks = ['Alpha', 'Bravo', 'Charlie', 'Delta', 'Echo'];

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      _tasks.insert(newIndex, _tasks.removeAt(oldIndex));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const StatusMessage(
                id: 'lists_reorder_instructions',
                message:
                    'Drag the handle to reorder. '
                    'Goal: sort them in reverse order.',
              ),
              ValueReadout(
                id: 'lists_reorder_value',
                label: 'Order',
                value: _tasks.join(', '),
              ),
            ],
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            itemCount: _tasks.length,
            onReorderItem: _onReorder,
            itemBuilder: (context, index) {
              final task = _tasks[index];
              final slug = task.toLowerCase();
              return ListTile(
                key: ValueKey(task),
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(task).testId('lists_reorder_item_$slug'),
                trailing: ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.drag_handle, semanticLabel: 'Drag'),
                  ),
                ).testId('lists_reorder_handle_$slug'),
              );
            },
          ),
        ),
      ],
    );
  }
}
