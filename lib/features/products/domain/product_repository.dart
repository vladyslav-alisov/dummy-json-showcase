import 'product.dart';

typedef ProductRequest = ({
  Future<List<Product>> result,
  void Function() cancel,
});

abstract interface class ProductRepository {
  ProductRequest getProducts({required int limit, required int skip});
}
