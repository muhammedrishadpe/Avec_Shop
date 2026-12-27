import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:avec_shop_app/main.dart';
import 'package:avec_shop_app/providers/cart.dart';
import 'package:avec_shop_app/providers/product.dart';

Product _product(String id, double price) => Product(
      id: id,
      title: 'Item $id',
      description: 'A test product',
      price: price,
      imageUrl: '',
    );

void main() {
  group('Cart', () {
    test('counts units and totals across lines', () {
      final cart = Cart()
        ..addItem(_product('a', 10))
        ..addItem(_product('a', 10))
        ..addItem(_product('b', 2.5));

      expect(cart.itemCount, 3);
      expect(cart.totalAmount, closeTo(22.5, 0.001));
    });

    test('removeSingleItem drops the line when the last unit goes', () {
      final cart = Cart()..addItem(_product('a', 10));
      cart.removeSingleItem('a');
      expect(cart.isEmpty, isTrue);
    });
  });

  group('Product.fromJson', () {
    test('accepts whole-number prices and missing fields', () {
      final product = Product.fromJson('x', {'title': 'Mug', 'price': 12});
      expect(product.price, 12.0);
      expect(product.isFavorite, isFalse);
      expect(product.imageUrl, '');
    });
  });

  testWidgets('demo shop shows products and adds one to the bag',
      (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('avec'), findsOneWidget);
    expect(find.text('Cast iron pan'), findsOneWidget);

    await tester.tap(find.byTooltip('Add to bag').first);
    await tester.pump();

    expect(find.text('1'), findsOneWidget); // badge on the bag icon

    // Let the snack bar time out so no timers are left running.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
