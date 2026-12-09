import 'package:equatable/equatable.dart';

import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/conversations/domain/entities/send_message_result.dart';
import 'package:dali_alsham/features/conversations/domain/repositories/conversations_repository.dart';

class SendConversationMessageParams extends Equatable {
  const SendConversationMessageParams({required this.id, required this.text});

  final int id;
  final String text;

  @override
  List<Object?> get props => [id, text];
}

/// Sends one message into a conversation.
class SendConversationMessage
    implements UseCase<SendMessageResult, SendConversationMessageParams> {
  const SendConversationMessage(this._repository);

  final ConversationsRepository _repository;

  @override
  Future<Result<SendMessageResult>> call(
    SendConversationMessageParams params,
  ) => _repository.sendMessage(id: params.id, text: params.text);
}
