import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/network/api_models.dart';
import '../../data/network/mock_backend.dart';
import '../../data/repositories/auth_repository.dart';
import 'otp_screen.dart';
import 'widgets/password_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberMe = false;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final result = await context.services.auth.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;
      switch (result) {
        case LoginSuccess():
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.profile,
            ModalRoute.withName(AppRoutes.home),
          );
        case LoginNeedsOtp(:final email):
          Navigator.of(context).pushNamed(
            AppRoutes.otp,
            arguments: OtpArgs(email: email, purpose: OtpPurpose.login),
          );
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openSignup() async {
    final email = await Navigator.of(context)
        .pushNamed<String>(AppRoutes.signup);
    if (email != null && mounted) {
      _emailController.text = email;
      _passwordController.clear();
      context.showSnack('Account created. Please log in.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Gaps.lg),
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Welcome back',
                    style: textTheme.headlineMedium,
                  ).testId('login_title'),
                  const SizedBox(height: Gaps.xs),
                  Text('Sign in to continue', style: textTheme.bodyLarge),
                  const SizedBox(height: Gaps.lg),
                  if (_error != null) ...[
                    StatusMessage(
                      id: 'login_error_message',
                      message: _error!,
                      type: MessageType.error,
                    ),
                    const SizedBox(height: Gaps.md),
                  ],
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    validator: Validators.email,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      hintText: 'you@example.com',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ).testId('login_email_input'),
                  const SizedBox(height: Gaps.md),
                  PasswordField(
                    id: 'login_password_input',
                    controller: _passwordController,
                    validator: (v) => Validators.required(v, field: 'Password'),
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: Gaps.sm),
                  Row(
                    children: [
                      Expanded(
                        child: CheckboxListTile(
                          value: _rememberMe,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text('Remember me'),
                          onChanged: (v) =>
                              setState(() => _rememberMe = v ?? false),
                        ).actionId('login_remember_checkbox'),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.forgotPassword),
                        child: const Text('Forgot password?'),
                      ).actionId('login_forgot_password_link'),
                    ],
                  ),
                  const SizedBox(height: Gaps.md),
                  LoadingButton(
                    id: 'login_submit_button',
                    label: 'Log in',
                    isLoading: _isLoading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: Gaps.md),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text("Don't have an account?"),
                      TextButton(
                        onPressed: _openSignup,
                        child: const Text('Sign up'),
                      ).actionId('login_signup_link'),
                    ],
                  ),
                  const SizedBox(height: Gaps.lg),
                  const _TestAccounts(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TestAccounts extends StatelessWidget {
  const _TestAccounts();

  static const _accounts = [
    ('tester@automation.com', 'Logs in successfully'),
    ('locked@automation.com', 'Account locked error (423)'),
    ('slow@automation.com', 'Logs in after +5 s (long wait)'),
    ('mfa@automation.com', 'Requires OTP ${MockBackend.otpCode}'),
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: const Icon(Icons.science_outlined),
        title: const Text('Test accounts'),
        subtitle: const Text(
          'Password for all: ${MockBackend.defaultPassword}',
        ),
        children: [
          for (final (email, behaviour) in _accounts)
            ListTile(
              dense: true,
              title: Text(email),
              subtitle: Text(behaviour),
            ),
        ],
      ),
    ).testId('login_test_accounts');
  }
}
