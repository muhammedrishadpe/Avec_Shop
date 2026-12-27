import 'package:flutter/foundation.dart';

import 'product.dart';

class CartItem {
  const CartItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.imageUrl,
    required this.quantity,
  });

  final String productId;
  final String title;
  final double price;
  final String imageUrl;
  final int quantity;

  double get total => price * quantity;

  CartItem withQuantity(int value) => CartItem(
        productId: productId,
        title: title,
        price: price,
        imageUrl: imageUrl,
        quantity: value,
      );

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'title': title,
        'price': price,
        'imageUrl': imageUrl,
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        productId: (json['productId'] ?? json['id'] ?? '') as String,
        title: (json['title'] as String?) ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        imageUrl: (json['imageUrl'] as String?) ?? '',
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      );
}

/// The shopping bag, keyed by product id.
class Cart with ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => Map.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  /// Number of units in the bag (two mugs count as two).
  int get itemCount =>
      _items.values.fold<int>(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      _items.values.fold<double>(0.0, (sum, item) => sum + item.total);

  int quantityOf(String productId) => _items[productId]?.quantity ?? 0;

  void addItem(Product product) {
    final existing = _items[product.id];
    _items[product.id] = existing != null
        ? existing.withQuantity(existing.quantity + 1)
        : CartItem(
            productId: product.id,
            title: product.title,
            price: product.price,
            imageUrl: product.imageUrl,
            quantity: 1,
          );
    notifyListeners();
  }

  /// Adds one more of something that is already in the bag.
  void increase(String productId) {
    final existing = _items[productId];
    if (existing == null) return;
    _items[productId] = existing.withQuantity(existing.quantity + 1);
    notifyListeners();
  }

  void removeSingleItem(String productId) {
    final existing = _items[productId];
    if (existing == null) return;
    if (existing.quantity > 1) {
      _items[productId] = existing.withQuantity(existing.quantity - 1);
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    if (_items.remove(productId) != null) notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
