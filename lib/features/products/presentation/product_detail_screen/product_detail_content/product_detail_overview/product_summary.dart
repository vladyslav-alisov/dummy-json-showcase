import 'package:flutter/material.dart';

import '../../../../domain/product.dart';

class ProductSummary extends StatelessWidget {
  const ProductSummary({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.category.replaceAll('-', ' '),
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: Text(product.title, style: theme.textTheme.headlineSmall),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '\$${product.price.toStringAsFixed(2)}',
              style: theme.textTheme.titleLarge,
            ),
            if (product.discountPercentage > 0)
              Text('${product.discountPercentage.toStringAsFixed(2)}% off'),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            Text('${product.rating.toStringAsFixed(2)} out of 5 stars'),
            Text(
              product.stock == 0 ? 'Out of stock' : '${product.stock} in stock',
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(product.description, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}
