import '../errors/failures.dart';
import '../functional/either.dart';

/// Represents a success or failure outcome of an operation.
///
/// Wraps [Either] to standardize error handling across layers.
class Result<T> {
  const Result._(this._value);

  /// Create a success result.
  factory Result.success(T value) {
    return Result<T>._(Right<Failure, T>(value));
  }

  /// Create a failure result.
  factory Result.failure(Failure failure) {
    return Result<T>._(Left<Failure, T>(failure));
  }

  final Either<Failure, T> _value;

  /// Whether the result is successful.
  bool get isSuccess => _value.isRight;

  /// Whether the result is a failure.
  bool get isFailure => _value.isLeft;

  /// Get the data if present, otherwise null.
  T? get dataOrNull => _value.rightOrNull;

  /// Get the failure if present, otherwise null.
  Failure? get failureOrNull => _value.leftOrNull;

  /// Transform the result by providing success and failure handlers.
  R fold<R>(
    R Function(Failure failure) onFailure,
    R Function(T data) onSuccess,
  ) {
    return _value.fold(onFailure, onSuccess);
  }
}
