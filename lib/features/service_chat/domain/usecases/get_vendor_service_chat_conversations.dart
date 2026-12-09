import 'package:equatable/equatable.dart';

import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/service_chat/domain/entities/vendor_service_chat_conversations_page.dart';
import 'package:dali_alsham/features/service_chat/domain/repositories/vendor_service_chat_repository.dart';

class VendorServiceChatConversationsParams extends Equatable {
  const VendorServiceChatConversationsParams({required this.page, this.perPage = 10});

  final int page;
  final int perPage;

  @override
  List<Object?> get props => [page, perPage];
}

/// Reads one page of the vendor's chat threads.
class GetVendorServiceChatConversations
    implements
        UseCase<
          VendorServiceChatConversationsPage,
          VendorServiceChatConversationsParams
        > {
  const GetVendorServiceChatConversations(this._repository);

  final VendorServiceChatRepository _repository;

  @override
  Future<Result<VendorServiceChatConversationsPage>> call(
    VendorServiceChatConversationsParams params,
  ) => _repository.getConversations(page: params.page, perPage: params.perPage);
}
