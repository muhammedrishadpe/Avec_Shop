import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart.dart';
import '../providers/product.dart';
import '../providers/products_provider.dart';
import '../screens/product_detail_screen.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'product_image.dart';

/// One product in the catalogue grid: photo with a favourite toggle,
/// then the name, the price and a button that adds it to the bag.
class ProductItem extends StatelessWidget {
  const ProductItem({super.key});

  @override
  Widget build(BuildContext context) {
    final product = context.watch<Product>();

    return Semantics(
      button: true,
      label: '${product.title}, ${formatPrice(product.price)}',
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).pushNamed(
          ProductDetailScreen.routeName,
          arguments: product.id,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Hero(
                      tag: 'product-${product.id}',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: ProductImage(
                          url: product.imageUrl,
                          title: product.title,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _FavoriteButton(product: product),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(formatPrice(product.price), style: AppText.price),
                    ],
                  ),
                ),
                _AddToBagButton(product: product),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.product});

  final Product product;

  Future<void> _toggle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ProductsProvider>().toggleFavorite(product);
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text('Favourite not saved. Check your connection.'),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFav = product.isFavorite;
    return Material(
      color: AppColors.card,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: isFav ? 'Remove from favourites' : 'Add to favourites',
        visualDensity: VisualDensity.compact,
        onPressed: () => _toggle(context),
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            key: ValueKey(isFav),
            size: 20,
            color: isFav ? AppColors.brass : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

class _AddToBagButton extends StatelessWidget {
  const _AddToBagButton({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ink,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: 'Add to bag',
        visualDensity: VisualDensity.compact,
        icon: const Icon(Icons.add, color: Colors.white, size: 20),
        onPressed: () {
          final cart = context.read<Cart>();
          cart.addItem(product);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('${product.title} added to your bag'),
                duration: const Duration(seconds: 2),
                action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () => cart.removeSingleItem(product.id),
                ),
              ),
            );
        },
      ),
    );
  }
}
