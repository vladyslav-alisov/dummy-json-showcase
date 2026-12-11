import 'package:get_it/get_it.dart';

import '../../domain/auth_repository.dart';
import '../data_sources/auth_api_exception.dart';
import '../data_sources/auth_api_service.dart';
import '../data_sources/token_storage_exception.dart';
import '../data_sources/token_storage_service.dart';
import '../models/login_request.dart';

class DummyJsonAuthRepository implements AuthRepository {
  final AuthApiService _authApi = GetIt.instance<AuthApiService>();
  final TokenStorageService _tokenStorage =
      GetIt.instance<TokenStorageService>();

  @override
  Future<bool> restoreSession() async {
    return await _tokenStorage.readTokens() != null;
  }

  @override
  Future<SignInResult> signIn({
    required String username,
    required String password,
  }) async {
    try {
      final tokens = await _authApi.login(
        LoginRequest(username: username, password: password),
      );
      await _tokenStorage.saveTokens(tokens);
      return SignInResult.success;
    } on AuthApiException catch (exception) {
      return switch (exception.error) {
        AuthApiError.http
            when exception.statusCode == 400 || exception.statusCode == 401 =>
          SignInResult.invalidCredentials,
        AuthApiError.connection => SignInResult.connectionError,
        AuthApiError.timeout => SignInResult.timeout,
        _ => SignInResult.unavailable,
      };
    } on TokenStorageException {
      return SignInResult.storageError;
    }
  }
}
