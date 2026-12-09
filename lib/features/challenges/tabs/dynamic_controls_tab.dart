import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/automation/test_id.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';

enum _Visibility { visible, invisible, gone }

/// Controls whose existence or enabled state changes after an async delay,
/// plus an element that can be visible, invisible-but-present or removed.
class DynamicControlsTab extends StatefulWidget {
  const DynamicControlsTab({super.key});

  static const delay = Duration(seconds: 2);

  @override
  State<DynamicControlsTab> createState() => _DynamicControlsTabState();
}

class _DynamicControlsTabState extends State<DynamicControlsTab> {
  bool _checkboxPresent = true;
  bool _checked = false;
  bool _checkboxLoading = false;
  String? _checkboxMessage;

  bool _inputEnabled = false;
  bool _inputLoading = false;
  String? _inputMessage;

  _Visibility _visibility = _Visibility.visible;

  final _timers = <Timer>[];

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  void _later(VoidCallback action) {
    _timers.add(
      Timer(DynamicControlsTab.delay, () {
        if (mounted) setState(action);
      }),
    );
  }

  void _toggleCheckbox() {
    setState(() {
      _checkboxLoading = true;
      _checkboxMessage = null;
    });
    _later(() {
      _checkboxLoading = false;
      _checkboxPresent = !_checkboxPresent;
      _checked = false;
      _checkboxMessage = _checkboxPresent ? "It's back!" : "It's gone!";
    });
  }

  void _toggleInput() {
    setState(() {
      _inputLoading = true;
      _inputMessage = null;
    });
    _later(() {
      _inputLoading = false;
      _inputEnabled = !_inputEnabled;
      _inputMessage = _inputEnabled ? "It's enabled!" : "It's disabled!";
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: Gaps.pagePadding,
      children: [
        SectionCard(
          title: 'Remove / add a checkbox',
          subtitle: 'The checkbox leaves the UI tree for real, after 2 s.',
          icon: Icons.check_box_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_checkboxPresent)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('A checkbox'),
                  value: _checked,
                  onChanged: (v) => setState(() => _checked = v ?? false),
                ).actionId('challenges_dynamic_checkbox'),
              _Progress(
                visible: _checkboxLoading,
                id: 'challenges_checkbox_loading',
              ),
              const SizedBox(height: Gaps.sm),
              FilledButton.tonal(
                onPressed: _checkboxLoading ? null : _toggleCheckbox,
                child: Text(_checkboxPresent ? 'Remove' : 'Add'),
              ).actionId('challenges_toggle_checkbox_button'),
              if (_checkboxMessage != null) ...[
                const SizedBox(height: Gaps.sm),
                StatusMessage(
                  id: 'challenges_checkbox_message',
                  message: _checkboxMessage!,
                  type: MessageType.success,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: Gaps.md),
        SectionCard(
          title: 'Enable / disable an input',
          subtitle: 'Typing only works once the field is enabled.',
          icon: Icons.keyboard_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                enabled: _inputEnabled,
                decoration: InputDecoration(
                  labelText: 'Dynamic input',
                  hintText: _inputEnabled ? 'Type something' : 'Disabled',
                ),
              ).testId('challenges_dynamic_input'),
              _Progress(visible: _inputLoading, id: 'challenges_input_loading'),
              const SizedBox(height: Gaps.sm),
              FilledButton.tonal(
                onPressed: _inputLoading ? null : _toggleInput,
                child: Text(_inputEnabled ? 'Disable' : 'Enable'),
              ).actionId('challenges_toggle_input_button'),
              if (_inputMessage != null) ...[
                const SizedBox(height: Gaps.sm),
                StatusMessage(
                  id: 'challenges_input_message',
                  message: _inputMessage!,
                  type: MessageType.success,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: Gaps.md),
        SectionCard(
          title: 'Visible vs. invisible vs. gone',
          subtitle:
              'Invisible keeps the element in the tree (isDisplayed is '
              'false); gone removes it completely.',
          icon: Icons.visibility_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<_Visibility>(
                showSelectedIcon: false,
                segments: [
                  for (final v in _Visibility.values)
                    ButtonSegment(
                      value: v,
                      label: Text(v.name[0].toUpperCase() + v.name.substring(1))
                          .testId('challenges_visibility_${v.name}'),
                    ),
                ],
                selected: {_visibility},
                onSelectionChanged: (s) =>
                    setState(() => _visibility = s.first),
              ),
              const SizedBox(height: Gaps.md),
              SizedBox(
                height: 56,
                child: switch (_visibility) {
                  _Visibility.gone => const SizedBox.shrink(),
                  final v => Opacity(
                    opacity: v == _Visibility.visible ? 1 : 0,
                    alwaysIncludeSemantics: true,
                    child: const _Target(),
                  ),
                },
              ),
              ValueReadout(
                id: 'challenges_visibility_value',
                label: 'State',
                value: _visibility.name,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Target extends StatelessWidget {
  const _Target();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Now you see me',
        style: TextStyle(
          color: scheme.onTertiaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ).testId('challenges_visibility_target'),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.visible, required this.id});

  final bool visible;
  final String id;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Gaps.sm),
      child: Row(
        children: [
          const Expanded(child: LinearProgressIndicator()),
          const SizedBox(width: Gaps.sm),
          const Text('Wait for it…').testId(id),
        ],
      ),
    );
  }
}
