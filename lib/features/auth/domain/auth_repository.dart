enum SignInResult {
  success,
  invalidCredentials,
  connectionError,
  timeout,
  unavailable,
  storageError,
}

abstract interface class AuthRepository {
  Future<bool> restoreSession();

  Future<SignInResult> signIn({
    required String username,
    required String password,
  });
}
