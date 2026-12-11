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

  testWidgets('A 401 refreshes and saves both tokens before retrying', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    await tester.runAsync(configureDependencies);
    final secureStorage = _GatedSecureStorage();
    getIt.pushNewScope(
      init: (scope) {
        scope.registerSingleton<EnvService>(_TestEnvService());
        scope.registerSingleton<FlutterSecureStorage>(secureStorage);
      },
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
      refreshCalls++;
      expectSync(refreshCalls, 1);
      expectSync(request.method, 'POST');
      expectSync(request.uri.path, '/auth/refresh');
      expectSync(request.headers['authorization'], isNull);
      expectSync(jsonDecode(body), {'refreshToken': 'original-refresh'});
      return _jsonResponse(200, refreshedTokens);
    });

    var requestAttempts = 0;
    final dio = getIt<Dio>(instanceName: authenticatedDioInstanceName);
    dio.httpClientAdapter = _TestAdapter((request, _) async {
      requestAttempts++;
      expectSync(requestAttempts, lessThanOrEqualTo(2));
      expectSync(request.method, 'GET');
      expectSync(request.uri.path, '/auth/me');
      expectSync(request.queryParameters, {'view': 'summary'});
      expectSync(request.headers['x-request-id'], 'profile-request');

      if (requestAttempts == 1) {
        expectSync(request.headers['authorization'], 'Bearer expired-access');
        return _jsonResponse(401, {'message': 'Access token expired'});
      }

      expectSync(request.headers['authorization'], 'Bearer renewed-access');
      expectSync((await storage.readTokens())?.toJson(), refreshedTokens);
      return _jsonResponse(200, {'id': 1});
    });

    secureStorage.holdWrites = true;
    final request = dio.get<Map<String, dynamic>>(
      '/auth/me',
      queryParameters: {'view': 'summary'},
      options: Options(headers: {'x-request-id': 'profile-request'}),
    );

    try {
      await tester.pump(Duration.zero);
      expect(secureStorage.writeStarted.isCompleted, isTrue);
      expect(requestAttempts, 1);
    } finally {
      secureStorage.releaseWrite.complete();
    }

    await tester.pump(Duration.zero);
    final response = await request;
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

class _GatedSecureStorage extends FlutterSecureStorage {
  bool holdWrites = false;
  final writeStarted = Completer<void>();
  final releaseWrite = Completer<void>();

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (holdWrites) {
      writeStarted.complete();
      await releaseWrite.future;
    }
    await super.write(
      key: key,
      value: value,
      iOptions: iOptions,
      aOptions: aOptions,
      lOptions: lOptions,
      webOptions: webOptions,
      mOptions: mOptions,
      wOptions: wOptions,
    );
  }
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
