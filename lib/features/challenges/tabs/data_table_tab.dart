import 'package:flutter/material.dart';

import '../../../core/automation/test_id.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common_widgets.dart';

class _Employee {
  const _Employee(
    this.id,
    this.name,
    this.department,
    this.salary,
    this.active,
  );

  final int id;
  final String name;
  final String department;
  final int salary;
  final bool active;
}

const _names = [
  'Ada Lovelace',
  'Alan Turing',
  'Grace Hopper',
  'Linus Torvalds',
  'Margaret Hamilton',
  'Dennis Ritchie',
  'Barbara Liskov',
  'Ken Thompson',
  'Katherine Johnson',
  'Tim Berners-Lee',
  'Radia Perlman',
  'Guido van Rossum',
  'Frances Allen',
  'James Gosling',
  'Hedy Lamarr',
  'Bjarne Stroustrup',
  'Annie Easley',
  'John McCarthy',
  'Joan Clarke',
  'Donald Knuth',
  'Sophie Wilson',
  'Brian Kernighan',
  'Mary Jackson',
  'Anders Hejlsberg',
];
const _departments = ['Engineering', 'QA', 'Design', 'Product', 'Support'];

final _employees = [
  for (var i = 0; i < _names.length; i++)
    _Employee(
      i + 1,
      _names[i],
      _departments[(i * 3) % _departments.length],
      48000 + ((i * 7919) % 70) * 1000,
      i % 4 != 2,
    ),
];

enum _Column { name, department, salary, status }

/// Sortable, searchable, paginated table with row selection and bulk delete.
/// Cells have ids `challenges_table_cell_<employeeId>_<column>`; the table
/// scrolls horizontally on narrow screens.
class DataTableTab extends StatefulWidget {
  const DataTableTab({super.key});

  static const pageSize = 5;

  @override
  State<DataTableTab> createState() => _DataTableTabState();
}

class _DataTableTabState extends State<DataTableTab> {
  final List<_Employee> _rows = List.of(_employees);
  final Set<int> _selected = {};
  final _search = TextEditingController();
  _Column _sortColumn = _Column.name;
  bool _ascending = true;
  int _page = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<_Employee> get _filtered {
    final q = _search.text.trim().toLowerCase();
    final list = [
      for (final e in _rows)
        if (q.isEmpty ||
            e.name.toLowerCase().contains(q) ||
            e.department.toLowerCase().contains(q))
          e,
    ];
    int compare(_Employee a, _Employee b) => switch (_sortColumn) {
      _Column.name => a.name.compareTo(b.name),
      _Column.department => a.department.compareTo(b.department),
      _Column.salary => a.salary.compareTo(b.salary),
      _Column.status => (a.active ? 0 : 1).compareTo(b.active ? 0 : 1),
    };
    list.sort((a, b) => _ascending ? compare(a, b) : compare(b, a));
    return list;
  }

  void _sort(_Column column) => setState(() {
    _ascending = _sortColumn == column ? !_ascending : true;
    _sortColumn = column;
    _page = 0;
  });

  void _deleteSelected() => setState(() {
    _rows.removeWhere((e) => _selected.contains(e.id));
    _selected.clear();
    _page = 0;
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filtered = _filtered;
    final pages = (filtered.length / DataTableTab.pageSize).ceil().clamp(1, 99);
    final page = _page.clamp(0, pages - 1);
    final visible = filtered
        .skip(page * DataTableTab.pageSize)
        .take(DataTableTab.pageSize)
        .toList();
    final allVisibleSelected =
        visible.isNotEmpty && visible.every((e) => _selected.contains(e.id));

    DataColumn column(_Column c, String label, {bool numeric = false}) =>
        DataColumn(
          numeric: numeric,
          label: Text(label).testId('challenges_table_header_${c.name}'),
          onSort: (_, _) => _sort(c),
        );

    return ListView(
      padding: Gaps.pagePadding,
      children: [
        TextField(
          controller: _search,
          onChanged: (_) => setState(() => _page = 0),
          decoration: const InputDecoration(
            hintText: 'Filter by name or department',
            prefixIcon: Icon(Icons.filter_list_rounded),
          ),
        ).testId('challenges_table_search_input'),
        const SizedBox(height: Gaps.sm),
        Row(
          children: [
            Expanded(
              child: ValueReadout(
                id: 'challenges_table_selected_count',
                label: 'Selected',
                value: '${_selected.length}',
              ),
            ),
            TextButton.icon(
              onPressed: _selected.isEmpty ? null : _deleteSelected,
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Delete'),
            ).actionId('challenges_table_delete_button'),
          ],
        ),
        const SizedBox(height: Gaps.sm),
        Card(
          clipBehavior: Clip.antiAlias,
          child: filtered.isEmpty
              ? const EmptyView(
                  id: 'challenges_table_empty',
                  icon: Icons.table_rows_outlined,
                  title: 'No matching rows',
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    showCheckboxColumn: false,
                    sortColumnIndex: _sortColumn.index + 1,
                    sortAscending: _ascending,
                    headingRowColor: WidgetStatePropertyAll(
                      scheme.primaryContainer.withValues(alpha: 0.5),
                    ),
                    columnSpacing: 24,
                    columns: [
                      DataColumn(
                        label: Checkbox(
                          value: allVisibleSelected,
                          onChanged: (v) => setState(() {
                            for (final e in visible) {
                              v == true
                                  ? _selected.add(e.id)
                                  : _selected.remove(e.id);
                            }
                          }),
                        ).actionId('challenges_table_select_all'),
                      ),
                      column(_Column.name, 'Name'),
                      column(_Column.department, 'Department'),
                      column(_Column.salary, 'Salary', numeric: true),
                      column(_Column.status, 'Status'),
                    ],
                    rows: [
                      for (final e in visible)
                        DataRow(
                          selected: _selected.contains(e.id),
                          cells: [
                            DataCell(
                              Checkbox(
                                value: _selected.contains(e.id),
                                onChanged: (v) => setState(
                                  () => v == true
                                      ? _selected.add(e.id)
                                      : _selected.remove(e.id),
                                ),
                              ).actionId('challenges_table_select_${e.id}'),
                            ),
                            DataCell(
                              Text(e.name)
                                  .testId('challenges_table_cell_${e.id}_name'),
                            ),
                            DataCell(
                              Text(e.department).testId(
                                'challenges_table_cell_${e.id}_department',
                              ),
                            ),
                            DataCell(
                              Text(
                                formatMoney(e.salary.toDouble()),
                              ).testId('challenges_table_cell_${e.id}_salary'),
                            ),
                            DataCell(
                              _StatusPill(
                                active: e.active,
                              ).testId('challenges_table_cell_${e.id}_status'),
                            ),
                          ],
                        ),
                    ],
                  ),
                ).testId('challenges_table'),
        ),
        const SizedBox(height: Gaps.sm),
        Row(
          children: [
            IconButton.filledTonal(
              tooltip: 'Previous page',
              onPressed: page > 0
                  ? () => setState(() => _page = page - 1)
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ).actionId('challenges_table_prev_button'),
            Expanded(
              child: Text(
                'Page ${page + 1} of $pages · ${filtered.length} rows',
                textAlign: TextAlign.center,
              ).testId('challenges_table_page'),
            ),
            IconButton.filledTonal(
              tooltip: 'Next page',
              onPressed: page < pages - 1
                  ? () => setState(() => _page = page + 1)
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ).actionId('challenges_table_next_button'),
          ],
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: active ? palette.successContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        active ? 'Active' : 'Inactive',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: active ? palette.onSuccessContainer : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
