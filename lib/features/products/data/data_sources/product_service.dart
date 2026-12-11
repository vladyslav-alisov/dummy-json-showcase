import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/network/dio_client.dart';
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
      queryParameters: {'limit': limit, 'skip': skip},
      cancelToken: cancelToken,
    );
  }

  Future<ProductsResponse> searchProducts({
    required String query,
    required int limit,
    required int skip,
    CancelToken? cancelToken,
  }) {
    return _get(
      '/auth/products/search',
      queryParameters: {'q': query, 'limit': limit, 'skip': skip},
      cancelToken: cancelToken,
    );
  }

  Future<ProductsResponse> _get(
    String path, {
    required Map<String, Object> queryParameters,
    required CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Object?>(
      path,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    );
    return ProductsResponse.fromJson(response.data);
  }
}
