import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../domain/product.dart';
import '../../domain/product_page.dart';
import '../../domain/product_repository.dart';
import '../data_sources/product_service.dart';
import '../models/product.dart' as model;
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
  Future<Product> getProductById(int id) async {
    final product = await _sendRequest(() => _service.getProductById(id));
    return _toProduct(product);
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

  @override
  Future<void> deleteProduct(int id) {
    return _sendRequest(() => _service.deleteProduct(id));
  }

  ProductRequest _request(
    Future<ProductsResponse> Function(CancelToken) fetch,
  ) {
    final cancelToken = CancelToken();
    return (
      result: _loadProducts(() => fetch(cancelToken)),
      cancel: cancelToken.cancel,
    );
  }

  Future<ProductPage> _loadProducts(
    Future<ProductsResponse> Function() fetch,
  ) async {
    final response = await _sendRequest(fetch);
    return ProductPage(
      total: response.total,
      products: response.products.map(_toProduct),
    );
  }

  Future<T> _sendRequest<T>(Future<T> Function() send) async {
    try {
      return await send();
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel) {
        throw const ProductRequestCancelled();
      }
      rethrow;
    }
  }

  Product _toProduct(model.Product product) {
    return Product(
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
      tags: product.tags ?? const [],
      sku: product.sku,
      weight: product.weight,
      dimensions: product.dimensions,
      warrantyInformation: product.warrantyInformation,
      shippingInformation: product.shippingInformation,
      availabilityStatus: product.availabilityStatus,
      reviews: product.reviews ?? const [],
      returnPolicy: product.returnPolicy,
      minimumOrderQuantity: product.minimumOrderQuantity,
      meta: product.meta,
    );
  }
}
