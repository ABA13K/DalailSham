import 'package:equatable/equatable.dart';

/// What the backend broadcast: a title, a body and optionally a picture.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.imageUrl,
    this.type = 'general',
    this.data,
  });

  final int id;
  final String title;
  final String body;
  final String? imageUrl;
  final String type;
  final Map<String, dynamic>? data;

  @override
  List<Object?> get props => [id, title, body, imageUrl, type, data];
}

/// A message that arrived over FCM before the backend list caught up, so it can
/// be shown the moment it lands.
class IncomingPush extends Equatable {
  const IncomingPush({
    required this.id,
    required this.title,
    required this.body,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String body;
  final String? imageUrl;

  bool get hasContent => title.trim().isNotEmpty || body.trim().isNotEmpty;

  @override
  List<Object?> get props => [id, title, body, imageUrl];
}

/// One delivery of a notification to this device, which is what gets read.
class NotificationRecipient extends Equatable {
  const NotificationRecipient({
    required this.recipientId,
    required this.notification,
    this.isRead = false,
    this.readAt,
    this.createdAt,
  });

  final int recipientId;
  final bool isRead;
  final DateTime? readAt;
  final DateTime? createdAt;
  final AppNotification notification;

  NotificationRecipient markedRead(DateTime at) => NotificationRecipient(
    recipientId: recipientId,
    isRead: true,
    readAt: at,
    createdAt: createdAt,
    notification: notification,
  );

  @override
  List<Object?> get props => [
    recipientId,
    isRead,
    readAt,
    createdAt,
    notification,
  ];
}

/// One page of deliveries with the unread count the bell wears.
class NotificationPage {
  const NotificationPage({
    required this.recipients,
    required this.hasMore,
    this.unread = 0,
    this.isGuest = false,
    this.nextPage,
    this.total = 0,
  });

  final List<NotificationRecipient> recipients;
  final int unread;
  final bool isGuest;
  final bool hasMore;
  final int? nextPage;
  final int total;
}

/// The device row the backend created for this install's push token.
class RegisteredDevice extends Equatable {
  const RegisteredDevice({required this.deviceId, this.isGuest = false});

  final int deviceId;
  final bool isGuest;

  @override
  List<Object?> get props => [deviceId, isGuest];
}