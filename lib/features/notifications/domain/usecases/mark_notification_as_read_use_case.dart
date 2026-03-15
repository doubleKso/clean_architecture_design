import 'package:app_core/app_core.dart';
import 'package:equatable/equatable.dart';

import '../repositories/notification_repository.dart';

/// Use case for Mark Notification As Read.
class MarkNotificationAsReadUseCase
    implements UseCase<void, MarkNotificationAsReadParams> {
  const MarkNotificationAsReadUseCase(this._repository);

  final NotificationRepository _repository;

  @override
  Future<Result<void>> call(MarkNotificationAsReadParams params) {
    return _repository.markAsRead(params.id);
  }
}

/// Parameters for Mark Notification As Read.
class MarkNotificationAsReadParams extends Equatable {
  const MarkNotificationAsReadParams(this.id);

  final String id;

  @override
  List<Object> get props => [id];
}
