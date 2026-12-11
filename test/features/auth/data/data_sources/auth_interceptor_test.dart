import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dummy_json_showcase/core/network/dio_client.dart';
import 'package:dummy_json_showcase/dependencies.dart';
import 'package:dummy_json_showcase/features/auth/data/data_sources/token_storage_exception.dart';
import 'package:dummy_json_showcase/features/auth/data/data_sources/token_storage_service.dart';
import 'package:dummy_json_showcase/features/auth/data/models/auth_tokens_response.dart';
import 'package:dummy_json_showcase/features/auth/domain/auth_repository.dart';
import 'package:dummy_json_showcase/features/auth/presentation/auth_provider.dart';

void main() {
  late Dio authDio;
  late TokenStorageService storage;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    configureDependencies();
    authDio = getIt<Dio>(instanceName: authDioInstanceName);
    storage = getIt<TokenStorageService>();
    await storage.saveTokens(AuthTokensResponse.fromJson(_originalTokens));
  });
  tearDown(() => getIt.reset());

  test(
    'Concurrent and late 401s share refresh and preserve the request',
    () async {
      final refreshStarted = Completer<void>();
      final releaseRefresh = Completer<void>();
      final lateRequestSent = Completer<void>();
      final releaseLateResponse = Completer<void>();
      var refreshCalls = 0;
      var originalRequests = 0;
      var retries = 0;
      authDio.httpClientAdapter = _TestAdapter((request, body) async {
        refreshCalls++;
        expect(request.method, 'POST');
        expect(request.path, '/auth/refresh');
        expect(request.headers['authorization'], isNull);
        expect(jsonDecode(body), {'refreshToken': 'original-refresh'});
        refreshStarted.complete();
        await releaseRefresh.future;
        return _response(200, _updatedTokens);
      });
      final dio = getIt<Dio>(instanceName: authenticatedDioInstanceName);
      dio.httpClientAdapter = _TestAdapter((request, body) async {
        if (request.path == '/resource') {
          expect(request.method, 'PATCH');
          expect(request.queryParameters, {'page': 2});
          expect(request.headers['x-request-id'], 'example');
          expect(jsonDecode(body), {'value': 42});
        }
        if (request.headers['authorization'] == 'Bearer original-access') {
          originalRequests++;
          if (request.path == '/late') {
            lateRequestSent.complete();
            await releaseLateResponse.future;
          }
          return _response(401);
        }
        expect(request.headers['authorization'], 'Bearer updated-access');
        retries++;
        return _response(200);
      });

      final late = dio.get<Object?>('/late');
      await lateRequestSent.future;
      final concurrent = Future.wait([
        dio.get<Object?>('/auth/me'),
        dio.patch<Object?>(
          '/resource',
          data: {'value': 42},
          queryParameters: {'page': 2},
          options: Options(headers: {'x-request-id': 'example'}),
        ),
      ]);
      await refreshStarted.future;
      releaseRefresh.complete();
      expect((await concurrent).map((response) => response.statusCode), [
        200,
        200,
      ]);
      releaseLateResponse.complete();
      expect((await late).statusCode, 200);

      expect(originalRequests, 3);
      expect(retries, 3);
      expect(refreshCalls, 1);
      expect((await storage.readTokens())?.toJson(), _updatedTokens);
    },
  );

  test('A retried request that receives another 401 completes once', () async {
    var refreshCalls = 0;
    var requestCalls = 0;
    authDio.httpClientAdapter = _TestAdapter((_, _) {
      refreshCalls++;
      return _response(200, _updatedTokens);
    });
    final dio = getIt<Dio>(instanceName: authenticatedDioInstanceName);
    dio.httpClientAdapter = _TestAdapter((_, _) {
      requestCalls++;
      return _response(401);
    });

    await expectLater(
      dio.get<Object?>(
        '/auth/me',
        options: Options(validateStatus: (_) => true),
      ),
      throwsA(_unauthorized),
    );

    expect(refreshCalls, 1);
    expect(requestCalls, 2);
  });

  test(
    'Refresh rejection clears tokens and invalidates AuthProvider',
    () async {
      authDio.httpClientAdapter = _TestAdapter((_, _) => _response(401));
      final dio = getIt<Dio>(instanceName: authenticatedDioInstanceName);
      dio.httpClientAdapter = _TestAdapter((_, _) => _response(401));
      final provider = getIt<AuthProvider>();
      addTearDown(provider.dispose);
      final restored = Completer<void>();
      provider.addListener(() {
        if (!restored.isCompleted &&
            provider.state == AuthState.authenticated) {
          restored.complete();
        }
      });
      await restored.future;

      await expectLater(dio.get<Object?>('/auth/me'), throwsA(_unauthorized));

      expect(await storage.readTokens(), isNull);
      expect(provider.state, AuthState.unauthenticated);
    },
  );

  test('Repeated logout during a refresh write clears the session', () async {
    final blockedStorage = _BlockedTokenStorage();
    getIt.pushNewScope(
      init: (scope) =>
          scope.registerSingleton<TokenStorageService>(blockedStorage),
    );
    authDio.httpClientAdapter = _TestAdapter(
      (_, _) => _response(200, _updatedTokens),
    );
    final dio = getIt<Dio>(instanceName: authenticatedDioInstanceName);
    var requestCalls = 0;
    dio.httpClientAdapter = _TestAdapter((_, _) {
      requestCalls++;
      return _response(401);
    });
    final result = expectLater(
      dio.get<Object?>('/auth/me'),
      throwsA(_unauthorized),
    );
    await blockedStorage.writeStarted.future;

    final repository = getIt<AuthRepository>();
    final clearing = repository.logout();
    final repeatedLogout = repository.logout();
    expect(await repository.sessionForRequest(), isNull);
    blockedStorage.releaseWrite.complete();
    expect(await clearing, isTrue);
    expect(await repeatedLogout, isTrue);
    await result;

    expect(await blockedStorage.readTokens(), isNull);
    expect(await repository.restoreSession(), isFalse);
    expect(requestCalls, 1);
  });

  test(
    'A login response arriving after logout cannot restore tokens',
    () async {
      final loginStarted = Completer<void>();
      final releaseLogin = Completer<void>();
      authDio.httpClientAdapter = _TestAdapter((request, _) async {
        expect(request.path, '/auth/login');
        loginStarted.complete();
        await releaseLogin.future;
        return _response(200, _updatedTokens);
      });
      final repository = getIt<AuthRepository>();
      final pendingLogin = repository.signIn(
        username: 'test-user',
        password: 'test-password',
      );
      await loginStarted.future;

      expect(await repository.logout(), isTrue);
      releaseLogin.complete();

      expect(await pendingLogin, isNot(SignInResult.success));
      expect(await repository.sessionForRequest(), isNull);
      expect(await storage.readTokens(), isNull);
    },
  );

  test('Secure storage failure still ends the in-memory session', () async {
    getIt.pushNewScope(
      init: (scope) =>
          scope.registerSingleton<TokenStorageService>(_FailingTokenStorage()),
    );
    final repository = getIt<AuthRepository>();
    expect(await repository.restoreSession(), isTrue);
    final provider = getIt<AuthProvider>();
    addTearDown(provider.dispose);
    final restored = Completer<void>();
    provider.addListener(() {
      if (!restored.isCompleted && provider.state == AuthState.authenticated) {
        restored.complete();
      }
    });
    await restored.future;

    await provider.logout();

    expect(await repository.sessionForRequest(), isNull);
    expect(provider.state, AuthState.unauthenticated);
    expect(
      provider.errorMessage,
      'Could not clear saved sign-in data from this device.',
    );
  });
}

