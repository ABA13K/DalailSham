import 'package:equatable/equatable.dart';

import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/conversations/domain/entities/conversation_messages_page.dart';
import 'package:dali_alsham/features/conversations/domain/repositories/conversations_repository.dart';

class ConversationMessagesParams extends Equatable {
  const ConversationMessagesParams({
    required this.id,
    this.page = 1,
    this.perPage = 10,
  });

  final int id;
  final int page;
  final int perPage;

  @override
  List<Object?> get props => [id, page, perPage];
}

/// One page of the messages inside a conversation.
class GetConversationMessages
    implements UseCase<ConversationMessagesPage, ConversationMessagesParams> {
  const GetConversationMessages(this._repository);

  final ConversationsRepository _repository;

  @override
  Future<Result<ConversationMessagesPage>> call(
    ConversationMessagesParams params,
  ) => _repository.getMessages(
    id: params.id,
    page: params.page,
    perPage: params.perPage,
  );
}
