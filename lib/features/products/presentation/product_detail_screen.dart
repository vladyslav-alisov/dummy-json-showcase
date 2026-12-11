import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../dependencies.dart';
import 'product_detail_provider.dart';
import 'product_detail_screen/product_delete_button.dart';
import 'product_detail_screen/product_detail_content.dart';
import 'product_detail_screen/product_detail_error.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProductDetailProvider>(
      key: ValueKey(productId),
      create: (_) {
        final provider = getIt<ProductDetailProvider>();
        unawaited(provider.loadProduct(productId));
        return provider;
      },
      child: ScaffoldMessenger(
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Product details'),
            actions: [ProductDeleteButton(productId: productId)],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Consumer<ProductDetailProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const CircularProgressIndicator(
                        semanticsLabel: 'Loading product details',
                      );
                    }

                    final product = provider.product;
                    if (product != null) {
                      return ProductDetailContent(product: product);
                    }

                    return ProductDetailError(
                      message:
                          provider.errorMessage ??
                          'Could not load the product.',
                      onRetry: provider.retry,
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
