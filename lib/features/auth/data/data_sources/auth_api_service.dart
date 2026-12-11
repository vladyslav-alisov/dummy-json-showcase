import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/network/dio_client.dart';
import '../models/auth_tokens_response.dart';
import '../models/login_request.dart';
import '../models/refresh_tokens_request.dart';
import 'auth_api_exception.dart';

class AuthApiService {
  final Dio _dio = GetIt.instance<Dio>(instanceName: authDioInstanceName);

  Future<AuthTokensResponse> login(LoginRequest request) {
    return _post('/auth/login', request.toJson());
  }

  Future<AuthTokensResponse> refreshTokens(RefreshTokensRequest request) {
    return _post('/auth/refresh', request.toJson());
  }

  Future<AuthTokensResponse> _post(
    String path,
    Map<String, Object> data,
  ) async {
    try {
      final response = await _dio.post<Object?>(
        path,
        data: data,
        options: Options(receiveDataWhenStatusError: false),
      );
      return AuthTokensResponse.fromJson(response.data);
    } on DioException catch (exception) {
      final error = switch (exception.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.transformTimeout => AuthApiError.timeout,
        DioExceptionType.connectionError ||
        DioExceptionType.badCertificate => AuthApiError.connection,
        DioExceptionType.badResponse => AuthApiError.http,
        DioExceptionType.cancel => AuthApiError.cancelled,
        DioExceptionType.unknown when exception.error is FormatException =>
          AuthApiError.invalidResponse,
        DioExceptionType.unknown => AuthApiError.unexpected,
      };
      throw AuthApiException(error, statusCode: exception.response?.statusCode);
    } on FormatException {
      throw const AuthApiException(AuthApiError.invalidResponse);
    }
  }
}
