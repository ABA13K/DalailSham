import 'package:equatable/equatable.dart';

import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/conversations/domain/repositories/conversations_repository.dart';

class DeleteConversationParams extends Equatable {
  const DeleteConversationParams({required this.id});

  final int id;

  @override
  List<Object?> get props => [id];
}

/// Deletes one conversation.
class DeleteConversation implements UseCase<void, DeleteConversationParams> {
  const DeleteConversation(this._repository);

  final ConversationsRepository _repository;

  @override
  Future<Result<void>> call(DeleteConversationParams params) =>
      _repository.deleteConversation(params.id);
}
