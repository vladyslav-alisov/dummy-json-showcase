import 'package:flutter/material.dart';

import '../../../domain/product.dart';

class ProductReviews extends StatelessWidget {
  const ProductReviews({super.key, required this.reviews});

  final List<ProductReview> reviews;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Semantics(
            header: true,
            child: Text('Customer reviews', style: textTheme.titleLarge),
          ),
          for (final review in reviews)
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(review.reviewerName, style: textTheme.titleMedium),
                    Text('${review.rating} out of 5 stars'),
                    Text(review.comment),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
