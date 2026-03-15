import '../errors/failures.dart';
import 'result.dart';

/// Functional helpers for composing [Result] values.
extension ResultExtensions<T> on Result<T> {
  /// Transform the success value while preserving failures.
  Result<R> map<R>(R Function(T data) transform) {
    return fold(
      Result<R>.failure,
      (data) => Result<R>.success(transform(data)),
    );
  }

  /// Transform the success value into another [Result].
  Result<R> flatMap<R>(Result<R> Function(T data) transform) {
    return fold(Result<R>.failure, transform);
  }

  /// Async version of [map].
  Future<Result<R>> asyncMap<R>(Future<R> Function(T data) transform) async {
    return fold(
      (failure) async => Result<R>.failure(failure),
      (data) async => Result<R>.success(await transform(data)),
    );
  }

  /// Async version of [flatMap].
  Future<Result<R>> asyncFlatMap<R>(
    Future<Result<R>> Function(T data) transform,
  ) async {
    return fold(
      (failure) async => Result<R>.failure(failure),
      (data) async => transform(data),
    );
  }

  /// Transform only the failure side of the result.
  Result<T> mapFailure(Failure Function(Failure failure) transform) {
    return fold(
      (failure) => Result<T>.failure(transform(failure)),
      Result<T>.success,
    );
  }
}
