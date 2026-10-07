import 'package:flutter/material.dart';

import '../../../core/automation/test_id.dart';

/// FAQ-style expandable rows: the answer exists only while expanded.
class ExpandTab extends StatelessWidget {
  const ExpandTab({super.key});

  static const _faqs = [
    (
      'How do I locate elements?',
      'Use AppiumBy.id with the resource-id exposed through Semantics.identifier.',
    ),
    (
      'Why is my element not found?',
      'It may not be built yet. Lazy lists only build visible rows: scroll first.',
    ),
    (
      'Should I use Thread.sleep?',
      'No. Prefer explicit waits (WebDriverWait + ExpectedConditions).',
    ),
    (
      'How do I read a text?',
      'Read the text or content-desc attribute of the located element.',
    ),
    (
      'How do I handle the keyboard?',
      'Hide it with driver.hideKeyboard() or tap outside the input.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final (index, (question, answer)) in _faqs.indexed)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              title: Text(question).testId('lists_faq_${index + 1}'),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(answer).testId('lists_faq_${index + 1}_answer')],
            ),
          ),
      ],
    ).testId('lists_faq_list');
  }
}
