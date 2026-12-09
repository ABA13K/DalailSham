import 'package:dali_alsham/core/error/result.dart';

import '../entities/conversation.dart';
import '../entities/conversation_messages_page.dart';
import '../entities/send_message_result.dart';

abstract interface class ConversationsRepository {
  /// Starts a new, empty conversation and returns it.
  Future<Result<Conversation>> startConversation();

  /// Every conversation, newest first.
  Future<Result<List<Conversation>>> getConversations();

  /// One page of the messages inside [id].
  Future<Result<ConversationMessagesPage>> getMessages({
    required int id,
    required int page,
    int perPage = 10,
  });

  /// Sends [text] into conversation [id] and returns the assistant's reply.
  Future<Result<SendMessageResult>> sendMessage({
    required int id,
    required String text,
  });

  /// Deletes conversation [id].
  Future<Result<void>> deleteConversation(int id);
}
