import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

class FormResultScreen extends StatelessWidget {
  const FormResultScreen({super.key, required this.values});

  final Map<String, String> values;

  String _idFor(String label) =>
      'result_${label.toLowerCase().replaceAll(' ', '_')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submission')),
      body: ListView(
        padding: Gaps.pagePadding,
        children: [
          const StatusMessage(
            id: 'result_success_message',
            message: 'Form submitted successfully',
            type: MessageType.success,
          ),
          const SizedBox(height: Gaps.md),
          Card(
            child: Column(
              children: [
                for (final entry in values.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Gaps.md,
                      vertical: Gaps.sm,
                    ),
                    child: ValueReadout(
                      id: _idFor(entry.key),
                      label: entry.key,
                      value: entry.value.isEmpty ? '-' : entry.value,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Gaps.lg),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Back to form'),
          ).actionId('result_back_button'),
        ],
      ),
    );
  }
}
