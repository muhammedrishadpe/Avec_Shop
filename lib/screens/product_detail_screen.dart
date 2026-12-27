import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart.dart';
import '../providers/products_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/cart_badge.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_image.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key});

  static const routeName = '/product-detail';

  @override
  Widget build(BuildContext context) {
    final productId = ModalRoute.of(context)?.settings.arguments as String?;
    final product = productId == null
        ? null
        : context.watch<ProductsProvider>().findById(productId);

    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off,
          title: 'Product not found',
          message: 'It may have been removed from the shop.',
        ),
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            expandedHeight: (width * 1.05).clamp(320.0, 520.0).toDouble(),
            backgroundColor: AppColors.paper,
            leading: const _RoundButton(child: BackButton()),
            actions: [
              _RoundButton(
                child: Consumer<Cart>(
                  builder: (_, cart, child) =>
                      CartBadge(count: cart.itemCount, child: child!),
                  child: IconButton(
                    tooltip: 'Your bag',
                    icon: const Icon(Icons.shopping_bag_outlined),
                    onPressed: () =>
                        Navigator.of(context).pushNamed(CartScreen.routeName),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'product-${product.id}',
                child: ProductImage(
                  url: product.imageUrl,
                  title: product.title,
                  initialSize: 120,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.title, style: textTheme.headlineSmall),
                      const SizedBox(height: 12),
                      Text(formatPrice(product.price),
                          style: AppText.priceLarge),
                      const SizedBox(height: 20),
                      const Divider(height: 1),
                      const SizedBox(height: 20),
                      Text(product.description, style: textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _AddToBagBar(productId: product.id),
    );
  }
}

class _AddToBagBar extends StatelessWidget {
  const _AddToBagBar({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final inBag = cart.quantityOf(productId);
    final product = context.read<ProductsProvider>().findById(productId);

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: const BoxDecoration(
          color: AppColors.card,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                inBag == 0 ? 'Not in your bag yet' : '$inBag in your bag',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            FilledButton.icon(
              onPressed: product == null
                  ? null
                  : () {
                      cart.addItem(product);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(
                          content: Text('${product.title} added to your bag'),
                          duration: const Duration(seconds: 2),
                        ));
                    },
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24),
              ),
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Add to bag'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Keeps app bar buttons readable on top of a photo.
class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Material(
        color: AppColors.card,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}
