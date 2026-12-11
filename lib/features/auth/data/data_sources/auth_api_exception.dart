enum AuthApiError {
  connection,
  timeout,
  http,
  invalidResponse,
  cancelled,
  unexpected,
}

class AuthApiException implements Exception {
  const AuthApiException(this.error, {this.statusCode});

  final AuthApiError error;
  final int? statusCode;

  @override
  String toString() {
    return 'AuthApiException(${error.name}'
        '${statusCode == null ? '' : ', HTTP $statusCode'})';
  }
}
