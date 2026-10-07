import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// Synchronization challenges. Each one needs an explicit wait condition
/// (presence, invisibility, enabled, text-to-be, ...) instead of sleeps.
class WaitsScreen extends StatefulWidget {
  const WaitsScreen({super.key});

  @override
  State<WaitsScreen> createState() => _WaitsScreenState();
}

class _WaitsScreenState extends State<WaitsScreen> {
  int _resetCount = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Waits & Synchronization'),
        actions: [
          IconButton(
            tooltip: 'Reset all',
            icon: const Icon(Icons.restart_alt),
            onPressed: () => setState(() => _resetCount++),
          ).actionId('waits_reset_button'),
        ],
      ),
      body: SingleChildScrollView(
        // A new key disposes every scenario, cancelling its timers.
        key: ValueKey(_resetCount),
        padding: Gaps.pagePadding,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DelayedAppearance(),
            SizedBox(height: Gaps.md),
            _DisappearingSpinner(),
            SizedBox(height: Gaps.md),
            _EnableAfterCountdown(),
            SizedBox(height: Gaps.md),
            _ProgressScenario(),
            SizedBox(height: Gaps.md),
            _ChangingText(),
            SizedBox(height: Gaps.md),
            _RandomDelay(),
            SizedBox(height: Gaps.md),
            _AsyncValidation(),
            SizedBox(height: Gaps.md),
            _TransientMessage(),
            SizedBox(height: Gaps.md),
            _DelayedNavigation(),
            SizedBox(height: Gaps.xl),
          ],
        ),
      ).testId('waits_list'),
    );
  }
}

/// Base for scenarios that schedule timers: cancels them on dispose.
abstract class _TimedState<T extends StatefulWidget> extends State<T> {
  final List<Timer> _timers = [];

  void after(Duration delay, VoidCallback action) {
    _timers.add(
      Timer(delay, () {
        if (mounted) action();
      }),
    );
  }

  Timer every(Duration period, void Function(Timer) action) {
    final timer = Timer.periodic(period, (t) {
      if (mounted) action(t);
    });
    _timers.add(timer);
    return timer;
  }

  void cancelTimers() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
  }

  @override
  void dispose() {
    cancelTimers();
    super.dispose();
  }
}

// 1 ------------------------------------------------------------------------

class _DelayedAppearance extends StatefulWidget {
  const _DelayedAppearance();

  @override
  State<_DelayedAppearance> createState() => _DelayedAppearanceState();
}

class _DelayedAppearanceState extends _TimedState<_DelayedAppearance> {
  bool _loading = false;
  bool _loaded = false;

  void _start() {
    setState(() {
      _loading = true;
      _loaded = false;
    });
    after(const Duration(seconds: 3), () {
      setState(() {
        _loading = false;
        _loaded = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: '1. Element appears after 3 s',
      subtitle: 'Wait for presence / visibility',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoadingButton(
            id: 'waits_delayed_button',
            label: 'Load content',
            isLoading: _loading,
            onPressed: _start,
          ),
          if (_loaded) ...[
            const SizedBox(height: Gaps.md),
            const StatusMessage(
              id: 'waits_delayed_text',
              message: 'Content loaded!',
              type: MessageType.success,
            ),
          ],
        ],
      ),
    );
  }
}

// 2 ------------------------------------------------------------------------

class _DisappearingSpinner extends StatefulWidget {
  const _DisappearingSpinner();

  @override
  State<_DisappearingSpinner> createState() => _DisappearingSpinnerState();
}

class _DisappearingSpinnerState extends _TimedState<_DisappearingSpinner> {
  bool _running = false;
  bool _done = false;

  void _start() {
    setState(() {
      _running = true;
      _done = false;
    });
    after(const Duration(seconds: 4), () {
      setState(() {
        _running = false;
        _done = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: '2. Loader disappears after 4 s',
      subtitle: 'Wait for invisibility',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton(
            onPressed: _running ? null : _start,
            child: const Text('Start process'),
          ).actionId('waits_disappear_button'),
          const SizedBox(height: Gaps.md),
          if (_running)
            const Center(
              child: CircularProgressIndicator(semanticsLabel: 'Working'),
            ).testId('waits_disappear_spinner'),
          if (_done)
            const Text('Process finished').testId('waits_disappear_done'),
        ],
      ),
    );
  }
}

// 3 ------------------------------------------------------------------------

class _EnableAfterCountdown extends StatefulWidget {
  const _EnableAfterCountdown();

