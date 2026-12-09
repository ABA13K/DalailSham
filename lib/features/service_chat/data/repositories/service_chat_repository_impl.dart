import 'package:dali_alsham/core/error/failures.dart';
import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/features/service_chat/data/datasources/service_chat_remote_datasource.dart';
import 'package:dali_alsham/features/service_chat/domain/entities/service_chat_conversations_page.dart';
import 'package:dali_alsham/features/service_chat/domain/entities/service_chat_message.dart';
import 'package:dali_alsham/features/service_chat/domain/repositories/service_chat_repository.dart';

class ServiceChatRepositoryImpl implements ServiceChatRepository {
  const ServiceChatRepositoryImpl(this._remoteDataSource);

  final ServiceChatRemoteDataSource _remoteDataSource;

  @override
  Future<Result<void>> start({required int serviceId}) =>
      _run(() => _remoteDataSource.start(serviceId: serviceId));

  @override
  Future<Result<ServiceChatConversationsPage>> getConversations({
    required int page,
    int perPage = 10,
  }) => _run(
    () => _remoteDataSource.getConversations(page: page, perPage: perPage),
  );

  @override
  Future<Result<List<ServiceChatMessage>>> getMessages({
    required int conversationId,
    required int page,
    int perPage = 10,
  }) => _run(
    () => _remoteDataSource.getMessages(
      conversationId: conversationId,
      page: page,
      perPage: perPage,
    ),
  );

  @override
  Future<Result<ServiceChatMessage>> sendMessage({
    required int conversationId,
    required String text,
  }) => _run(
    () => _remoteDataSource.sendMessage(
      conversationId: conversationId,
      text: text,
    ),
  );

  Future<Result<T>> _run<T>(Future<T> Function() request) async {
    try {
      return Success(await request());
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }
}
