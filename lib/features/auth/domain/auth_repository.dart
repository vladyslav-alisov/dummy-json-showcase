enum SignInResult {
  success,
  invalidCredentials,
  connectionError,
  timeout,
  unavailable,
  storageError,
}

typedef AuthRequestSession = ({
  Object id,
  int tokenRevision,
  String accessToken,
});

abstract interface class AuthRepository {
  Stream<void> get sessionInvalidations;

  Future<bool> restoreSession();

  Future<AuthRequestSession?> sessionForRequest();

  Future<bool> refreshSession({
    required Object sessionId,
    required int tokenRevision,
  });

  Future<void> invalidateSession();

  Future<SignInResult> signIn({
    required String username,
    required String password,
  });
}
