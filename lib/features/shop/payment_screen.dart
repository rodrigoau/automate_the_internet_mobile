import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/models.dart';
import '../../data/network/api_models.dart';
import '../../data/repositories/shop_repository.dart';
import 'order_result_screen.dart';
import 'widgets/shop_widgets.dart';

/// Test cards understood by the mock payment gateway.
const testCards = [
  ('4242 4242 4242 4242', 'Approved'),
  ('4000 0027 6000 3184', 'Requires 3-D Secure (OTP 123456)'),
  ('4000 0000 0000 0002', 'Declined'),
  ('4000 0000 0000 9995', 'Insufficient funds'),
  ('4000 0000 0000 0119', 'Processing error (500)'),
];

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _holderController = TextEditingController();
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  bool _saveCard = false;
  bool _isProcessing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _numberController.addListener(() => setState(() {}));
    _holderController.addListener(() => setState(() {}));
    _expiryController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _holderController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    final services = context.services;
    final navigator = Navigator.of(context);
    final total = services.cart.total;
    setState(() => _isProcessing = true);
    try {
      final result = await services.shop.pay(
        amount: total,
        cardNumber: _numberController.text,
        expiry: _expiryController.text,
        cvv: _cvvController.text,
        holder: _holderController.text.trim(),
      );
      final Order? order = switch (result) {
        PaymentApproved(:final order) => order,
        PaymentNeedsAuthentication(:final paymentId) =>
          await navigator.pushNamed<Order>(
            AppRoutes.threeDs,
            arguments: paymentId,
          ),
      };
      if (order == null) {
        if (mounted) setState(() => _error = 'Authentication was cancelled');
        return;
      }
      services.cart.clear();
      navigator.pushNamedAndRemoveUntil(
        AppRoutes.orderResult,
        ModalRoute.withName(AppRoutes.shop),
        arguments: OrderOutcome.success(order),
      );
    } on ApiException catch (e) {
      if (e.statusCode == 402) {
        // Card declined: dedicated failure screen, user can come back.
        navigator.pushNamed(
          AppRoutes.orderResult,
          arguments: OrderOutcome.failure(e.message),
        );
      } else if (mounted) {
        setState(() => _error = e.message);
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _fillTestCard(String number) {
    _numberController.text = number;
    if (_holderController.text.isEmpty) _holderController.text = 'Test User';
    if (_expiryController.text.isEmpty) _expiryController.text = '12/30';
    if (_cvvController.text.isEmpty) _cvvController.text = '123';
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.services.cart;
    return PopScope(
      // Block back navigation while the payment is being processed.
      canPop: !_isProcessing,
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(title: const Text('Payment')),
            body: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: Gaps.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const CheckoutProgress(step: 1),
                    const SizedBox(height: Gaps.md),
                    _CardPreview(
                      number: _numberController.text,
                      holder: _holderController.text,
                      expiry: _expiryController.text,
                    ),
                    const SizedBox(height: Gaps.md),
                    if (_error != null) ...[
                      StatusMessage(
                        id: 'payment_error_message',
                        message: _error!,
                        type: MessageType.error,
                      ),
                      const SizedBox(height: Gaps.md),
                    ],
                    _cardForm(),
                    const SizedBox(height: Gaps.md),
                    _TestCardsPanel(onSelected: _fillTestCard),
                    const SizedBox(height: Gaps.md),
                    SectionCard(
                      title: 'Order summary',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (cart.shippingAddress != null)
                            Text('Ship to: ${cart.shippingAddress!.singleLine}')
                                .testId('payment_shipping_address'),
                          const SizedBox(height: Gaps.sm),
                          const OrderSummary(idPrefix: 'payment'),
                        ],
                      ),
                    ),
                    const SizedBox(height: Gaps.lg),
                    LoadingButton(
                      id: 'payment_pay_button',
                      label: 'Pay ${formatMoney(cart.total)}',
                      icon: Icons.lock,
                      isLoading: _isProcessing,
                      onPressed: cart.isEmpty ? null : _pay,
                    ),
                    const SizedBox(height: Gaps.lg),
                  ],
                ),
              ),
            ),
          ),
          if (_isProcessing) const _ProcessingOverlay(),
        ],
      ),
    );
  }

  Widget _cardForm() {
    return SectionCard(
      title: 'Card details',
      child: Column(
        children: [
          TextFormField(
            controller: _holderController,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            validator: (v) => Validators.required(v, field: 'Cardholder name'),
            decoration: const InputDecoration(labelText: 'Cardholder name'),
          ).testId('payment_card_holder_input'),
          const SizedBox(height: Gaps.md),
          TextFormField(
            controller: _numberController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: [CardNumberInputFormatter()],
            validator: Validators.cardNumber,
            decoration: InputDecoration(
              labelText: 'Card number',
              hintText: '4242 4242 4242 4242',
              prefixIcon: const Icon(Icons.credit_card),
              suffixText: CardBrand.detect(_numberController.text).label,
            ),
          ).testId('payment_card_number_input'),
          const SizedBox(height: Gaps.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _expiryController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [ExpiryDateInputFormatter()],
                  validator: Validators.expiry,
                  decoration: const InputDecoration(
                    labelText: 'Expiry',
                    hintText: 'MM/YY',
                  ),
                ).testId('payment_expiry_input'),
              ),
              const SizedBox(width: Gaps.md),
              Expanded(
                child: TextFormField(
                  controller: _cvvController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  validator: Validators.cvv,
                  decoration: const InputDecoration(labelText: 'CVV'),
                ).testId('payment_cvv_input'),
              ),
            ],
          ),
          CheckboxListTile(
            value: _saveCard,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Save card for future purchases'),
            onChanged: (v) => setState(() => _saveCard = v ?? false),
          ).actionId('payment_save_card_checkbox'),
        ],
      ),
    );
  }
}

