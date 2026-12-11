import '../../domain/auth_repository.dart';

class UnavailableAuthRepository implements AuthRepository {
  const UnavailableAuthRepository();

  @override
  Future<SignInResult> signIn({
    required String username,
    required String password,
  }) async => SignInResult.unavailable;
}
