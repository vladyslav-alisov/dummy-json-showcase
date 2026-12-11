import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../domain/product.dart';
import '../../domain/product_page.dart';
import '../../domain/product_repository.dart';
import '../data_sources/product_service.dart';

class DummyJsonProductRepository implements ProductRepository {
  final _service = GetIt.instance<ProductService>();

  @override
  ProductRequest getProducts({required int limit, required int skip}) {
    final cancelToken = CancelToken();
    return (
      result: _loadProducts(limit: limit, skip: skip, cancelToken: cancelToken),
      cancel: cancelToken.cancel,
    );
  }

  Future<ProductPage> _loadProducts({
    required int limit,
    required int skip,
    required CancelToken cancelToken,
  }) async {
    final response = await _service.getProducts(
      limit: limit,
      skip: skip,
      cancelToken: cancelToken,
    );

    return ProductPage(
      total: response.total,
      products: response.products.map(
        (product) => Product(
          id: product.id,
          title: product.title,
          description: product.description,
          category: product.category,
          price: product.price,
          discountPercentage: product.discountPercentage,
          rating: product.rating,
          stock: product.stock,
          brand: product.brand,
          thumbnail: product.thumbnail,
          images: product.images,
        ),
      ),
    );
  }
}
