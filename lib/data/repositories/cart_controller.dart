import 'package:flutter/foundation.dart';

import '../models/models.dart';

/// Cart and checkout draft shared by the shop flow screens.
class CartController extends ChangeNotifier {
  static const taxRate = 0.08;

  final Map<int, CartItem> _items = {};
  ShippingAddress? shippingAddress;
  ShippingMethod shippingMethod = ShippingMethod.standard;

  List<CartItem> get items => _items.values.toList();
  bool get isEmpty => _items.isEmpty;
  int get itemCount => _items.values.fold(0, (sum, i) => sum + i.quantity);

  int quantityOf(Product product) => _items[product.id]?.quantity ?? 0;

  double get subtotal => _items.values.fold(0, (sum, i) => sum + i.total);
  double get tax => subtotal * taxRate;
  double get shipping => isEmpty ? 0 : shippingMethod.cost;
  double get total => subtotal + tax + shipping;

  /// Returns false when the stock limit was reached.
  bool add(Product product) {
    final current = quantityOf(product);
    if (current >= product.stock) return false;
    _items[product.id] = CartItem(product: product, quantity: current + 1);
    notifyListeners();
    return true;
  }

  void decrement(Product product) {
    final current = quantityOf(product);
    if (current <= 1) {
      _items.remove(product.id);
    } else {
      _items[product.id] = _items[product.id]!.copyWith(quantity: current - 1);
    }
    notifyListeners();
  }

  void remove(Product product) {
    _items.remove(product.id);
    notifyListeners();
  }

  void updateShipping(ShippingAddress address, ShippingMethod method) {
    shippingAddress = address;
    shippingMethod = method;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    shippingAddress = null;
    shippingMethod = ShippingMethod.standard;
    notifyListeners();
  }
}
