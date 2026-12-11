class RefreshTokensRequest {
  const RefreshTokensRequest({required this.refreshToken, this.expiresInMins});

  final String refreshToken;
  final int? expiresInMins;

  Map<String, Object> toJson() {
    return {
      'refreshToken': refreshToken,
      if (expiresInMins case final minutes?) 'expiresInMins': minutes,
    };
  }
}
