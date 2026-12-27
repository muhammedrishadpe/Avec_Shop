import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/http_exception.dart';
import 'cart.dart';

class OrderItem {
  const OrderItem({
    required this.id,
    required this.amount,
    required this.products,
    required this.dateTime,
  });

  final String id;
  final double amount;
  final List<CartItem> products;
  final DateTime dateTime;

  int get unitCount => products.fold<int>(0, (sum, item) => sum + item.quantity);
}

class Orders with ChangeNotifier {
  Orders({String? baseUrl, http.Client? client})
      : _baseUrl = baseUrl,
        _client = client ?? http.Client();

  final String? _baseUrl;
  final http.Client _client;
  final List<OrderItem> _orders = [];

  bool get isDemo => _baseUrl == null;

  List<OrderItem> get orders => List.unmodifiable(_orders);

  Uri get _url => Uri.parse('$_baseUrl/orders.json');

  Future<void> fetchAndSetOrders() async {
    if (isDemo) return;

    final response = await _client.get(_url);
    if (response.statusCode >= 400) {
      throw HttpException(
          'Could not load orders (status ${response.statusCode}).');
    }
    final decoded = json.decode(response.body);
    _orders.clear();
    if (decoded is Map<String, dynamic>) {
      decoded.forEach((id, value) {
        if (value is! Map<String, dynamic>) return;
        final products = (value['products'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(CartItem.fromJson)
            .toList();
        _orders.add(OrderItem(
          id: id,
          amount: (value['amount'] as num?)?.toDouble() ?? 0,
          products: products,
          dateTime: DateTime.tryParse(value['dateTime'] as String? ?? '') ??
              DateTime.now(),
        ));
      });
      _orders.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    }
    notifyListeners();
  }

  Future<void> addOrder(List<CartItem> cartProducts, double total) async {
    if (cartProducts.isEmpty) return;

    final timestamp = DateTime.now();
    var id = 'o${timestamp.microsecondsSinceEpoch}';

    if (!isDemo) {
      final response = await _client.post(
        _url,
        body: json.encode({
          'amount': total,
          'dateTime': timestamp.toIso8601String(),
          'products': cartProducts.map((item) => item.toJson()).toList(),
        }),
      );
      if (response.statusCode >= 400) {
        throw HttpException(
            'Could not place the order (status ${response.statusCode}).');
      }
      id = json.decode(response.body)['name'] as String;
    }

    _orders.insert(
      0,
      OrderItem(
        id: id,
        amount: total,
        products: List.of(cartProducts),
        dateTime: timestamp,
      ),
    );
    notifyListeners();
  }
}
