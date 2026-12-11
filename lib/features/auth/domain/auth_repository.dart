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

enum AuthSessionEvent { invalidated, storageCleanupFailed }

abstract interface class AuthRepository {
  Stream<AuthSessionEvent> get sessionEvents;

  Future<bool> restoreSession();

  Future<AuthRequestSession?> sessionForRequest();

  Future<bool> refreshSession({
    required Object sessionId,
    required int tokenRevision,
  });

  Future<bool> logout();

  Future<SignInResult> signIn({
    required String username,
    required String password,
  });
}
