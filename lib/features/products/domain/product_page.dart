import 'product.dart';

class ProductPage {
  ProductPage({required Iterable<Product> products, required this.total})
    : products = List.unmodifiable(products);

  final List<Product> products;
  final int total;
}
