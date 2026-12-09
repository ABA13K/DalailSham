import 'package:dali_alsham/core/error/result.dart';

import '../entities/service_chat_conversations_page.dart';
import '../entities/service_chat_message.dart';

abstract interface class ServiceChatRepository {
  /// Opens (or re-opens) the chat room with the service, so it appears in the
  /// reader's list.
  Future<Result<void>> start({required int serviceId});

  /// The reader's chat rooms, newest first, one page at a time.
  Future<Result<ServiceChatConversationsPage>> getConversations({
    required int page,
    int perPage = 10,
  });

  /// The lines inside one room, oldest first.
  Future<Result<List<ServiceChatMessage>>> getMessages({
    required int conversationId,
    required int page,
    int perPage = 10,
  });

  /// Sends [text] into the room and returns the stored line.
  Future<Result<ServiceChatMessage>> sendMessage({
    required int conversationId,
    required String text,
  });
}
