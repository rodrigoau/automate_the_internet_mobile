import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/automation/test_id.dart';
import '../../core/platform/native_ui.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';

/// Device-level automation: runtime permission prompts, clipboard, app
/// lifecycle (background / foreground), orientation, keyboard, deep links
/// and intents that leave the app (share sheet, browser, dialer, Settings).
class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key});

  static const permissions = [
    ('camera', 'Camera', Icons.photo_camera_rounded),
    ('location', 'Location', Icons.location_on_rounded),
    ('notifications', 'Notifications', Icons.notifications_rounded),
  ];

  static const deepLinks = [
    ('shop', 'automate://app/shop'),
    ('cart', 'automate://app/shop/cart'),
    ('settings', 'automate://app/settings'),
  ];

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  late final AppLifecycleListener _lifecycle;
  final Map<String, PermissionState?> _permissions = {};
  final _clipboardInput = TextEditingController(text: 'APPIUM-2024');
  final List<String> _lifecycleLog = [];

  String _clipboardValue = '(empty)';
  String _lifecycleState = 'resumed';
  int _resumeCount = 0;
  String _intentStatus = 'none';

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
    _refreshPermissions();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _clipboardInput.dispose();
    super.dispose();
  }

  void _onLifecycle(AppLifecycleState state) {
    setState(() {
      _lifecycleState = state.name;
      _lifecycleLog.insert(0, '${formatTime(DateTime.now())}  ${state.name}');
      if (_lifecycleLog.length > 6) _lifecycleLog.removeLast();
      if (state == AppLifecycleState.resumed) {
        _resumeCount++;
        if (_intentStatus.startsWith('Opened')) {
          _intentStatus = 'Returned to the app';
        }
      }
    });
    // The user may have changed a permission in Settings meanwhile.
    if (state == AppLifecycleState.resumed) _refreshPermissions();
  }

  Future<void> _refreshPermissions() async {
    for (final (id, _, _) in DeviceScreen.permissions) {
      final state = await NativeUi.checkPermission(id);
      if (!mounted) return;
      setState(() => _permissions[id] = state);
    }
  }

  Future<void> _request(String id) async {
    final state = await NativeUi.requestPermission(id);
    if (mounted) setState(() => _permissions[id] = state);
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _clipboardInput.text));
    if (mounted) {
      context.showSnack('Copied to clipboard', id: 'device_snackbar');
    }
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (mounted) {
      setState(() => _clipboardValue = data?.text ?? '(empty)');
    }
  }

  Future<void> _intent(String label, Future<bool> Function() action) async {
    final ok = await action();
    if (!mounted) return;
    setState(() => _intentStatus = ok ? 'Opened $label' : 'Unsupported');
  }

  @override
  Widget build(BuildContext context) {
    // Read insets above the Scaffold: it consumes the keyboard inset.
    final media = MediaQuery.of(context);
    final keyboardVisible = media.viewInsets.bottom > 0;
    final orientation = media.orientation.name;
    final size =
        '${media.size.width.round()} × ${media.size.height.round()} dp';

    return Scaffold(
      appBar: AppBar(title: const Text('Device & System')),
      body: ListView(
        padding: Gaps.pagePadding,
        children: [
          const StatusMessage(
            id: 'device_instructions',
            message:
                'These scenarios talk to Android itself: system dialogs, '
                'other apps and device state.',
          ),
          const SizedBox(height: Gaps.md),
          SectionCard(
            title: 'Runtime permissions',
            subtitle:
                'Real system prompts. Deny twice to reach "permanently '
                'denied", then fix it from App settings.',
            icon: Icons.verified_user_rounded,
            child: Column(
              children: [
                for (final (id, label, icon) in DeviceScreen.permissions)
                  _PermissionRow(
                    id: id,
                    label: label,
                    icon: icon,
                    state: _permissions[id],
                    onRequest: () => _request(id),
                  ),
                const SizedBox(height: Gaps.sm),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _intent('app settings', NativeUi.openAppSettings),
                    icon: const Icon(Icons.settings_applications_rounded),
                    label: const Text('Open app settings'),
                  ).actionId('device_open_settings_button'),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gaps.md),
          SectionCard(
            title: 'Clipboard',
            subtitle: 'Pair with Appium setClipboard / getClipboard.',
            icon: Icons.content_paste_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _clipboardInput,
                  decoration: const InputDecoration(labelText: 'Text to copy'),
                ).testId('device_clipboard_input'),
                const SizedBox(height: Gaps.sm),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: _copy,
                        icon: const Icon(Icons.copy_rounded),
                        label: const Text('Copy'),
                      ).actionId('device_copy_button'),
                    ),
                    const SizedBox(width: Gaps.sm),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: _paste,
                        icon: const Icon(Icons.paste_rounded),
                        label: const Text('Paste'),
                      ).actionId('device_paste_button'),
                    ),
                  ],
                ),
                ValueReadout(
                  id: 'device_clipboard_value',
                  label: 'Clipboard',
                  value: _clipboardValue,
                ),
              ],
            ),
          ),
          const SizedBox(height: Gaps.md),
          SectionCard(
            title: 'App lifecycle',
            subtitle:
                'Send the app to the background (Home button or '
                'runAppInBackground) and bring it back.',
            icon: Icons.sync_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ValueReadout(
                  id: 'device_lifecycle_state',
                  label: 'State',
                  value: _lifecycleState,
                ),
                ValueReadout(
                  id: 'device_resume_count',
                  label: 'Returned from background',
                  value: '$_resumeCount',
                ),
                const SizedBox(height: Gaps.sm),
                Text(
                  _lifecycleLog.isEmpty
                      ? 'No transitions yet'
                      : _lifecycleLog.join('\n'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ).testId('device_lifecycle_log'),
              ],
            ),
          ),
          const SizedBox(height: Gaps.md),
          SectionCard(
            title: 'Screen & keyboard',
            subtitle: 'Rotate the device or open / hide the keyboard.',
            icon: Icons.screen_rotation_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ValueReadout(
                  id: 'device_orientation_value',
                  label: 'Orientation',
                  value: orientation,
                ),
                ValueReadout(
                  id: 'device_screen_size',
                  label: 'Screen',
                  value: size,
                ),
                ValueReadout(
                  id: 'device_text_scale',
                  label: 'Font scale',
                  value: '${media.textScaler.scale(10) / 10}x',
                ),
                ValueReadout(
                  id: 'device_keyboard_state',
                  label: 'Keyboard',
                  value: keyboardVisible ? 'visible' : 'hidden',
                ),
                const SizedBox(height: Gaps.sm),
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Tap to open the keyboard',
                    prefixIcon: Icon(Icons.keyboard_rounded),
                  ),
                ).testId('device_keyboard_input'),
              ],
            ),
          ),
          const SizedBox(height: Gaps.md),
          SectionCard(
            title: 'Deep links',
            subtitle:
                'Open from adb / Appium (mobile: deepLink) or with the '
                'buttons, which fire a real VIEW intent.',
            icon: Icons.link_rounded,
            child: Column(
              children: [
                for (final (id, url) in DeviceScreen.deepLinks)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      url,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                    trailing: const Icon(Icons.open_in_new_rounded),
                    onTap: () => _intent(url, () => NativeUi.openUrl(url)),
                  ).actionId('device_deeplink_$id'),
              ],
            ),
          ),
          const SizedBox(height: Gaps.md),
          SectionCard(
            title: 'Leave the app',
            subtitle:
                'Each action opens another app. Use activateApp or Back to '
                'return.',
            icon: Icons.open_in_browser_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: Gaps.sm,
                  runSpacing: Gaps.sm,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.share_rounded),
                      label: const Text('Share'),
                      onPressed: () => _intent(
                        'share sheet',
                        () => NativeUi.share(
                          'Practicing mobile automation with Appium!',
                        ),
                      ),
                    ).actionId('device_share_button'),
                    ActionChip(
                      avatar: const Icon(Icons.public_rounded),
                      label: const Text('Open browser'),
                      onPressed: () => _intent(
                        'browser',
                        () => NativeUi.openUrl('https://appium.io'),
                      ),
                    ).actionId('device_open_browser_button'),
                    ActionChip(
                      avatar: const Icon(Icons.call_rounded),
                      label: const Text('Dialer'),
                      onPressed: () => _intent(
                        'dialer',
                        () => NativeUi.dial('+15555550100'),
                      ),
                    ).actionId('device_dial_button'),
                  ],
                ),
                ValueReadout(
                  id: 'device_intent_status',
                  label: 'Last intent',
                  value: _intentStatus,
                ),
              ],
            ),
          ),
          const SizedBox(height: Gaps.lg),
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.id,
    required this.label,
    required this.icon,
    required this.state,
    required this.onRequest,
  });

  final String id;
  final String label;
  final IconData icon;
  final PermissionState? state;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final (text, background, foreground) = switch (state) {
      PermissionState.granted => (
        'granted',
        palette.successContainer,
        palette.onSuccessContainer,
      ),
      PermissionState.denied => (
        'denied',
        palette.warningContainer,
        palette.onWarningContainer,
      ),
      PermissionState.permanentlyDenied => (
        'permanently denied',
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      PermissionState.unsupported => (
        'unsupported',
        scheme.surfaceContainerHigh,
        scheme.onSurfaceVariant,
      ),
      null => (
        'checking…',
        scheme.surfaceContainerHigh,
        scheme.onSurfaceVariant,
      ),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          AccentIcon(icon: icon, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    text,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ).testId('device_permission_${id}_status'),
                ),
              ],
            ),
          ),
          FilledButton.tonal(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 40)),
            onPressed:
                state == PermissionState.granted ||
                    state == PermissionState.unsupported
                ? null
                : onRequest,
            child: const Text('Request'),
          ).actionId('device_permission_${id}_button'),
        ],
      ),
    );
  }
}
