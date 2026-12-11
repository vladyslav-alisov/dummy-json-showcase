class LoginRequest {
  const LoginRequest({
    required this.username,
    required this.password,
    this.expiresInMins,
  });

  final String username;
  final String password;
  final int? expiresInMins;

  Map<String, Object> toJson() {
    return {
      'username': username,
      'password': password,
      if (expiresInMins case final minutes?) 'expiresInMins': minutes,
    };
  }
}
