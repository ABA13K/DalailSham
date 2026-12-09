import 'package:equatable/equatable.dart';

import 'service_chat_conversation.dart';

/// One page of the signed-in reader's service chat rooms, newest first.
class ServiceChatConversationsPage extends Equatable {
  const ServiceChatConversationsPage({
    required this.conversations,
    required this.hasMore,
    this.nextPage,
  });

  final List<ServiceChatConversation> conversations;
  final bool hasMore;
  final int? nextPage;

  @override
  List<Object?> get props => [conversations, hasMore, nextPage];
}
