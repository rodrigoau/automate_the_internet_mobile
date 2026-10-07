class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.active,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int,
    name: json['name'] as String,
    email: json['email'] as String,
    role: json['role'] as String,
    active: json['active'] as bool,
  );

  final int id;
  final String name;
  final String email;
  final String role;
  final bool active;

  String get initials => name
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'active': active,
  };
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    required this.stock,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as int,
    name: json['name'] as String,
    description: json['description'] as String,
    category: json['category'] as String,
    price: (json['price'] as num).toDouble(),
    rating: (json['rating'] as num).toDouble(),
    stock: json['stock'] as int,
  );

  final int id;
  final String name;
  final String description;
  final String category;
  final double price;
  final double rating;
  final int stock;

  bool get inStock => stock > 0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'category': category,
    'price': price,
    'rating': rating,
    'stock': stock,
  };
}

class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get total => product.price * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);
}

enum ShippingMethod {
  standard('Standard', '5-7 business days', 4.99),
  express('Express', '2-3 business days', 12.99),
  overnight('Overnight', 'Next business day', 24.99);

  const ShippingMethod(this.label, this.eta, this.cost);

  final String label;
  final String eta;
  final double cost;
}

class ShippingAddress {
  const ShippingAddress({
    required this.fullName,
    required this.street,
    required this.city,
    required this.zipCode,
    required this.country,
    required this.phone,
  });

  final String fullName;
  final String street;
  final String city;
  final String zipCode;
  final String country;
  final String phone;

  String get singleLine => '$street, $city $zipCode, $country';
}

class Order {
  const Order({
    required this.id,
    required this.total,
    required this.cardLast4,
    required this.status,
  });

  final String id;
  final double total;
  final String cardLast4;
  final String status;
}
