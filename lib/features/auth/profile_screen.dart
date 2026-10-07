import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?').testId('logout_dialog_title'),
        content: const Text('You will need to log in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ).actionId('logout_cancel_button'),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Log out'),
          ).actionId('logout_confirm_button'),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.services.auth.logout();
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.services.auth;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListenableBuilder(
        listenable: auth,
        builder: (context, _) {
          final user = auth.currentUser;
          if (user == null) {
            return Center(
              child: const Text('You are not logged in')
                  .testId('profile_logged_out_message'),
            );
          }
          final textTheme = Theme.of(context).textTheme;
          return ListView(
            padding: const EdgeInsets.all(Gaps.lg),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 40,
                  child: Text(user.initials, style: textTheme.headlineSmall),
                ),
              ),
              const SizedBox(height: Gaps.md),
              Center(
                child: Text(
                  'Welcome, ${user.name}!',
                  style: textTheme.headlineSmall,
                ).testId('profile_welcome_message'),
              ),
              const SizedBox(height: Gaps.lg),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('Email'),
                      subtitle: Text(user.email),
                    ).actionId('profile_email'),
                    ListTile(
                      leading: const Icon(Icons.badge_outlined),
                      title: const Text('Role'),
                      subtitle: Text(user.role),
                    ).actionId('profile_role'),
                  ],
                ),
              ),
              const SizedBox(height: Gaps.lg),
              OutlinedButton.icon(
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
              ).actionId('profile_logout_button'),
            ],
          );
        },
      ),
    );
  }
}
