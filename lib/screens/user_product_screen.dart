import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/products_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/user_product_item.dart';
import 'edit_product_screen.dart';

class UserProductScreen extends StatelessWidget {
  const UserProductScreen({super.key});

  static const routeName = '/user-products';

  Future<void> _refresh(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ProductsProvider>().fetchAndSetProducts();
    } catch (_) {
      messenger.showSnackBar(const SnackBar(
        content: Text('Products not refreshed. Check your connection.'),
      ));
    }
  }

  void _addProduct(BuildContext context) =>
      Navigator.of(context).pushNamed(EditProductScreen.routeName);

  @override
  Widget build(BuildContext context) {
    final productsData = context.watch<ProductsProvider>();
    final products = productsData.items;

    return Scaffold(
      appBar: AppBar(title: const Text('Manage products')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addProduct(context),
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New product',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: products.isEmpty
          ? EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No products yet',
              message: 'Add a product and it goes straight into the shop.',
              actionLabel: 'Add a product',
              onAction: () => _addProduct(context),
            )
          : RefreshIndicator(
              color: AppColors.ink,
              onRefresh: () => _refresh(context),
              child: ListView(
                padding: const EdgeInsets.only(top: 4, bottom: 96),
                children: [
                  if (productsData.isDemo) const _DemoNotice(),
                  for (final product in products)
                    UserProductItem(
                      key: ValueKey(product.id),
                      product: product,
                    ),
                ],
              ),
            ),
    );
  }
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.inkSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 20, color: AppColors.ink),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Demo mode: changes stay on this device until the app closes. '
              'Connect a Firebase database to keep them.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.ink,
                    height: 1.4,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
