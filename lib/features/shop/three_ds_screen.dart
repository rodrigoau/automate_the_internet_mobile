import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/network/api_models.dart';
import '../../data/network/mock_backend.dart';

/// Simulated bank "3-D Secure" challenge. Pops with the approved [Order]
/// or `null` when cancelled.
class ThreeDsScreen extends StatefulWidget {
  const ThreeDsScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  State<ThreeDsScreen> createState() => _ThreeDsScreenState();
}

class _ThreeDsScreenState extends State<ThreeDsScreen> {
  final _codeController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_codeController.text.length != 6) {
      setState(() => _error = 'Enter the 6-digit code');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    try {
      final order = await context.services.shop.confirmPayment(
        widget.paymentId,
        _codeController.text,
      );
      navigator.pop(order);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure authentication'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Cancel',
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ).actionId('threeds_cancel_button'),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Gaps.lg),
        children: [
          const Icon(Icons.account_balance, size: 64),
          const SizedBox(height: Gaps.md),
          Text(
            'Automation Bank',
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ).testId('threeds_bank_name'),
          const SizedBox(height: Gaps.sm),
          Text(
            'Your bank needs to confirm this purchase. Enter the code sent '
            'to your phone (hint: ${MockBackend.otpCode}).',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Gaps.sm),
          Text(
            'Payment ID: ${widget.paymentId}',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ).testId('threeds_payment_id'),
          const SizedBox(height: Gaps.lg),
          if (_error != null) ...[
            StatusMessage(
              id: 'threeds_error_message',
              message: _error!,
              type: MessageType.error,
            ),
            const SizedBox(height: Gaps.md),
          ],
          TextField(
            controller: _codeController,
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(letterSpacing: 8),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(labelText: 'Verification code'),
          ).testId('threeds_code_input'),
          const SizedBox(height: Gaps.lg),
          LoadingButton(
            id: 'threeds_submit_button',
            label: 'Confirm payment',
            isLoading: _isLoading,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
