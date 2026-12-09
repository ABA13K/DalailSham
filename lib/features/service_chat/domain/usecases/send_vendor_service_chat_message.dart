import 'package:equatable/equatable.dart';

import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/service_chat/domain/entities/service_chat_message.dart';
import 'package:dali_alsham/features/service_chat/domain/repositories/vendor_service_chat_repository.dart';

class SendVendorServiceChatMessageParams extends Equatable {
  const SendVendorServiceChatMessageParams({
    required this.conversationId,
    required this.text,
  });

  final int conversationId;
  final String text;

  @override
  List<Object?> get props => [conversationId, text];
}

/// Sends one line into a vendor chat thread.
class SendVendorServiceChatMessage
    implements
        UseCase<ServiceChatMessage, SendVendorServiceChatMessageParams> {
  const SendVendorServiceChatMessage(this._repository);

  final VendorServiceChatRepository _repository;

  @override
  Future<Result<ServiceChatMessage>> call(
    SendVendorServiceChatMessageParams params,
  ) => _repository.sendMessage(
    conversationId: params.conversationId,
    text: params.text,
  );
}
