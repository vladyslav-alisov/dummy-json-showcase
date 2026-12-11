import 'package:flutter/material.dart';

import '../../../domain/product.dart';
import 'product_detail_overview/product_image_gallery.dart';
import 'product_detail_overview/product_summary.dart';

class ProductDetailOverview extends StatelessWidget {
  const ProductDetailOverview({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final gallery = ProductImageGallery(product: product);
    final summary = ProductSummary(product: product);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: gallery),
              const SizedBox(width: 24),
              Expanded(child: summary),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [gallery, const SizedBox(height: 16), summary],
        );
      },
    );
  }
}
