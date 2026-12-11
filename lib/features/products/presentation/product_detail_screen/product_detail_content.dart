import 'package:flutter/material.dart';

import '../../domain/product.dart';
import 'product_detail_content/product_detail_overview.dart';
import 'product_detail_content/product_information.dart';
import 'product_detail_content/product_reviews.dart';

class ProductDetailContent extends StatelessWidget {
  const ProductDetailContent({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        ProductDetailOverview(product: product),
        ProductInformation(product: product),
        if (product.reviews.isNotEmpty)
          ProductReviews(reviews: product.reviews),
      ],
    );
  }
}
