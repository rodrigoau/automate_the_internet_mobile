import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/repositories/settings_controller.dart';

/// Realistic settings page: theme switching (light/dark/system), dependent
/// toggles, a single-choice dialog, licenses and a destructive reset.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const version = '1.0.0 (1)';

  Future<void> _pickLanguage(
    BuildContext context,
    SettingsController settings,
  ) async {
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Language').testId('settings_language_dialog_title'),
        children: [
          RadioGroup<String>(
            groupValue: settings.language,
            onChanged: (value) => Navigator.of(context).pop(value),
            child: Column(
              children: [
                for (final language in SettingsController.languages)
                  RadioListTile<String>(
                    value: language,
                    title: Text(language),
                  ).actionId(
                    'settings_language_option_${language.toLowerCase()}',
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (picked != null) settings.language = picked;
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.restart_alt_rounded,
          color: Theme.of(context).colorScheme.error,
          size: 36,
        ),
        title: const Text('Reset app data?').testId('settings_reset_title'),
        content: const Text(
          'You will be logged out, the cart will be emptied and every '
          'setting and network condition goes back to its default.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ).actionId('settings_reset_cancel_button'),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              minimumSize: const Size(64, 44),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ).actionId('settings_reset_confirm_button'),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.services.resetAll();
      context.showSnack('App data reset', id: 'settings_snackbar');
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = context.services;
    final settings = services.settings;
    final auth = services.auth;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: Listenable.merge([settings, auth]),
        builder: (context, _) {
          final scheme = Theme.of(context).colorScheme;
          final user = auth.currentUser;
          return ListView(
            padding: Gaps.pagePadding,
            children: [
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: Gaps.md,
                    vertical: Gaps.sm,
                  ),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      (user?.name ?? 'G').substring(0, 1),
                      style: TextStyle(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  title: Text(user?.name ?? 'Guest')
                      .testId('settings_account_name'),
                  subtitle: Text(user?.email ?? 'Not signed in'),
                  trailing: user == null
                      ? FilledButton.tonal(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(64, 40),
                          ),
                          onPressed: () =>
                              Navigator.of(context).pushNamed(AppRoutes.login),
                          child: const Text('Sign in'),
                        ).actionId('settings_sign_in_button')
                      : const Icon(Icons.verified_rounded),
                ),
              ),
              const _Header('Appearance'),
              Card(
                child: Padding(
                  padding: Gaps.pagePadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: [
                          for (final (mode, label, icon) in [
                            (
                              ThemeMode.light,
                              'Light',
                              Icons.light_mode_rounded,
                            ),
                            (ThemeMode.dark, 'Dark', Icons.dark_mode_rounded),
                            (
                              ThemeMode.system,
                              'System',
                              Icons.brightness_auto_rounded,
                            ),
                          ])
                            ButtonSegment(
                              value: mode,
                              icon: Icon(icon),
                              label: Text(label)
                                  .testId('settings_theme_${mode.name}'),
                            ),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (value) =>
                            settings.themeMode = value.first,
                      ),
                      ValueReadout(
                        id: 'settings_theme_value',
                        label: 'Theme',
                        value: settings.themeMode.name,
                      ),
                    ],
                  ),
                ),
              ),
              const _Header('Notifications & security'),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_rounded),
                      title: const Text('Push notifications'),
                      subtitle: const Text('Order updates and alerts'),
                      value: settings.pushNotifications,
                      onChanged: (v) => settings.pushNotifications = v,
                    ).actionId('settings_push_switch'),
                    const Divider(indent: 16, endIndent: 16),
                    SwitchListTile(
                      secondary: const Icon(Icons.mail_rounded),
                      title: const Text('Email digest'),
                      subtitle: Text(
                        settings.pushNotifications
                            ? 'Weekly summary'
                            : 'Requires push notifications',
                      ),
                      value:
                          settings.pushNotifications &&
                          settings.emailNotifications,
                      onChanged: settings.pushNotifications
                          ? (v) => settings.emailNotifications = v
                          : null,
                    ).actionId('settings_email_switch'),
                    const Divider(indent: 16, endIndent: 16),
                    SwitchListTile(
                      secondary: const Icon(Icons.fingerprint_rounded),
                      title: const Text('Biometric login'),
                      value: settings.biometricLogin,
                      onChanged: (v) => settings.biometricLogin = v,
                    ).actionId('settings_biometric_switch'),
                  ],
                ),
              ),
              const _Header('General'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.translate_rounded),
                      title: const Text('Language'),
                      subtitle: Text(settings.language)
                          .testId('settings_language_value'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _pickLanguage(context, settings),
                    ).actionId('settings_language_tile'),
                    const Divider(indent: 16, endIndent: 16),
                    ListTile(
                      leading: const Icon(Icons.description_rounded),
                      title: const Text('Open source licenses'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showLicensePage(
                        context: context,
                        applicationName: 'Automate The Internet',
                        applicationVersion: version,
                      ),
                    ).actionId('settings_licenses_tile'),
                    const Divider(indent: 16, endIndent: 16),
                    ListTile(
                      leading: const Icon(Icons.info_rounded),
                      title: const Text('Version'),
                      trailing: const Text(version)
                          .testId('settings_app_version'),
                    ),
                  ],
                ),
              ),
              const _Header('Danger zone'),
              Card(
                child: ListTile(
                  leading: Icon(Icons.restart_alt_rounded, color: scheme.error),
                  title: Text(
                    'Reset app data',
                    style: TextStyle(color: scheme.error),
                  ),
                  subtitle: const Text('Log out and restore defaults'),
                  onTap: () => _confirmReset(context),
                ).actionId('settings_reset_button'),
              ),
              const SizedBox(height: Gaps.lg),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gaps.xs, Gaps.lg, 0, Gaps.sm),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
