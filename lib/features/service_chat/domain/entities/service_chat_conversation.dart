import 'package:equatable/equatable.dart';

/// One chat room between the signed-in reader and a service (vendor).
class ServiceChatConversation extends Equatable {
  const ServiceChatConversation({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    this.serviceSlug,
    this.serviceImage,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
  });

  final int id;

  /// The service the room is with; used to match it after a "start" call.
  final int serviceId;
  final String serviceName;
  final String? serviceSlug;
  final String? serviceImage;

  /// The newest line, if the room has any.
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;

  @override
  List<Object?> get props => [
    id,
    serviceId,
    serviceName,
    serviceSlug,
    serviceImage,
    lastMessage,
    lastMessageAt,
    unreadCount,
  ];
}
