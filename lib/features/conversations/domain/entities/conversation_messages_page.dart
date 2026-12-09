import 'package:equatable/equatable.dart';

import 'conversation_message.dart';

/// One page of a conversation's messages, with enough pagination to walk
/// backwards towards the oldest ones.
class ConversationMessagesPage extends Equatable {
  const ConversationMessagesPage({
    required this.messages,
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
  });

  /// Oldest-first, as the backend returns them.
  final List<ConversationMessage> messages;
  final int currentPage;
  final int lastPage;
  final int total;

  bool get hasOlder => currentPage > 1;
  int? get previousPage => hasOlder ? currentPage - 1 : null;

  @override
  List<Object?> get props => [messages, currentPage, lastPage, total];
}
