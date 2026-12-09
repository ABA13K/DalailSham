import 'package:dali_alsham/core/network/remote_image.dart';
import 'package:dali_alsham/features/notifications/domain/entities/app_notification.dart';

/// JSON/DTO representation of [AppNotification].
class AppNotificationModel extends AppNotification {
  const AppNotificationModel({
    required super.id,
    required super.title,
    required super.body,
    super.imageUrl,
    super.type,
    super.data,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return AppNotificationModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: _text(json['title']) ?? '',
      body: _text(json['body']) ?? '',
      imageUrl: normalizeRemoteImageUrl(json['image']),
      type: _text(json['type']) ?? 'general',
      data: data is Map<String, dynamic> ? data : null,
    );
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

/// JSON/DTO representation of [NotificationRecipient].
class NotificationRecipientModel extends NotificationRecipient {
  const NotificationRecipientModel({
    required super.recipientId,
    required super.notification,
    super.isRead,
    super.readAt,
    super.createdAt,
  });

  factory NotificationRecipientModel.fromJson(Map<String, dynamic> json) {
    final notification = json['notification'];
    return NotificationRecipientModel(
      recipientId: (json['recipient_id'] as num?)?.toInt() ?? 0,
      isRead: json['is_read'] == true,
      readAt: _date(json['read_at']),
      createdAt: _date(json['created_at']),
      notification: AppNotificationModel.fromJson(
        notification is Map<String, dynamic> ? notification : const {},
      ),
    );
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}

/// JSON/DTO representation of [RegisteredDevice].
class RegisteredDeviceModel extends RegisteredDevice {
  const RegisteredDeviceModel({required super.deviceId, super.isGuest});

  factory RegisteredDeviceModel.fromJson(Map<String, dynamic> json) =>
      RegisteredDeviceModel(
        deviceId: (json['device_id'] as num?)?.toInt() ?? 0,
        isGuest: json['is_guest'] == true,
      );
}