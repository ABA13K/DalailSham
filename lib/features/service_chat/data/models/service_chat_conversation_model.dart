import 'package:dali_alsham/features/service_chat/domain/entities/service_chat_conversation.dart';

/// JSON/DTO representation of [ServiceChatConversation].
class ServiceChatConversationModel extends ServiceChatConversation {
  const ServiceChatConversationModel({
    required super.id,
    required super.serviceId,
    required super.serviceName,
    super.serviceSlug,
    super.serviceImage,
    super.lastMessage,
    super.lastMessageAt,
    super.unreadCount,
  });

  factory ServiceChatConversationModel.fromJson(Map<String, dynamic> json) {
    final service = _map(json['service']);
    final lastMessage = _map(json['last_message']);
    return ServiceChatConversationModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      serviceId: (service['id'] as num?)?.toInt() ?? 0,
      serviceName: (service['name'] as String?) ?? '',
      serviceSlug: service['slug'] as String?,
      serviceImage: service['image'] as String?,
      lastMessage: lastMessage['preview'] as String?,
      lastMessageAt: DateTime.tryParse(lastMessage['at'] as String? ?? ''),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
    );
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic> ? value : const <String, dynamic>{};
}
