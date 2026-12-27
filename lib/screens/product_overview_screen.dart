import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart.dart';
import '../providers/products_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cart_badge.dart';
import '../widgets/empty_state.dart';
import '../widgets/products_grid.dart';
import 'cart_screen.dart';

enum ProductFilter { all, favorites }

class ProductsOverviewScreen extends StatefulWidget {
  const ProductsOverviewScreen({super.key});

  @override
  State<ProductsOverviewScreen> createState() => _ProductsOverviewScreenState();
}

class _ProductsOverviewScreenState extends State<ProductsOverviewScreen> {
  ProductFilter _filter = ProductFilter.all;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Run after the first frame so the provider can be read safely.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await context.read<ProductsProvider>().fetchAndSetProducts();
    } catch (error) {
      _error = 'The shop could not be loaded. Check your connection and try again.';
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final productsData = context.watch<ProductsProvider>();
    final showFavs = _filter == ProductFilter.favorites;
    final products =
        showFavs ? productsData.favoriteItems : productsData.items;

    Widget body;
    if (_isLoading && productsData.items.isEmpty) {
      body = const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (_error != null && productsData.items.isEmpty) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'Shop not loaded',
          message: _error!,
          actionLabel: 'Try again',
          onAction: _load,
        ),
      );
    } else if (products.isEmpty) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: showFavs
            ? EmptyState(
                icon: Icons.favorite_border,
                title: 'No favourites yet',
                message: 'Tap the heart on a product to keep it here.',
                actionLabel: 'Browse all products',
                onAction: () => setState(() => _filter = ProductFilter.all),
              )
            : const EmptyState(
                icon: Icons.storefront_outlined,
                title: 'The shop is empty',
                message: 'Add your first product under Manage.',
              ),
      );
    } else {
      body = ProductsGrid(products: products);
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.ink,
          onRefresh: _load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _Header(productCount: productsData.items.length)),
              SliverToBoxAdapter(
                child: _FilterBar(
                  value: _filter,
                  favoriteCount: productsData.favoriteItems.length,
                  onChanged: (value) => setState(() => _filter = value),
                ),
              ),
              body,
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.productCount});

  final int productCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 8, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('avec', style: AppText.wordmark),
                const SizedBox(height: 10),
                Text(
                  'Good things for every day',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  '$productCount ${productCount == 1 ? 'product' : 'products'} in the shop',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Consumer<Cart>(
            builder: (_, cart, child) =>
                CartBadge(count: cart.itemCount, child: child!),
            child: IconButton(
              tooltip: 'Your bag',
              iconSize: 26,
              icon: const Icon(Icons.shopping_bag_outlined),
              onPressed: () =>
                  Navigator.of(context).pushNamed(CartScreen.routeName),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.value,
    required this.favoriteCount,
    required this.onChanged,
  });

  final ProductFilter value;
  final int favoriteCount;
  final ValueChanged<ProductFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Row(
        children: [
          _FilterPill(
            label: 'All',
            selected: value == ProductFilter.all,
            onTap: () => onChanged(ProductFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: favoriteCount > 0 ? 'Favourites ($favoriteCount)' : 'Favourites',
            selected: value == ProductFilter.favorites,
            onTap: () => onChanged(ProductFilter.favorites),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.ink : Colors.transparent,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? AppColors.ink : AppColors.line),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: selected ? Colors.white : AppColors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
