import 'package:equatable/equatable.dart';

import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/service_chat/domain/repositories/service_chat_repository.dart';

class StartServiceChatParams extends Equatable {
  const StartServiceChatParams({required this.serviceId});

  final int serviceId;

  @override
  List<Object?> get props => [serviceId];
}

/// Opens the chat room with a service.
class StartServiceChat implements UseCase<void, StartServiceChatParams> {
  const StartServiceChat(this._repository);

  final ServiceChatRepository _repository;

  @override
  Future<Result<void>> call(StartServiceChatParams params) =>
      _repository.start(serviceId: params.serviceId);
}
