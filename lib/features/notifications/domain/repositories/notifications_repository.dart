import 'package:dali_alsham/core/error/result.dart';

import '../entities/app_notification.dart';

abstract interface class NotificationsRepository {
  Future<Result<RegisteredDevice>> registerDevice({
    required String token,
    required String platform,
    required String deviceId,
    required String deviceName,
  });

  /// Stops deliveries to [token]; [authenticated] drops it from the reader's
  /// account too. Answers with the backend's message.
  Future<Result<String>> unregisterDevice({
    required String token,
    required String locale,
    required bool authenticated,
  });

  Future<Result<NotificationPage>> getNotifications({
    required String deviceToken,
    required String locale,
    required int page,
    required int perPage,
    required bool authenticated,
  });

  Future<Result<String>> markRead({
    required String deviceToken,
    required int recipientId,
    required bool authenticated,
  });

  Future<Result<int>> markAllRead({
    required String deviceToken,
    required bool authenticated,
  });
}
