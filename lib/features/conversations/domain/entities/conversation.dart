import 'package:equatable/equatable.dart';

/// One chat with the assistant, as the conversations listing returns it.
class Conversation extends Equatable {
  const Conversation({
    required this.id,
    required this.title,
    this.messagesCount = 0,
    this.lastMessageAt,
    this.lastMessage,
  });

  final int id;
  final String title;
  final int messagesCount;
  final DateTime? lastMessageAt;
  final String? lastMessage;

  @override
  List<Object?> get props => [
    id,
    title,
    messagesCount,
    lastMessageAt,
    lastMessage,
  ];
}
