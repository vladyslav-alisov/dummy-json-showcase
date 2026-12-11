import 'product.dart';
import 'product_page.dart';

typedef ProductRequest = ({Future<ProductPage> result, void Function() cancel});

class ProductRequestCancelled implements Exception {
  const ProductRequestCancelled();
}

abstract interface class ProductRepository {
  ProductRequest getProducts({required int limit, required int skip});

  Future<Product> getProductById(int id);

  ProductRequest searchProducts({
    required String query,
    required int limit,
    required int skip,
  });

  Future<void> deleteProduct(int id);
}
