import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/models.dart';
import '../../data/network/api_models.dart';
import 'widgets/shop_widgets.dart';

enum ProductSort {
  featured('Featured'),
  priceAsc('Price: low to high'),
  priceDesc('Price: high to low'),
  name('Name (A-Z)');

  const ProductSort(this.label);

  final String label;
}

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Product>? _products;
  String? _error;
  String _category = 'all';
  ProductSort _sort = ProductSort.featured;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _products = null;
      _error = null;
    });
    try {
      final products = await context.services.shop.fetchProducts();
      if (mounted) setState(() => _products = products);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  List<Product> get _visibleProducts {
    final filtered = _products!
        .where((p) => _category == 'all' || p.category == _category)
        .toList();
    switch (_sort) {
      case ProductSort.featured:
        break;
      case ProductSort.priceAsc:
        filtered.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceDesc:
        filtered.sort((a, b) => b.price.compareTo(a.price));
      case ProductSort.name:
        filtered.sort((a, b) => a.name.compareTo(b.name));
    }
    return filtered;
  }

  void _addToCart(Product product) {
    final added = context.services.cart.add(product);
    context.showSnack(
      added
          ? 'Added ${product.name} to cart'
          : 'Only ${product.stock} units of ${product.name} available',
      id: 'shop_snackbar_message',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          PopupMenuButton<ProductSort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (value) => setState(() => _sort = value),
            itemBuilder: (context) => [
              for (final sort in ProductSort.values)
                PopupMenuItem(
                  value: sort,
                  child: Text(sort.label).testId('shop_sort_${sort.name}'),
                ),
            ],
          ).actionId('shop_sort_button'),
          const CartActionButton(),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_error != null) {
      return ErrorView(idPrefix: 'shop', message: _error!, onRetry: _load);
    }
    if (_products == null) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading products'),
      ).testId('shop_products_loading');
    }
    final categories = {'all', ..._products!.map((p) => p.category)};
    final products = _visibleProducts;
    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Gaps.md),
            children: [
              for (final category in categories)
                Padding(
                  padding: const EdgeInsets.only(right: Gaps.sm),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ).actionId('shop_category_$category'),
                ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView.separated(
              padding: Gaps.pagePadding,
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(height: Gaps.sm),
              itemBuilder: (context, index) => _ProductCard(
                product: products[index],
                onAdd: () => _addToCart(products[index]),
              ),
            ).testId('shop_product_list'),
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onAdd});

  static final _compact = ButtonStyle(
    minimumSize: WidgetStateProperty.all(const Size(88, 40)),
  );

  final Product product;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context)
                .pushNamed(AppRoutes.productDetail, arguments: product),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ProductThumbnail(category: product.category),
              const SizedBox(width: Gaps.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: textTheme.titleSmall,
                    ).testId('shop_product_${product.id}_name'),
                    const SizedBox(height: Gaps.xs),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 16,
                          color: Colors.amber.shade700,
                        ),
                        Text(' ${product.rating}'),
                      ],
                    ),
                    const SizedBox(height: Gaps.xs),
                    Text(
                      formatMoney(product.price),
                      style: textTheme.titleMedium,
                    ).testId('shop_product_${product.id}_price'),
                  ],
                ),
              ),
              product.inStock
                  ? FilledButton.tonal(
                      style: _compact,
                      onPressed: onAdd,
                      child: const Text('Add'),
                    ).actionId('shop_product_${product.id}_add_button')
                  : OutlinedButton(
                      style: _compact,
                      onPressed: null,
                      child: const Text('Sold out'),
                    ).actionId('shop_product_${product.id}_add_button'),
            ],
          ),
        ),
      ),
    ).testId('shop_product_${product.id}');
  }
}
