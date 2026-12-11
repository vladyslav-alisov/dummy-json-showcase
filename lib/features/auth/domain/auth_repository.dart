enum SignInResult { success, unavailable }

abstract interface class AuthRepository {
  Future<SignInResult> signIn({
    required String username,
    required String password,
  });
}
