import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Small brass counter on top of an icon. Named CartBadge because Flutter
/// already ships a `Badge` widget and two classes with the same name clash.
class CartBadge extends StatelessWidget {
  const CartBadge({super.key, required this.child, required this.count});

  final Widget child;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        child,
        if (count > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: AppColors.brass,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: AppColors.paper, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                count > 99 ? '99+' : '$count',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  height: 1.4,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
