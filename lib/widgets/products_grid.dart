import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product.dart';
import 'product_item.dart';

class ProductsGrid extends StatelessWidget {
  const ProductsGrid({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      sliver: SliverGrid(
        // Columns grow with the screen width so tablets and the web
        // don't end up with two giant tiles.
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          childAspectRatio: 0.66,
          crossAxisSpacing: 16,
          mainAxisSpacing: 24,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, i) => ChangeNotifierProvider<Product>.value(
            key: ValueKey(products[i].id),
            value: products[i],
            child: const ProductItem(),
          ),
          childCount: products.length,
        ),
      ),
    );
  }
}
