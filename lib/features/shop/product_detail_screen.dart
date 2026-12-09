import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/models.dart';
import 'widgets/shop_widgets.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final cart = context.services.cart;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        actions: const [CartActionButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Gaps.lg),
        children: [
          Center(
            child: ProductThumbnail(category: product.category, size: 160),
          ),
          const SizedBox(height: Gaps.lg),
          Text(
            product.name,
            style: textTheme.headlineSmall,
          ).testId('product_detail_name'),
          const SizedBox(height: Gaps.sm),
          Text(
            formatMoney(product.price),
            style: textTheme.headlineMedium,
          ).testId('product_detail_price'),
          const SizedBox(height: Gaps.sm),
          Text(
            product.inStock ? '${product.stock} in stock' : 'Out of stock',
            style: TextStyle(
              color: product.inStock
                  ? context.palette.success
                  : Theme.of(context).colorScheme.error,
            ),
          ).testId('product_detail_stock'),
          const SizedBox(height: Gaps.md),
          Text(
            product.description,
            style: textTheme.bodyLarge,
          ).testId('product_detail_description'),
          const SizedBox(height: Gaps.lg),
          ListenableBuilder(
            listenable: cart,
            builder: (context, _) => ValueReadout(
              id: 'product_detail_in_cart',
              label: 'In your cart',
              value: '${cart.quantityOf(product)}',
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: Gaps.pagePadding,
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.cart),
                  child: const Text('View cart'),
                ).actionId('product_detail_view_cart_button'),
              ),
              const SizedBox(width: Gaps.md),
              Expanded(
                child: FilledButton(
                  onPressed: product.inStock
                      ? () {
                          final added = cart.add(product);
                          context.showSnack(
                            added ? 'Added to cart' : 'No more stock available',
                            id: 'product_detail_snackbar',
                          );
                        }
                      : null,
                  child: const Text('Add to cart'),
                ).actionId('product_detail_add_button'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
