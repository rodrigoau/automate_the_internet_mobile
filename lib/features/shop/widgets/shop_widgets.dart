import 'package:flutter/material.dart';

import '../../../core/automation/test_id.dart';
import '../../../core/di/app_scope.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/theme/app_theme.dart';

IconData categoryIcon(String category) => switch (category) {
  'audio' => Icons.headphones,
  'wearables' => Icons.watch,
  'computers' => Icons.keyboard,
  'cameras' => Icons.photo_camera,
  _ => Icons.shopping_bag,
};

/// Placeholder "image" for a product (no network images: works offline).
class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({super.key, required this.category, this.size = 56});

  final String category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.18),
            color.withValues(alpha: 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(size / 4),
      ),
      child: Icon(categoryIcon(category), size: size / 2, color: color),
    );
  }
}

/// Accent color per product category, from the app palette.
Color categoryColor(String category) => switch (category) {
  'audio' => AppColors.violet,
  'wearables' => AppColors.tealAccent,
  'computers' => AppColors.blue,
  'cameras' => AppColors.coralAccent,
  _ => AppColors.indigo,
};

/// App bar cart action with a live item-count badge.
class CartActionButton extends StatelessWidget {
  const CartActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.services.cart;
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) => IconButton(
        tooltip: 'Cart, ${cart.itemCount} items',
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.cart),
        icon: Badge(
          isLabelVisible: cart.itemCount > 0,
          label: Text('${cart.itemCount}'),
          child: const Icon(Icons.shopping_cart_outlined),
        ),
      ).actionId('shop_cart_button'),
    );
  }
}

/// Subtotal / tax / shipping / total block shared by cart and checkout.
class OrderSummary extends StatelessWidget {
  const OrderSummary({
    super.key,
    required this.idPrefix,
    this.includeShipping = true,
  });

  final String idPrefix;
  final bool includeShipping;

  @override
  Widget build(BuildContext context) {
    final cart = context.services.cart;
    final textTheme = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) => Column(
        children: [
          _row('Subtotal', formatMoney(cart.subtotal), '${idPrefix}_subtotal'),
          _row('Tax (8%)', formatMoney(cart.tax), '${idPrefix}_tax'),
          if (includeShipping)
            _row(
              'Shipping (${cart.shippingMethod.label})',
              formatMoney(cart.shipping),
              '${idPrefix}_shipping',
            ),
          const Divider(height: Gaps.lg),
          _row(
            'Total',
            formatMoney(
              includeShipping ? cart.total : cart.subtotal + cart.tax,
            ),
            '${idPrefix}_total',
            style: textTheme.titleMedium,
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, String id, {TextStyle? style}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gaps.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: Gaps.sm),
          Text(value, style: style).testId(id),
        ],
      ),
    );
  }
}

/// Step indicator for the checkout: Shipping -> Payment -> Done.
class CheckoutProgress extends StatelessWidget {
  const CheckoutProgress({super.key, required this.step});

  static const _steps = ['Shipping', 'Payment', 'Done'];

  final int step;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var i = 0; i < _steps.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Divider(
                color: i <= step ? scheme.primary : scheme.outlineVariant,
                thickness: 2,
              ),
            ),
          Semantics(
            selected: i == step,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: i <= step
                      ? scheme.primary
                      : scheme.surfaceContainerHigh,
                  foregroundColor: i <= step
                      ? scheme.onPrimary
                      : scheme.onSurface,
                  child: Text('${i + 1}'),
                ),
                const SizedBox(height: Gaps.xs),
                Text(_steps[i]),
              ],
            ),
          ).actionId('checkout_step_${_steps[i].toLowerCase()}'),
        ],
      ],
    );
  }
}
