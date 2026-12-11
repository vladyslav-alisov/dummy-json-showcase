import 'package:flutter/foundation.dart';

import '../domain/auth_repository.dart';

class LoginController extends ChangeNotifier {
  LoginController(this._repository);

  final AuthRepository _repository;

  bool _isSubmitting = false;
  bool _disposed = false;
  String? _errorMessage;

  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  static String? validateUsername(String? value) {
    return value == null || value.trim().isEmpty
        ? 'Enter your username.'
        : null;
  }

  static String? validatePassword(String? value) {
    return value == null || value.trim().isEmpty
        ? 'Enter your password.'
        : null;
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> submit({
    required String username,
    required String password,
  }) async {
    if (_isSubmitting) return;

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.signIn(
        username: username.trim(),
        password: password,
      );
      _errorMessage = switch (result) {
        SignInResult.success => null,
        SignInResult.unavailable => 'Sign-in is currently unavailable.',
      };
    } on Exception {
      _errorMessage = 'Could not sign in. Please try again.';
    } finally {
      _isSubmitting = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
