class AuthTokensResponse {
  const AuthTokensResponse._({
    required this.accessToken,
    required this.refreshToken,
  });

  factory AuthTokensResponse.fromJson(Object? json) {
    return switch (json) {
      {
        'accessToken': final String accessToken,
        'refreshToken': final String refreshToken,
      }
          when accessToken.trim().isNotEmpty &&
              refreshToken.trim().isNotEmpty =>
        AuthTokensResponse._(
          accessToken: accessToken,
          refreshToken: refreshToken,
        ),
      _ => throw const FormatException(
        'Invalid authentication token response.',
      ),
    };
  }

  final String accessToken;
  final String refreshToken;

  Map<String, String> toJson() {
    return {'accessToken': accessToken, 'refreshToken': refreshToken};
  }
}
