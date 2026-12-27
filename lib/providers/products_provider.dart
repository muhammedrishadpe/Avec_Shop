import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../data/seed_products.dart';
import '../models/http_exception.dart';
import 'product.dart';

class ProductsProvider with ChangeNotifier {
  /// [baseUrl] is a Firebase Realtime Database URL. When it is null the
  /// provider works in memory with sample products (demo mode).
  ProductsProvider({String? baseUrl, http.Client? client})
      : _baseUrl = baseUrl,
        _client = client ?? http.Client() {
    if (isDemo) _items = seedProducts();
  }

  final String? _baseUrl;
  final http.Client _client;
  List<Product> _items = [];

  bool get isDemo => _baseUrl == null;

  List<Product> get items => List.unmodifiable(_items);

  List<Product> get favoriteItems =>
      _items.where((product) => product.isFavorite).toList();

  /// Returns null if the product no longer exists (for example after it was
  /// deleted while its detail page was still open).
  Product? findById(String id) {
    for (final product in _items) {
      if (product.id == id) return product;
    }
    return null;
  }

  Uri _url(String path) => Uri.parse('$_baseUrl/$path.json');

  Future<void> fetchAndSetProducts() async {
    if (isDemo) return;

    final response = await _client.get(_url('productsprovider'));
    if (response.statusCode >= 400) {
      throw HttpException(
          'Could not load products (status ${response.statusCode}).');
    }

    // An empty database returns the literal `null`.
    final decoded = json.decode(response.body);
    if (decoded is! Map<String, dynamic>) {
      _items = [];
      notifyListeners();
      return;
    }

    _items = decoded.entries
        .where((entry) => entry.value is Map<String, dynamic>)
        .map((entry) => Product.fromJson(
            entry.key, entry.value as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }

  Future<void> addProduct(Product product) async {
    var id = 'p${DateTime.now().microsecondsSinceEpoch}';

    if (!isDemo) {
      final response = await _client.post(
        _url('productsprovider'),
        body: json.encode(product.toJson()),
      );
      if (response.statusCode >= 400) {
        throw HttpException(
            'Could not save the product (status ${response.statusCode}).');
      }
      id = json.decode(response.body)['name'] as String;
    }

    _items.insert(0, product.copyWith(id: id));
    notifyListeners();
  }

  Future<void> updateProduct(String id, Product updated) async {
    final index = _items.indexWhere((product) => product.id == id);
    if (index < 0) {
      throw const HttpException('This product no longer exists.');
    }

    // Keep the favourite flag; the edit form doesn't change it.
    final merged = updated.copyWith(isFavorite: _items[index].isFavorite);

    if (!isDemo) {
      final response = await _client.patch(
        _url('productsprovider/$id'),
        body: json.encode({
          'title': merged.title,
          'description': merged.description,
          'imageUrl': merged.imageUrl,
          'price': merged.price,
        }),
      );
      if (response.statusCode >= 400) {
        throw HttpException(
            'Could not update the product (status ${response.statusCode}).');
      }
    }

    _items[index] = merged;
    notifyListeners();
  }

  /// Removes the product right away and puts it back if the server refuses.
  Future<void> deleteProduct(String id) async {
    final index = _items.indexWhere((product) => product.id == id);
    if (index < 0) return;

    final removed = _items.removeAt(index);
    notifyListeners();

    if (isDemo) return;

    try {
      final response = await _client.delete(_url('productsprovider/$id'));
      if (response.statusCode >= 400) {
        throw HttpException(
            'Could not delete the product (status ${response.statusCode}).');
      }
    } catch (_) {
      _items.insert(index, removed);
      notifyListeners();
      rethrow;
    }
  }

  /// Flips the favourite flag straight away and rolls it back if saving fails.
  Future<void> toggleFavorite(Product product) async {
    final newValue = !product.isFavorite;
    product.setFavorite(newValue);
    notifyListeners(); // so the favourites filter updates too

    if (isDemo) return;

    try {
      final response = await _client.patch(
        _url('productsprovider/${product.id}'),
        body: json.encode({'isFavorite': newValue}),
      );
      if (response.statusCode >= 400) {
        throw HttpException(
            'Could not save favourite (status ${response.statusCode}).');
      }
    } catch (_) {
      product.setFavorite(!newValue);
      notifyListeners();
      rethrow;
    }
  }
}
