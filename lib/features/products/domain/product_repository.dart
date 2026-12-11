import 'product_page.dart';

typedef ProductRequest = ({Future<ProductPage> result, void Function() cancel});

abstract interface class ProductRepository {
  ProductRequest getProducts({required int limit, required int skip});
}
