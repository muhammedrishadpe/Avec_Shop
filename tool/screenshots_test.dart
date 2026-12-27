// Renders the main screens of the app to PNG files in docs/screenshots.
//
//   flutter test --update-goldens tool/screenshots_test.dart
//
// Runs in demo mode, so no backend is needed. Tests can't reach the network,
// which means products show their tinted initial tiles instead of photos.

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:avec_shop_app/main.dart';
import 'package:avec_shop_app/providers/cart.dart';
import 'package:avec_shop_app/providers/orders.dart';
import 'package:avec_shop_app/providers/products_provider.dart';
import 'package:avec_shop_app/screens/home_shell.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (!file.existsSync()) continue;
    loader.addFont(
      file.readAsBytes().then((bytes) =>
          ByteData.view(bytes.buffer, bytes.offsetInBytes, bytes.length)),
    );
  }
  await loader.load();
}

Future<void> _loadFonts() async {
  await _loadFont('Lato', [
    'lib/assets/fonts/Lato-Regular.ttf',
    'lib/assets/fonts/Lato-Bold.ttf',
  ]);
  await _loadFont('Anton', ['lib/assets/fonts/Anton-Regular.ttf']);

  // Icons come from the Flutter SDK, otherwise they render as boxes.
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    await _loadFont('MaterialIcons', [
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  }
}

BuildContext _shellContext(WidgetTester tester) =>
    tester.element(find.byType(HomeShell).first);

Finder _navLabel(String label) => find.descendant(
      of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _startApp(WidgetTester tester) async {
  // iPhone 14 size: 390 x 844 logical pixels.
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
}

Future<void> _snap(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('../docs/screenshots/$name.png'),
  );
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('shop', (tester) async {
    await _startApp(tester);
    final context = _shellContext(tester);
    final products = context.read<ProductsProvider>();
    await products.toggleFavorite(products.items[2]);
    context.read<Cart>()
      ..addItem(products.items[0])
      ..addItem(products.items[3]);
    await _snap(tester, 'shop');
  });

  testWidgets('product', (tester) async {
    await _startApp(tester);
    final context = _shellContext(tester);
    final id = context.read<ProductsProvider>().items.first.id;
    Navigator.of(context).pushNamed('/product-detail', arguments: id);
    await _snap(tester, 'product');
  });

  testWidgets('bag', (tester) async {
    await _startApp(tester);
    final context = _shellContext(tester);
    final products = context.read<ProductsProvider>().items;
    context.read<Cart>()
      ..addItem(products[0])
      ..addItem(products[2])
      ..addItem(products[2])
      ..addItem(products[4]);
    Navigator.of(context).pushNamed('/cart');
    await _snap(tester, 'bag');
  });

  testWidgets('orders', (tester) async {
    await _startApp(tester);
    final context = _shellContext(tester);
    final products = context.read<ProductsProvider>().items;
    final cart = context.read<Cart>()
      ..addItem(products[1])
      ..addItem(products[5])
      ..addItem(products[5]);
    await context
        .read<Orders>()
        .addOrder(cart.items.values.toList(), cart.totalAmount);
    cart
      ..clear()
      ..addItem(products[0]);
    await context
        .read<Orders>()
        .addOrder(cart.items.values.toList(), cart.totalAmount);
    cart.clear();

    await tester.tap(_navLabel('Orders'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.expand_more).first);
    await _snap(tester, 'orders');
  });

  testWidgets('manage', (tester) async {
    await _startApp(tester);
    await tester.tap(_navLabel('Manage'));
    await _snap(tester, 'manage');
  });

  testWidgets('edit', (tester) async {
    await _startApp(tester);
    final context = _shellContext(tester);
    final id = context.read<ProductsProvider>().items[0].id;
    Navigator.of(context).pushNamed('/edit-product', arguments: id);
    await _snap(tester, 'edit');
  });
}
