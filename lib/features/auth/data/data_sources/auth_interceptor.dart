import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/config/env_service.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/auth_repository.dart';

class AuthInterceptor extends Interceptor {
  static const _authorization = 'authorization';
  static const _sessionId = 'auth.sessionId';
  static const _tokenRevision = 'auth.tokenRevision';
  static const _retried = 'auth.retried';

  final _baseUri = GetIt.instance<EnvService>().apiBaseUri;
  final AuthRepository _repository = GetIt.instance<AuthRepository>();
  late final Dio _dio = GetIt.instance<Dio>(
    instanceName: authenticatedDioInstanceName,
  );

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isAuthenticatedEndpoint(options.uri)) {
      handler.next(options);
      return;
    }

    try {
      final session = await _repository.sessionForRequest();
      if (options.extra[_retried] == true &&
          (session == null || session.id != options.extra[_sessionId])) {
        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.cancel,
            message: 'The authentication session changed.',
          ),
        );
        return;
      }
      if (session != null) {
        options.headers[_authorization] = 'Bearer ${session.accessToken}';
        options.extra[_sessionId] = session.id;
        options.extra[_tokenRevision] = session.tokenRevision;
        options.followRedirects = false;
      }
      handler.next(options);
    } catch (_) {
      handler.reject(
        DioException(
          requestOptions: options,
          message: 'Could not load the authentication session.',
        ),
      );
    }
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (response.statusCode == 401 &&
        response.requestOptions.extra[_sessionId] != null) {
      handler.reject(
        DioException.badResponse(
          statusCode: 401,
          requestOptions: response.requestOptions,
          response: response,
        ),
        true,
      );
      return;
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    final sessionId = request.extra[_sessionId];
    final tokenRevision = request.extra[_tokenRevision];
    if (err.response?.statusCode != 401 ||
        request.extra[_retried] == true ||
        sessionId == null ||
        tokenRevision is! int ||
        request.cancelToken?.isCancelled == true) {
      handler.next(err);
      return;
    }

    try {
      final refreshed = await _repository.refreshSession(
        sessionId: sessionId,
        tokenRevision: tokenRevision,
      );
      final Object? body = request.data;
      // A one-shot request stream may already have been consumed by Dio.
      if (!refreshed ||
          body is Stream ||
          request.cancelToken?.isCancelled == true) {
        handler.next(err);
        return;
      }

      final response = await _dio.fetch<dynamic>(
        request.copyWith(
          data: body is FormData ? body.clone() : body,
          extra: {...request.extra, _retried: true},
        ),
      );
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    } catch (_) {
      handler.next(err);
    }
  }

  bool _isAuthenticatedEndpoint(Uri uri) {
    final basePath = _baseUri.path.replaceFirst(RegExp(r'/$'), '');
    return uri.scheme == _baseUri.scheme &&
        uri.host == _baseUri.host &&
        uri.port == _baseUri.port &&
        uri.path != '$basePath/auth/login' &&
        uri.path != '$basePath/auth/refresh';
  }
}
