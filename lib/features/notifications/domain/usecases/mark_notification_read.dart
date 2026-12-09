import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/notifications/domain/repositories/notifications_repository.dart';

class MarkNotificationReadParams {
  const MarkNotificationReadParams({
    required this.deviceToken,
    required this.recipientId,
    this.authenticated = false,
  });

  final String deviceToken;
  final int recipientId;
  final bool authenticated;
}

/// Marks one delivery read; the answer carries the backend's message.
class MarkNotificationRead
    implements UseCase<String, MarkNotificationReadParams> {
  const MarkNotificationRead(this._repository);

  final NotificationsRepository _repository;

  @override
  Future<Result<String>> call(MarkNotificationReadParams params) =>
      _repository.markRead(
        deviceToken: params.deviceToken,
        recipientId: params.recipientId,
        authenticated: params.authenticated,
      );
}