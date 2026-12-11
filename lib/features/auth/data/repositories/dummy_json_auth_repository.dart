import 'dart:async';

import 'package:get_it/get_it.dart';

import '../../domain/auth_repository.dart';
import '../data_sources/auth_api_exception.dart';
import '../data_sources/auth_api_service.dart';
import '../data_sources/token_storage_exception.dart';
import '../data_sources/token_storage_service.dart';
import '../models/auth_tokens_response.dart';
import '../models/login_request.dart';
import '../models/refresh_tokens_request.dart';

class DummyJsonAuthRepository implements AuthRepository, Disposable {
  DummyJsonAuthRepository() {
    _initialization = _loadStoredTokens();
  }

  final AuthApiService _authApi = GetIt.instance<AuthApiService>();
  final TokenStorageService _tokenStorage = GetIt.instance<TokenStorageService>();
  final _sessionEvents = StreamController<AuthSessionEvent>.broadcast();

  late final Future<void> _initialization;

  Future<void> _storageWrites = Future<void>.value();
  Object _sessionId = Object();
  int _tokenRevision = 0;
  AuthTokensResponse? _tokens;
  Future<bool>? _refreshInFlight;

  @override
  Stream<AuthSessionEvent> get sessionEvents => _sessionEvents.stream;

  Future<void> _loadStoredTokens() async {
    final sessionId = _sessionId;
    try {
      final tokens = await _tokenStorage.readTokens();
      if (_sessionId == sessionId) _tokens = tokens;
    } on TokenStorageException {
      // A storage read failure leaves the session unauthenticated.
    }
  }

  @override
  Future<bool> restoreSession() async {
    await _initialization;
    return _tokens != null;
  }

  @override
  Future<AuthRequestSession?> sessionForRequest() async {
    await _initialization;
    final tokens = _tokens;
    return tokens == null ? null : (id: _sessionId, tokenRevision: _tokenRevision, accessToken: tokens.accessToken);
  }

  @override
  Future<bool> refreshSession({required Object sessionId, required int tokenRevision}) async {
    await _initialization;
    final tokens = _tokens;
    if (tokens == null || sessionId != _sessionId) return false;
    if (tokenRevision != _tokenRevision) return true;

    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;

    late final Future<bool> refresh;
    refresh = _refreshTokens(tokens.refreshToken, _sessionId).whenComplete(() {
      if (identical(_refreshInFlight, refresh)) _refreshInFlight = null;
    });
    _refreshInFlight = refresh;
    return refresh;
  }

  Future<bool> _refreshTokens(String refreshToken, Object sessionId) async {
    try {
      final tokens = await _authApi.refreshTokens(RefreshTokensRequest(refreshToken: refreshToken));
      return await _persistTokens(tokens, sessionId, newSession: false);
    } on Exception {
      if (_sessionId == sessionId) await logout();
      return false;
    }
  }

  @override
  Future<SignInResult> signIn({required String username, required String password}) async {
    final sessionId = _sessionId;
    try {
      final tokens = await _authApi.login(LoginRequest(username: username, password: password));
      final saved = await _persistTokens(tokens, sessionId, newSession: true);
      return saved ? SignInResult.success : SignInResult.unavailable;
    } on AuthApiException catch (exception) {
      return switch (exception.error) {
        AuthApiError.http when exception.statusCode == 400 || exception.statusCode == 401 =>
          SignInResult.invalidCredentials,
        AuthApiError.connection => SignInResult.connectionError,
        AuthApiError.timeout => SignInResult.timeout,
        _ => SignInResult.unavailable,
      };
    } on TokenStorageException {
      return SignInResult.storageError;
    }
  }

  Future<bool> _persistTokens(AuthTokensResponse tokens, Object sessionId, {required bool newSession}) {
    return _serializeStorageWrite(() async {
      if (_sessionId != sessionId) return false;
      await _tokenStorage.saveTokens(tokens);
      if (_sessionId != sessionId) return false;
      if (newSession) {
        _sessionId = Object();
        _refreshInFlight = null;
      }
      _tokens = tokens;
      _tokenRevision++;
      return true;
    });
  }

  @override
  Future<bool> logout() async {
    final sessionId = Object();
    _sessionId = sessionId;
    _tokens = null;
    _refreshInFlight = null;
    // Order deletion after any write already in progress.
    final clearing = _serializeStorageWrite(_tokenStorage.clearTokens);
    _sessionEvents.add(AuthSessionEvent.invalidated);
    try {
      await clearing;
      return true;
    } on TokenStorageException {
      if (_sessionId == sessionId) {
        _sessionEvents.add(AuthSessionEvent.storageCleanupFailed);
      }
      return false;
    }
  }

  Future<T> _serializeStorageWrite<T>(Future<T> Function() write) {
    final result = _storageWrites.then((_) => write());
    _storageWrites = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  @override
  Future<void> onDispose() {
    _sessionId = Object();
    _tokens = null;
    _refreshInFlight = null;
    return _sessionEvents.close();
  }
}
