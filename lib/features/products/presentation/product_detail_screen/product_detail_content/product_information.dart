import 'package:flutter/material.dart';

import '../../../domain/product.dart';

class ProductInformation extends StatelessWidget {
  const ProductInformation({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final fields = <(String, String)>[
      if (product.brand case final brand?) ('Brand', brand),
      if (product.sku case final sku?) ('SKU', sku),
      if (product.weight case final weight?) ('Weight', '$weight'),
      if (product.dimensions case final dimensions?)
        (
          'Dimensions (width × height × depth)',
          '${dimensions.width} × ${dimensions.height} × ${dimensions.depth}',
        ),
      if (product.shippingInformation case final shipping?)
        ('Shipping', shipping),
      if (product.warrantyInformation case final warranty?)
        ('Warranty', warranty),
      if (product.returnPolicy case final policy?) ('Returns', policy),
      if (product.minimumOrderQuantity case final quantity?)
        ('Minimum order quantity', '$quantity'),
    ];
    if (fields.isEmpty) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('Product information', style: textTheme.titleLarge),
          ),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  for (final (label, value) in fields)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: textTheme.labelLarge),
                        Text(value),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