class _CardPreview extends StatelessWidget {
  const _CardPreview({
    required this.number,
    required this.holder,
    required this.expiry,
  });

  final String number;
  final String holder;
  final String expiry;

  @override
  Widget build(BuildContext context) {
    final digits = number.replaceAll(' ', '');
    final masked = digits.length >= 4
        ? '•••• •••• •••• ${digits.substring(digits.length - 4)}'
        : '•••• •••• •••• ••••';
    const textStyle = TextStyle(color: Colors.white);
    // The card preview takes the detected brand's colors.
    final colors = switch (CardBrand.detect(number)) {
      CardBrand.visa => AppColors.brandGradient,
      CardBrand.mastercard => const [AppColors.coralAccent, AppColors.amber],
      CardBrand.amex => const [AppColors.tealAccent, AppColors.sky],
      CardBrand.unknown => const [AppColors.slate, Color(0xFF64748B)],
    };
    return AspectRatio(
      aspectRatio: 1.75,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.first.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.contactless, color: Colors.white),
                const Spacer(),
                Text(
                  CardBrand.detect(number).label,
                  style: textStyle.copyWith(fontWeight: FontWeight.bold),
                ).testId('payment_card_brand'),
              ],
            ),
            const Spacer(),
            Text(
              masked,
              style: textStyle.copyWith(fontSize: 22, letterSpacing: 2),
            ).testId('payment_card_preview_number'),
            const SizedBox(height: Gaps.md),
            Row(
              children: [
                Expanded(
                  child: Text(
                    holder.isEmpty ? 'CARDHOLDER' : holder.toUpperCase(),
                    style: textStyle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(expiry.isEmpty ? 'MM/YY' : expiry, style: textStyle),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TestCardsPanel extends StatelessWidget {
  const _TestCardsPanel({required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: const Icon(Icons.science_outlined),
        title: const Text('Test cards'),
        subtitle: const Text('Any future expiry and any CVV. Tap to fill.'),
        children: [
          for (final (number, outcome) in testCards)
            ListTile(
              dense: true,
              title: Text(number),
              subtitle: Text(outcome),
              onTap: () => onSelected(number),
            ).actionId('payment_test_card_${number.replaceAll(' ', '')}'),
        ],
      ),
    ).testId('payment_test_cards');
  }
}

class _ProcessingOverlay extends StatelessWidget {
  const _ProcessingOverlay();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.brandDeep.withValues(alpha: 0.55),
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(Gaps.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: Gaps.md),
                  const Text('Processing payment...')
                      .testId('payment_processing_text'),
                ],
              ),
            ),
          ),
        ),
      ).testId('payment_processing_overlay'),
    );
  }
}
