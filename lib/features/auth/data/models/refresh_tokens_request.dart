class RefreshTokensRequest {
  const RefreshTokensRequest({required this.refreshToken, this.expiresInMins});

  final String refreshToken;
  final int? expiresInMins;

  Map<String, Object> toJson() {
    return {'refreshToken': refreshToken, 'expiresInMins': ?expiresInMins};
  }
}
