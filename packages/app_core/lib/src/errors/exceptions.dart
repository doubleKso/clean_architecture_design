/// Base exception type for app-layer failures.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() {
    return '$runtimeType: $message';
  }
}

/// Exception for network connectivity or timeout issues.
class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// Exception for server-side errors (non-2xx responses).
class ServerException extends AppException {
  const ServerException({required String message, this.statusCode})
    : super(message);

  final int? statusCode;
}

/// Exception for local cache or persistence failures.
class CacheException extends AppException {
  const CacheException(super.message);
}

/// Exception for payload parsing/format errors.
class ParseException extends AppException {
  const ParseException(super.message);
}

/// Exception for unexpected error types.
class UnknownException extends AppException {
  const UnknownException(super.message);
}
