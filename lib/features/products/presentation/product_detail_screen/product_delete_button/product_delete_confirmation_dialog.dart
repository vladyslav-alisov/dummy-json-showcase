import 'package:flutter/material.dart';

class ProductDeleteConfirmationDialog extends StatelessWidget {
  const ProductDeleteConfirmationDialog({
    super.key,
    required this.productTitle,
  });

  final String productTitle;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Delete product?'),
      content: Text('“$productTitle” will be removed from the product list.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
