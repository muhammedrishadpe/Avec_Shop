import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shows a product photo, or a tinted tile with the product's initial when
/// there is no URL or the image fails to load.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    required this.title,
    this.fit = BoxFit.cover,
    this.initialSize = 56,
  });

  final String url;
  final String title;
  final BoxFit fit;
  final double initialSize;

  @override
  Widget build(BuildContext context) {
    final placeholder = _Placeholder(title: title, size: initialSize);
    if (url.trim().isEmpty) return placeholder;

    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, __, ___) => placeholder,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const ColoredBox(color: AppColors.inkSoft);
      },
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.title, required this.size});

  final String title;
  final double size;

  @override
  Widget build(BuildContext context) {
    final trimmed = title.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
    final tints = AppColors.placeholderTints;
    final tint = tints[trimmed.hashCode.abs() % tints.length];

    return ColoredBox(
      color: tint,
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontFamily: AppText.display,
            fontSize: size,
            color: AppColors.ink,
            height: 1,
          ),
        ),
      ),
    );
  }
}
