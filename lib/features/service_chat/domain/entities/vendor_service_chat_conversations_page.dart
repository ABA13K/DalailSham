import 'package:equatable/equatable.dart';

import 'vendor_service_chat_conversation.dart';

/// One page of the signed-in vendor's chat threads, newest first.
class VendorServiceChatConversationsPage extends Equatable {
  const VendorServiceChatConversationsPage({
    required this.conversations,
    required this.hasMore,
    this.nextPage,
  });

  final List<VendorServiceChatConversation> conversations;
  final bool hasMore;
  final int? nextPage;

  @override
  List<Object?> get props => [conversations, hasMore, nextPage];
}
