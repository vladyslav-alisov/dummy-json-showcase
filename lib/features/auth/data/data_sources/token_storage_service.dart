import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../models/auth_tokens_response.dart';
import 'token_storage_exception.dart';

class TokenStorageService {
  static const _tokenPairKey = 'auth_token_pair';

  final FlutterSecureStorage _storage = GetIt.instance<FlutterSecureStorage>();

  Future<void> saveTokens(AuthTokensResponse tokens) {
    final encodedTokens = jsonEncode(tokens.toJson());
    return _runStorageOperation(
      TokenStorageOperation.write,
      () => _storage.write(key: _tokenPairKey, value: encodedTokens),
    );
  }

  Future<AuthTokensResponse?> readTokens() async {
    final encodedTokens = await _runStorageOperation(
      TokenStorageOperation.read,
      () => _storage.read(key: _tokenPairKey),
    );
    if (encodedTokens == null) return null;

    try {
      return AuthTokensResponse.fromJson(jsonDecode(encodedTokens));
    } on FormatException {
      return null;
    }
  }

  Future<void> updateTokens(AuthTokensResponse tokens) => saveTokens(tokens);

  Future<void> clearTokens() {
    return _runStorageOperation(TokenStorageOperation.delete, () async {
      try {
        await _storage.delete(key: _tokenPairKey);
      } catch (_) {
        // An empty entry still prevents restoration if deletion fails.
        await _storage.write(key: _tokenPairKey, value: '');
      }
    });
  }

  Future<T> _runStorageOperation<T>(
    TokenStorageOperation operation,
    Future<T> Function() run,
  ) async {
    try {
      return await run();
    } catch (_) {
      throw TokenStorageException(operation);
    }
  }
}