  @override
  State<_EnableAfterCountdown> createState() => _EnableAfterCountdownState();
}

class _EnableAfterCountdownState extends _TimedState<_EnableAfterCountdown> {
  static const _seconds = 5;
  int? _remaining;
  bool _clicked = false;

  void _start() {
    cancelTimers();
    setState(() {
      _remaining = _seconds;
      _clicked = false;
    });
    every(const Duration(seconds: 1), (timer) {
      setState(() => _remaining = _remaining! - 1);
      if (_remaining == 0) timer.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _remaining == 0;
    return SectionCard(
      title: '3. Button enabled after countdown',
      subtitle: 'Wait for element to be clickable',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton(
            onPressed: _start,
            child: const Text('Start countdown'),
          ).actionId('waits_countdown_start_button'),
          const SizedBox(height: Gaps.sm),
          ValueReadout(
            id: 'waits_countdown_value',
            label: 'Remaining',
            value: _remaining == null ? '-' : '${_remaining}s',
          ),
          const SizedBox(height: Gaps.sm),
          FilledButton(
            onPressed: enabled ? () => setState(() => _clicked = true) : null,
            child: const Text('I am enabled now'),
          ).actionId('waits_enabled_button'),
          if (_clicked) ...[
            const SizedBox(height: Gaps.sm),
            const StatusMessage(
              id: 'waits_enabled_result',
              message: 'Button clicked',
              type: MessageType.success,
            ),
          ],
        ],
      ),
    );
  }
}

// 4 ------------------------------------------------------------------------

class _ProgressScenario extends StatefulWidget {
  const _ProgressScenario();

  @override
  State<_ProgressScenario> createState() => _ProgressScenarioState();
}

class _ProgressScenarioState extends _TimedState<_ProgressScenario> {
  final _random = Random();
  double? _progress;

  void _start() {
    cancelTimers();
    setState(() => _progress = 0);
    every(const Duration(milliseconds: 300), (timer) {
      final next = (_progress! + 0.02 + _random.nextDouble() * 0.05).clamp(
        0.0,
        1.0,
      );
      setState(() => _progress = next);
      if (next >= 1) timer.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final percent = ((_progress ?? 0) * 100).round();
    return SectionCard(
      title: '4. Progress until 100%',
      subtitle: 'Poll a value / wait for text "Complete"',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton(
            onPressed: _progress != null && _progress! < 1 ? null : _start,
            child: const Text('Start download'),
          ).actionId('waits_progress_button'),
          const SizedBox(height: Gaps.md),
          LinearProgressIndicator(
            value: _progress ?? 0,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ).testId('waits_progress_bar'),
          ValueReadout(
            id: 'waits_progress_value',
            label: 'Progress',
            value: '$percent%',
          ),
          if (_progress == 1)
            const Padding(
              padding: EdgeInsets.only(top: Gaps.sm),
              child: StatusMessage(
                id: 'waits_progress_complete',
                message: 'Complete',
                type: MessageType.success,
              ),
            ),
        ],
      ),
    );
  }
}

// 5 ------------------------------------------------------------------------

class _ChangingText extends StatefulWidget {
  const _ChangingText();

  @override
  State<_ChangingText> createState() => _ChangingTextState();
}

class _ChangingTextState extends _TimedState<_ChangingText> {
  static const _states = ['Pending', 'Processing', 'Shipped', 'Delivered'];
  int? _index;

  void _start() {
    cancelTimers();
    setState(() => _index = 0);
    every(const Duration(seconds: 2), (timer) {
      setState(() => _index = _index! + 1);
      if (_index == _states.length - 1) timer.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: '5. Text changes over time',
      subtitle: 'Wait for text to be "Delivered" (every 2 s)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton(
            onPressed: _start,
            child: const Text('Track order'),
          ).actionId('waits_status_button'),
          ValueReadout(
            id: 'waits_status_value',
            label: 'Status',
            value: _index == null ? 'Not started' : _states[_index!],
          ),
        ],
      ),
    );
  }
}

// 6 ------------------------------------------------------------------------

class _RandomDelay extends StatefulWidget {
  const _RandomDelay();

