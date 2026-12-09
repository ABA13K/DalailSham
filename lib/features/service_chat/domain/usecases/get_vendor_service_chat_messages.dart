import 'package:equatable/equatable.dart';

import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/service_chat/domain/entities/service_chat_message.dart';
import 'package:dali_alsham/features/service_chat/domain/repositories/vendor_service_chat_repository.dart';

class VendorServiceChatMessagesParams extends Equatable {
  const VendorServiceChatMessagesParams({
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

/// Reads the lines of one vendor chat thread.
class GetVendorServiceChatMessages
    implements UseCase<List<ServiceChatMessage>, VendorServiceChatMessagesParams> {
  const GetVendorServiceChatMessages(this._repository);

  final VendorServiceChatRepository _repository;

  @override
  Future<Result<List<ServiceChatMessage>>> call(
    VendorServiceChatMessagesParams params,
  ) => _repository.getMessages(
    conversationId: params.conversationId,
    page: params.page,
    perPage: params.perPage,
  );
}
