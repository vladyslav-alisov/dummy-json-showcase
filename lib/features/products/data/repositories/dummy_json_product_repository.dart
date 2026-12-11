import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../domain/product.dart';
import '../../domain/product_page.dart';
import '../../domain/product_repository.dart';
import '../data_sources/product_service.dart';
import '../models/products_response.dart';

class DummyJsonProductRepository implements ProductRepository {
  final _service = GetIt.instance<ProductService>();

  @override
  ProductRequest getProducts({required int limit, required int skip}) {
    return _request(
      (cancelToken) => _service.getProducts(
        limit: limit,
        skip: skip,
        cancelToken: cancelToken,
      ),
    );
  }

  @override
  ProductRequest searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) {
    return _request(
      (cancelToken) => _service.searchProducts(
        query: query,
        limit: limit,
        skip: skip,
        cancelToken: cancelToken,
      ),
    );
  }

  ProductRequest _request(
    Future<ProductsResponse> Function(CancelToken) fetch,
  ) {
    final cancelToken = CancelToken();
    return (
      result: _loadProducts(fetch, cancelToken),
      cancel: cancelToken.cancel,
    );
  }

  Future<ProductPage> _loadProducts(
    Future<ProductsResponse> Function(CancelToken) fetch,
    CancelToken cancelToken,
  ) async {
    final ProductsResponse response;
    try {
      response = await fetch(cancelToken);
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel) {
        throw const ProductRequestCancelled();
      }
      rethrow;
    }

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