  @override
  State<_RandomDelay> createState() => _RandomDelayState();
}

class _RandomDelayState extends _TimedState<_RandomDelay> {
  final _random = Random();
  bool _waiting = false;
  String? _result;

  void _start() {
    final delayMs = 1000 + _random.nextInt(7000);
    setState(() {
      _waiting = true;
      _result = null;
    });
    after(Duration(milliseconds: delayMs), () {
      setState(() {
        _waiting = false;
        _result = 'Appeared after ${(delayMs / 1000).toStringAsFixed(1)} s';
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: '6. Random delay (1-8 s)',
      subtitle: 'Fixed sleeps will be flaky here',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoadingButton(
            id: 'waits_random_button',
            label: 'Trigger',
            isLoading: _waiting,
            onPressed: _start,
          ),
          if (_result != null) ...[
            const SizedBox(height: Gaps.md),
            StatusMessage(
              id: 'waits_random_text',
              message: _result!,
              type: MessageType.success,
            ),
          ],
        ],
      ),
    );
  }
}

// 7 ------------------------------------------------------------------------

class _AsyncValidation extends StatefulWidget {
  const _AsyncValidation();

  @override
  State<_AsyncValidation> createState() => _AsyncValidationState();
}

enum _Availability { idle, checking, available, taken }

class _AsyncValidationState extends _TimedState<_AsyncValidation> {
  static const _taken = {'admin', 'root', 'tester', 'appium'};
  _Availability _status = _Availability.idle;

  void _onChanged(String value) {
    cancelTimers();
    final username = value.trim().toLowerCase();
    if (username.isEmpty) {
      setState(() => _status = _Availability.idle);
      return;
    }
    setState(() => _status = _Availability.checking);
    // Debounce + simulated server check.
    after(const Duration(milliseconds: 1500), () {
      setState(
        () => _status = _taken.contains(username)
            ? _Availability.taken
            : _Availability.available,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final (text, type) = switch (_status) {
      _Availability.idle => ('Type a username', MessageType.info),
      _Availability.checking => ('Checking availability...', MessageType.info),
      _Availability.available => ('Username is available', MessageType.success),
      _Availability.taken => ('Username is already taken', MessageType.error),
    };
    return SectionCard(
      title: '7. Async validation (debounced)',
      subtitle: 'Taken: admin, root, tester, appium',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            onChanged: _onChanged,
            decoration: const InputDecoration(labelText: 'Username'),
          ).testId('waits_username_input'),
          const SizedBox(height: Gaps.sm),
          StatusMessage(id: 'waits_username_status', message: text, type: type),
        ],
      ),
    );
  }
}

// 8 ------------------------------------------------------------------------

class _TransientMessage extends StatelessWidget {
  const _TransientMessage();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: '8. Transient message (2 s)',
      subtitle: 'Catch the snackbar before it disappears',
      child: OutlinedButton(
        onPressed: () {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                duration: const Duration(seconds: 2),
                content: const Text('Saved successfully')
                    .testId('waits_toast_message'),
              ),
            );
        },
        child: const Text('Show message'),
      ).actionId('waits_toast_button'),
    );
  }
}

// 9 ------------------------------------------------------------------------

class _DelayedNavigation extends StatefulWidget {
  const _DelayedNavigation();

  @override
  State<_DelayedNavigation> createState() => _DelayedNavigationState();
}

class _DelayedNavigationState extends _TimedState<_DelayedNavigation> {
  int? _remaining;

  void _start() {
    cancelTimers();
    setState(() => _remaining = 3);
    every(const Duration(seconds: 1), (timer) {
      setState(() => _remaining = _remaining! - 1);
      if (_remaining == 0) {
        timer.cancel();
        setState(() => _remaining = null);
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const _RedirectedScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: '9. Automatic redirect',
      subtitle: 'Wait for the new screen to load',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton(
            onPressed: _remaining == null ? _start : null,
            child: Text(
              _remaining == null
                  ? 'Redirect me in 3 s'
                  : 'Redirecting in ${_remaining}s...',
            ),
          ).actionId('waits_redirect_button'),
        ],
      ),
    );
  }
}

class _RedirectedScreen extends StatelessWidget {
  const _RedirectedScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Redirected')),
      body: Center(
        child: const Text('You were redirected!')
            .testId('waits_redirected_title'),
      ),
    );
  }
}
