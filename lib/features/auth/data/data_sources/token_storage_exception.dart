enum TokenStorageOperation { read, write, delete }

class TokenStorageException implements Exception {
  const TokenStorageException(this.operation);

  final TokenStorageOperation operation;

  @override
  String toString() => 'TokenStorageException(${operation.name})';
}