const _originalTokens = {
  'accessToken': 'original-access',
  'refreshToken': 'original-refresh',
};

const _updatedTokens = {
  'accessToken': 'updated-access',
  'refreshToken': 'updated-refresh',
};

final _unauthorized = isA<DioException>().having(
  (error) => error.response?.statusCode,
  'statusCode',
  401,
);

ResponseBody _response(int status, [Map<String, String> body = const {}]) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

class _TestAdapter implements HttpClientAdapter {
  _TestAdapter(this._handler);

  final FutureOr<ResponseBody> Function(RequestOptions, String) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = await utf8.decoder
        .bind(requestStream ?? const Stream.empty())
        .join();
    return _handler(options, body);
  }

  @override
  void close({bool force = false}) {}
}

class _BlockedTokenStorage extends Fake implements TokenStorageService {
  final writeStarted = Completer<void>();
  final releaseWrite = Completer<void>();
  AuthTokensResponse? _tokens = AuthTokensResponse.fromJson(_originalTokens);

  @override
  Future<AuthTokensResponse?> readTokens() async => _tokens;

  @override
  Future<void> saveTokens(AuthTokensResponse tokens) async {
    writeStarted.complete();
    await releaseWrite.future;
    _tokens = tokens;
  }

  @override
  Future<void> clearTokens() async => _tokens = null;
}

class _FailingTokenStorage extends Fake implements TokenStorageService {
  @override
  Future<AuthTokensResponse?> readTokens() async =>
      AuthTokensResponse.fromJson(_originalTokens);

  @override
  Future<void> clearTokens() async {
    throw const TokenStorageException(TokenStorageOperation.delete);
  }
}
