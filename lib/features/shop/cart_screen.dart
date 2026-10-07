import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import 'widgets/shop_widgets.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _checkout(BuildContext context) async {
    final services = context.services;
    if (!services.auth.isLoggedIn) {
      final choice = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Log in to checkout?')
              .testId('cart_login_dialog_title'),
          content: const Text(
            'Log in to use your saved details, or continue as a guest.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop('guest'),
              child: const Text('Continue as guest'),
            ).actionId('cart_login_dialog_guest_button'),
            FilledButton(
              onPressed: () => Navigator.of(context).pop('login'),
              child: const Text('Log in'),
            ).actionId('cart_login_dialog_login_button'),
          ],
        ),
      );
      if (!context.mounted || choice == null) return;
      if (choice == 'login') {
        Navigator.of(context).pushNamed(AppRoutes.login);
        return;
      }
    }
    Navigator.of(context).pushNamed(AppRoutes.shipping);
  }

  Future<void> _confirmRemove(BuildContext context, Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove item?'),
        content: Text('Remove ${product.name} from your cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ).actionId('cart_remove_cancel_button'),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ).actionId('cart_remove_confirm_button'),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.services.cart.remove(product);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.services.cart;
    return Scaffold(
      appBar: AppBar(title: const Text('Your cart')),
      body: ListenableBuilder(
        listenable: cart,
        builder: (context, _) {
          if (cart.isEmpty) return const _EmptyCart();
          return ListView(
            padding: Gaps.pagePadding,
            children: [
              for (final item in cart.items) ...[
                _CartItemTile(
                  item: item,
                  onRemove: () => _confirmRemove(context, item.product),
                ),
                const SizedBox(height: Gaps.sm),
              ],
              const SizedBox(height: Gaps.md),
              const Card(
                child: Padding(
                  padding: Gaps.pagePadding,
                  child: OrderSummary(idPrefix: 'cart', includeShipping: false),
                ),
              ),
            ],
          ).testId('cart_item_list');
        },
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: cart,
        builder: (context, _) => cart.isEmpty
            ? const SizedBox.shrink()
            : SafeArea(
                child: Padding(
                  padding: Gaps.pagePadding,
                  child: FilledButton(
                    onPressed: () => _checkout(context),
                    child: Text('Checkout (${cart.itemCount} items)'),
                  ).actionId('cart_checkout_button'),
                ),
              ),
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item, required this.onRemove});

  final CartItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final cart = context.services.cart;
    final product = item.product;
    final id = 'cart_item_${product.id}';
    final atStockLimit = item.quantity >= product.stock;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ProductThumbnail(category: product.category, size: 48),
            const SizedBox(width: Gaps.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name).testId('${id}_name'),
                  Text(
                    formatMoney(item.total),
                    style: Theme.of(context).textTheme.titleSmall,
                  ).testId('${id}_total'),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Decrease quantity',
              onPressed: () => cart.decrement(product),
              icon: const Icon(Icons.remove_circle_outline),
            ).actionId('${id}_decrement'),
            Text('${item.quantity}').testId('${id}_quantity'),
            IconButton(
              tooltip: 'Increase quantity',
              onPressed: atStockLimit ? null : () => cart.add(product),
              icon: const Icon(Icons.add_circle_outline),
            ).actionId('${id}_increment'),
            IconButton(
              tooltip: 'Remove',
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline),
            ).actionId('${id}_remove'),
          ],
        ),
      ),
    ).testId(id);
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Gaps.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.remove_shopping_cart_outlined, size: 72),
            const SizedBox(height: Gaps.md),
            const Text('Your cart is empty').testId('cart_empty_message'),
            const SizedBox(height: Gaps.md),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context)
                      .popUntil(ModalRoute.withName(AppRoutes.shop)),
              child: const Text('Continue shopping'),
            ).actionId('cart_continue_shopping_button'),
          ],
        ),
      ),
    );
  }
}
