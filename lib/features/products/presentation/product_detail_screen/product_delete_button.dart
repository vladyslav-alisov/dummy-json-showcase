import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../product_detail_provider.dart';
import '../product_provider.dart';
import 'product_delete_button/product_delete_confirmation_dialog.dart';

class ProductDeleteButton extends StatelessWidget {
  const ProductDeleteButton({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    final title = context.select<ProductDetailProvider, String?>(
      (provider) => provider.product?.title,
    );
    if (title == null) return const SizedBox.shrink();

    final isDeleting = context.select<ProductProvider, bool>(
      (provider) => provider.isDeletingProduct(productId),
    );
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.error,
      ),
      onPressed: isDeleting ? null : () => _confirmDeletion(context, title),
      icon: isDeleting
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(
                semanticsLabel: 'Deleting product',
                strokeWidth: 2,
              ),
            )
          : const Icon(Icons.delete_outline),
      label: const Text('Delete'),
    );
  }

  Future<void> _confirmDeletion(BuildContext context, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ProductDeleteConfirmationDialog(productTitle: title),
    );
    if (confirmed != true || !context.mounted) return;

    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) return;
    final provider = context.read<ProductProvider>();
    if (provider.isDeletingProduct(productId)) return;

    try {
      await provider.deleteProduct(productId);
    } catch (_) {
      if (!context.mounted || !route.isCurrent) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not delete the product. Please try again.'),
          ),
        );
      return;
    }

    if (!context.mounted || !route.isCurrent) return;
    Navigator.of(context).pop(true);
  }
}
