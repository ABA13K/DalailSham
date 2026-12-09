import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/conversations/domain/entities/conversation.dart';
import 'package:dali_alsham/features/conversations/domain/repositories/conversations_repository.dart';

/// Opens a fresh conversation with the assistant.
class StartConversation implements UseCase<Conversation, NoParams> {
  const StartConversation(this._repository);

  final ConversationsRepository _repository;

  @override
  Future<Result<Conversation>> call(NoParams params) =>
      _repository.startConversation();
}
