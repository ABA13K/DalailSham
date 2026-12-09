import 'package:equatable/equatable.dart';

import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/service_chat/domain/entities/service_chat_conversations_page.dart';
import 'package:dali_alsham/features/service_chat/domain/repositories/service_chat_repository.dart';

class ServiceChatConversationsParams extends Equatable {
  const ServiceChatConversationsParams({required this.page, this.perPage = 10});

  final int page;
  final int perPage;

  @override
  List<Object?> get props => [page, perPage];
}

/// Reads one page of the reader's service chat rooms.
class GetServiceChatConversations
    implements UseCase<ServiceChatConversationsPage, ServiceChatConversationsParams> {
  const GetServiceChatConversations(this._repository);

  final ServiceChatRepository _repository;

  @override
  Future<Result<ServiceChatConversationsPage>> call(
    ServiceChatConversationsParams params,
  ) => _repository.getConversations(page: params.page, perPage: params.perPage);
}
