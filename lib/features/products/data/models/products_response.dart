import 'product.dart';

class ProductsResponse {
  ProductsResponse({
    required List<Product> products,
    required this.total,
    required this.skip,
    required this.limit,
  }) : products = List.unmodifiable(products);

  factory ProductsResponse.fromJson(Object? json) {
    return switch (json) {
      {
        'products': final List<Object?> products,
        'total': final int total,
        'skip': final int skip,
        'limit': final int limit,
      } =>
        ProductsResponse(
          products: products.map(Product.fromJson).toList(),
          total: total,
          skip: skip,
          limit: limit,
        ),
      _ => throw const FormatException('Invalid products response.'),
    };
  }

  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  Map<String, Object> toJson() {
    return {
      'products': [for (final product in products) product.toJson()],
      'total': total,
      'skip': skip,
      'limit': limit,
    };
  }
}
