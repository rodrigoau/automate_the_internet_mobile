import 'package:flutter/material.dart';

import '../../../core/automation/test_id.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';

class _Email {
  const _Email(this.id, this.sender, this.subject);

  final int id;
  final String sender;
  final String subject;
}

/// Swipe left to delete, right to archive, with an UNDO snackbar.
class SwipeTab extends StatefulWidget {
  const SwipeTab({super.key});

  @override
  State<SwipeTab> createState() => _SwipeTabState();
}

class _SwipeTabState extends State<SwipeTab> {
  late final List<_Email> _emails = List.generate(
    12,
    (i) => _Email(i + 1, 'Sender ${i + 1}', 'Weekly report #${i + 1}'),
  );
  int _archived = 0;
  int _deleted = 0;

  void _onDismissed(int index, _Email email, DismissDirection direction) {
    final archived = direction == DismissDirection.startToEnd;
    setState(() {
      _emails.removeAt(index);
      archived ? _archived++ : _deleted++;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${archived ? 'Archived' : 'Deleted'} email ${email.id}',
          ).testId('lists_swipe_snackbar'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () => setState(() {
              _emails.insert(index, email);
              archived ? _archived-- : _deleted--;
            }),
          ),
        ),
      );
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
                id: 'lists_swipe_instructions',
                message: 'Swipe right to archive, left to delete.',
              ),
              ValueReadout(
                id: 'lists_swipe_stats',
                label: 'Stats',
                value:
                    'archived $_archived, deleted $_deleted, '
                    'remaining ${_emails.length}',
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _emails.length,
            itemBuilder: (context, index) {
              final email = _emails[index];
              return Dismissible(
                key: ValueKey(email.id),
                background: _SwipeBackground(
                  color: context.palette.success,
                  icon: Icons.archive,
                  alignment: Alignment.centerLeft,
                ),
                secondaryBackground: _SwipeBackground(
                  color: Theme.of(context).colorScheme.error,
                  icon: Icons.delete,
                  alignment: Alignment.centerRight,
                ),
                onDismissed: (direction) =>
                    _onDismissed(index, email, direction),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.mail_outline)),
                  title: Text(email.subject),
                  subtitle: Text(email.sender),
                ),
              ).actionId('lists_swipe_item_${email.id}');
            },
          ).testId('lists_swipe_list'),
        ),
      ],
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.color,
    required this.icon,
    required this.alignment,
  });

  final Color color;
  final IconData icon;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Icon(icon, color: Colors.white),
    );
  }
}
