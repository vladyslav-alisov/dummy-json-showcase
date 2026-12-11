import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dummy_json_showcase/core/config/env_service.dart';
import 'package:dummy_json_showcase/core/network/dio_client.dart';
import 'package:dummy_json_showcase/dependencies.dart';
import 'package:dummy_json_showcase/features/auth/data/data_sources/token_storage_service.dart';
import 'package:dummy_json_showcase/features/auth/data/models/auth_tokens_response.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => getIt.reset());

  test('A 401 refreshes and saves both tokens before retrying', () async {
    FlutterSecureStorage.setMockInitialValues({});
    await configureDependencies();
    getIt.pushNewScope(
      init: (scope) => scope.registerSingleton<EnvService>(_TestEnvService()),
    );

    final storage = getIt<TokenStorageService>();
    await storage.saveTokens(
      AuthTokensResponse.fromJson({
        'accessToken': 'expired-access',
        'refreshToken': 'original-refresh',
      }),
    );

    const refreshedTokens = {
      'accessToken': 'renewed-access',
      'refreshToken': 'renewed-refresh',
    };
    var refreshCalls = 0;
    final authDio = getIt<Dio>(instanceName: authDioInstanceName);
    authDio.httpClientAdapter = _TestAdapter((request, body) {
      expect(++refreshCalls, 1);
      expect(request.method, 'POST');
      expect(request.uri.path, '/auth/refresh');
      expect(request.headers['authorization'], isNull);
      expect(jsonDecode(body), {'refreshToken': 'original-refresh'});
      return _jsonResponse(200, refreshedTokens);
    });

    var requestAttempts = 0;
    final dio = getIt<Dio>(instanceName: authenticatedDioInstanceName);
    dio.httpClientAdapter = _TestAdapter((request, _) async {
      requestAttempts++;
      expect(requestAttempts, lessThanOrEqualTo(2));
      expect(request.method, 'GET');
      expect(request.uri.path, '/auth/me');
      expect(request.queryParameters, {'view': 'summary'});
      expect(request.headers['x-request-id'], 'profile-request');

      if (requestAttempts == 1) {
        expect(request.headers['authorization'], 'Bearer expired-access');
        return _jsonResponse(401, {'message': 'Access token expired'});
      }

      expect(request.headers['authorization'], 'Bearer renewed-access');
      expect((await storage.readTokens())?.toJson(), refreshedTokens);
      return _jsonResponse(200, {'id': 1});
    });

    final response = await dio.get<Map<String, dynamic>>(
      '/auth/me',
      queryParameters: {'view': 'summary'},
      options: Options(headers: {'x-request-id': 'profile-request'}),
    );

    expect(response.statusCode, 200);
    expect(response.data, {'id': 1});
    expect(refreshCalls, 1);
    expect(requestAttempts, 2);
    expect((await storage.readTokens())?.toJson(), refreshedTokens);
  });
}

class _TestEnvService extends Fake implements EnvService {
  @override
  final apiBaseUri = Uri.parse('https://api.example.test');
}

ResponseBody _jsonResponse(int status, Map<String, Object> body) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

class _TestAdapter implements HttpClientAdapter {
  _TestAdapter(this._handle);

  final FutureOr<ResponseBody> Function(RequestOptions, String) _handle;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = await utf8.decoder
        .bind(requestStream ?? const Stream.empty())
        .join();
    return _handle(options, body);
  }

  @override
  void close({bool force = false}) {}
}
