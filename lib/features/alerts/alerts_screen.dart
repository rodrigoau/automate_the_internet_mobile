import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/platform/native_ui.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';

/// Dialogs, sheets, snackbars, banners, pickers and native Android popups.
class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String _lastResult = 'none';

  void _setResult(String value) {
    if (mounted) setState(() => _lastResult = value);
  }

  // ---------------------------------------------------------------- dialogs

  Future<void> _simpleAlert() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Heads up!').testId('alerts_dialog_title'),
        content: const Text('This is a simple alert with one action.')
            .testId('alerts_dialog_message'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ).actionId('alerts_dialog_ok_button'),
        ],
      ),
    );
    _setResult('alert closed');
  }

  Future<void> _confirmDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete file?').testId('alerts_dialog_title'),
        content: const Text('Tap outside to dismiss without choosing.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ).actionId('alerts_dialog_cancel_button'),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ).actionId('alerts_dialog_confirm_button'),
        ],
      ),
    );
    _setResult(switch (confirmed) {
      true => 'confirmed',
      false => 'cancelled',
      null => 'dismissed',
    });
  }

  Future<void> _promptDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('What is your name?').testId('alerts_dialog_title'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Your name'),
        ).testId('alerts_prompt_input'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ).actionId('alerts_dialog_cancel_button'),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Submit'),
          ).actionId('alerts_prompt_submit_button'),
        ],
      ),
    );
    controller.dispose();
    _setResult(name == null || name.isEmpty ? 'no name' : 'Hello, $name');
  }

  Future<void> _blockingDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _TermsDialog(),
    );
    _setResult('terms accepted');
  }

  Future<void> _choiceDialog() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Choose a language').testId('alerts_dialog_title'),
        children: [
          for (final language in ['English', 'Español', 'Português'])
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(language),
              child: Text(language),
            ).actionId('alerts_choice_${language.toLowerCase()}'),
        ],
      ),
    );
    _setResult(choice ?? 'dismissed');
  }

  Future<void> _loadingDialog() async {
    final navigator = Navigator.of(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: Gaps.lg),
              Expanded(child: Text('Saving, please wait...')),
            ],
          ),
        ),
      ).testId('alerts_loading_dialog'),
    );
    await Future<void>.delayed(const Duration(seconds: 3));
    navigator.pop();
    _setResult('saved after loading');
  }

  // ------------------------------------------------------- sheets & bars

  Future<void> _bottomSheet() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (label, icon) in [
              ('Share', Icons.share),
              ('Copy link', Icons.link),
              ('Delete', Icons.delete_outline),
            ])
              ListTile(
                leading: Icon(icon),
                title: Text(label),
                onTap: () => Navigator.of(context).pop(label),
              ).actionId(
                'alerts_sheet_${label.toLowerCase().replaceAll(' ', '_')}',
              ),
          ],
        ),
      ).testId('alerts_bottom_sheet'),
    );
    _setResult(action == null ? 'sheet dismissed' : 'sheet: $action');
  }

  void _snackbarWithAction() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Message archived')
              .testId('alerts_snackbar_message'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () => _setResult('undo pressed'),
          ),
        ),
      );
    _setResult('snackbar shown');
  }

  void _showBanner() {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentMaterialBanner()
      ..showMaterialBanner(
        MaterialBanner(
          leading: const Icon(Icons.wifi_off),
          content: const Text('You are offline. Some features are limited.')
              .testId('alerts_banner_text'),
          actions: [
            TextButton(
              onPressed: () {
                messenger.hideCurrentMaterialBanner();
                _setResult('banner dismissed');
              },
              child: const Text('DISMISS'),
            ).actionId('alerts_banner_dismiss_button'),
          ],
        ),
      );
  }

  // ---------------------------------------------------------------- pickers

  Future<void> _datePicker() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    _setResult(date == null ? 'date cancelled' : 'date ${formatDate(date)}');
  }

  Future<void> _dateRangePicker() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 1),
    );
    _setResult(
      range == null
          ? 'range cancelled'
          : 'range ${formatDate(range.start)} -> ${formatDate(range.end)}',
    );
  }

  Future<void> _timePicker() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (!mounted) return;
    _setResult(
      time == null ? 'time cancelled' : 'time ${time.format(context)}',
    );
  }

  // ----------------------------------------------------------------- native

  Future<void> _nativeToast() async {
    final shown = await NativeUi.showToast('Hello from a native Android Toast');
    if (!shown && mounted) {
      context.showSnack('Native toasts are only available on Android');
    }
    _setResult('native toast shown');
  }

  Future<void> _nativeDialog() async {
    final result = await NativeUi.showDialog(
      title: 'Native dialog',
      message: 'This dialog is an android.app.AlertDialog, not Flutter.',
    );
    _setResult(switch (result) {
      true => 'native OK',
      false => 'native Cancel',
      null => 'native dismissed',
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget button(String id, String label, VoidCallback onPressed) => Padding(
      padding: const EdgeInsets.only(bottom: Gaps.sm),
      child: OutlinedButton(
        onPressed: onPressed,
        child: Text(label),
      ).actionId(id),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Alerts & Dialogs')),
      body: Column(
        children: [
          Material(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Gaps.md,
                vertical: Gaps.xs,
              ),
              child: ValueReadout(
                id: 'alerts_last_result',
                label: 'Last result',
                value: _lastResult,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: Gaps.pagePadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionCard(
                    title: 'Dialogs',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        button(
                          'alerts_simple_button',
                          'Simple alert',
                          _simpleAlert,
                        ),
                        button(
                          'alerts_confirm_button',
                          'Confirm dialog',
                          _confirmDialog,
                        ),
                        button(
                          'alerts_prompt_button',
                          'Prompt (text input)',
                          _promptDialog,
                        ),
                        button(
                          'alerts_choice_button',
                          'Choice dialog',
                          _choiceDialog,
                        ),
                        button(
                          'alerts_blocking_button',
                          'Non-dismissible dialog',
                          _blockingDialog,
                        ),
                        button(
                          'alerts_loading_button',
                          'Loading dialog (3 s)',
                          _loadingDialog,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gaps.md),
                  SectionCard(
                    title: 'Sheets, snackbars & banners',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        button(
                          'alerts_sheet_button',
                          'Bottom sheet',
                          _bottomSheet,
                        ),
                        button(
                          'alerts_snackbar_button',
                          'Snackbar with UNDO',
                          _snackbarWithAction,
                        ),
                        button(
                          'alerts_banner_button',
                          'Material banner',
                          _showBanner,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Flexible(
                              child: Text('Long-press the icon for a tooltip'),
                            ),
                            Tooltip(
                              message: 'Tooltips appear on long press',
                              child: const Padding(
                                padding: EdgeInsets.all(Gaps.sm),
                                child: Icon(Icons.help_outline),
                              ).testId('alerts_tooltip_icon'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gaps.md),
                  SectionCard(
                    title: 'Pickers',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        button(
                          'alerts_date_button',
                          'Date picker',
                          _datePicker,
                        ),
                        button(
                          'alerts_date_range_button',
                          'Date range picker',
                          _dateRangePicker,
                        ),
                        button(
                          'alerts_time_button',
                          'Time picker',
                          _timePicker,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gaps.md),
                  SectionCard(
                    title: 'Native Android UI',
                    subtitle:
                        'Real Android views: switch your locator strategy',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        button(
                          'alerts_native_toast_button',
                          'Native Toast',
                          _nativeToast,
                        ),
                        button(
                          'alerts_native_dialog_button',
                          'Native AlertDialog',
                          _nativeDialog,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gaps.xl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TermsDialog extends StatefulWidget {
  const _TermsDialog();

  @override
  State<_TermsDialog> createState() => _TermsDialogState();
}

class _TermsDialogState extends State<_TermsDialog> {
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: const Text('Terms of use').testId('alerts_dialog_title'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'This dialog cannot be dismissed by tapping outside or with '
              'the back button. Accept to continue.',
            ),
            CheckboxListTile(
              value: _accepted,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('I understand'),
              onChanged: (v) => setState(() => _accepted = v ?? false),
            ).actionId('alerts_terms_checkbox'),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: _accepted ? () => Navigator.of(context).pop() : null,
            child: const Text('Continue'),
          ).actionId('alerts_terms_continue_button'),
        ],
      ),
    );
  }
}
