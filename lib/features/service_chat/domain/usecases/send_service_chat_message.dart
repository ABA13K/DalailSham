import 'package:equatable/equatable.dart';

import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/service_chat/domain/entities/service_chat_message.dart';
import 'package:dali_alsham/features/service_chat/domain/repositories/service_chat_repository.dart';

class SendServiceChatMessageParams extends Equatable {
  const SendServiceChatMessageParams({
    required this.conversationId,
    required this.text,
  });

  final int conversationId;
  final String text;

  @override
  List<Object?> get props => [conversationId, text];
}

/// Sends one line into a service chat room.
class SendServiceChatMessage
    implements UseCase<ServiceChatMessage, SendServiceChatMessageParams> {
  const SendServiceChatMessage(this._repository);

  final ServiceChatRepository _repository;

  @override
  Future<Result<ServiceChatMessage>> call(SendServiceChatMessageParams params) =>
      _repository.sendMessage(
        conversationId: params.conversationId,
        text: params.text,
      );
}
