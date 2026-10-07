import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/network/api_models.dart';
import 'widgets/password_field.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.email});

  final String email;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await context.services.auth.resetPassword(
        widget.email,
        _passwordController.text,
      );
      navigator.popUntil(ModalRoute.withName(AppRoutes.login));
      messenger.showSnackBar(
        SnackBar(
          content: const Text(
            'Password updated. Log in with your new password.',
          ).testId('reset_success_message'),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Gaps.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Choose a new password for ${widget.email}')
                    .testId('reset_description'),
                const SizedBox(height: Gaps.lg),
                if (_error != null) ...[
                  StatusMessage(
                    id: 'reset_error_message',
                    message: _error!,
                    type: MessageType.error,
                  ),
                  const SizedBox(height: Gaps.md),
                ],
                PasswordField(
                  id: 'reset_password_input',
                  label: 'New password',
                  controller: _passwordController,
                  textInputAction: TextInputAction.next,
                  validator: Validators.password,
                ),
                const SizedBox(height: Gaps.md),
                PasswordField(
                  id: 'reset_confirm_password_input',
                  label: 'Confirm new password',
                  controller: _confirmController,
                  validator: Validators.match(() => _passwordController.text),
                ),
                const SizedBox(height: Gaps.lg),
                LoadingButton(
                  id: 'reset_submit_button',
                  label: 'Update password',
                  isLoading: _isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
