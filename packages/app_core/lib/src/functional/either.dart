/// Functional type representing either a left or right value.
///
/// By convention, left is failure and right is success.
sealed class Either<L, R> {
  const Either();

  /// Transform the value by providing handlers for both sides.
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight);

  bool get isLeft;
  bool get isRight;

  L? get leftOrNull;
  R? get rightOrNull;
}

/// Left side of [Either], typically used for failure.
class Left<L, R> extends Either<L, R> {
  const Left(this.value);

  final L value;

  @override
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) {
    return onLeft(value);
  }

  @override
  bool get isLeft => true;

  @override
  bool get isRight => false;

  @override
  L get leftOrNull => value;

  @override
  R? get rightOrNull => null;
}

/// Right side of [Either], typically used for success.
class Right<L, R> extends Either<L, R> {
  const Right(this.value);

  final R value;

  @override
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) {
    return onRight(value);
  }

  @override
  bool get isLeft => false;

  @override
  bool get isRight => true;

  @override
  L? get leftOrNull => null;

  @override
  R get rightOrNull => value;
}
