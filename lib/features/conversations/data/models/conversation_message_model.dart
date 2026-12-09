import 'package:dali_alsham/features/conversations/domain/entities/conversation_message.dart';

import 'embedded_service_model.dart';

/// JSON/DTO representation of [ConversationMessage].
class ConversationMessageModel extends ConversationMessage {
  const ConversationMessageModel({
    required super.id,
    required super.role,
    required super.content,
    required super.createdAt,
    super.attachments,
    super.services,
  });

  factory ConversationMessageModel.fromJson(Map<String, dynamic> json) {
    return ConversationMessageModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      role: (json['role'] as String?) ?? 'assistant',
      content: (json['content'] as String?) ?? '',
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      attachments: [
        for (final item in _list(json['attachments']))
          if (item is String) item,
      ],
      services: [
        for (final item in _list(json['services']))
          if (item is Map<String, dynamic>) EmbeddedServiceModel.fromJson(item),
      ],
    );
  }

  static List<dynamic> _list(Object? value) => value is List ? value : const [];
}
