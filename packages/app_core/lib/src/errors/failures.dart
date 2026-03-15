import 'package:equatable/equatable.dart';

/// Base failure type returned by use cases and repositories.
///
/// Failures are value objects and should be safe to surface in UI messages.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Failure describing network connectivity or timeouts.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Failure describing server-side errors.
class ServerFailure extends Failure {
  const ServerFailure({required String message, this.statusCode})
    : super(message);

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

/// Failure describing cache or persistence issues.
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// Failure describing parsing or serialization issues.
class ParsingFailure extends Failure {
  const ParsingFailure(super.message);
}

/// Failure describing unknown or unexpected errors.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
