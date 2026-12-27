import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart.dart';
import '../providers/orders.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/cart_item.dart';
import '../widgets/empty_state.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const routeName = '/cart';

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final items = cart.items.values.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Your bag')),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your bag is empty',
              message: 'Products you add from the shop show up here.',
              actionLabel: 'Back to the shop',
              onAction: () => Navigator.of(context).pop(),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 4, bottom: 16),
              itemCount: items.length,
              itemBuilder: (_, i) => CartItemTile(item: items[i]),
            ),
      bottomNavigationBar: cart.isEmpty ? null : _CheckoutBar(cart: cart),
    );
  }
}

class _CheckoutBar extends StatefulWidget {
  const _CheckoutBar({required this.cart});

  final Cart cart;

  @override
  State<_CheckoutBar> createState() => _CheckoutBarState();
}

class _CheckoutBarState extends State<_CheckoutBar> {
  bool _isPlacing = false;

  Future<void> _placeOrder() async {
    final cart = widget.cart;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _isPlacing = true);
    try {
      await context
          .read<Orders>()
          .addOrder(cart.items.values.toList(), cart.totalAmount);
      cart.clear();
      messenger.showSnackBar(
        const SnackBar(content: Text('Order placed. You can find it under Orders.')),
      );
      navigator.pop();
    } catch (_) {
      messenger.showSnackBar(const SnackBar(
        content: Text('Order not placed. Check your connection and try again.'),
      ));
    } finally {
      if (mounted) setState(() => _isPlacing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    final units = cart.itemCount;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
        decoration: const BoxDecoration(
          color: AppColors.card,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    'Total for $units ${units == 1 ? 'item' : 'items'}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Text(formatPrice(cart.totalAmount),
                    style: AppText.price.copyWith(fontSize: 26)),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isPlacing ? null : _placeOrder,
                child: _isPlacing
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.4, color: Colors.white),
                      )
                    : const Text('Place order'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
