import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/notifications/domain/entities/app_notification.dart';
import 'package:dali_alsham/features/notifications/domain/repositories/notifications_repository.dart';

class NotificationsParams {
  const NotificationsParams({
    required this.deviceToken,
    required this.locale,
    this.page = 1,
    this.perPage = 20,
    this.authenticated = false,
  });

  final String deviceToken;
  final String locale;
  final int page;
  final int perPage;
  final bool authenticated;
}

class GetNotifications
    implements UseCase<NotificationPage, NotificationsParams> {
  const GetNotifications(this._repository);

  final NotificationsRepository _repository;

  @override
  Future<Result<NotificationPage>> call(NotificationsParams params) =>
      _repository.getNotifications(
        deviceToken: params.deviceToken,
        locale: params.locale,
        page: params.page,
        perPage: params.perPage,
        authenticated: params.authenticated,
      );
}