import 'package:flutter/material.dart';

import '../../../../domain/product.dart';

class ProductImageGallery extends StatefulWidget {
  const ProductImageGallery({super.key, required this.product});

  final Product product;

  @override
  State<ProductImageGallery> createState() => _ProductImageGalleryState();
}

class _ProductImageGalleryState extends State<ProductImageGallery> {
  final _controller = PageController();
  int _page = 0;

  void _showImage(int page) {
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images = product.images.isNotEmpty
        ? product.images
        : [if (product.thumbnail.isNotEmpty) product.thumbnail];

    const fallback = Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        semanticLabel: 'Product image unavailable',
      ),
    );

    return Column(
      children: [
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: images.isEmpty
                ? fallback
                : PageView.builder(
                    controller: _controller,
                    itemCount: images.length,
                    onPageChanged: (page) => setState(() => _page = page),
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.all(12),
                        child: Image.network(
                          images[index],
                          fit: BoxFit.contain,
                          semanticLabel:
                              '${product.title}, image ${index + 1} of ${images.length}',
                          errorBuilder: (context, error, stackTrace) =>
                              fallback,
                        ),
                      );
                    },
                  ),
          ),
        ),
        if (images.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _page > 0 ? () => _showImage(_page - 1) : null,
                tooltip: 'Previous image',
                icon: const Icon(Icons.chevron_left),
              ),
              Flexible(
                child: Text(
                  '${_page + 1} / ${images.length}',
                  semanticsLabel: 'Image ${_page + 1} of ${images.length}',
                ),
              ),
              IconButton(
                onPressed: _page < images.length - 1
                    ? () => _showImage(_page + 1)
                    : null,
                tooltip: 'Next image',
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
