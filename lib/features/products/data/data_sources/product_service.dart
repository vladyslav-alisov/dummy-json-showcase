import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/network/dio_client.dart';
import '../models/product.dart';
import '../models/products_response.dart';

class ProductService {
  final Dio _dio = GetIt.instance<Dio>(
    instanceName: authenticatedDioInstanceName,
  );

  Future<ProductsResponse> getProducts({
    required int limit,
    required int skip,
    CancelToken? cancelToken,
  }) {
    return _get(
      '/auth/products',
      ProductsResponse.fromJson,
      queryParameters: {'limit': limit, 'skip': skip},
      cancelToken: cancelToken,
    );
  }

  Future<Product> getProductById(int id) {
    return _get('/auth/products/$id', Product.fromJson);
  }

  Future<ProductsResponse> searchProducts({
    required String query,
    required int limit,
    required int skip,
    CancelToken? cancelToken,
  }) {
    return _get(
      '/auth/products/search',
      ProductsResponse.fromJson,
      queryParameters: {'q': query, 'limit': limit, 'skip': skip},
      cancelToken: cancelToken,
    );
  }

  Future<void> deleteProduct(int id) async {
    await _dio.delete<void>('/auth/products/$id');
  }

  Future<T> _get<T>(
    String path,
    T Function(Object?) fromJson, {
    Map<String, Object>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Object?>(
      path,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    );
    return fromJson(response.data);
  }
}
