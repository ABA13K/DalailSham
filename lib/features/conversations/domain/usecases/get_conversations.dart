import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/conversations/domain/entities/conversation.dart';
import 'package:dali_alsham/features/conversations/domain/repositories/conversations_repository.dart';

/// Every conversation the reader started, newest first.
class GetConversations implements UseCase<List<Conversation>, NoParams> {
  const GetConversations(this._repository);

  final ConversationsRepository _repository;

  @override
  Future<Result<List<Conversation>>> call(NoParams params) =>
      _repository.getConversations();
}
