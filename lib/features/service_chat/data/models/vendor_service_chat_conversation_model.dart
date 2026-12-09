import 'package:dali_alsham/features/service_chat/domain/entities/vendor_service_chat_conversation.dart';

/// JSON/DTO representation of [VendorServiceChatConversation].
class VendorServiceChatConversationModel extends VendorServiceChatConversation {
  const VendorServiceChatConversationModel({
    required super.id,
    required super.userName,
    super.userAvatar,
    super.lastMessage,
    super.lastMessageAt,
    super.unreadCount,
  });

  factory VendorServiceChatConversationModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final user = _map(json['user']);
    final lastMessage = _map(json['last_message']);
    return VendorServiceChatConversationModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userName: (user['full_name'] as String?) ?? '',
      userAvatar: user['avatar'] as String?,
      lastMessage: lastMessage['preview'] as String?,
      lastMessageAt: DateTime.tryParse(lastMessage['at'] as String? ?? ''),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
    );
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic> ? value : const <String, dynamic>{};
}
