import 'package:flutter_bloc/flutter_bloc.dart';

import '../../errors/failures.dart';
import '../../result/result.dart';

/// Base BLoC that standardizes handling of [Result] responses.
///
/// Provides helpers to map success/failure to UI states with minimal boilerplate.
abstract class ResultBloc<Event, State> extends Bloc<Event, State> {
  ResultBloc(super.initialState);

  /// Emit either success or failure state based on a [Result].
  void emitResult<T>(
    Result<T> result,
    Emitter<State> emit, {
    required State Function(Failure failure) onFailure,
    required State Function(T data) onSuccess,
  }) {
    result.fold(
      (failure) => emit(onFailure(failure)),
      (data) => emit(onSuccess(data)),
    );
  }

  /// Convenience helper for request -> loading -> success/failure flow.
  ///
  /// Emits [loadingState] before awaiting the request.
  Future<void> executeResult<T>({
    required Emitter<State> emit,
    required State loadingState,
    required Future<Result<T>> Function() request,
    required State Function(Failure failure) onFailure,
    required State Function(T data) onSuccess,
  }) async {
    emit(loadingState);

    final result = await request();
    emitResult(result, emit, onFailure: onFailure, onSuccess: onSuccess);
  }
}
