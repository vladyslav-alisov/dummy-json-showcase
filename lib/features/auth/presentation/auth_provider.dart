import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import '../domain/auth_repository.dart';

enum AuthState { initializing, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    _sessionInvalidations = _repository.sessionInvalidations.listen(
      (_) => _onSessionInvalidated(),
    );
    unawaited(_restoreSession());
  }

  final AuthRepository _repository = GetIt.instance<AuthRepository>();
  late final StreamSubscription<void> _sessionInvalidations;

  AuthState _state = AuthState.initializing;
  int _sessionRevision = 0;
  bool _isSubmitting = false;
  bool _disposed = false;
  String? _errorMessage;

  AuthState get state => _state;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<void> _restoreSession() async {
    var hasSession = false;
    try {
      hasSession = await _repository.restoreSession();
    } on Exception {
      // Show sign-in quietly if storage is unavailable.
    }
    if (_disposed || _state != AuthState.initializing) return;
    _state = hasSession ? AuthState.authenticated : AuthState.unauthenticated;
    notifyListeners();
  }

  void _onSessionInvalidated() {
    _sessionRevision++;
    _state = AuthState.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }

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

  Future<void> signIn({
    required String username,
    required String password,
  }) async {
    if (_disposed || _state != AuthState.unauthenticated || _isSubmitting) {
      return;
    }

    _isSubmitting = true;
    _errorMessage = null;
    final sessionRevision = _sessionRevision;
    notifyListeners();

    try {
      final result = await _repository.signIn(
        username: username.trim(),
        password: password,
      );
      if (_sessionRevision != sessionRevision) return;
      if (result == SignInResult.success) _state = AuthState.authenticated;
      _errorMessage = switch (result) {
        SignInResult.success => null,
        SignInResult.invalidCredentials => 'Incorrect username or password.',
        SignInResult.connectionError =>
          'Could not reach the server. Check your connection and try again.',
        SignInResult.timeout => 'Sign-in timed out. Please try again.',
        SignInResult.unavailable => 'Sign-in is currently unavailable.',
        SignInResult.storageError =>
          'Could not save your session. Please try again.',
      };
    } on Exception {
      if (_sessionRevision == sessionRevision) {
        _errorMessage = 'Could not sign in. Please try again.';
      }
    } finally {
      _isSubmitting = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_sessionInvalidations.cancel());
    super.dispose();
  }
}
