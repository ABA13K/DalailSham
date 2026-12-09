import 'package:equatable/equatable.dart';

import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/service_chat/domain/entities/service_chat_message.dart';
import 'package:dali_alsham/features/service_chat/domain/repositories/service_chat_repository.dart';

class ServiceChatMessagesParams extends Equatable {
  const ServiceChatMessagesParams({
    required this.conversationId,
    required this.page,
    this.perPage = 10,
  });

  final int conversationId;
  final int page;
  final int perPage;

  @override
  List<Object?> get props => [conversationId, page, perPage];
}

/// Reads the lines of one service chat room.
class GetServiceChatMessages
    implements UseCase<List<ServiceChatMessage>, ServiceChatMessagesParams> {
  const GetServiceChatMessages(this._repository);

  final ServiceChatRepository _repository;

  @override
  Future<Result<List<ServiceChatMessage>>> call(
    ServiceChatMessagesParams params,
  ) => _repository.getMessages(
    conversationId: params.conversationId,
    page: params.page,
    perPage: params.perPage,
  );
}
