import 'package:dali_alsham/features/conversations/domain/entities/conversation.dart';

/// JSON/DTO representation of [Conversation].
class ConversationModel extends Conversation {
  const ConversationModel({
    required super.id,
    required super.title,
    super.messagesCount,
    super.lastMessageAt,
    super.lastMessage,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String?)?.trim() ?? '',
      messagesCount: (json['messages_count'] as num?)?.toInt() ?? 0,
      lastMessageAt: _date(json['last_message_at']),
      lastMessage: _text(json['last_message']),
    );
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static String? _text(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
