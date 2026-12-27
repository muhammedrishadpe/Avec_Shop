import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/orders.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/order_item.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, this.onBrowse});

  static const routeName = '/orders';

  /// Called by the empty state's button to switch back to the shop tab.
  final VoidCallback? onBrowse;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await context.read<Orders>().fetchAndSetOrders();
    } catch (_) {
      _error = 'Your orders could not be loaded. Check your connection and try again.';
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<Orders>().orders;

    Widget body;
    if (_isLoading && orders.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error != null && orders.isEmpty) {
      body = EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Orders not loaded',
        message: _error!,
        actionLabel: 'Try again',
        onAction: _load,
      );
    } else if (orders.isEmpty) {
      body = EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No orders yet',
        message: 'When you place an order from your bag, it appears here.',
        actionLabel: widget.onBrowse == null ? null : 'Go to the shop',
        onAction: widget.onBrowse,
      );
    } else {
      body = RefreshIndicator(
        color: AppColors.ink,
        onRefresh: _load,
        child: ListView.builder(
          padding: const EdgeInsets.only(top: 4, bottom: 24),
          itemCount: orders.length,
          itemBuilder: (_, i) => OrderCard(order: orders[i]),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: body,
    );
  }
}
