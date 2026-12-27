import 'package:flutter/material.dart';

import '../providers/orders.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// An order in the history. Tap to see what was in it.
class OrderCard extends StatefulWidget {
  const OrderCard({super.key, required this.order});

  final OrderItem order;

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final textTheme = Theme.of(context).textTheme;
    final units = order.unitCount;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(formatPrice(order.amount),
                              style: AppText.price.copyWith(fontSize: 22)),
                          const SizedBox(height: 6),
                          Text(
                            '$units ${units == 1 ? 'item' : 'items'}, '
                            'ordered ${formatOrderDate(order.dateTime)}',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Icons.expand_more,
                          color: AppColors.muted),
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: _expanded
                      ? Padding(
                          padding: const EdgeInsets.only(top: 14, right: 6),
                          child: Column(
                            children: [
                              const Divider(height: 1),
                              const SizedBox(height: 10),
                              for (final item in order.products)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 5),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(item.title,
                                            style: textTheme.bodyMedium),
                                      ),
                                      Text(
                                        '${item.quantity} × ${formatPrice(item.price)}',
                                        style: textTheme.bodyMedium?.copyWith(
                                            color: AppColors.muted),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
