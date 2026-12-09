import 'package:equatable/equatable.dart';

import 'embedded_service.dart';

/// One message inside a conversation, sent by the reader or the assistant.
class ConversationMessage extends Equatable {
  const ConversationMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    this.attachments = const [],
    this.services = const [],
  });

  final int id;

  /// `user` or `assistant`; decides which side of the bubble it lands on.
  final String role;
  final String content;
  final DateTime createdAt;
  final List<String> attachments;
  final List<EmbeddedService> services;

  bool get isMine => role == 'user';

  @override
  List<Object?> get props => [
    id,
    role,
    content,
    createdAt,
    attachments,
    services,
  ];
}
