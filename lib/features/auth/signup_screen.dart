import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/network/api_models.dart';
import 'widgets/password_field.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _acceptedTerms = false;
  bool _termsError = false;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formValid = _formKey.currentState!.validate();
    setState(() {
      _error = null;
      _termsError = !_acceptedTerms;
    });
    if (!formValid || !_acceptedTerms) return;

    setState(() => _isLoading = true);
    final email = _emailController.text.trim();
    try {
      await context.services.auth.signUp(
        name: _nameController.text.trim(),
        email: email,
        password: _passwordController.text,
      );
      if (!mounted) return;
      await _showSuccessDialog();
      if (mounted) Navigator.of(context).pop(email);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showSuccessDialog() {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.check_circle_rounded,
          color: context.palette.success,
          size: 56,
        ),
        title: const Text('Account created').testId('signup_success_title'),
        content: const Text('Your account is ready. You can now log in.'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Go to login'),
          ).actionId('signup_success_continue_button'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Gaps.lg),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Join us',
                  style: textTheme.headlineMedium,
                ).testId('signup_title'),
                const SizedBox(height: Gaps.lg),
                if (_error != null) ...[
                  StatusMessage(
                    id: 'signup_error_message',
                    message: _error!,
                    type: MessageType.error,
                  ),
                  const SizedBox(height: Gaps.md),
                ],
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.required(v, field: 'Full name'),
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ).testId('signup_name_input'),
                const SizedBox(height: Gaps.md),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: Validators.email,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    helperText: 'tester@automation.com is already taken',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ).testId('signup_email_input'),
                const SizedBox(height: Gaps.md),
                PasswordField(
                  id: 'signup_password_input',
                  controller: _passwordController,
                  textInputAction: TextInputAction.next,
                  validator: Validators.password,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: Gaps.sm),
                _PasswordRulesChecklist(password: _passwordController.text),
                const SizedBox(height: Gaps.md),
                PasswordField(
                  id: 'signup_confirm_password_input',
                  label: 'Confirm password',
                  controller: _confirmController,
                  validator: Validators.match(() => _passwordController.text),
                ),
                const SizedBox(height: Gaps.sm),
                CheckboxListTile(
                  value: _acceptedTerms,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('I accept the Terms and Privacy Policy'),
                  subtitle: _termsError
                      ? Text(
                          'You must accept the terms',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        )
                      : null,
                  onChanged: (v) => setState(() {
                    _acceptedTerms = v ?? false;
                    if (_acceptedTerms) _termsError = false;
                  }),
                ).actionId('signup_terms_checkbox'),
                const SizedBox(height: Gaps.md),
                LoadingButton(
                  id: 'signup_submit_button',
                  label: 'Create account',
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

/// Live checklist; each row exposes `checked` so tests can assert the rules.
class _PasswordRulesChecklist extends StatelessWidget {
  const _PasswordRulesChecklist({required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final rule in PasswordRules.values)
          Semantics(
            checked: rule.isMetBy(password),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Icon(
                    rule.isMetBy(password)
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 18,
                    color: rule.isMetBy(password)
                        ? context.palette.success
                        : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: Gaps.sm),
                  Flexible(child: Text('Contains ${rule.label}')),
                ],
              ),
            ),
          ).actionId('signup_rule_${rule.name}'),
      ],
    );
  }
}
