import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/notifications/domain/repositories/notifications_repository.dart';

class MarkAllNotificationsReadParams {
  const MarkAllNotificationsReadParams({
    required this.deviceToken,
    this.authenticated = false,
  });

  final String deviceToken;
  final bool authenticated;
}

/// Marks every delivery read; the answer is how many changed.
class MarkAllNotificationsRead
    implements UseCase<int, MarkAllNotificationsReadParams> {
  const MarkAllNotificationsRead(this._repository);

  final NotificationsRepository _repository;

  @override
  Future<Result<int>> call(MarkAllNotificationsReadParams params) =>
      _repository.markAllRead(
        deviceToken: params.deviceToken,
        authenticated: params.authenticated,
      );
}