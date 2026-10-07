import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/network/api_models.dart';
import '../../data/network/mock_backend.dart';

enum OtpPurpose { login, reset }

class OtpArgs {
  const OtpArgs({required this.email, required this.purpose});

  final String email;
  final OtpPurpose purpose;
}

/// Six single-digit boxes with auto-advance focus and a resend countdown.
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.args});

  static const length = 6;
  static const resendSeconds = 30;

  final OtpArgs args;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _controllers = List.generate(
    OtpScreen.length,
    (_) => TextEditingController(),
  );
  final _focusNodes = List.generate(OtpScreen.length, (_) => FocusNode());

  Timer? _timer;
  int _secondsLeft = OtpScreen.resendSeconds;
  bool _isLoading = false;
  String? _error;

  String get _code => _controllers.map((c) => c.text).join();

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = OtpScreen.resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) timer.cancel();
      setState(() => _secondsLeft--);
    });
  }

  void _onDigitChanged(int index, String value) {
    if (value.length > 2) {
      // Pasting / sendKeys of the full code into any box fills all of them.
      final digits = value.split('');
      for (var i = 0; i < OtpScreen.length; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      _focusNodes[digits.length.clamp(0, OtpScreen.length - 1)].requestFocus();
    } else if (value.length == 2) {
      // Typing over a filled box keeps only the newest digit.
      _controllers[index].text = value.substring(1);
      if (index < OtpScreen.length - 1) _focusNodes[index + 1].requestFocus();
    } else if (value.isNotEmpty && index < OtpScreen.length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    setState(() => _error = null);
    if (_code.length == OtpScreen.length) FocusScope.of(context).unfocus();
  }

  Future<void> _verify() async {
    if (_code.length != OtpScreen.length) {
      setState(() => _error = 'Enter the 6-digit code');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final auth = context.services.auth;
    final navigator = Navigator.of(context);
    try {
      switch (widget.args.purpose) {
        case OtpPurpose.login:
          await auth.verifyLoginOtp(widget.args.email, _code);
          navigator.pushNamedAndRemoveUntil(
            AppRoutes.profile,
            ModalRoute.withName(AppRoutes.home),
          );
        case OtpPurpose.reset:
          await auth.verifyResetOtp(widget.args.email, _code);
          navigator.pushReplacementNamed(
            AppRoutes.resetPassword,
            arguments: widget.args.email,
          );
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _resend() {
    for (final c in _controllers) {
      c.clear();
    }
    _focusNodes.first.requestFocus();
    _startCountdown();
    context.showSnack('A new code was sent', id: 'otp_resent_message');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final canResend = _secondsLeft <= 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Verification')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Gaps.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Enter verification code',
                style: textTheme.headlineSmall,
              ).testId('otp_title'),
              const SizedBox(height: Gaps.sm),
              Text(
                'We sent a 6-digit code to ${widget.args.email}. '
                'Hint: ${MockBackend.otpCode}',
              ).testId('otp_description'),
              const SizedBox(height: Gaps.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < OtpScreen.length; i++)
                    SizedBox(
                      width: 48,
                      child: TextField(
                        controller: _controllers[i],
                        focusNode: _focusNodes[i],
                        autofocus: i == 0,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        style: textTheme.headlineSmall,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          counterText: '',
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                        onChanged: (value) => _onDigitChanged(i, value),
                      ).testId('otp_digit_${i + 1}'),
                    ),
                ],
              ),
              const SizedBox(height: Gaps.md),
              if (_error != null) ...[
                StatusMessage(
                  id: 'otp_error_message',
                  message: _error!,
                  type: MessageType.error,
                ),
                const SizedBox(height: Gaps.md),
              ],
              LoadingButton(
                id: 'otp_verify_button',
                label: 'Verify',
                isLoading: _isLoading,
                onPressed: _verify,
              ),
              const SizedBox(height: Gaps.md),
              Center(
                child: canResend
                    ? TextButton(
                        onPressed: _resend,
                        child: const Text('Resend code'),
                      ).actionId('otp_resend_button')
                    : Text('Resend code in ${_secondsLeft}s')
                          .testId('otp_resend_timer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
