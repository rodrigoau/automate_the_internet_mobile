import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/automation/test_id.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';

/// Content that changes on every load: random text, elements that sometimes
/// disappear, an element that shifts position, an occasional typo and a
/// non-deterministic notification. Assert on structure, not on exact text.
class DynamicContentTab extends StatefulWidget {
  const DynamicContentTab({super.key});

  @override
  State<DynamicContentTab> createState() => _DynamicContentTabState();
}

class _DynamicContentTabState extends State<DynamicContentTab> {
  static const _sentences = [
    'Automation is cheaper than repeating the same test forever.',
    'Flaky tests are usually waiting for the wrong thing.',
    'Prefer stable ids over positions and visible text.',
    'An explicit wait beats a fixed sleep every time.',
    'Small, independent tests are easier to debug.',
    'Every element you assert on should have a reason to exist.',
    'A screenshot on failure saves an hour of guessing.',
  ];
  static const _icons = [
    Icons.face_rounded,
    Icons.pets_rounded,
    Icons.rocket_launch_rounded,
    Icons.emoji_nature_rounded,
    Icons.sports_esports_rounded,
    Icons.local_cafe_rounded,
  ];
  static const _menu = ['Home', 'About', 'Contact', 'Portfolio', 'Gallery'];
  static const _notifications = [
    ('Action successful', MessageType.success),
    ('Action unsuccessful, please try again', MessageType.error),
    ('Action completed with warnings', MessageType.warning),
  ];

  final _random = Random();
  int _loads = 0;
  late List<(int, int)> _rows;
  late bool _galleryVisible;
  late double _shift;
  late bool _hasTypo;
  int _shiftTaps = 0;
  (String, MessageType)? _notification;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  void _generate() {
    _loads++;
    _rows = [
      for (var i = 0; i < 3; i++)
        (_random.nextInt(_icons.length), _random.nextInt(_sentences.length)),
    ];
    _galleryVisible = _random.nextBool();
    _shift = _random.nextDouble() * 2 - 1; // -1 … 1 (Align.x)
    _hasTypo = _random.nextBool();
    _notification = null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: Gaps.pagePadding,
      children: [
        Row(
          children: [
            Expanded(
              child: ValueReadout(
                id: 'challenges_load_count',
                label: 'Loads',
                value: '$_loads',
              ),
            ),
            FilledButton.icon(
              onPressed: () => setState(_generate),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reload'),
            ).actionId('challenges_reload_button'),
          ],
        ),
        const SizedBox(height: Gaps.md),
        SectionCard(
          title: 'Dynamic content',
          subtitle: 'Icons and text change on every reload.',
          icon: Icons.shuffle_rounded,
          child: Column(
            children: [
              for (final (i, (icon, sentence)) in _rows.indexed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: AccentIcon(
                    icon: _icons[icon],
                    color: AppColors.accents[icon % AppColors.accents.length],
                  ),
                  title: Text(_sentences[sentence])
                      .testId('challenges_content_row_${i + 1}'),
                ),
            ],
          ),
        ),
        const SizedBox(height: Gaps.md),
        SectionCard(
          title: 'Disappearing elements',
          subtitle: '"Gallery" is only there on some loads.',
          icon: Icons.visibility_off_rounded,
          child: Wrap(
            spacing: Gaps.sm,
            runSpacing: Gaps.sm,
            children: [
              for (final item in _menu)
                if (item != 'Gallery' || _galleryVisible)
                  ActionChip(
                    label: Text(item),
                    onPressed: () => context.showSnack(
                      'Opened $item',
                      id: 'challenges_menu_snackbar',
                    ),
                  ).actionId('challenges_menu_${item.toLowerCase()}'),
            ],
          ),
        ),
        const SizedBox(height: Gaps.md),
        SectionCard(
          title: 'Shifting content',
          subtitle: 'The button moves horizontally on every reload.',
          icon: Icons.open_with_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 64,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutBack,
                  alignment: Alignment(_shift, 0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(64, 44),
                      ),
                      onPressed: () => setState(() => _shiftTaps++),
                      child: const Text('Catch me'),
                    ).actionId('challenges_shifting_button'),
                  ),
                ),
              ),
              ValueReadout(
                id: 'challenges_shifting_taps',
                label: 'Caught',
                value: '$_shiftTaps',
              ),
            ],
          ),
        ),
        const SizedBox(height: Gaps.md),
        SectionCard(
          title: 'Typos',
          subtitle: 'Exact-text assertions fail half of the time.',
          icon: Icons.spellcheck_rounded,
          child: Text(
            _hasTypo
                ? "Sometimes you'll see a typo, other times you won,t."
                : "Sometimes you'll see a typo, other times you won't.",
          ).testId('challenges_typo_text'),
        ),
        const SizedBox(height: Gaps.md),
        SectionCard(
          title: 'Notification messages',
          subtitle: 'The result is random: handle every outcome.',
          icon: Icons.campaign_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton(
                onPressed: () => setState(
                  () => _notification =
                      _notifications[_random.nextInt(_notifications.length)],
                ),
                child: const Text('Trigger notification'),
              ).actionId('challenges_notification_button'),
              if (_notification case (final text, final type)) ...[
                const SizedBox(height: Gaps.sm),
                StatusMessage(
                  id: 'challenges_notification_message',
                  message: text,
                  type: type,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
