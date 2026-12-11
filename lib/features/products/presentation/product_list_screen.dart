import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../dependencies.dart';
import '../../auth/presentation/auth_provider.dart';
import 'product_list_screen/product_list_item.dart';
import 'product_provider.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          TextButton(
            onPressed: context.read<AuthProvider>().logout,
            child: const Text('Log out'),
          ),
        ],
      ),
      body: ChangeNotifierProvider<ProductProvider>(
        create: (_) => getIt<ProductProvider>(),
        builder: (context, _) {
          final provider = context.watch<ProductProvider>();
          final products = provider.products;

          return SafeArea(
            top: false,
            child: switch (provider.state) {
              ProductLoadState.loading => const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Loading products',
                ),
              ),
              ProductLoadState.error => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Could not load products.'),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: provider.retry,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              ),
              ProductLoadState.loaded when products.isEmpty => const Center(
                child: Text('No products available.'),
              ),
              ProductLoadState.loaded => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: products.length,
                    itemBuilder: (context, index) =>
                        ProductListItem(product: products[index]),
                  ),
                ),
              ),
            },
          );
        },
      ),
    );
  }
}
