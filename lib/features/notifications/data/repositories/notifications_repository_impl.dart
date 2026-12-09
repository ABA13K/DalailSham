import 'package:dali_alsham/core/error/failures.dart';
import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:dali_alsham/features/notifications/domain/entities/app_notification.dart';
import 'package:dali_alsham/features/notifications/domain/repositories/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._remoteDataSource);

  final NotificationsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<RegisteredDevice>> registerDevice({
    required String token,
    required String platform,
    required String deviceId,
    required String deviceName,
  }) async {
    try {
      return Success(
        await _remoteDataSource.registerDevice(
          token: token,
          platform: platform,
          deviceId: deviceId,
          deviceName: deviceName,
        ),
      );
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }

  @override
  Future<Result<String>> unregisterDevice({
    required String token,
    required String locale,
    required bool authenticated,
  }) async {
    try {
      return Success(
        await _remoteDataSource.unregisterDevice(
          token: token,
          locale: locale,
          authenticated: authenticated,
        ),
      );
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }

  @override
  Future<Result<NotificationPage>> getNotifications({
    required String deviceToken,
    required String locale,
    required int page,
    required int perPage,
    required bool authenticated,
  }) async {
    try {
      return Success(
        await _remoteDataSource.fetchNotifications(
          deviceToken: deviceToken,
          locale: locale,
          page: page,
          perPage: perPage,
          authenticated: authenticated,
        ),
      );
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }

  @override
  Future<Result<String>> markRead({
    required String deviceToken,
    required int recipientId,
    required bool authenticated,
  }) async {
    try {
      return Success(
        await _remoteDataSource.markRead(
          deviceToken: deviceToken,
          recipientId: recipientId,
          authenticated: authenticated,
        ),
      );
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }

  @override
  Future<Result<int>> markAllRead({
    required String deviceToken,
    required bool authenticated,
  }) async {
    try {
      return Success(
        await _remoteDataSource.markAllRead(
          deviceToken: deviceToken,
          authenticated: authenticated,
        ),
      );
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }
}
