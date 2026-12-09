import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/models.dart';
import 'widgets/shop_widgets.dart';

class OrderOutcome {
  const OrderOutcome.success(Order this.order) : errorMessage = null;

  const OrderOutcome.failure(String this.errorMessage) : order = null;

  final Order? order;
  final String? errorMessage;

  bool get isSuccess => order != null;
}

class OrderResultScreen extends StatelessWidget {
  const OrderResultScreen({super.key, required this.result});

  final OrderOutcome result;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final order = result.order;
    return Scaffold(
      appBar: AppBar(
        title: Text(result.isSuccess ? 'Order confirmed' : 'Payment failed'),
        automaticallyImplyLeading: !result.isSuccess,
      ),
      body: ListView(
        padding: const EdgeInsets.all(Gaps.lg),
        children: [
          if (result.isSuccess) ...[
            const CheckoutProgress(step: 2),
            const SizedBox(height: Gaps.xl),
          ],
          Icon(
            result.isSuccess ? Icons.check_circle : Icons.cancel,
            size: 96,
            color: result.isSuccess
                ? context.palette.success
                : Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: Gaps.md),
          Text(
            result.isSuccess ? 'Payment successful!' : 'Payment declined',
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall,
          ).testId('order_result_title'),
          const SizedBox(height: Gaps.lg),
          if (order != null)
            Card(
              child: Padding(
                padding: Gaps.pagePadding,
                child: Column(
                  children: [
                    ValueReadout(
                      id: 'order_result_order_id',
                      label: 'Order',
                      value: order.id,
                    ),
                    ValueReadout(
                      id: 'order_result_total',
                      label: 'Charged',
                      value: formatMoney(order.total),
                    ),
                    ValueReadout(
                      id: 'order_result_card',
                      label: 'Card',
                      value: '•••• ${order.cardLast4}',
                    ),
                  ],
                ),
              ),
            )
          else
            StatusMessage(
              id: 'order_result_message',
              message: result.errorMessage!,
              type: MessageType.error,
            ),
          const SizedBox(height: Gaps.xl),
          if (result.isSuccess)
            FilledButton(
              onPressed: () =>
                  Navigator.of(context)
                      .popUntil(ModalRoute.withName(AppRoutes.shop)),
              child: const Text('Continue shopping'),
            ).actionId('order_result_continue_button')
          else
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Try another card'),
            ).actionId('order_result_retry_button'),
        ],
      ),
    );
  }
}
