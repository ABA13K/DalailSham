import 'package:dali_alsham/core/error/result.dart';

import '../entities/service_chat_message.dart';
import '../entities/vendor_service_chat_conversations_page.dart';

abstract interface class VendorServiceChatRepository {
  Future<Result<VendorServiceChatConversationsPage>> getConversations({
    required int page,
    int perPage = 10,
  });

  Future<Result<List<ServiceChatMessage>>> getMessages({
    required int conversationId,
    required int page,
    int perPage = 10,
  });

  Future<Result<ServiceChatMessage>> sendMessage({
    required int conversationId,
    required String text,
  });
}
