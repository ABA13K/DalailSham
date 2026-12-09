import 'package:dali_alsham/features/service_chat/domain/entities/service_chat_message.dart';

/// JSON/DTO representation of [ServiceChatMessage].
class ServiceChatMessageModel extends ServiceChatMessage {
  const ServiceChatMessageModel({
    required super.id,
    required super.isMine,
    required super.content,
    required super.createdAt,
  });

  factory ServiceChatMessageModel.fromJson(
    Map<String, dynamic> json, {
    String mineSender = 'user',
  }) {
    return ServiceChatMessageModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      isMine: (json['sender_type'] as String?) == mineSender,
      content: (json['content'] as String?) ?? '',
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
